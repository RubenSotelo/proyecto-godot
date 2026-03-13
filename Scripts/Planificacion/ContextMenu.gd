extends PopupPanel
class_name ContextMenu

@onready var root: VBoxContainer = $Margin/VBox

var _current_character_id: String = ""
var _current_it: MapInteractable

func show_for(character_id: String, it: MapInteractable) -> void:
	_current_character_id = character_id
	_current_it = it

	for c in root.get_children():
		c.queue_free()

	if _current_character_id == "" or _current_it == null: return

	var estado = GameManager.ensure_state(it.id, it.tipo)
	var estado_string = "CERRADA" 
	
	# ¡CORREGIDO! Mapeo correcto de estados para todos los objetos
	if it.tipo == "DOOR" or it.tipo == "VAULT":
		estado_string = "ABIERTA" if estado.get("open", false) else "CERRADA"
	elif it.tipo == "CAMARA":
		estado_string = "ACTIVA" if estado.get("active", true) else "DESACTIVADA"
	elif it.tipo == "HOSTAGE":
		estado_string = estado.get("state", "FREE")

	var acciones = ActionResolver.obtener_acciones_posibles(_current_character_id, it.tipo, estado_string)

	var from_pos: Vector2 = SquadManager.get_character_pos(_current_character_id)
	var to_pos: Vector2 = _current_it.get_target_global_pos()
	var nav_map = _current_it.get_world_2d().navigation_map
	var ruta: PackedVector2Array = NavigationServer2D.map_get_path(nav_map, from_pos, to_pos, true)
	
	var distancia_real: float = 0.0
	if ruta.size() > 1:
		for i in range(ruta.size() - 1):
			distancia_real += ruta[i].distance_to(ruta[i + 1])
	else:
		distancia_real = 9999.0 
		
	var travel_s = ActionResolver.calcular_tiempo_viaje(_current_character_id, distancia_real)
	
	if distancia_real > 9000.0:
		var btn_error = Button.new()
		btn_error.text = "Camino Bloqueado"
		btn_error.disabled = true
		root.add_child(btn_error)
		popup_centered()
		return 

	for a in acciones:
		var action_id = a["id"]
		var action_s = ActionResolver.calcular_tiempo_ejecucion(_current_character_id, action_id)
		if action_id == "cruzar": action_s = 0.0

		var b = Button.new()
		b.text = "%s | Viaje: %.1fs | Acción: %.1fs" % [a["nombre"], travel_s, action_s]
		b.pressed.connect(func(): _on_action_pressed(action_id, travel_s, action_s))
		root.add_child(b)

	popup_centered()

func _on_action_pressed(action_id: String, travel_s: float, action_s: float) -> void:
	if _current_character_id == "" or _current_it == null:
		hide()
		return

	var to_pos: Vector2 = _current_it.get_target_global_pos()
	TimelineManager.agregar_accion(
		_current_character_id, action_id, _current_it.get_path(), travel_s, action_s
	)

	if action_id != "wait":
		SquadManager.set_character_pos(_current_character_id, to_pos)

	_simular_cambio_estado(action_id)
	hide()

func _simular_cambio_estado(action_id: String) -> void:
	var st = GameManager.ensure_state(_current_it.id, _current_it.tipo)
	
	match action_id:
		"forzar", "explotar", "abrir_seguro", "forzar_boveda", "cruzar":
			st["open"] = true
			
			# ¡CORREGIDO AQUÍ! Llamamos a la función segura
			if _current_it.has_method("set_door_blocked"):
				_current_it.set_door_blocked(false)
			
			# ¡VITAL! Desbloqueamos la zona para poder interactuar adentro
			if _current_it.target_zone_unlock != "":
				GameManager.unlock_zone(_current_it.target_zone_unlock)
				
		"desactivar", "hackear_red":
			st["active"] = false
		"tomar_rehen":
			st["state"] = "CAPTURED"
			
	GameManager.world_changed.emit()

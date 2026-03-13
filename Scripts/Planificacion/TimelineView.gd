extends Control
class_name TimelineView

@export var panel_height: float = 180.0
@export var seconds_to_px: float = 90.0 # Cuántos píxeles representa 1 segundo de juego

var _expanded: Dictionary = {}
var _scroll: ScrollContainer
var _vbox: VBoxContainer

func _ready() -> void:
	set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	offset_left = 0
	offset_right = 0
	offset_bottom = 0
	offset_top = -panel_height
	z_index = 1000

	_build_ui()
	refresh()
	
	# NUEVO: Nos conectamos a la señal del nuevo TimelineManager
	TimelineManager.timeline_actualizada.connect(refresh)

func _build_ui() -> void:
	_scroll = ScrollContainer.new()
	_scroll.anchor_left = 0
	_scroll.anchor_top = 0
	_scroll.anchor_right = 1
	_scroll.anchor_bottom = 1
	add_child(_scroll)

	_vbox = VBoxContainer.new()
	_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_scroll.add_child(_vbox)

func refresh() -> void:
	if _vbox == null:
		return

	# Limpiamos todo antes de redibujar
	for c in _vbox.get_children():
		c.queue_free()

	# Pedimos los IDs de los personajes al SquadManager
	var ids: Array = SquadManager.character_db.keys()
	ids.sort()

	# Calculamos el tiempo total del atraco para saber qué tan ancha debe ser la línea
	var total_end: float = 0.0
	for cid_any in ids:
		var cid := String(cid_any)
		var arr: Array = TimelineManager.obtener_timeline_personaje(cid)
		if arr.size() > 0:
			# Tomamos el tiempo de fin de la última acción
			total_end = maxf(total_end, float(arr[-1].get("tiempo_fin", 0.0)))

	# Dibujamos una fila por cada personaje
	for cid_any in ids:
		var cid := String(cid_any)
		var cdata: CharacterData = SquadManager.character_db[cid]
		_build_character_row(cid, cdata.nombre, total_end)

func _build_character_row(cid: String, display_name: String, total_end: float) -> void:
	if not _expanded.has(cid):
		_expanded[cid] = true

	var row := VBoxContainer.new()
	row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_theme_constant_override("separation", 2)

	# --- ENCABEZADO DE LA FILA (Botón y Nombre) ---
	var header := HBoxContainer.new()
	header.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(header)

	var toggle_btn := Button.new()
	toggle_btn.custom_minimum_size = Vector2(26, 0)
	var is_open: bool = bool(_expanded[cid])
	toggle_btn.text = "▾" if is_open else "▸"
	toggle_btn.pressed.connect(func():
		_expanded[cid] = not bool(_expanded[cid])
		refresh()
	)
	header.add_child(toggle_btn)

	var label := Label.new()
	label.text = display_name
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(label)

	# --- PISTA DE LA LÍNEA DE TIEMPO ---
	if is_open:
		var timeline := Control.new()
		timeline.custom_minimum_size = Vector2(0, 26)
		timeline.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(timeline)

		var bg := ColorRect.new()
		bg.color = Color(0, 0, 0, 0.25) # Fondo oscuro
		bg.set_anchors_preset(Control.PRESET_FULL_RECT)
		timeline.add_child(bg)

		var rail := Control.new()
		rail.set_anchors_preset(Control.PRESET_FULL_RECT)
		timeline.add_child(rail)

		# Pedimos las acciones ordenadas de este personaje
		var arr2: Array = TimelineManager.obtener_timeline_personaje(cid)
		
		for a in arr2:
			var s: float = float(a.get("tiempo_inicio", 0.0))
			var e: float = float(a.get("tiempo_fin", 0.0))
			var tipo_accion: String = String(a.get("tipo", ""))
			var id_accion: String = String(a.get("id", ""))
			
			var w: float = maxf((e - s) * seconds_to_px, 3.0) # Ancho en píxeles
			var x: float = s * seconds_to_px # Posición en X

			# Creamos el rectángulo visual de la acción
			var bar := ColorRect.new()
			bar.position = Vector2(x, 4)
			bar.size = Vector2(w, 18)
			
			if tipo_accion == "wait":
				bar.color = Color(0.5, 0.5, 0.5, 0.75) 
			else:
				bar.color = Color(0.2, 0.9, 1.0, 0.75) 
				
			# Añadimos un texto de ayuda al poner el mouse encima
			bar.tooltip_text = "%s (%.1fs)\n[Clic Derecho para Borrar]" % [tipo_accion, (e - s)]
			
			# ¡NUEVO! Conectamos el evento de entrada (clic) específicamente para este bloque
			bar.gui_input.connect(func(event: InputEvent):
				if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_RIGHT:
					# Llamamos a nuestro cerebro lógico para que destruya esta acción y sus dependencias
					TimelineManager.borrar_accion_en_cascada(id_accion)
			)
			
			rail.add_child(bar)

		# Aseguramos que el raíl se pueda scrollear si el plan es muy largo
		if total_end > 0.0:
			var total_px: float = total_end * seconds_to_px
			rail.custom_minimum_size = Vector2(total_px + 40.0, 0)

	_vbox.add_child(row)

extends Node2D
class_name PlanningController

@export var interactables_root: NodePath = NodePath("MapRoot/Interactables")
@export var crew_layer: NodePath = NodePath("MapRoot/CrewLayer")
@export var spawn_marker: NodePath = NodePath("MapRoot/SpawnEntrance")
@export var camera_path: NodePath = NodePath("MapRoot/Camera2D")

@onready var root_node: Node = get_node_or_null(interactables_root)
@onready var crew_root: Node2D = get_node_or_null(crew_layer) as Node2D
@onready var spawn: Node2D = get_node_or_null(spawn_marker) as Node2D
@onready var cam: Camera2D = get_node_or_null(camera_path) as Camera2D

var crew_nodes: Dictionary = {}

func _ready() -> void:
	if cam:
		cam.make_current()
		if spawn: cam.global_position = spawn.global_position

	_spawn_crew()

	if root_node:
		for n in root_node.get_children():
			if n is MapInteractable:
				(n as MapInteractable).clicked.connect(_on_interactable_clicked)

	SquadManager.character_pos_changed.connect(_on_character_pos_changed)
	SquadManager.selection_changed.connect(_refresh)
	GameManager.world_changed.connect(_refresh)
	
	if SquadManager.has_signal("navigation_changed"):
		SquadManager.navigation_changed.connect(force_nav_recalc)

	_refresh()

func _spawn_crew() -> void:
	if crew_root == null or spawn == null: return

	var ids: Array = []
	for k in SquadManager.character_db.keys(): ids.append(String(k))
	ids.sort()

	var i: int = 0
	for cid in ids:
		var cdata = SquadManager.character_db[cid]
		if cdata == null or cdata.escena_plan == null: continue

		var inst = cdata.escena_plan.instantiate()
		crew_root.add_child(inst)

		var world_p: Vector2 = spawn.global_position + Vector2(0, float(i) * 32.0)
		if inst is Node2D:
			inst.global_position = world_p
			inst.visible = true

		crew_nodes[cid] = inst
		SquadManager.init_character_pos(cid, world_p)
		i += 1

	GameManager.emit_signal("world_changed")

func _refresh() -> void:
	var sel: String = SquadManager.selected_character_id
	if root_node == null: return

	for n in root_node.get_children():
		if n is MapInteractable:
			var it: MapInteractable = n as MapInteractable
			var ok: bool = false
			
			# ¡CORREGIDO! Si la zona está en blanco, siempre se puede interactuar (Entrada)
			if sel != "" and (it.zona == "" or GameManager.is_zone_unlocked(it.zona)):
				var estado = GameManager.ensure_state(it.id, it.tipo)
				var estado_string = "CERRADA"
				
				if (it.tipo == "DOOR" or it.tipo == "VAULT") and estado.get("open", false) == true:
					estado_string = "ABIERTA"
				elif it.tipo == "CAMARA" and estado.get("active", true) == false:
					estado_string = "DESACTIVADA"
				elif it.tipo == "CAMARA" and estado.get("active", true) == true:
					estado_string = "ACTIVA"
				elif it.tipo == "HOSTAGE":
					estado_string = estado.get("state", "FREE")
					
				var acts := ActionResolver.obtener_acciones_posibles(sel, it.tipo, estado_string)
				ok = acts.size() > 0 
				
			it.set_highlight(ok)

func _on_interactable_clicked(it: MapInteractable) -> void:
	if SquadManager.selected_character_id == "": return
	if it.zona != "" and not GameManager.is_zone_unlocked(it.zona): return
		
	var context_menu = get_tree().current_scene.get_node_or_null("UI/ContextMenu")
	if context_menu and context_menu.has_method("show_for"):
		context_menu.show_for(SquadManager.selected_character_id, it)
	else:
		push_error("No se encontró el nodo UI/ContextMenu")

func _on_character_pos_changed(character_id: String, pos: Vector2) -> void:
	if not crew_nodes.has(character_id): return
	var inst: Node = crew_nodes[character_id]
	if inst and inst.has_method("move_to"):
		inst.move_to(pos)

func force_nav_recalc() -> void:
	for cid in crew_nodes.keys():
		var inst: Node = crew_nodes[cid]
		if inst and inst.has_node("NavigationAgent2D"):
			var nav: NavigationAgent2D = inst.get_node("NavigationAgent2D") as NavigationAgent2D
			if nav and nav.target_position != Vector2.ZERO:
				var t: Vector2 = nav.target_position
				nav.target_position = Vector2.ZERO
				nav.target_position = t

extends Area2D
class_name MapInteractable

signal clicked(it: MapInteractable)

@export var id: String = ""
@export var tipo: String = "DOOR"
@export var zona: String = ""
@export var target_zone_unlock: String = ""

@onready var target: Marker2D = get_node_or_null("Target")
@onready var door_blocker: StaticBody2D = get_node_or_null("DoorBlocker") as StaticBody2D

var _outline: Line2D

func _ready() -> void:
	# Hace clickeable el área
	input_pickable = true
	monitoring = true
	monitorable = true

	# Build highlight outline
	_outline = Line2D.new()
	_outline.visible = false
	_outline.width = 3.0
	_outline.default_color = Color(1, 1, 0.4, 1.0)
	add_child(_outline)
	_rebuild_outline()

	# ¡CORREGIDO AQUÍ! Evitamos el error del "disabled"
	if (tipo == "DOOR" or tipo == "VAULT") and door_blocker:
		var st = GameManager.ensure_state(id, tipo)
		var is_open = bool(st.get("open", false))
		set_door_blocked(not is_open) # Si está abierta (true), bloqueado es false

func _input_event(_viewport, event, _shape_idx) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		emit_signal("clicked", self)

func get_target_global_pos() -> Vector2:
	if target != null:
		return target.global_position
	return global_position

func set_highlight(on: bool) -> void:
	if _outline:
		_outline.visible = on

# NUEVA FUNCIÓN: Maneja la colisión de forma segura en Godot 4
func set_door_blocked(is_blocked: bool) -> void:
	if door_blocker:
		if is_blocked:
			# Enciende las colisiones
			door_blocker.process_mode = Node.PROCESS_MODE_INHERIT
		else:
			# Apaga el StaticBody2D por completo (los personajes pueden pasar)
			door_blocker.process_mode = Node.PROCESS_MODE_DISABLED

func _rebuild_outline() -> void:
	_outline.clear_points()
	var cs := get_node_or_null("CollisionShape2D") as CollisionShape2D
	if cs and cs.shape:
		if cs.shape is RectangleShape2D:
			var ext = (cs.shape as RectangleShape2D).size * 0.5
			_outline.add_point(cs.position + Vector2(-ext.x, -ext.y))
			_outline.add_point(cs.position + Vector2( ext.x, -ext.y))
			_outline.add_point(cs.position + Vector2( ext.x,  ext.y))
			_outline.add_point(cs.position + Vector2(-ext.x,  ext.y))
		else:
			_outline.add_point(cs.position + Vector2(-8,-8))
			_outline.add_point(cs.position + Vector2( 8,-8))
			_outline.add_point(cs.position + Vector2( 8, 8))
			_outline.add_point(cs.position + Vector2(-8, 8))

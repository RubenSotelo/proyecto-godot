extends Node2D
class_name PlanCharacter

@export var speed_px: float = 140.0

@onready var navigation_agent := $NavigationAgent2D
var anim_sprite: AnimatedSprite2D = null
var current_anim: String = ""

func _ready() -> void:
	anim_sprite = get_node_or_null("AnimatedSprite2D") as AnimatedSprite2D
	if anim_sprite == null:
		anim_sprite = find_child_of_type("AnimatedSprite2D") as AnimatedSprite2D

	_play_anim("idle")

func set_speed(v: float) -> void:
	speed_px = max(v, 1.0)

# Esta función es llamada por PlanningController cuando el ContextMenu emite la posición
func move_to(destination: Vector2) -> void:
	if navigation_agent != null:
		navigation_agent.target_position = destination
		_play_anim("walk")
	else:
		position = destination
		_play_anim("idle")

func _process(delta: float) -> void:
	if navigation_agent != null and not navigation_agent.is_navigation_finished():
		# Obtenemos el siguiente punto en la ruta generada por el mapa
		var next_pos = navigation_agent.get_next_path_position()
		var direccion = position.direction_to(next_pos)
		
		# Movemos al personaje
		position = position.move_toward(next_pos, speed_px * delta)
		
		# Hacemos que mire a la izquierda o derecha (Flip H)
		if anim_sprite != null:
			if direccion.x < -0.1:
				anim_sprite.flip_h = true
			elif direccion.x > 0.1:
				anim_sprite.flip_h = false
		
		_play_anim("walk")
	else:
		_play_anim("idle")

func _play_anim(anim_name: String) -> void:
	if anim_sprite == null or current_anim == anim_name:
		return
	if anim_sprite.sprite_frames != null and anim_sprite.sprite_frames.has_animation(anim_name):
		anim_sprite.play(anim_name)
		current_anim = anim_name

func find_child_of_type(_class_name: String) -> Node:
	for child in get_children():
		if str(child.get_class()) == _class_name:
			return child
		if child.get_child_count() > 0:
			var deeper = (child as Node).find_child_of_type(_class_name)
			if deeper != null: return deeper
	return null

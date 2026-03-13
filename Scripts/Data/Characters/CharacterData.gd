extends Resource
class_name CharacterData

@export var id: String
@export var nombre: String

@export var vida_max: int = 5
@export var fuerza: int = 1
@export var rapidez: float = 140.0
@export var habilidad: int = 0

@export var icono_plan: Texture2D
@export var escena_plan: PackedScene
@export var sprite_atraco: PackedScene

@export var tags: Array[String] = []

extends Resource
class_name WeaponData

@export var id: String
@export var nombre: String

@export var danio: int = 1
@export var tiempo_entre_disparos: float = 0.25
@export var disparos_por_rafaga: int = 1

@export var intimidacion: float = 1.0
@export var ruido: float = 1.0

@export var icono_plan: Texture2D
@export var escena_atraco: PackedScene

@export var tags: Array[String] = [] # ej: ["pistol","shotgun"]

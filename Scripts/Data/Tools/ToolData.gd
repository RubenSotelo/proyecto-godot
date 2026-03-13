extends Resource
class_name ToolData

@export var id: String
@export var nombre: String

@export var afecta_tipos: Array[String] = []  # ["CAMERA","VAULT","DOOR"]
@export var tiempo_base: float = 5.0
@export var objetivos_simultaneos: int = 1

@export var icono_plan: Texture2D
@export var escena_atraco: PackedScene

@export var tags: Array[String] = [] # ej: ["jammer","drill","card"]

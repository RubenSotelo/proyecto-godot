extends Node
# Autoload: SquadManager

signal selection_changed
signal character_pos_changed(character_id, pos)
signal navigation_changed

var pending_equip: Dictionary = {} # Guarda {"type": "WEAPON"/"TOOL", "id": "..."}
var selected_character_id: String = ""

# Bases de datos de recursos
var character_db: Dictionary = {} # id -> CharacterData
var weapon_db: Dictionary = {}    # id -> WeaponData
var tool_db: Dictionary = {}      # id -> ToolData

var crew_loadout: Dictionary = {} # id -> {weapon_id, tool_id}
var crew_plan_pos: Dictionary = {} # id -> Vector2

func _ready() -> void:
	# Rescatamos tu excelente sistema de carga automática
	_load_db_recursive("res://Scripts/Data/Characters", character_db)
	_load_db_recursive("res://Scripts/Data/Weapons", weapon_db)
	_load_db_recursive("res://Scripts/Data/Tools", tool_db)

	for cid in character_db.keys():
		crew_loadout[cid] = {"weapon_id":"", "tool_id":""}

func _load_db_recursive(dir_path: String, out_db: Dictionary) -> void:
	var d := DirAccess.open(dir_path)
	if d == null: return

	for f in d.get_files():
		if not (f.ends_with(".tres") or f.ends_with(".res")): continue
		var res = ResourceLoader.load(dir_path + "/" + f)
		if res == null: continue
		if res.has_method("get") and res.get("id") != null:
			out_db[res.id] = res

	for sub in d.get_directories():
		if sub.begins_with("."): continue
		_load_db_recursive(dir_path + "/" + sub, out_db)

# --- Gestión de Selección y Equipamiento ---
func set_selected_character(id: String) -> void:
	selected_character_id = id
	emit_signal("selection_changed")

func equip_weapon(character_id: String, weapon_id: String) -> void:
	crew_loadout[character_id]["weapon_id"] = weapon_id
	crew_loadout[character_id]["tool_id"] = ""
	GameManager.emit_signal("world_changed") # Avisamos al GameManager

func equip_tool(character_id: String, tool_id: String) -> void:
	crew_loadout[character_id]["tool_id"] = tool_id
	crew_loadout[character_id]["weapon_id"] = ""
	GameManager.emit_signal("world_changed")

# --- Lectura de Datos ---
func get_character_speed(character_id: String) -> float:
	if character_db.has(character_id):
		# Aquí luego podemos restarle la penalización de peso del arma
		return max(float(character_db[character_id].rapidez), 1.0)
	return 140.0

func init_character_pos(character_id: String, pos: Vector2) -> void:
	crew_plan_pos[character_id] = pos

func get_character_pos(character_id: String) -> Vector2:
	return crew_plan_pos.get(character_id, Vector2.ZERO)

func set_character_pos(character_id: String, pos: Vector2) -> void:
	crew_plan_pos[character_id] = pos
	emit_signal("character_pos_changed", character_id, pos)
	GameManager.emit_signal("world_changed")

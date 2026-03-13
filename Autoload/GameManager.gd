extends Node
# Autoload: GameManager

signal world_changed
signal money_changed(nuevo_monto)

var dinero_total: int = 0
var nivel_actual_id: String = ""

# Estado del nivel actual (sacado de tu código original)
var unlocked_zones: Dictionary = {"Calle": true, "Lobby": true}
var world_state: Dictionary = {}

func is_zone_unlocked(zona: String) -> bool:
	return bool(unlocked_zones.get(zona, false))

func unlock_zone(zona: String) -> void:
	if zona == "": return
	if not unlocked_zones.get(zona, false):
		unlocked_zones[zona] = true
		emit_signal("world_changed")

func ensure_state(id: String, tipo: String) -> Dictionary:
	if not world_state.has(id):
		var st: Dictionary = {}
		match tipo:
			"DOOR": st = {"open": false, "lock_state": "UNKNOWN"}
			"CAMERA": st = {"active": true}
			"VAULT": st = {"open": false, "lock_state": "UNKNOWN"}
			"HOSTAGE": st = {"state": "FREE"}
			"LOOT": st = {"picked": false}
			_: st = {}
		world_state[id] = st
	return world_state[id]

# --- NUEVO: Gestión de Economía ---
func sumar_dinero(cantidad: int) -> void:
	dinero_total += cantidad
	emit_signal("money_changed", dinero_total)

func gastar_dinero(cantidad: int) -> bool:
	if dinero_total >= cantidad:
		dinero_total -= cantidad
		emit_signal("money_changed", dinero_total)
		return true
	return false

extends Control
class_name WeaponsPanel

signal request_assign_to_character

@export var item_scene: PackedScene
@onready var list: VBoxContainer = $ScrollContainer/List

func _ready() -> void:
	refresh()
	GameManager.world_changed.connect(refresh)

func refresh() -> void:
	for c in list.get_children():
		c.queue_free()

	var ids := SquadManager.weapon_db.keys()
	ids.sort()

	for wid in ids:
		var wdata: WeaponData = SquadManager.weapon_db[wid]
		var item: IconItem = item_scene.instantiate()
		item.set_data(wdata.id, wdata.nombre, wdata.icono_plan)
		item.pressed.connect(func(): _on_weapon_pressed(wdata.id))
		list.add_child(item)

func _on_weapon_pressed(weapon_id: String) -> void:
	SquadManager.pending_equip = {"type":"WEAPON", "id": weapon_id}
	emit_signal("request_assign_to_character")

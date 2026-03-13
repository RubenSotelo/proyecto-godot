extends Control
class_name ToolsPanel

signal request_assign_to_character

@export var item_scene: PackedScene
@onready var list: VBoxContainer = $ScrollContainer/List

func _ready() -> void:
	refresh()
	GameManager.world_changed.connect(refresh)

func refresh() -> void:
	for c in list.get_children():
		c.queue_free()

	var ids := SquadManager.tool_db.keys()
	ids.sort()

	for tid in ids:
		var tdata: ToolData = SquadManager.tool_db[tid]
		var item: IconItem = item_scene.instantiate()
		item.set_data(tdata.id, tdata.nombre, tdata.icono_plan)
		item.pressed.connect(func(): _on_tool_pressed(tdata.id))
		list.add_child(item)

func _on_tool_pressed(tool_id: String) -> void:
	SquadManager.pending_equip = {"type":"TOOL", "id": tool_id}
	emit_signal("request_assign_to_character")

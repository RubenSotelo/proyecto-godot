extends Button
class_name IconItem

@onready var icon_rect: TextureRect = $VBoxContainer/Icon
@onready var name_label: Label = $VBoxContainer/Name
@onready var sub_label: Label = get_node_or_null("VBoxContainer/Sub") as Label

var item_id: String = ""

func set_data(id: String, display_name: String, tex: Texture2D) -> void:
	item_id = id
	if not is_node_ready():
		await ready
	name_label.text = display_name
	icon_rect.texture = tex

func set_sub(subtext: String) -> void:
	if not is_node_ready():
		await ready
	if sub_label == null:
		return
	sub_label.text = subtext

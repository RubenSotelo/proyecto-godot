extends Control
class_name CharactersPanel

@export var item_scene: PackedScene
@onready var list: VBoxContainer = $ScrollContainer/List

func _ready() -> void:
	refresh()
	GameManager.world_changed.connect(refresh)
	SquadManager.selection_changed.connect(_update_selection_visual)
	_update_selection_visual()

func refresh() -> void:
	for c in list.get_children():
		c.queue_free()

	var ids: Array = SquadManager.character_db.keys()
	ids.sort()

	for cid in ids:
		var cdata: CharacterData = SquadManager.character_db[cid]
		var item: IconItem = item_scene.instantiate()

		item.set_data(cdata.id, cdata.nombre, cdata.icono_plan)
		item.pressed.connect(func(): _on_character_pressed(cdata.id))

		# ----- SUBTEXTO (equipo actual) -----
		var loadout: Dictionary = SquadManager.crew_loadout.get(cdata.id, {"weapon_id":"", "tool_id":""})
		var wid: String = String(loadout.get("weapon_id", ""))
		var tid: String = String(loadout.get("tool_id", ""))

		var sub_text: String = "Sin equipo"
		if wid != "" and SquadManager.weapon_db.has(wid):
			sub_text = "Arma: %s" % SquadManager.weapon_db[wid].nombre
		elif tid != "" and SquadManager.tool_db.has(tid):
			sub_text = "Herr: %s" % SquadManager.tool_db[tid].nombre

		if item.has_method("set_sub"):
			item.set_sub(sub_text)
		else:
			item.tooltip_text = sub_text

		list.add_child(item)

	_update_selection_visual()

func _on_character_pressed(cid: String) -> void:
	# Si hay equipo pendiente, lo asigna al personaje clickeado
	if SquadManager.pending_equip.has("type"):
		var t: String = String(SquadManager.pending_equip["type"])
		var pid: String = String(SquadManager.pending_equip["id"])

		if t == "TOOL":
			SquadManager.equip_tool(cid, pid)
		elif t == "WEAPON":
			SquadManager.equip_weapon(cid, pid)

		SquadManager.pending_equip = {}

	# Selección activa para interactuar en el mapa
	SquadManager.set_selected_character(cid)

func _update_selection_visual() -> void:
	var selected: String = SquadManager.selected_character_id

	for child in list.get_children():
		if child is IconItem:
			var is_sel: bool = (child.item_id == selected)
			child.modulate = Color(1, 1, 1, 1)
			if is_sel:
				child.modulate = Color(1, 1, 0.7, 1)

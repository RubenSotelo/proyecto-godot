extends Control
class_name SidePanelController

@onready var tabs: TabContainer = $Content/TabContainer

@onready var btn_personajes: Button = $Buttons/BtnPersonaje
@onready var btn_herramientas: Button = $Buttons/BtnHerramienta
@onready var btn_armas: Button = $Buttons/BtnArma

func _ready() -> void:
	# Oculta pestañas
	if tabs.has_method("set_tabs_visible"):
		tabs.set_tabs_visible(false)
	elif "tabs_visible" in tabs:
		tabs.tabs_visible = false

	# Botones cambian panel
	btn_personajes.pressed.connect(func(): tabs.current_tab = 0)
	btn_herramientas.pressed.connect(func(): tabs.current_tab = 1)
	btn_armas.pressed.connect(func(): tabs.current_tab = 2)

	# Muestra personajes por defecto
	tabs.current_tab = 0

	# Conecta señales de Tools/Weapons -> abrir personajes
	_wire_assign_signal(1) # ToolsPanel
	_wire_assign_signal(2) # WeaponsPanel

func _wire_assign_signal(tab_index: int) -> void:
	var panel: Control = tabs.get_tab_control(tab_index)
	if panel != null and panel.has_signal("request_assign_to_character"):
		panel.connect("request_assign_to_character", Callable(self, "_open_characters"))

func _open_characters() -> void:
	tabs.current_tab = 0

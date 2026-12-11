extends Control

@onready var menu_screens: Control = $MenuScreens

func _ready() -> void:
	menu_screens.level_selected.connect(_start_selected_level)
	menu_screens.volume_changed.connect(_set_volume)
	menu_screens.sfx_volume_changed.connect(_set_sfx_volume)
	menu_screens.return_to_menu_requested.connect(_show_main_page)

func _start_selected_level(level_index: int) -> void:
	GameState.selected_level = level_index
	get_tree().change_scene_to_file("res://scenes/main.tscn")

func _show_main_page() -> void:
	menu_screens.show_page("main")

func _set_volume(volume: float) -> void:
	GameState.apply_master_volume(volume)

func _set_sfx_volume(volume: float) -> void:
	GameState.apply_sfx_volume(volume)

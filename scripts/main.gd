extends Node2D

const PLAYER_START := Vector2(640.0, 360.0)
const FISH_SCENE := preload("res://scenes/fish.tscn")
const UNDERWATER_BG := preload("res://assets/ui/settings_bg.jpg")
const ANIM_SHADER: Shader = preload("res://shaders/underwater_anim.gdshader")
const SPAWN_POSITIONS := [
	Vector2(180, 195), Vector2(420, 240), Vector2(840, 185), Vector2(1090, 260),
	Vector2(240, 370), Vector2(490, 430), Vector2(790, 350), Vector2(1050, 440),
	Vector2(170, 520), Vector2(430, 540), Vector2(830, 525), Vector2(1080, 535),
]

@onready var score_manager: Node = $ScoreManager
@onready var mission_manager: Node = $MissionManager
@onready var fish_container: Node2D = $FishContainer
@onready var player: Node2D = $Player
@onready var score_label: Label = $GameplayUI/Score
@onready var score_feedback_label: Label = $GameplayUI/ScoreFeedback
@onready var mission_label: Label = $GameplayUI/Mission
@onready var objective_label: Label = $GameplayUI/Objective
@onready var mission_result_label: Label = $GameplayUI/MissionResult
@onready var timer_label: Label = $GameplayUI/Timer
@onready var game_screens: Control = $GameScreens

var _feedback_time := 0.0
var _mission_score_checkpoint := 0

func _ready() -> void:
	# Animated underwater background (replaces static _draw() texture).
	_add_animated_bg()

	score_manager.score_changed.connect(_on_score_changed)
	mission_manager.mission_started.connect(_on_mission_started)
	mission_manager.mission_progress_changed.connect(_on_mission_progress_changed)
	mission_manager.mission_completed.connect(_on_mission_completed)
	mission_manager.mission_failed.connect(_on_mission_failed)
	mission_manager.time_changed.connect(_on_time_changed)
	game_screens.next_level_requested.connect(_start_next_level)
	game_screens.retry_requested.connect(_retry_level)
	game_screens.return_to_menu_requested.connect(_return_to_main_menu)
	$Instructions.hide()
	$GameplayUI.hide()
	_update_score_label(0)
	mission_manager.start_mission(GameState.selected_level)
	game_screens.show_page("hud")

func _add_animated_bg() -> void:
	## Insert a full-viewport animated TextureRect on a background CanvasLayer
	## so it always renders behind gameplay nodes.
	var cl := CanvasLayer.new()
	cl.layer = -10
	add_child(cl)

	var bg := TextureRect.new()
	bg.texture = UNDERWATER_BG
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE

	var mat := ShaderMaterial.new()
	mat.shader = ANIM_SHADER
	bg.material = mat
	cl.add_child(bg)



func _start_next_level() -> void:
	mission_manager.start_next_mission()
	game_screens.show_page("hud")

func _retry_level() -> void:
	mission_manager.retry_current_mission()
	game_screens.show_page("hud")

func _return_to_main_menu() -> void:
	get_tree().change_scene_to_file("res://scenes/main_menu.tscn")

func _show_settings_message() -> void:
	$MainMenu/SettingsHint.show()

func _quit_game() -> void:
	get_tree().quit()

func _process(delta: float) -> void:
	if _feedback_time <= 0.0:
		return
	_feedback_time -= delta
	if _feedback_time <= 0.0:
		score_feedback_label.hide()

func _on_fish_caught(fish_kind: int) -> void:
	score_manager.award_for_fish(fish_kind)
	mission_manager.register_catch(fish_kind)

func _on_score_changed(total_score: int, gained_points: int) -> void:
	_update_score_label(total_score)
	game_screens.update_hud(total_score, timer_label.text, objective_label.text)
	if gained_points <= 0:
		return
	score_feedback_label.text = "+%d" % gained_points
	score_feedback_label.show()
	_feedback_time = 0.8

func _update_score_label(total_score: int) -> void:
	score_label.text = "SKOR: %d" % total_score

func _on_mission_started(mission_number: int, requirements: Dictionary) -> void:
	_mission_score_checkpoint = int(score_manager.get("total_score"))
	mission_label.text = "MISI %d" % mission_number
	mission_result_label.hide()
	game_screens.set_hud_level(mission_number)
	_spawn_mission_fish(requirements)

func _on_mission_progress_changed(_requirements: Dictionary, _captured: Dictionary) -> void:
	objective_label.text = "Target: %s" % mission_manager.objective_text()
	game_screens.update_hud(int(score_manager.get("total_score")), timer_label.text, mission_manager.objective_text())

func _on_mission_completed(mission_number: int, game_won: bool) -> void:
	mission_result_label.show()
	if game_won:
		mission_result_label.text = "SEMUA MISI SELESAI!\nKamu berhasil menguasai Arus Nusantara."
	else:
		mission_result_label.text = "MISI %d SELESAI!\nTekan N untuk memulai misi berikutnya." % mission_number
	$Instructions.hide()
	$GameplayUI.hide()
	game_screens.show_win(mission_number, game_won)

func _on_mission_failed(mission_number: int) -> void:
	score_manager.set_total_score(_mission_score_checkpoint)
	for fish in fish_container.get_children():
		fish.queue_free()
	player.call("reset_for_level")
	objective_label.text = "Waktu habis. Target belum tercapai."
	mission_result_label.text = "MISI %d GAGAL!\nTekan Enter untuk mengulang misi ini." % mission_number
	mission_result_label.show()
	$Instructions.hide()
	$GameplayUI.hide()
	game_screens.show_lose(mission_number)

func _on_time_changed(time_remaining: float) -> void:
	var remaining_seconds := ceili(time_remaining)
	timer_label.text = "WAKTU: %d:%02d" % [floori(remaining_seconds / 60.0), remaining_seconds % 60]
	game_screens.update_hud(int(score_manager.get("total_score")), timer_label.text, mission_manager.objective_text())

func _spawn_mission_fish(requirements: Dictionary) -> void:
	for fish in fish_container.get_children():
		fish.queue_free()
	var positions := SPAWN_POSITIONS.duplicate()
	positions.shuffle()
	var viewport_w := get_viewport_rect().size.x
	var spawn_index := 0
	var offscreen_wave := 0

	for fish_kind in requirements:
		for amount in int(requirements[fish_kind]):
			var fish := FISH_SCENE.instantiate()
			fish.set("fish_kind", fish_kind)

			# Spawn ~55% of fish outside the left/right screen edges so they swim in naturally.
			if spawn_index % 2 == 1:
				var from_left := (offscreen_wave % 2 == 0)
				var margin := 80.0 + float(offscreen_wave / 2) * 55.0
				var spawn_x := -margin if from_left else viewport_w + margin
				var spawn_y := randf_range(170.0, 540.0)
				fish.position = Vector2(spawn_x, spawn_y)
				fish.set("swim_direction", Vector2.RIGHT if from_left else Vector2.LEFT)
				offscreen_wave += 1
			else:
				var base_pos: Vector2 = positions[(spawn_index / 2) % positions.size()]
				fish.position = base_pos + Vector2(randf_range(-35.0, 35.0), randf_range(-25.0, 25.0))
				fish.set("swim_direction", Vector2.RIGHT if spawn_index % 4 == 0 else Vector2.LEFT)

			fish_container.add_child(fish)
			fish.connect("caught", _on_fish_caught)
			spawn_index += 1

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_N:
		mission_manager.start_next_mission()
	if event is InputEventKey and event.pressed and not event.echo and (event.keycode == KEY_ENTER or event.keycode == KEY_KP_ENTER):
		mission_manager.retry_current_mission()

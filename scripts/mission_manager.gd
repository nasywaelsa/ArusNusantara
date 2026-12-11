extends Node

signal mission_started(mission_number: int, requirements: Dictionary)
signal mission_progress_changed(requirements: Dictionary, captured: Dictionary)
signal mission_completed(mission_number: int, game_won: bool)
signal mission_failed(mission_number: int)
signal time_changed(time_remaining: float)

const FISH_NAMES := {
	0: "Baronang",
	1: "Kakap",
	2: "Barakuda",
	3: "Sarden",
}

const MISSIONS := [
	{0: 10},
	{1: 8, 0: 6},
	{2: 7, 1: 6, 0: 5},
]

const TIME_LIMITS := [24.0, 34.0, 42.0]

var active_mission_index := -1
var captured: Dictionary = {}
var awaiting_next_mission := false
var game_won := false
var time_remaining := 0.0
var mission_running := false

func start_first_mission() -> void:
	_start_mission(0)

func start_mission(mission_index: int) -> void:
	if mission_index < 0 or mission_index >= MISSIONS.size():
		return
	_start_mission(mission_index)

func start_next_mission() -> void:
	if not awaiting_next_mission or game_won:
		return
	_start_mission(active_mission_index + 1)

func retry_current_mission() -> void:
	if mission_running or game_won or active_mission_index < 0:
		return
	_start_mission(active_mission_index)

func _process(delta: float) -> void:
	if not mission_running:
		return
	time_remaining = maxf(0.0, time_remaining - delta)
	time_changed.emit(time_remaining)
	if is_zero_approx(time_remaining):
		mission_running = false
		mission_failed.emit(active_mission_index + 1)

func register_catch(fish_kind: int) -> void:
	if not mission_running or awaiting_next_mission or game_won or active_mission_index < 0:
		return
	var requirements: Dictionary = MISSIONS[active_mission_index]
	if not requirements.has(fish_kind):
		return
	captured[fish_kind] = int(captured.get(fish_kind, 0)) + 1
	mission_progress_changed.emit(requirements, captured)
	if _are_requirements_complete(requirements):
		mission_running = false
		awaiting_next_mission = true
		game_won = active_mission_index == MISSIONS.size() - 1
		mission_completed.emit(active_mission_index + 1, game_won)

func objective_text() -> String:
	if active_mission_index < 0:
		return ""
	var parts: Array[String] = []
	var requirements: Dictionary = MISSIONS[active_mission_index]
	for fish_kind in requirements:
		parts.append("%s %d/%d" % [FISH_NAMES[fish_kind], int(captured.get(fish_kind, 0)), requirements[fish_kind]])
	return " · ".join(parts)

func _start_mission(mission_index: int) -> void:
	active_mission_index = mission_index
	captured = {}
	awaiting_next_mission = false
	time_remaining = TIME_LIMITS[active_mission_index]
	mission_running = true
	mission_started.emit(active_mission_index + 1, MISSIONS[active_mission_index])
	mission_progress_changed.emit(MISSIONS[active_mission_index], captured)
	time_changed.emit(time_remaining)

func _are_requirements_complete(requirements: Dictionary) -> bool:
	for fish_kind in requirements:
		if int(captured.get(fish_kind, 0)) < int(requirements[fish_kind]):
			return false
	return true

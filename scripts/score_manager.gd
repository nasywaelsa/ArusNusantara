extends Node

signal score_changed(total_score: int, gained_points: int)

const FISH_POINTS := {
	0: 10, # Baronang
	1: 20, # Kakap
	2: 30, # Barakuda
	3: 5,  # Sarden
}

var total_score := 0

func award_for_fish(fish_kind: int) -> void:
	var gained_points := int(FISH_POINTS.get(fish_kind, 0))
	if gained_points <= 0:
		return
	total_score += gained_points
	score_changed.emit(total_score, gained_points)

func set_total_score(new_total: int) -> void:
	total_score = max(0, new_total)
	score_changed.emit(total_score, 0)

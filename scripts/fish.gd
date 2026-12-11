extends Area2D

signal caught(fish_kind: int)

enum FishKind { BARONANG, KAKAP, BARAKUDA, SARDEN }

const FISH_SHEET: Texture2D = preload("res://assets/ui/level_fish_sheet.png")
const FISH_SWIM_SHADER: Shader = preload("res://shaders/fish_swim.gdshader")
const FISH_SPRITE_CONFIG := {
	FishKind.BARONANG: { "region": Rect2(21.0, 156.0, 445.0, 292.0), "target_width": 84.0, "freq": 6.5 },
	FishKind.KAKAP: { "region": Rect2(750.0, 148.0, 510.0, 324.0), "target_width": 94.0, "freq": 7.8 },
	FishKind.BARAKUDA: { "region": Rect2(258.0, 645.0, 777.0, 244.0), "target_width": 132.0, "freq": 9.5 },
	FishKind.SARDEN: { "region": Rect2(258.0, 645.0, 777.0, 244.0), "target_width": 72.0, "freq": 8.8 },
}

@export var fish_kind: FishKind = FishKind.BARONANG
@export var swim_direction := Vector2.RIGHT
@export var play_area_padding := 56.0

var _is_caught := false
var _caught_display_time := 0.0
var _turn_time := 0.0
var _swim_phase := 0.0
var _target_direction := Vector2.RIGHT
var _base_scale := Vector2.ONE
var _has_entered_play_area := false
var _sprite: Sprite2D

func _ready() -> void:
	add_to_group("fish")
	swim_direction = swim_direction.normalized()
	_has_entered_play_area = _is_inside_play_area(global_position)
	# Keep off-screen spawns swimming straight into the play area initially.
	_target_direction = swim_direction if not _has_entered_play_area else swim_direction.rotated(randf_range(-0.35, 0.35)).normalized()
	_turn_time = randf_range(1.2, 3.0)
	_swim_phase = randf_range(0.0, TAU)
	_setup_sprite()
	_update_sprite_orientation(0.0)
	queue_redraw()

func _physics_process(delta: float) -> void:
	if _is_caught:
		_caught_display_time -= delta
		if _caught_display_time <= 0.0:
			queue_free()
		return

	_update_swim_direction(delta)
	var freq := float(FISH_SPRITE_CONFIG.get(fish_kind, FISH_SPRITE_CONFIG[FishKind.BARONANG]).get("freq", 7.0))
	_swim_phase += delta * freq
	# Burst-and-glide speed modulation synchronized with tail beats.
	var burst := 0.84 + 0.24 * sin(_swim_phase)
	global_position += swim_direction * (_get_speed() * burst) * delta
	_keep_inside_play_area()
	_update_sprite_orientation(delta)

func catch() -> void:
	if _is_caught:
		return
	_is_caught = true
	# Collision callbacks cannot modify Area2D monitoring state immediately.
	set_deferred("monitorable", false)
	set_deferred("monitoring", false)
	_caught_display_time = 0.8
	if _sprite != null:
		_sprite.modulate = Color(1.0, 0.93, 0.55, 0.92)
	caught.emit(fish_kind)
	queue_redraw()

func _update_swim_direction(delta: float) -> void:
	if not _has_entered_play_area:
		# Swim smoothly inward until the fish fully enters the play area.
		var center_y := get_viewport_rect().size.y * 0.5
		var inward_y := clampf((center_y - global_position.y) * 0.0015, -0.25, 0.25)
		_target_direction = Vector2(signf(swim_direction.x) if not is_zero_approx(swim_direction.x) else 1.0, inward_y).normalized()
		swim_direction = swim_direction.lerp(_target_direction, clampf(delta * 3.0, 0.0, 1.0)).normalized()
		return

	if fish_kind == FishKind.KAKAP:
		var player := get_tree().get_first_node_in_group("player") as Node2D
		if player != null and global_position.distance_to(player.global_position) < 220.0:
			_target_direction = (global_position - player.global_position).normalized()
			swim_direction = swim_direction.lerp(_target_direction, clampf(delta * 5.0, 0.0, 1.0)).normalized()
			return

	_turn_time -= delta
	if _turn_time <= 0.0:
		if fish_kind == FishKind.BARONANG:
			_target_direction = swim_direction.rotated(randf_range(-0.95, 0.95)).normalized()
		elif fish_kind == FishKind.BARAKUDA:
			_target_direction = swim_direction.rotated(randf_range(-0.45, 0.45)).normalized()
		else:
			_target_direction = swim_direction.rotated(randf_range(-0.75, 0.75)).normalized()
		_turn_time = randf_range(1.4, 3.2)

	# Gentle organic meander so fish swim along curved paths, not straight lines.
	var weave := Vector2(-swim_direction.y, swim_direction.x) * sin(_swim_phase * 0.35) * 0.28
	var desired := (_target_direction + weave).normalized()
	swim_direction = swim_direction.lerp(desired, clampf(delta * 2.6, 0.0, 1.0)).normalized()

func _is_inside_play_area(pos: Vector2) -> bool:
	var play_area := get_viewport_rect().size
	return pos.x >= play_area_padding and pos.x <= play_area.x - play_area_padding \
		and pos.y >= play_area_padding and pos.y <= play_area.y - 145.0

func _keep_inside_play_area() -> void:
	var play_area := get_viewport_rect().size
	var lower_bound := Vector2(play_area_padding, play_area_padding)
	var upper_bound := Vector2(play_area.x - play_area_padding, play_area.y - 145.0)
	if not _has_entered_play_area:
		if _is_inside_play_area(global_position):
			_has_entered_play_area = true
		return
	var clamped_position := global_position.clamp(lower_bound, upper_bound)
	if clamped_position != global_position:
		global_position = clamped_position
		var normal := _edge_normal(clamped_position, lower_bound, upper_bound)
		swim_direction = swim_direction.bounce(normal).normalized()
		_target_direction = swim_direction

func _edge_normal(point: Vector2, lower_bound: Vector2, upper_bound: Vector2) -> Vector2:
	if is_equal_approx(point.x, lower_bound.x):
		return Vector2.RIGHT
	if is_equal_approx(point.x, upper_bound.x):
		return Vector2.LEFT
	if is_equal_approx(point.y, lower_bound.y):
		return Vector2.DOWN
	return Vector2.UP

func _get_speed() -> float:
	match fish_kind:
		FishKind.KAKAP:
			return 135.0
		FishKind.BARAKUDA:
			return 255.0
		FishKind.SARDEN:
			return 115.0
		_:
			return 85.0

func _setup_sprite() -> void:
	var cfg: Dictionary = FISH_SPRITE_CONFIG.get(fish_kind, FISH_SPRITE_CONFIG[FishKind.BARONANG])
	var region: Rect2 = cfg["region"]
	var target_width: float = cfg["target_width"]
	var atlas := AtlasTexture.new()
	atlas.atlas = FISH_SHEET
	atlas.region = region

	_sprite = Sprite2D.new()
	_sprite.texture = atlas
	var uniform_scale := target_width / region.size.x
	_base_scale = Vector2(uniform_scale, uniform_scale)
	_sprite.scale = _base_scale

	var sheet_size := FISH_SHEET.get_size()
	var mat := ShaderMaterial.new()
	mat.shader = FISH_SWIM_SHADER
	mat.set_shader_parameter("region_uv_min", region.position / sheet_size)
	mat.set_shader_parameter("region_uv_size", region.size / sheet_size)
	mat.set_shader_parameter("swim_freq", float(cfg.get("freq", 7.0)))
	mat.set_shader_parameter("phase_offset", _swim_phase)
	_sprite.material = mat

	add_child(_sprite)

func _update_sprite_orientation(delta: float) -> void:
	if _sprite == null:
		return
	_sprite.flip_h = swim_direction.x > 0.0
	var tilt := clampf(swim_direction.y * 0.42, -0.45, 0.45)
	var wobble := sin(_swim_phase) * 0.075
	var target_rot := (tilt if _sprite.flip_h else -tilt) + wobble
	_sprite.rotation = lerp_angle(_sprite.rotation, target_rot, clampf(delta * 10.0, 0.0, 1.0)) if delta > 0.0 else target_rot
	_sprite.position.y = sin(_swim_phase * 0.85) * 3.0
	var stretch := sin(_swim_phase) * 0.045
	_sprite.scale = Vector2(_base_scale.x * (1.0 + stretch), _base_scale.y * (1.0 - stretch * 0.6))

func _draw() -> void:
	if _is_caught:
		draw_circle(Vector2.ZERO, 34.0, Color(1.0, 0.87, 0.29, 0.35))

class_name DiverPlayer
extends CharacterBody2D

## Tunable movement values for the first gameplay prototype.
@export var move_speed := 300.0
@export var boundary_padding := 28.0

@onready var aim_pivot: Node2D = $AimPivot
@onready var spear: Node2D = $AimPivot/Spear

## Diver character-sheet swimming sprite (Gerakan Berenang).
const DIVER_TEX: Texture2D = preload("res://assets/sprites/diver_swim.png")
const SPEAR_ATTACH_OFFSET := Vector2(26.0, 2.0)

var _spear_is_attached := true
var _sprite: Sprite2D
var _base_scale := Vector2.ONE
var _swim_time := 0.0
var _bubbles: CPUParticles2D

func _ready() -> void:
	add_to_group("player")
	_sprite = Sprite2D.new()
	_sprite.texture = DIVER_TEX
	# Scale diver to ~96px tall (~118px wide) so it is clearly larger than the spear.
	var target_h := 96.0
	var scale_f := target_h / float(DIVER_TEX.get_height())
	_base_scale = Vector2(scale_f, scale_f)
	_sprite.scale = _base_scale
	add_child(_sprite)
	_setup_swim_bubbles()
	if _spear_is_attached:
		spear.position = SPEAR_ATTACH_OFFSET

func _setup_swim_bubbles() -> void:
	## Lightweight procedural bubble trail emitted while swimming.
	_bubbles = CPUParticles2D.new()
	_bubbles.amount = 10
	_bubbles.lifetime = 0.75
	_bubbles.preprocess = 0.1
	_bubbles.emitting = false
	_bubbles.local_coords = false
	_bubbles.direction = Vector2(0, -1)
	_bubbles.spread = 35.0
	_bubbles.initial_velocity_min = 18.0
	_bubbles.initial_velocity_max = 42.0
	_bubbles.gravity = Vector2(0, -28.0)
	_bubbles.scale_amount_min = 2.0
	_bubbles.scale_amount_max = 4.5
	_bubbles.color = Color(0.82, 0.96, 1.0, 0.55)
	add_child(_bubbles)

func _physics_process(delta: float) -> void:
	var movement_input := Vector2(
		float(Input.is_key_pressed(KEY_D)) - float(Input.is_key_pressed(KEY_A)),
		float(Input.is_key_pressed(KEY_S)) - float(Input.is_key_pressed(KEY_W))
	).normalized()
	velocity = movement_input * move_speed
	move_and_slide()
	_apply_play_area_bounds()
	_update_aim()
	_update_swim_animation(delta)
	if Input.is_key_pressed(KEY_R):
		spear.recall()

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_accept"):
		return
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		_fire_spear()

func _fire_spear() -> void:
	if not _spear_is_attached:
		return
	_spear_is_attached = false
	var fire_direction := (get_global_mouse_position() - global_position).normalized()
	spear.reparent(get_tree().current_scene, true)
	spear.launch(self, fire_direction)
	spear.returned_to_player.connect(_attach_spear, CONNECT_ONE_SHOT)

func _attach_spear() -> void:
	spear.reparent(aim_pivot, true)
	spear.position = SPEAR_ATTACH_OFFSET
	spear.rotation = 0.0
	_spear_is_attached = true

func reset_for_level() -> void:
	if not _spear_is_attached:
		spear.reparent(aim_pivot, true)
	spear.position = SPEAR_ATTACH_OFFSET
	spear.rotation = 0.0
	spear.reset_state()
	_spear_is_attached = true

func _update_aim() -> void:
	if _spear_is_attached:
		var aim_angle := (get_global_mouse_position() - global_position).angle()
		aim_pivot.global_rotation = aim_angle
	if _sprite:
		if absf(velocity.x) > 20.0:
			_sprite.flip_h = velocity.x < 0.0
		elif _spear_is_attached:
			_sprite.flip_h = (get_global_mouse_position().x < global_position.x)

func _update_swim_animation(delta: float) -> void:
	## Animate realistic swimming strokes, body tilt, and bubble trail.
	if _sprite == null:
		return
	var is_moving := velocity.length() > 15.0
	_swim_time += delta * (8.5 if is_moving else 2.2)

	if _bubbles != null:
		_bubbles.emitting = is_moving
		var facing := -1.0 if _sprite.flip_h else 1.0
		_bubbles.position = Vector2(-facing * 36.0, 6.0)

	var target_rot := 0.0
	var bob_y := 0.0
	var stretch := 0.0
	if is_moving:
		var facing := -1.0 if _sprite.flip_h else 1.0
		var v_ratio := clampf(velocity.y / move_speed, -1.0, 1.0)
		target_rot = v_ratio * 0.28 * facing + sin(_swim_time) * 0.075
		bob_y = sin(_swim_time * 2.0) * 3.5
		stretch = sin(_swim_time) * 0.05
	else:
		target_rot = sin(_swim_time * 0.85) * 0.035
		bob_y = sin(_swim_time) * 3.0
		stretch = sin(_swim_time * 0.7) * 0.018

	_sprite.rotation = lerp_angle(_sprite.rotation, target_rot, clampf(delta * 10.0, 0.0, 1.0))
	_sprite.position.y = lerpf(_sprite.position.y, bob_y, clampf(delta * 10.0, 0.0, 1.0))
	_sprite.scale = Vector2(
		_base_scale.x * (1.0 + stretch),
		_base_scale.y * (1.0 - stretch * 0.7)
	)

func _apply_play_area_bounds() -> void:
	var play_area := get_viewport_rect().size
	global_position = global_position.clamp(
		Vector2(boundary_padding, boundary_padding),
		Vector2(play_area.x - boundary_padding, play_area.y - boundary_padding)
	)

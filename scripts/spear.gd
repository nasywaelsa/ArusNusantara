class_name SpearProjectile
extends Area2D

signal caught_target(target: Node2D)
signal returned_to_player

@export var projectile_speed := 820.0
@export var return_speed := 1050.0
@export var maximum_range := 520.0

var is_in_flight := false
var is_returning := false
var is_stuck := false
var _launch_position := Vector2.ZERO
var _owner_player: Node2D

## Spear character-sheet sprite (Tombak Ikan), pointing right along +X axis.
const SPEAR_TEX: Texture2D = preload("res://assets/sprites/spear.png")
## SFX played when spear hits a fish.
const SFX_HIT: AudioStream = preload("res://assets/audio/sfx_spear_hit.mp3")

var _sfx_player: AudioStreamPlayer

func _ready() -> void:
	area_entered.connect(_on_area_entered)
	body_entered.connect(_on_body_entered)

	var spr := Sprite2D.new()
	spr.texture = SPEAR_TEX
	var target_w := 56.0
	var scale_f := target_w / float(SPEAR_TEX.get_width())
	spr.scale = Vector2(scale_f, scale_f)
	spr.position = Vector2(target_w * 0.5, 0.0)
	add_child(spr)

	# Dedicated AudioStreamPlayer on the SFX bus so volume follows the SFX slider.
	_sfx_player = AudioStreamPlayer.new()
	_sfx_player.stream = SFX_HIT
	_sfx_player.bus = GameState.BUS_SFX
	_sfx_player.autoplay = false
	add_child(_sfx_player)

func launch(owner_player: Node2D, direction: Vector2) -> void:
	_owner_player = owner_player
	_launch_position = global_position
	global_rotation = direction.angle()
	is_in_flight = true
	is_returning = false
	is_stuck = false
	monitoring = true
	set_physics_process(true)
	# Play SFX immediately on throw — no travel delay.
	if _sfx_player != null:
		_sfx_player.stop()
		_sfx_player.play()

func recall() -> void:
	if is_in_flight:
		is_returning = true

func reset_state() -> void:
	is_in_flight = false
	is_returning = false
	is_stuck = false
	monitoring = false

func _physics_process(delta: float) -> void:
	if not is_in_flight:
		return

	if is_returning:
		var to_player := _owner_player.global_position - global_position
		global_rotation = to_player.angle()
		global_position += to_player.normalized() * return_speed * delta
		if to_player.length() <= 30.0:
			_return_to_player()
		return

	if is_stuck:
		return

	global_position += Vector2.RIGHT.rotated(global_rotation) * projectile_speed * delta
	if global_position.distance_to(_launch_position) >= maximum_range:
		is_stuck = true

func _on_area_entered(area: Area2D) -> void:
	if area == _owner_player:
		return
	_hit_target(area)

func _on_body_entered(body: Node2D) -> void:
	if body == _owner_player:
		return
	_hit_target(body)

func _hit_target(target: Node2D) -> void:
	if not is_in_flight or is_returning or is_stuck:
		return
	if target.has_method("catch"):
		target.catch()
	caught_target.emit(target)
	is_stuck = true

func _return_to_player() -> void:
	is_in_flight = false
	is_returning = false
	is_stuck = false
	monitoring = false
	returned_to_player.emit()



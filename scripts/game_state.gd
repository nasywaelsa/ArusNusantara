extends Node

const BGM_PATH := "res://assets/audio/bgm_nusantara.mp3"
const BUS_MUSIC := &"Music"
const BUS_SFX := &"SFX"

var selected_level := 0
var master_volume := 0.75
var sfx_volume := 0.85
var _bgm_player: AudioStreamPlayer

func _ready() -> void:
	_ensure_audio_buses()
	apply_master_volume(master_volume)
	apply_sfx_volume(sfx_volume)
	_setup_bgm()

func _ensure_audio_buses() -> void:
	## Create dedicated Music and SFX buses routed to Master if missing.
	for bus_name in [BUS_MUSIC, BUS_SFX]:
		if AudioServer.get_bus_index(bus_name) == -1:
			var idx := AudioServer.bus_count
			AudioServer.add_bus(idx)
			AudioServer.set_bus_name(idx, bus_name)
			AudioServer.set_bus_send(idx, &"Master")

func _setup_bgm() -> void:
	## Create a persistent AudioStreamPlayer on the autoload so BGM plays seamlessly across scenes.
	_bgm_player = AudioStreamPlayer.new()
	_bgm_player.name = "BGMPlayer"
	_bgm_player.bus = BUS_MUSIC
	var stream := load(BGM_PATH)
	if stream is AudioStreamMP3:
		(stream as AudioStreamMP3).loop = true
	_bgm_player.stream = stream
	_bgm_player.autoplay = false
	add_child(_bgm_player)
	_bgm_player.play()

func apply_master_volume(volume: float) -> void:
	master_volume = clampf(volume, 0.0, 1.0)
	_set_bus_volume(BUS_MUSIC, master_volume)

func apply_sfx_volume(volume: float) -> void:
	sfx_volume = clampf(volume, 0.0, 1.0)
	_set_bus_volume(BUS_SFX, sfx_volume)

func _set_bus_volume(bus_name: StringName, linear_vol: float) -> void:
	var idx := AudioServer.get_bus_index(bus_name)
	if idx == -1:
		idx = 0
	AudioServer.set_bus_mute(idx, linear_vol <= 0.001)
	if linear_vol > 0.001:
		AudioServer.set_bus_volume_db(idx, linear_to_db(linear_vol))

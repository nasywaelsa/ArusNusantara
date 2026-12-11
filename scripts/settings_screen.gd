extends Control

signal back_requested
signal volume_changed(volume: float)
signal sfx_volume_changed(volume: float)

const GLOSSY_SHADER: Shader = preload("res://shaders/glossy_box.gdshader")
const UNDERWATER_ANIM_SHADER: Shader = preload("res://shaders/underwater_anim.gdshader")
const YAY_HOLIDAY_FONT: FontFile = preload("res://assets/fonts/YayHoliday.otf")
const FREDOKA_FONT: FontFile = preload("res://assets/fonts/Fredoka.ttf")

const BOX_PAD := 16.0
const TRACK_WIDTH := 484.0
const TRACK_HEIGHT := 14.0
const KNOB_SIZE := Vector2(30.0, 38.0)
const MUSIC_KNOB_Y := 72.0
const SFX_KNOB_Y := 212.0
const TAG_WGHT := 2003265652 # OpenType 'wght'
const TAG_WDTH := 2003072104 # OpenType 'wdth'

var _fredoka_medium: FontVariation
var _fredoka_bold: FontVariation

@onready var _bg_rect: TextureRect = $Background
@onready var _back_button: Button = $BackButton
@onready var _back_box: ColorRect = $BackButton/GlossyBox
@onready var _back_gloss: ColorRect = $BackButton/GlossHighlight
@onready var _back_label: Label = $BackButton/Label

@onready var _banner_box: ColorRect = $CenterAnchor/TitleBanner/GlossyBox
@onready var _banner_gloss: ColorRect = $CenterAnchor/TitleBanner/GlossHighlight
@onready var _title_label: Label = $CenterAnchor/TitleBanner/TitleLabel

@onready var _panel_box: ColorRect = $CenterAnchor/AudioPanel/GlossyBox
@onready var _volume_title: Label = $CenterAnchor/AudioPanel/VolumeLabel
@onready var _percent_label: Label = $CenterAnchor/AudioPanel/PercentLabel
@onready var _track_box: ColorRect = $CenterAnchor/AudioPanel/SliderTrack
@onready var _fill_box: ColorRect = $CenterAnchor/AudioPanel/SliderFill
@onready var _knob_box: ColorRect = $CenterAnchor/AudioPanel/SliderKnob
@onready var _slider: HSlider = $CenterAnchor/AudioPanel/VolumeSlider

@onready var _sfx_title: Label = $CenterAnchor/AudioPanel/SfxLabel
@onready var _sfx_percent_label: Label = $CenterAnchor/AudioPanel/SfxPercentLabel
@onready var _sfx_track_box: ColorRect = $CenterAnchor/AudioPanel/SfxSliderTrack
@onready var _sfx_fill_box: ColorRect = $CenterAnchor/AudioPanel/SfxSliderFill
@onready var _sfx_knob_box: ColorRect = $CenterAnchor/AudioPanel/SfxSliderKnob
@onready var _sfx_slider: HSlider = $CenterAnchor/AudioPanel/SfxSlider

func _ready() -> void:
	_setup_animated_bg()
	_setup_fonts()
	_setup_visuals()
	_setup_slider(_slider, _knob_box, _on_music_slider_changed)
	_setup_slider(_sfx_slider, _sfx_knob_box, _on_sfx_slider_changed)
	_setup_back_button()
	set_volume_percent(roundi(GameState.master_volume * 100.0), false)
	set_sfx_percent(roundi(GameState.sfx_volume * 100.0), false)

func _setup_animated_bg() -> void:
	var mat := ShaderMaterial.new()
	mat.shader = UNDERWATER_ANIM_SHADER
	_bg_rect.material = mat

func set_volume_percent(percent: int, emit_signal_change: bool = true) -> void:
	var clamped := clampi(percent, 0, 100)
	_slider.set_value_no_signal(float(clamped))
	_update_slider_visuals_for(float(clamped) / 100.0, _percent_label, _fill_box, _knob_box, MUSIC_KNOB_Y)
	if emit_signal_change:
		volume_changed.emit(float(clamped) / 100.0)

func set_sfx_percent(percent: int, emit_signal_change: bool = true) -> void:
	var clamped := clampi(percent, 0, 100)
	_sfx_slider.set_value_no_signal(float(clamped))
	_update_slider_visuals_for(float(clamped) / 100.0, _sfx_percent_label, _sfx_fill_box, _sfx_knob_box, SFX_KNOB_Y)
	if emit_signal_change:
		sfx_volume_changed.emit(float(clamped) / 100.0)

func _setup_fonts() -> void:
	_fredoka_medium = FontVariation.new()
	_fredoka_medium.base_font = FREDOKA_FONT
	_fredoka_medium.variation_opentype = { TAG_WGHT: 500, TAG_WDTH: 100 }

	_fredoka_bold = FontVariation.new()
	_fredoka_bold.base_font = FREDOKA_FONT
	_fredoka_bold.variation_opentype = { TAG_WGHT: 700, TAG_WDTH: 100 }

	_back_label.add_theme_font_override("font", _fredoka_bold)
	_title_label.add_theme_font_override("font", YAY_HOLIDAY_FONT)
	_volume_title.add_theme_font_override("font", _fredoka_medium)
	_percent_label.add_theme_font_override("font", _fredoka_medium)
	_sfx_title.add_theme_font_override("font", _fredoka_medium)
	_sfx_percent_label.add_theme_font_override("font", _fredoka_medium)

func _setup_visuals() -> void:
	# ‹ Back button (160x60, glossy sky-blue gradient)
	_apply_glossy_box(_back_box, Vector2(160.0, 60.0), {
		"corner_radius": 20.0,
		"gradient_vertical": true,
		"color_start": Color("96eaf4"),
		"color_mid": Color("45bfe3"),
		"color_end": Color("167faf"),
		"mid_stop": 0.35,
		"border_width": 3.0,
		"border_color": Color("fffade"),
		"shadow_offset": Vector2(0.0, 7.0),
		"shadow_blur": 3.0,
		"shadow_color": Color(0.024, 0.235, 0.255, 0.5),
		"inner_top_offset": 3.0,
		"inner_top_blur": 3.0,
		"inner_top_color": Color(1.0, 1.0, 1.0, 0.65),
		"inner_bottom_offset": 7.0,
		"inner_bottom_blur": 4.0,
		"inner_bottom_color": Color(0.090, 0.243, 0.153, 0.38),
	})
	_apply_gloss_highlight(_back_gloss, Vector2(140.0, 20.0), 12.0, 0.48)

	# SETTINGS title banner (338x83, glossy green gradient)
	_apply_glossy_box(_banner_box, Vector2(338.0, 83.0), {
		"corner_radius": 18.0,
		"gradient_vertical": false,
		"color_start": Color("56b033"),
		"color_mid": Color("8dcd45"),
		"color_end": Color("c3e956"),
		"mid_stop": 0.5,
		"border_width": 1.0,
		"border_color": Color("d4f68a"),
		"shadow_offset": Vector2(0.0, 7.0),
		"shadow_blur": 3.0,
		"shadow_color": Color(0.024, 0.235, 0.255, 0.5),
		"inner_top_offset": 3.0,
		"inner_top_blur": 3.0,
		"inner_top_color": Color(1.0, 1.0, 1.0, 0.65),
		"inner_bottom_offset": 7.0,
		"inner_bottom_blur": 4.0,
		"inner_bottom_color": Color(0.090, 0.243, 0.153, 0.38),
	})
	_apply_gloss_highlight(_banner_gloss, Vector2(314.0, 22.0), 12.0, 0.26)

	# Audio settings card (548x320, warm cream-to-gold gradient)
	_apply_glossy_box(_panel_box, Vector2(548.0, 320.0), {
		"corner_radius": 26.0,
		"gradient_vertical": false,
		"color_start": Color("ece0cf"),
		"color_mid": Color("efd58a"),
		"color_end": Color("f2ca46"),
		"mid_stop": 0.5,
		"border_width": 3.0,
		"border_color": Color("fffcdf"),
		"shadow_offset": Vector2(0.0, 8.0),
		"shadow_blur": 6.0,
		"shadow_color": Color(0.020, 0.231, 0.282, 0.45),
		"inner_top_offset": 4.0,
		"inner_top_blur": 4.0,
		"inner_top_color": Color(1.0, 1.0, 1.0, 0.80),
		"inner_bottom_offset": 7.0,
		"inner_bottom_blur": 4.0,
		"inner_bottom_color": Color(0.651, 0.443, 0.231, 0.25),
	})

	_apply_slider_visuals_style(_track_box, _fill_box, _knob_box)
	_apply_slider_visuals_style(_sfx_track_box, _sfx_fill_box, _sfx_knob_box)

func _apply_slider_visuals_style(track_box: ColorRect, fill_box: ColorRect, knob_box: ColorRect) -> void:
	## Shared glossy track, fill, and knob styling for both Music and SFX sliders.
	_apply_glossy_box(track_box, Vector2(TRACK_WIDTH, TRACK_HEIGHT), {
		"corner_radius": 7.0,
		"gradient_vertical": true,
		"color_start": Color("204d60"),
		"color_mid": Color("204d60"),
		"color_end": Color("204d60"),
		"mid_stop": 0.5,
		"border_width": 1.0,
		"border_color": Color("fffade"),
		"shadow_offset": Vector2.ZERO,
		"shadow_blur": 0.0,
		"shadow_color": Color(0, 0, 0, 0),
		"inner_top_offset": 3.0,
		"inner_top_blur": 3.0,
		"inner_top_color": Color(0.020, 0.180, 0.243, 0.50),
		"inner_bottom_offset": 0.0,
		"inner_bottom_blur": 0.0,
		"inner_bottom_color": Color(0, 0, 0, 0),
	})

	_apply_glossy_box(fill_box, Vector2(TRACK_WIDTH * 0.75, TRACK_HEIGHT), {
		"corner_radius": 7.0,
		"gradient_vertical": false,
		"color_start": Color("56b033"),
		"color_mid": Color("8dcd45"),
		"color_end": Color("c3e956"),
		"mid_stop": 0.5,
		"border_width": 0.0,
		"border_color": Color(0, 0, 0, 0),
		"shadow_offset": Vector2.ZERO,
		"shadow_blur": 0.0,
		"shadow_color": Color(0, 0, 0, 0),
		"inner_top_offset": 2.0,
		"inner_top_blur": 2.0,
		"inner_top_color": Color(1.0, 1.0, 1.0, 0.70),
		"inner_bottom_offset": 2.0,
		"inner_bottom_blur": 2.0,
		"inner_bottom_color": Color(0.106, 0.365, 0.235, 0.40),
	})

	_apply_glossy_box(knob_box, KNOB_SIZE, {
		"corner_radius": 15.0,
		"gradient_vertical": true,
		"color_start": Color("fffecc"),
		"color_mid": Color("ffd74d"),
		"color_end": Color("d99416"),
		"mid_stop": 0.40,
		"border_width": 2.0,
		"border_color": Color.WHITE,
		"shadow_offset": Vector2(0.0, 7.0),
		"shadow_blur": 3.0,
		"shadow_color": Color(0.024, 0.235, 0.255, 0.5),
		"inner_top_offset": 3.0,
		"inner_top_blur": 3.0,
		"inner_top_color": Color(1.0, 1.0, 1.0, 0.65),
		"inner_bottom_offset": 7.0,
		"inner_bottom_blur": 4.0,
		"inner_bottom_color": Color(0.090, 0.243, 0.153, 0.38),
	})

func _setup_slider(slider: HSlider, knob_box: ColorRect, on_changed: Callable) -> void:
	var empty_style := StyleBoxEmpty.new()
	slider.add_theme_stylebox_override("slider", empty_style)
	slider.add_theme_stylebox_override("grabber_area", empty_style)
	slider.add_theme_stylebox_override("grabber_area_highlight", empty_style)

	var transparent_img := Image.create(int(KNOB_SIZE.x), int(KNOB_SIZE.y), false, Image.FORMAT_RGBA8)
	transparent_img.fill(Color(0, 0, 0, 0))
	var grabber_tex := ImageTexture.create_from_image(transparent_img)
	slider.add_theme_icon_override("grabber", grabber_tex)
	slider.add_theme_icon_override("grabber_highlight", grabber_tex)
	slider.add_theme_icon_override("grabber_disabled", grabber_tex)

	slider.value_changed.connect(on_changed)
	slider.mouse_entered.connect(func(): _set_box_brightness(knob_box, 1.07))
	slider.mouse_exited.connect(func(): _set_box_brightness(knob_box, 1.0))

func _setup_back_button() -> void:
	var empty_style := StyleBoxEmpty.new()
	for state_name in ["normal", "hover", "pressed", "focus", "disabled"]:
		_back_button.add_theme_stylebox_override(state_name, empty_style)
	_back_button.pressed.connect(back_requested.emit)
	_back_button.mouse_entered.connect(func(): _set_box_brightness(_back_box, 1.07))
	_back_button.mouse_exited.connect(func():
		_set_box_brightness(_back_box, 1.0)
		_back_box.position = Vector2(-BOX_PAD, -BOX_PAD)
		_back_gloss.position = Vector2(10.0 - BOX_PAD, 7.0 - BOX_PAD)
		_back_label.position = Vector2.ZERO
	)
	_back_button.button_down.connect(func():
		_back_box.position = Vector2(-BOX_PAD, -BOX_PAD + 2.0)
		_back_gloss.position = Vector2(10.0 - BOX_PAD, 9.0 - BOX_PAD)
		_back_label.position = Vector2(0.0, 2.0)
	)
	_back_button.button_up.connect(func():
		_back_box.position = Vector2(-BOX_PAD, -BOX_PAD)
		_back_gloss.position = Vector2(10.0 - BOX_PAD, 7.0 - BOX_PAD)
		_back_label.position = Vector2.ZERO
	)

func _on_music_slider_changed(val: float) -> void:
	var ratio := clampf(val / 100.0, 0.0, 1.0)
	_update_slider_visuals_for(ratio, _percent_label, _fill_box, _knob_box, MUSIC_KNOB_Y)
	volume_changed.emit(ratio)

func _on_sfx_slider_changed(val: float) -> void:
	var ratio := clampf(val / 100.0, 0.0, 1.0)
	_update_slider_visuals_for(ratio, _sfx_percent_label, _sfx_fill_box, _sfx_knob_box, SFX_KNOB_Y)
	sfx_volume_changed.emit(ratio)

func _update_slider_visuals_for(ratio: float, percent_lbl: Label, fill_box: ColorRect, knob_box: ColorRect, knob_y: float) -> void:
	var clamped := clampf(ratio, 0.0, 1.0)
	percent_lbl.text = "%d%%" % roundi(clamped * 100.0)

	var fill_w := TRACK_WIDTH * clamped
	fill_box.visible = fill_w > 1.0
	if fill_box.visible:
		fill_box.size = Vector2(fill_w + BOX_PAD * 2.0, TRACK_HEIGHT + BOX_PAD * 2.0)
		var mat := fill_box.material as ShaderMaterial
		mat.set_shader_parameter("box_size", Vector2(fill_w, TRACK_HEIGHT))

	var knob_center_x := 32.0 + fill_w
	knob_box.position = Vector2(knob_center_x - KNOB_SIZE.x * 0.5 - BOX_PAD, knob_y - BOX_PAD)

func _apply_glossy_box(rect: ColorRect, box_size: Vector2, params: Dictionary) -> void:
	var mat := ShaderMaterial.new()
	mat.shader = GLOSSY_SHADER
	mat.set_shader_parameter("box_size", box_size)
	mat.set_shader_parameter("padding", BOX_PAD)
	for key in params:
		mat.set_shader_parameter(key, params[key])
	rect.material = mat
	rect.size = box_size + Vector2(BOX_PAD * 2.0, BOX_PAD * 2.0)

func _apply_gloss_highlight(rect: ColorRect, box_size: Vector2, radius: float, alpha_top: float) -> void:
	_apply_glossy_box(rect, box_size, {
		"corner_radius": radius,
		"gradient_vertical": true,
		"color_start": Color(1.0, 1.0, 1.0, alpha_top),
		"color_mid": Color(1.0, 1.0, 1.0, alpha_top * 0.45),
		"color_end": Color(1.0, 1.0, 1.0, 0.0),
		"mid_stop": 0.5,
		"border_width": 0.0,
		"border_color": Color(0, 0, 0, 0),
		"shadow_offset": Vector2.ZERO,
		"shadow_blur": 0.0,
		"shadow_color": Color(0, 0, 0, 0),
		"inner_top_color": Color(0, 0, 0, 0),
		"inner_bottom_color": Color(0, 0, 0, 0),
	})

func _set_box_brightness(rect: ColorRect, value: float) -> void:
	var mat := rect.material as ShaderMaterial
	if mat != null:
		mat.set_shader_parameter("brightness_boost", value)

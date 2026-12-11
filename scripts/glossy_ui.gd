class_name GlossyUI
extends RefCounted

const GLOSSY_SHADER: Shader = preload("res://shaders/glossy_box.gdshader")
const YAY_HOLIDAY_FONT: FontFile = preload("res://assets/fonts/YayHoliday.otf")
const MONTSERRAT_BOLD: FontFile = preload("res://assets/fonts/Montserrat-Bold.ttf")
const MONTSERRAT_MEDIUM: FontFile = preload("res://assets/fonts/Montserrat-Medium.ttf")
const FREDOKA_FONT: FontFile = preload("res://assets/fonts/Fredoka.ttf")

const BOX_PAD := 16.0
const TAG_WGHT := 2003265652
const TAG_WDTH := 2003072104

static var _fredoka_medium_cache: FontVariation
static var _fredoka_bold_cache: FontVariation

static func fredoka_medium() -> FontVariation:
	if _fredoka_medium_cache == null:
		_fredoka_medium_cache = FontVariation.new()
		_fredoka_medium_cache.base_font = FREDOKA_FONT
		_fredoka_medium_cache.variation_opentype = { TAG_WGHT: 500, TAG_WDTH: 100 }
	return _fredoka_medium_cache

static func fredoka_bold() -> FontVariation:
	if _fredoka_bold_cache == null:
		_fredoka_bold_cache = FontVariation.new()
		_fredoka_bold_cache.base_font = FREDOKA_FONT
		_fredoka_bold_cache.variation_opentype = { TAG_WGHT: 700, TAG_WDTH: 100 }
	return _fredoka_bold_cache

static func preset(style_name: String) -> Dictionary:
	match style_name:
		"button_green":
			return {
				"corner_radius": 20.0,
				"gradient_vertical": false,
				"color_start": Color("64b446"),
				"color_mid": Color("83b94b"),
				"color_end": Color("a2bf4f"),
				"mid_stop": 0.5,
				"border_width": 3.0,
				"border_color": Color("fffade"),
				"shadow_offset": Vector2(0.0, 7.0),
				"shadow_blur": 3.0,
				"shadow_color": Color(0.024, 0.235, 0.255, 0.50),
				"inner_top_offset": 3.0,
				"inner_top_blur": 3.0,
				"inner_top_color": Color(1.0, 1.0, 1.0, 0.65),
				"inner_bottom_offset": 7.0,
				"inner_bottom_blur": 4.0,
				"inner_bottom_color": Color(0.090, 0.243, 0.153, 0.38),
			}
		"button_green_bright":
			return {
				"corner_radius": 20.0,
				"gradient_vertical": false,
				"color_start": Color("56b033"),
				"color_mid": Color("8dcd45"),
				"color_end": Color("c3e956"),
				"mid_stop": 0.5,
				"border_width": 3.0,
				"border_color": Color("fffade"),
				"shadow_offset": Vector2(0.0, 7.0),
				"shadow_blur": 3.0,
				"shadow_color": Color(0.024, 0.235, 0.255, 0.50),
				"inner_top_offset": 3.0,
				"inner_top_blur": 3.0,
				"inner_top_color": Color(1.0, 1.0, 1.0, 0.65),
				"inner_bottom_offset": 7.0,
				"inner_bottom_blur": 4.0,
				"inner_bottom_color": Color(0.090, 0.243, 0.153, 0.38),
			}
		"button_brown":
			return {
				"corner_radius": 20.0,
				"gradient_vertical": true,
				"color_start": Color("b39863"),
				"color_mid": Color("917c5a"),
				"color_end": Color("595a59"),
				"mid_stop": 0.35,
				"border_width": 3.0,
				"border_color": Color("fffade"),
				"shadow_offset": Vector2(0.0, 7.0),
				"shadow_blur": 3.0,
				"shadow_color": Color(0.024, 0.235, 0.255, 0.50),
				"inner_top_offset": 3.0,
				"inner_top_blur": 3.0,
				"inner_top_color": Color(1.0, 1.0, 1.0, 0.65),
				"inner_bottom_offset": 7.0,
				"inner_bottom_blur": 4.0,
				"inner_bottom_color": Color(0.090, 0.243, 0.153, 0.38),
			}
		"button_red":
			return {
				"corner_radius": 20.0,
				"gradient_vertical": false,
				"color_start": Color("ba3234"),
				"color_mid": Color("d54447"),
				"color_end": Color("f05659"),
				"mid_stop": 0.5,
				"border_width": 3.0,
				"border_color": Color("fffade"),
				"shadow_offset": Vector2(0.0, 7.0),
				"shadow_blur": 3.0,
				"shadow_color": Color(0.024, 0.235, 0.255, 0.50),
				"inner_top_offset": 3.0,
				"inner_top_blur": 3.0,
				"inner_top_color": Color(1.0, 1.0, 1.0, 0.65),
				"inner_bottom_offset": 7.0,
				"inner_bottom_blur": 4.0,
				"inner_bottom_color": Color(0.090, 0.243, 0.153, 0.38),
			}
		"button_blue":
			return {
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
				"shadow_color": Color(0.024, 0.235, 0.255, 0.50),
				"inner_top_offset": 3.0,
				"inner_top_blur": 3.0,
				"inner_top_color": Color(1.0, 1.0, 1.0, 0.65),
				"inner_bottom_offset": 7.0,
				"inner_bottom_blur": 4.0,
				"inner_bottom_color": Color(0.090, 0.243, 0.153, 0.38),
			}
		"button_gold":
			return {
				"corner_radius": 20.0,
				"gradient_vertical": true,
				"color_start": Color("ffe670"),
				"color_mid": Color("ffb900"),
				"color_end": Color("ec8500"),
				"mid_stop": 0.52,
				"border_width": 3.0,
				"border_color": Color("fffade"),
				"shadow_offset": Vector2(0.0, 7.0),
				"shadow_blur": 3.0,
				"shadow_color": Color(0.024, 0.235, 0.255, 0.50),
				"inner_top_offset": 3.0,
				"inner_top_blur": 3.0,
				"inner_top_color": Color(1.0, 1.0, 1.0, 0.65),
				"inner_bottom_offset": 7.0,
				"inner_bottom_blur": 4.0,
				"inner_bottom_color": Color(0.090, 0.243, 0.153, 0.38),
			}
		"banner_green":
			return {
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
				"shadow_color": Color(0.024, 0.235, 0.255, 0.50),
				"inner_top_offset": 3.0,
				"inner_top_blur": 3.0,
				"inner_top_color": Color(1.0, 1.0, 1.0, 0.65),
				"inner_bottom_offset": 7.0,
				"inner_bottom_blur": 4.0,
				"inner_bottom_color": Color(0.090, 0.243, 0.153, 0.38),
			}
		"banner_red":
			return {
				"corner_radius": 18.0,
				"gradient_vertical": true,
				"color_start": Color("ffaf97"),
				"color_mid": Color("f07879"),
				"color_end": Color("b93c57"),
				"mid_stop": 0.40,
				"border_width": 1.0,
				"border_color": Color("ffcba9"),
				"shadow_offset": Vector2(0.0, 7.0),
				"shadow_blur": 3.0,
				"shadow_color": Color(0.024, 0.235, 0.255, 0.50),
				"inner_top_offset": 3.0,
				"inner_top_blur": 3.0,
				"inner_top_color": Color(1.0, 1.0, 1.0, 0.65),
				"inner_bottom_offset": 7.0,
				"inner_bottom_blur": 4.0,
				"inner_bottom_color": Color(0.090, 0.243, 0.153, 0.38),
			}
		"card_cream":
			return {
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
			}
		"card_timer":
			return {
				"corner_radius": 24.0,
				"gradient_vertical": true,
				"color_start": Color("fff486"),
				"color_mid": Color("ffd449"),
				"color_end": Color("e7a224"),
				"mid_stop": 0.40,
				"border_width": 3.0,
				"border_color": Color("fffade"),
				"shadow_offset": Vector2(0.0, 7.0),
				"shadow_blur": 3.0,
				"shadow_color": Color(0.024, 0.235, 0.255, 0.50),
				"inner_top_offset": 3.0,
				"inner_top_blur": 3.0,
				"inner_top_color": Color(1.0, 1.0, 1.0, 0.65),
				"inner_bottom_offset": 7.0,
				"inner_bottom_blur": 4.0,
				"inner_bottom_color": Color(0.090, 0.243, 0.153, 0.38),
			}
		"progress_track":
			return {
				"corner_radius": 5.0,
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
			}
		"progress_fill":
			return {
				"corner_radius": 5.0,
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
			}
		_:
			return {}

static func create_box(parent: Control, pos: Vector2, box_size: Vector2, params: Dictionary) -> ColorRect:
	var rect := ColorRect.new()
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rect.position = pos - Vector2(BOX_PAD, BOX_PAD)
	rect.size = box_size + Vector2(BOX_PAD * 2.0, BOX_PAD * 2.0)
	var mat := ShaderMaterial.new()
	mat.shader = GLOSSY_SHADER
	mat.set_shader_parameter("box_size", box_size)
	mat.set_shader_parameter("padding", BOX_PAD)
	for key in params:
		mat.set_shader_parameter(key, params[key])
	rect.material = mat
	parent.add_child(rect)
	return rect

static func create_gloss_strip(parent: Control, pos: Vector2, box_size: Vector2, radius: float = 12.0, alpha_top: float = 0.48) -> ColorRect:
	return create_box(parent, pos, box_size, {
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

static func create_glossy_button(
	parent: Control,
	pos: Vector2,
	btn_size: Vector2,
	text: String,
	style_name: String,
	callback: Callable,
	font_size: int = 25,
	text_color: Color = Color.WHITE,
	dark_text: bool = false
) -> Button:
	var btn := Button.new()
	btn.position = pos
	btn.size = btn_size
	btn.flat = true
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	var empty := StyleBoxEmpty.new()
	for state_name in ["normal", "hover", "pressed", "focus", "disabled"]:
		btn.add_theme_stylebox_override(state_name, empty)

	var box := create_box(btn, Vector2.ZERO, btn_size, preset(style_name))
	var gloss_pos := Vector2(10.0, 7.0)
	var gloss_size := Vector2(btn_size.x - 20.0, btn_size.y * 0.33)
	var gloss := create_gloss_strip(btn, gloss_pos, gloss_size, 12.0, 0.48)

	var lbl := Label.new()
	lbl.text = text
	lbl.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lbl.add_theme_font_override("font", MONTSERRAT_BOLD)
	lbl.add_theme_font_size_override("font_size", font_size)
	lbl.add_theme_color_override("font_color", text_color)
	if dark_text:
		lbl.add_theme_color_override("font_shadow_color", Color(1.0, 1.0, 1.0, 0.45))
		lbl.add_theme_constant_override("shadow_offset_x", 0)
		lbl.add_theme_constant_override("shadow_offset_y", 1)
	else:
		lbl.add_theme_color_override("font_outline_color", Color(0.090, 0.243, 0.153, 0.72))
		lbl.add_theme_constant_override("outline_size", 4)
		lbl.add_theme_color_override("font_shadow_color", Color(0.090, 0.243, 0.153, 0.45))
		lbl.add_theme_constant_override("shadow_offset_x", 0)
		lbl.add_theme_constant_override("shadow_offset_y", 3)
	btn.add_child(lbl)

	btn.pressed.connect(callback)
	btn.mouse_entered.connect(func(): _set_brightness(box, 1.08))
	btn.mouse_exited.connect(func():
		_set_brightness(box, 1.0)
		box.position = Vector2(-BOX_PAD, -BOX_PAD)
		gloss.position = gloss_pos - Vector2(BOX_PAD, BOX_PAD)
		lbl.position = Vector2.ZERO
	)
	btn.button_down.connect(func():
		box.position = Vector2(-BOX_PAD, -BOX_PAD + 2.0)
		gloss.position = gloss_pos - Vector2(BOX_PAD, BOX_PAD - 2.0)
		lbl.position = Vector2(0.0, 2.0)
	)
	btn.button_up.connect(func():
		box.position = Vector2(-BOX_PAD, -BOX_PAD)
		gloss.position = gloss_pos - Vector2(BOX_PAD, BOX_PAD)
		lbl.position = Vector2.ZERO
	)

	parent.add_child(btn)
	return btn

static func create_title_banner(
	parent: Control,
	pos: Vector2,
	banner_size: Vector2,
	text: String,
	font_size: int,
	style_name: String = "banner_green"
) -> Control:
	var holder := Control.new()
	holder.position = pos
	holder.size = banner_size
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	create_box(holder, Vector2.ZERO, banner_size, preset(style_name))
	create_gloss_strip(holder, Vector2(12.0, 6.0), Vector2(banner_size.x - 24.0, banner_size.y * 0.27), 12.0, 0.28)

	var lbl := Label.new()
	lbl.text = text
	lbl.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lbl.add_theme_font_override("font", YAY_HOLIDAY_FONT)
	lbl.add_theme_font_size_override("font_size", font_size)
	lbl.add_theme_color_override("font_color", Color.WHITE)
	lbl.add_theme_color_override("font_outline_color", Color(0.090, 0.243, 0.153, 0.78))
	lbl.add_theme_constant_override("outline_size", 6)
	lbl.add_theme_color_override("font_shadow_color", Color(0.090, 0.243, 0.153, 0.45))
	lbl.add_theme_constant_override("shadow_offset_x", 0)
	lbl.add_theme_constant_override("shadow_offset_y", 3)
	holder.add_child(lbl)

	parent.add_child(holder)
	return holder

static func _set_brightness(rect: ColorRect, value: float) -> void:
	var mat := rect.material as ShaderMaterial
	if mat != null:
		mat.set_shader_parameter("brightness_boost", value)

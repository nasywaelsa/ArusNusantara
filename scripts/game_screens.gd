extends Control

signal level_selected(level_index: int)
signal volume_changed(volume: float)
signal sfx_volume_changed(volume: float)
signal return_to_menu_requested
signal retry_requested
signal next_level_requested

const PAGE_MAIN := "main"
const PAGE_LEVEL := "level"
const PAGE_SETTINGS := "settings"
const PAGE_HUD := "hud"
const PAGE_WIN := "win"
const PAGE_LOSE := "lose"

const BG_MAIN_MENU: Texture2D = preload("res://assets/ui/main_menu_bg.jpg")
const BG_UNDERWATER: Texture2D = preload("res://assets/ui/settings_bg.jpg")
const FISH_SHEET: Texture2D = preload("res://assets/ui/level_fish_sheet.png")
const SETTINGS_SCENE: PackedScene = preload("res://scenes/settings_screen.tscn")

const PROGRESS_WIDTH := 215.0
const PROGRESS_HEIGHT := 9.0

var _pages: Dictionary = {}
var _hud_score_value: Label
var _hud_timer_value: Label
var _hud_level_label: Label
var _hud_target_name: Label
var _hud_target_count: Label
var _hud_progress_fill: ColorRect
var _win_next_button: Button
var _active_level_number := 1

@export var gameplay_only := false

func _ready() -> void:
	if get_parent() is Node2D:
		set_anchors_preset(Control.PRESET_TOP_LEFT)
		position = Vector2.ZERO
		size = get_viewport_rect().size
	else:
		set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	if not gameplay_only:
		_build_main_page()
		_build_level_page()
		_build_settings_page()
	_build_hud_page()
	_build_win_page()
	_build_lose_page()
	show_page(PAGE_HUD if gameplay_only else PAGE_MAIN)

func show_page(page_name: String) -> void:
	for page in _pages.values():
		page.visible = false
	_pages[page_name].visible = true

func set_hud_level(mission_number: int) -> void:
	_active_level_number = mission_number
	if _hud_level_label != null:
		_hud_level_label.text = "LEVEL %d · TARGET" % mission_number

func update_hud(score: int, time_text: String, objective: String) -> void:
	_hud_score_value.text = str(score)
	_hud_timer_value.text = time_text.replace("WAKTU:", "").strip_edges()

	var cleaned := objective.replace("Target:", "").strip_edges()
	var parts := cleaned.split("·", false)
	var names: Array[String] = []
	var total_caught := 0
	var total_required := 0

	for part in parts:
		var tokens := part.strip_edges().split(" ", false)
		if tokens.size() >= 2 and "/" in tokens[-1]:
			var ratio_parts := tokens[-1].split("/")
			if ratio_parts.size() == 2:
				total_caught += int(ratio_parts[0])
				total_required += int(ratio_parts[1])
				names.append(" ".join(tokens.slice(0, tokens.size() - 1)))
		elif not part.strip_edges().is_empty():
			names.append(part.strip_edges())

	if not names.is_empty():
		_hud_target_name.text = " · ".join(names)
		_hud_target_name.add_theme_font_size_override("font_size", 15 if names.size() >= 3 else 21 if names.size() == 2 else 23)
	if total_required > 0:
		_hud_target_count.text = "%d / %d" % [total_caught, total_required]
		var ratio := clampf(float(total_caught) / float(total_required), 0.0, 1.0)
		var fill_w := PROGRESS_WIDTH * ratio
		_hud_progress_fill.visible = fill_w > 1.0
		if _hud_progress_fill.visible:
			_hud_progress_fill.size = Vector2(fill_w + GlossyUI.BOX_PAD * 2.0, PROGRESS_HEIGHT + GlossyUI.BOX_PAD * 2.0)
			var mat := _hud_progress_fill.material as ShaderMaterial
			if mat != null:
				mat.set_shader_parameter("box_size", Vector2(fill_w, PROGRESS_HEIGHT))

func show_win(mission_number: int, is_final_mission: bool) -> void:
	_active_level_number = mission_number
	_win_next_button.visible = not is_final_mission
	show_page(PAGE_WIN)

func show_lose(mission_number: int) -> void:
	_active_level_number = mission_number
	show_page(PAGE_LOSE)

func _create_page(page_name: String) -> Control:
	var page := Control.new()
	page.name = page_name.capitalize() + "Page"
	page.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(page)
	_pages[page_name] = page
	return page

func _add_bg_texture(page: Control, tex: Texture2D, main_menu: bool = false) -> void:
	## Adds a full-rect animated background to `page`.
	if main_menu:
		AnimatedBG.add_main_menu(page, tex)
	else:
		AnimatedBG.add_underwater(page, tex)

func _add_center_anchor(page: Control) -> Control:
	var anchor := Control.new()
	anchor.anchor_left = 0.5
	anchor.anchor_top = 0.5
	anchor.anchor_right = 0.5
	anchor.anchor_bottom = 0.5
	anchor.mouse_filter = Control.MOUSE_FILTER_IGNORE
	page.add_child(anchor)
	return anchor

func _build_main_page() -> void:
	var page := _create_page(PAGE_MAIN)
	_add_bg_texture(page, BG_MAIN_MENU, true)   # warm sunlit animated bg

	var title := Label.new()
	title.text = "ARUS\nNUSANTARA"
	title.position = Vector2(78.0, 93.0)
	title.size = Vector2(560.0, 210.0)
	title.add_theme_font_override("font", GlossyUI.YAY_HOLIDAY_FONT)
	title.add_theme_font_size_override("font_size", 96)
	title.add_theme_color_override("font_color", Color("fffee8"))
	title.add_theme_color_override("font_outline_color", Color("164d42"))
	title.add_theme_constant_override("outline_size", 14)
	title.add_theme_color_override("font_shadow_color", Color("164d42"))
	title.add_theme_constant_override("shadow_offset_x", 0)
	title.add_theme_constant_override("shadow_offset_y", 6)
	title.add_theme_constant_override("line_spacing", -14)
	page.add_child(title)

	GlossyUI.create_glossy_button(page, Vector2(84.0, 326.0), Vector2(330.0, 70.0), "Play   ›", "button_green", func(): show_page(PAGE_LEVEL), 32)
	GlossyUI.create_glossy_button(page, Vector2(84.0, 414.0), Vector2(330.0, 70.0), "Settings", "button_brown", func(): show_page(PAGE_SETTINGS), 32)
	GlossyUI.create_glossy_button(page, Vector2(84.0, 502.0), Vector2(330.0, 70.0), "Quit", "button_red", func(): get_tree().quit(), 32)

func _build_level_page() -> void:
	var page := _create_page(PAGE_LEVEL)
	_add_bg_texture(page, BG_UNDERWATER)

	GlossyUI.create_glossy_button(page, Vector2(80.0, 41.0), Vector2(160.0, 60.0), "‹  Back", "button_blue", func(): show_page(PAGE_MAIN), 22)

	var anchor := _add_center_anchor(page)
	GlossyUI.create_title_banner(anchor, Vector2(-112.0, -224.0), Vector2(224.0, 69.0), "MISSION", 48, "banner_green")

	var levels := [
		{
			"title": "Awal penyelaman",
			"title_size": 32,
			"button": "Level 1   ›",
			"region": Rect2(21.0, 156.0, 445.0, 292.0),
			"img_pos": Vector2(77.0, 97.0),
			"img_size": Vector2(200.0, 131.0),
			"card_x": -560.0,
		},
		{
			"title": "Kejar si kakap",
			"title_size": 32,
			"button": "Level 2   ›",
			"region": Rect2(750.0, 148.0, 510.0, 324.0),
			"img_pos": Vector2(68.0, 87.0),
			"img_size": Vector2(215.0, 137.0),
			"card_x": -179.0,
		},
		{
			"title": "Arus menantang",
			"title_size": 28,
			"button": "Main Level 3   ›",
			"region": Rect2(258.0, 645.0, 777.0, 244.0),
			"img_pos": Vector2(26.0, 115.0),
			"img_size": Vector2(300.0, 94.0),
			"card_x": 202.0,
		},
	]

	for i in range(levels.size()):
		var cfg: Dictionary = levels[i]
		var level_idx := i
		var card := Control.new()
		card.position = Vector2(cfg["card_x"], -105.0)
		card.size = Vector2(357.0, 330.0)
		anchor.add_child(card)

		GlossyUI.create_box(card, Vector2.ZERO, Vector2(357.0, 330.0), GlossyUI.preset("card_cream"))

		var card_title := Label.new()
		card_title.text = cfg["title"]
		card_title.position = Vector2(16.0, 28.0)
		card_title.size = Vector2(325.0, 42.0)
		card_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		card_title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		card_title.add_theme_font_override("font", GlossyUI.YAY_HOLIDAY_FONT)
		card_title.add_theme_font_size_override("font_size", cfg["title_size"])
		card_title.add_theme_color_override("font_color", Color("704720"))
		card.add_child(card_title)

		var atlas := AtlasTexture.new()
		atlas.atlas = FISH_SHEET
		atlas.region = cfg["region"]
		var fish_rect := TextureRect.new()
		fish_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		fish_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		fish_rect.clip_contents = true
		fish_rect.texture = atlas
		fish_rect.position = cfg["img_pos"]
		fish_rect.custom_minimum_size = cfg["img_size"]
		fish_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
		card.add_child(fish_rect)
		fish_rect.size = cfg["img_size"]

		GlossyUI.create_glossy_button(
			card,
			Vector2(24.0, 247.0),
			Vector2(309.0, 60.0),
			cfg["button"],
			"button_green_bright",
			func(): level_selected.emit(level_idx),
			25,
			Color("204b22"),
			true
		)

func _build_settings_page() -> void:
	var page := _create_page(PAGE_SETTINGS)
	var settings_view := SETTINGS_SCENE.instantiate()
	settings_view.back_requested.connect(func(): show_page(PAGE_MAIN))
	settings_view.volume_changed.connect(func(value: float): volume_changed.emit(value))
	settings_view.sfx_volume_changed.connect(func(value: float): sfx_volume_changed.emit(value))
	page.add_child(settings_view)

func _build_hud_page() -> void:
	var page := _create_page(PAGE_HUD)
	page.mouse_filter = Control.MOUSE_FILTER_IGNORE

	# Top-left Score card (184x88 at 32,28)
	var score_card := Control.new()
	score_card.position = Vector2(32.0, 28.0)
	score_card.size = Vector2(184.0, 88.0)
	score_card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	page.add_child(score_card)
	GlossyUI.create_box(score_card, Vector2.ZERO, Vector2(184.0, 88.0), GlossyUI.preset("card_cream"))

	var score_caption := Label.new()
	score_caption.text = "SKOR"
	score_caption.position = Vector2(21.0, 12.0)
	score_caption.size = Vector2(140.0, 18.0)
	score_caption.add_theme_font_override("font", GlossyUI.MONTSERRAT_BOLD)
	score_caption.add_theme_font_size_override("font_size", 13)
	score_caption.add_theme_color_override("font_color", Color("4b6e6d"))
	score_card.add_child(score_caption)

	_hud_score_value = Label.new()
	_hud_score_value.text = "0"
	_hud_score_value.position = Vector2(21.0, 30.0)
	_hud_score_value.size = Vector2(142.0, 46.0)
	_hud_score_value.add_theme_font_override("font", GlossyUI.YAY_HOLIDAY_FONT)
	_hud_score_value.add_theme_font_size_override("font_size", 35)
	_hud_score_value.add_theme_color_override("font_color", Color("123f4a"))
	score_card.add_child(_hud_score_value)

	# Top-center Timer card (156x88)
	var timer_card := Control.new()
	timer_card.anchor_left = 0.5
	timer_card.anchor_right = 0.5
	timer_card.offset_left = -78.0
	timer_card.offset_top = 28.0
	timer_card.offset_right = 78.0
	timer_card.offset_bottom = 116.0
	timer_card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	page.add_child(timer_card)
	GlossyUI.create_box(timer_card, Vector2.ZERO, Vector2(156.0, 88.0), GlossyUI.preset("card_timer"))

	var timer_caption := Label.new()
	timer_caption.text = "SISA WAKTU"
	timer_caption.position = Vector2(8.0, 12.0)
	timer_caption.size = Vector2(140.0, 16.0)
	timer_caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	timer_caption.add_theme_font_override("font", GlossyUI.MONTSERRAT_BOLD)
	timer_caption.add_theme_font_size_override("font_size", 12)
	timer_caption.add_theme_color_override("font_color", Color("123f4a"))
	timer_card.add_child(timer_caption)

	_hud_timer_value = Label.new()
	_hud_timer_value.text = "0:00"
	_hud_timer_value.position = Vector2(8.0, 30.0)
	_hud_timer_value.size = Vector2(140.0, 46.0)
	_hud_timer_value.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_hud_timer_value.add_theme_font_override("font", GlossyUI.YAY_HOLIDAY_FONT)
	_hud_timer_value.add_theme_font_size_override("font_size", 35)
	_hud_timer_value.add_theme_color_override("font_color", Color("123f4a"))
	timer_card.add_child(_hud_timer_value)

	# Top-right Target card (263x112)
	var target_card := Control.new()
	target_card.anchor_left = 1.0
	target_card.anchor_right = 1.0
	target_card.offset_left = -295.0
	target_card.offset_top = 28.0
	target_card.offset_right = -32.0
	target_card.offset_bottom = 140.0
	target_card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	page.add_child(target_card)
	GlossyUI.create_box(target_card, Vector2.ZERO, Vector2(263.0, 112.0), GlossyUI.preset("card_cream"))

	_hud_level_label = Label.new()
	_hud_level_label.text = "LEVEL %d · TARGET" % _active_level_number
	_hud_level_label.position = Vector2(21.0, 13.0)
	_hud_level_label.size = Vector2(220.0, 18.0)
	_hud_level_label.add_theme_font_override("font", GlossyUI.MONTSERRAT_BOLD)
	_hud_level_label.add_theme_font_size_override("font_size", 13)
	_hud_level_label.add_theme_color_override("font_color", Color("4b6e6d"))
	target_card.add_child(_hud_level_label)

	_hud_target_name = Label.new()
	_hud_target_name.text = "Baronang"
	_hud_target_name.position = Vector2(21.0, 41.0)
	_hud_target_name.size = Vector2(155.0, 32.0)
	_hud_target_name.add_theme_font_override("font", GlossyUI.YAY_HOLIDAY_FONT)
	_hud_target_name.add_theme_font_size_override("font_size", 23)
	_hud_target_name.add_theme_color_override("font_color", Color("123f4a"))
	target_card.add_child(_hud_target_name)

	_hud_target_count = Label.new()
	_hud_target_count.text = "0 / 3"
	_hud_target_count.position = Vector2(165.0, 41.0)
	_hud_target_count.size = Vector2(74.0, 32.0)
	_hud_target_count.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_hud_target_count.add_theme_font_override("font", GlossyUI.MONTSERRAT_MEDIUM)
	_hud_target_count.add_theme_font_size_override("font_size", 23)
	_hud_target_count.add_theme_color_override("font_color", Color("123f4a"))
	target_card.add_child(_hud_target_count)

	GlossyUI.create_box(target_card, Vector2(21.0, 83.0), Vector2(PROGRESS_WIDTH, PROGRESS_HEIGHT), GlossyUI.preset("progress_track"))
	_hud_progress_fill = GlossyUI.create_box(target_card, Vector2(21.0, 83.0), Vector2(72.0, PROGRESS_HEIGHT), GlossyUI.preset("progress_fill"))
	_hud_progress_fill.visible = false

func _build_win_page() -> void:
	var page := _create_page(PAGE_WIN)
	_add_bg_texture(page, BG_UNDERWATER)
	var anchor := _add_center_anchor(page)

	GlossyUI.create_title_banner(anchor, Vector2(-268.5, -178.0), Vector2(537.0, 90.0), "TANGKAPAN HEBAT!", 62, "banner_green")
	_win_next_button = GlossyUI.create_glossy_button(anchor, Vector2(-161.0, 22.0), Vector2(322.0, 62.0), "Next Level   ›", "button_green_bright", next_level_requested.emit, 25, Color("204b22"), true)
	GlossyUI.create_glossy_button(anchor, Vector2(-161.0, 98.0), Vector2(322.0, 62.0), "Main Menu", "button_blue", return_to_menu_requested.emit, 25)

func _build_lose_page() -> void:
	var page := _create_page(PAGE_LOSE)
	_add_bg_texture(page, BG_UNDERWATER)
	var anchor := _add_center_anchor(page)

	GlossyUI.create_title_banner(anchor, Vector2(-245.5, -165.0), Vector2(491.0, 90.0), "WAKTUMU HABIS!", 62, "banner_red")
	GlossyUI.create_glossy_button(anchor, Vector2(-160.0, 31.0), Vector2(322.0, 62.0), "Try Again   ↻", "button_gold", retry_requested.emit, 25, Color("204b22"), true)
	GlossyUI.create_glossy_button(anchor, Vector2(-160.0, 107.0), Vector2(322.0, 62.0), "Main Menu", "button_blue", return_to_menu_requested.emit, 25)

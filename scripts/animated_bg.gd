## animated_bg.gd
## Static helpers to create a full-rect animated background TextureRect
## with either the underwater or main-menu shader applied.
##
## Usage (in any Control _ready / _build_* function):
##   AnimatedBG.add_underwater(page, BG_UNDERWATER)
##   AnimatedBG.add_main_menu(page, BG_MAIN_MENU)

class_name AnimatedBG

## Underwater (cool, deep-blue) shader.
const SHADER_UNDERWATER: Shader = preload("res://shaders/underwater_anim.gdshader")
## Main-menu (warm, sunlit) shader.
const SHADER_MAIN_MENU: Shader  = preload("res://shaders/main_menu_anim.gdshader")

## Add an animated underwater background to `parent` using `tex`.
## Returns the TextureRect node so callers can tweak shader params.
static func add_underwater(parent: Control, tex: Texture2D) -> TextureRect:
	return _make_bg(parent, tex, SHADER_UNDERWATER)

## Add an animated main-menu background to `parent` using `tex`.
## Returns the TextureRect node so callers can tweak shader params.
static func add_main_menu(parent: Control, tex: Texture2D) -> TextureRect:
	return _make_bg(parent, tex, SHADER_MAIN_MENU)

## Internal: build the full-rect TextureRect with shader material.
static func _make_bg(parent: Control, tex: Texture2D, shader: Shader) -> TextureRect:
	var bg := TextureRect.new()
	bg.texture = tex
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE

	var mat := ShaderMaterial.new()
	mat.shader = shader
	bg.material = mat
	parent.add_child(bg)
	return bg

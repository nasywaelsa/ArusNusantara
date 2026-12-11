extends Control

signal play_requested
signal settings_requested
signal quit_requested

@onready var play_button: Button = $PlayButton
@onready var settings_button: Button = $SettingsButton
@onready var quit_button: Button = $QuitButton

func _ready() -> void:
	play_button.pressed.connect(play_requested.emit)
	settings_button.pressed.connect(settings_requested.emit)
	quit_button.pressed.connect(quit_requested.emit)
	queue_redraw()

func _draw() -> void:
	var screen := size
	# Temporary ocean illustration matching the Figma screen's composition.
	draw_rect(Rect2(Vector2.ZERO, screen), Color("063a57"))
	for y in range(0, int(screen.y), 42):
		draw_rect(Rect2(0, y, screen.x, 2), Color(0.18, 0.62, 0.76, 0.16))
	for x in range(80, int(screen.x), 195):
		draw_circle(Vector2(x, screen.y - 84), 47, Color("dc705d"))
		draw_circle(Vector2(x + 47, screen.y - 74), 34, Color("ef8c6e"))
		draw_line(Vector2(x - 18, screen.y - 32), Vector2(x - 36, screen.y - 115), Color("3c9b80"), 9.0)
		draw_line(Vector2(x + 26, screen.y - 28), Vector2(x + 56, screen.y - 106), Color("4bb08e"), 8.0)
	# Large distant fish silhouettes.
	draw_circle(Vector2(960, 350), 105, Color(0.09, 0.36, 0.47, 0.5))
	draw_colored_polygon(PackedVector2Array([Vector2(850, 350), Vector2(770, 285), Vector2(770, 415)]), Color(0.09, 0.36, 0.47, 0.5))
	draw_circle(Vector2(1105, 225), 50, Color(0.12, 0.43, 0.55, 0.55))
	draw_colored_polygon(PackedVector2Array([Vector2(1053, 225), Vector2(1015, 190), Vector2(1015, 260)]), Color(0.12, 0.43, 0.55, 0.55))

func _notification(what: int) -> void:
	if what == NOTIFICATION_RESIZED:
		queue_redraw()

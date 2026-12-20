extends Node

var font: Font
var vw: float = 720.0
var vh: float = 1280.0

func _ready() -> void:
	var cjk_font: Font = load("res://assets/fonts/NotoSansCJKsc-Regular.otf")
	if cjk_font:
		font = cjk_font
	else:
		font = ThemeDB.fallback_font
	# Calculate initial viewport size from screen aspect ratio (correct from frame 1)
	var screen: Vector2i = DisplayServer.screen_get_size()
	if screen.x > 0 and screen.y > 0:
		# With keep_height, height is fixed at 1280, width scales to screen aspect
		vw = 1280.0 * float(screen.x) / float(screen.y)
	_update_viewport_size()
	get_tree().root.size_changed.connect(_update_viewport_size)

func _update_viewport_size() -> void:
	var vs: Vector2 = get_viewport().get_visible_rect().size
	if vs.x > 0:
		vw = vs.x
	if vs.y > 0:
		vh = vs.y

func pixel_to_font_size(pixel_size: float) -> int:
	return int(pixel_size * 7.0)

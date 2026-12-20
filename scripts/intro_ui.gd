extends Node2D

var intro: Node2D = null

func _process(_delta: float) -> void:
	queue_redraw()

func _draw_text(text: String, cx: float, y: float, pixel_size: float, color: Color) -> void:
	var fs: int = DrawUtil.pixel_to_font_size(pixel_size)
	var f: Font = DrawUtil.font
	var w: float = f.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	draw_string(f, Vector2(cx - w / 2.0, y + fs), text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, color)

func _draw() -> void:
	if intro == null:
		return

	var cx: float = DrawUtil.vw / 2.0
	var line_height: float = 50.0

	for i: int in intro.lines.size():
		var y: float = intro.scroll_y + float(i) * line_height
		if y < -40 or y > 1320:
			continue

		var line: String = intro.lines[i]
		if line == "":
			continue

		# Fade at edges
		var alpha: float = 1.0
		if y < 200:
			alpha = clampf(y / 200.0, 0.0, 1.0)
		if y > DrawUtil.vh - 200.0:
			alpha = clampf((DrawUtil.vh - y) / 200.0, 0.0, 1.0)

		var color: Color = Color(1, 1, 1, alpha)
		var fs: int = DrawUtil.pixel_to_font_size(4.0)
		draw_string(DrawUtil.font, Vector2(60, y), line, HORIZONTAL_ALIGNMENT_CENTER, 600, fs, color)

	# SKIP text
	var hint: String = tr("INTRO_SKIP_HINT")
	draw_string(DrawUtil.font, Vector2(360 - DrawUtil.font.get_string_size(hint, HORIZONTAL_ALIGNMENT_LEFT, -1, 10).x / 2.0, 1250), hint, HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color(0.3, 0.3, 0.3))

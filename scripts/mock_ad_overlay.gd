extends Node2D

var ad_manager: Node = null

func _process(_delta: float) -> void:
	queue_redraw()

func _draw_text(text: String, cx: float, y: float, pixel_size: float, color: Color) -> void:
	var fs: int = DrawUtil.pixel_to_font_size(pixel_size)
	var f: Font = DrawUtil.font
	var w: float = f.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	draw_string(f, Vector2(cx - w / 2.0, y + fs), text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, color)

func _draw() -> void:
	if ad_manager == null:
		return
	var progress: float = ad_manager._mock_timer / ad_manager._mock_duration

	# Full screen black background
	draw_rect(Rect2(0, 0, DrawUtil.vw, DrawUtil.vh), Color(0.05, 0.05, 0.08))

	# AD label
	draw_rect(Rect2(310, 200, 100, 30), Color(1, 0.85, 0.2))
	draw_rect(Rect2(315, 205, 90, 20), Color(0.05, 0.05, 0.08))
	_draw_text("AD", 360.0, 207.0, 2.5, Color(1, 0.85, 0.2))

	# Main ad area (placeholder)
	draw_rect(Rect2(60, 300, 600, 400), Color(0.1, 0.1, 0.12))
	draw_rect(Rect2(60, 300, 600, 2), Color(0.25, 0.25, 0.25))
	draw_rect(Rect2(60, 698, 600, 2), Color(0.25, 0.25, 0.25))
	draw_rect(Rect2(60, 300, 2, 400), Color(0.25, 0.25, 0.25))
	draw_rect(Rect2(658, 300, 2, 400), Color(0.25, 0.25, 0.25))

	# Ad text
	_draw_text("MOCK AD", 360.0, 470.0, 5.0, Color(0.3, 0.3, 0.3))

	# Progress bar
	var bar_x: float = 160.0
	var bar_y: float = 780.0
	var bar_w: float = 400.0
	var bar_h: float = 8.0
	draw_rect(Rect2(bar_x, bar_y, bar_w, bar_h), Color(0.15, 0.15, 0.15))
	draw_rect(Rect2(bar_x, bar_y, bar_w * progress, bar_h), Color(1, 0.85, 0.2))

	# Remaining seconds
	var remaining: int = ceili(ad_manager._mock_duration - ad_manager._mock_timer)
	_draw_text(str(remaining), 360.0, 810.0, 3.0, Color(0.5, 0.5, 0.5))

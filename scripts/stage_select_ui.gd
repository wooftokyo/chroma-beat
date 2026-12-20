extends Node2D

var stage_select: Node2D = null

const STAGE_NAMES: Array[String] = [
	"STAGE_1", "STAGE_2", "STAGE_3", "STAGE_4", "STAGE_5",
	"STAGE_6", "STAGE_7", "STAGE_8", "STAGE_9", "STAGE_10",
]

const STAGE_COLORS: Array[Color] = [
	Color.RED,
	Color(0, 0.4, 1.0),
	Color(0, 0.8, 0.3),
	Color(1, 0.8, 0),
	Color(0.7, 0.2, 1.0),
	Color(0.5, 0.9, 1.0),
	Color(1, 0.3, 0.1),
	Color(1, 0, 0.8),
	Color(0.4, 0.4, 0.6),
	Color(1, 1, 1),
]

func _draw_text(text: String, cx: float, y: float, pixel_size: float, color: Color) -> void:
	var fs: int = DrawUtil.pixel_to_font_size(pixel_size)
	var f: Font = DrawUtil.font
	var w: float = f.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	draw_string(f, Vector2(cx - w / 2.0, y + fs), text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, color)

func _process(_delta: float) -> void:
	queue_redraw()

func _draw() -> void:
	if stage_select == null:
		return

	# BACK button
	draw_rect(Rect2(20, 20, 120, 45), Color(0.1, 0.1, 0.15))
	draw_rect(Rect2(20, 20, 120, 2), Color(0.5, 0.5, 1.0))
	draw_rect(Rect2(20, 63, 120, 2), Color(0.5, 0.5, 1.0))
	draw_rect(Rect2(20, 20, 2, 45), Color(0.5, 0.5, 1.0))
	draw_rect(Rect2(138, 20, 2, 45), Color(0.5, 0.5, 1.0))
	_draw_text(tr("BACK"), 80.0, 32.0, 2.5, Color(0.7, 0.7, 1.0))
	if stage_select.focus_index == 0:
		_draw_focus_border(Rect2(20, 20, 120, 45))

	# HANGAR button
	draw_rect(Rect2(560, 20, 140, 45), Color(0.1, 0.1, 0.15))
	draw_rect(Rect2(560, 20, 140, 2), Color(1.0, 0.8, 0.3))
	draw_rect(Rect2(560, 63, 140, 2), Color(1.0, 0.8, 0.3))
	draw_rect(Rect2(560, 20, 2, 45), Color(1.0, 0.8, 0.3))
	draw_rect(Rect2(698, 20, 2, 45), Color(1.0, 0.8, 0.3))
	_draw_text(tr("HANGAR"), 630.0, 32.0, 2.5, Color(1.0, 0.9, 0.4))
	if stage_select.focus_index == 1:
		_draw_focus_border(Rect2(560, 20, 140, 45))

	# Title
	_draw_text(tr("SELECT_STAGE"), 360.0, 100.0, 5.0, Color.WHITE)

	# Stage buttons (2 columns, 5 rows)
	var col_count: int = 2
	var btn_w: float = 280.0
	var btn_h: float = 120.0
	var gap_x: float = 40.0
	var gap_y: float = 30.0
	var start_x: float = (DrawUtil.vw - (btn_w * float(col_count) + gap_x * float(col_count - 1))) / 2.0
	var start_y: float = 200.0

	for si: int in 10:
		var col: int = si % col_count
		var row: int = si / col_count
		var bx: float = start_x + float(col) * (btn_w + gap_x)
		var by: float = start_y + float(row) * (btn_h + gap_y)
		var stage_num: int = si + 1
		var unlocked: bool = false
		for uid: Variant in GameData.unlocked_stages:
			if int(uid) == stage_num:
				unlocked = true
				break
		var stage_color: Color = STAGE_COLORS[si]

		if unlocked:
			draw_rect(Rect2(bx, by, btn_w, btn_h), Color(0.08, 0.08, 0.12))
			draw_rect(Rect2(bx, by, btn_w, 2), stage_color * 0.7)
			draw_rect(Rect2(bx, by + btn_h - 2, btn_w, 2), stage_color * 0.7)
			draw_rect(Rect2(bx, by, 2, btn_h), stage_color * 0.7)
			draw_rect(Rect2(bx + btn_w - 2, by, 2, btn_h), stage_color * 0.7)
			draw_rect(Rect2(bx, by, 6, btn_h), stage_color)
			_draw_text(tr("STAGE") % stage_num, bx + btn_w / 2.0 + 3.0, by + 15.0, 3.5, Color.WHITE)
			_draw_text(tr(STAGE_NAMES[si]), bx + btn_w / 2.0 + 3.0, by + 55.0, 2.0, stage_color)
			var shs: int = int(GameData.stage_high_scores.get(str(stage_num), 0))
			if shs > 0:
				_draw_text(tr("HI") + " " + str(shs), bx + btn_w / 2.0 + 3.0, by + 78.0, 1.5, Color(0.5, 0.5, 0.5))
			_draw_text(tr("PLAY"), bx + btn_w / 2.0 + 3.0, by + 96.0, 2.0, Color(0.5, 1.0, 0.5))
		else:
			draw_rect(Rect2(bx, by, btn_w, btn_h), Color(0.04, 0.04, 0.06))
			var border_c: Color = Color(0.12, 0.12, 0.12)
			draw_rect(Rect2(bx, by, btn_w, 2), border_c)
			draw_rect(Rect2(bx, by + btn_h - 2, btn_w, 2), border_c)
			draw_rect(Rect2(bx, by, 2, btn_h), border_c)
			draw_rect(Rect2(bx + btn_w - 2, by, 2, btn_h), border_c)
			_draw_text(tr("STAGE") % stage_num, bx + btn_w / 2.0, by + 25.0, 3.5, Color(0.25, 0.25, 0.25))
			# 前ステージのクリアスコアを表示
			var prev_stage_idx: int = si - 1
			if prev_stage_idx >= 0 and prev_stage_idx < GameData.STAGE_CLEAR_SCORES.size():
				var need: int = GameData.STAGE_CLEAR_SCORES[prev_stage_idx]
				_draw_text(tr("STAGE") % (si) + " " + str(need) + " " + tr("PTS"), bx + btn_w / 2.0, by + 65.0, 1.5, Color(0.25, 0.25, 0.25))
			_draw_text(tr("LOCKED"), bx + btn_w / 2.0, by + 85.0, 2.0, Color(0.2, 0.2, 0.2))
		if stage_select.focus_index == si + 2:
			_draw_focus_border(Rect2(bx, by, btn_w, btn_h))

	# CHROMA VOID (hidden stage 11)
	if GameData.chroma_void_unlocked:
		var void_y: float = start_y + 5.0 * (btn_h + gap_y) + 20.0
		var void_w: float = 600.0
		var void_x: float = (DrawUtil.vw - void_w) / 2.0
		var void_h: float = 100.0
		var t: float = stage_select.time
		var hue: float = fmod(t * 0.2, 1.0)
		var void_color: Color = Color.from_hsv(hue, 0.9, 1.0)
		draw_rect(Rect2(void_x, void_y, void_w, void_h), Color(0.03, 0.0, 0.06))
		draw_rect(Rect2(void_x, void_y, void_w, 2), void_color)
		draw_rect(Rect2(void_x, void_y + void_h - 2, void_w, 2), void_color)
		draw_rect(Rect2(void_x, void_y, 2, void_h), void_color)
		draw_rect(Rect2(void_x + void_w - 2, void_y, 2, void_h), void_color)
		# Rainbow glow bar
		draw_rect(Rect2(void_x, void_y, 6, void_h), void_color)
		draw_rect(Rect2(void_x + void_w - 6, void_y, 6, void_h), void_color)
		if stage_select.focus_index == 12:
			_draw_focus_border(Rect2(void_x, void_y, void_w, void_h))
		_draw_text(tr("STAGE") % 11, void_x + void_w / 2.0, void_y + 15.0, 4.0, void_color)
		_draw_text(tr("STAGE_11"), void_x + void_w / 2.0, void_y + 55.0, 2.5, Color(0.7, 0.7, 0.7))
		_draw_text(tr("PLAY"), void_x + void_w / 2.0, void_y + 78.0, 2.0, Color(0.5, 1.0, 0.5))
	_draw_text(tr("STAGE_SELECT_KEY_HINT"), 360.0, 1190.0, 1.5, Color(0.45, 0.45, 0.55))

func _draw_focus_border(rect: Rect2) -> void:
	var color: Color = Color(0.4, 0.9, 1.0, 0.9)
	draw_rect(Rect2(rect.position.x, rect.position.y, rect.size.x, 3), color)
	draw_rect(Rect2(rect.position.x, rect.position.y + rect.size.y - 3, rect.size.x, 3), color)
	draw_rect(Rect2(rect.position.x, rect.position.y, 3, rect.size.y), color)
	draw_rect(Rect2(rect.position.x + rect.size.x - 3, rect.position.y, 3, rect.size.y), color)

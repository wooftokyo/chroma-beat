extends Node2D

var time: float = 0.0
var _dragging_bgm: bool = false
var _dragging_se: bool = false
var _from_pause: bool = false
var _locale_cooldown: float = 0.0
var focus_index: int = 0
var _stick_nav_cooldown: float = 0.0
const InputUtil = preload("res://scripts/input_util.gd")

const LOCALE_LIST: Array[String] = ["en", "ja", "ko", "zh_CN", "zh_TW", "fr", "de", "es", "pt_BR", "it"]
const LOCALE_LABELS: Array[String] = ["EN", "JA", "KO", "简中", "繁中", "FR", "DE", "ES", "PT", "IT"]

func _draw_text(text: String, cx: float, y: float, pixel_size: float, color: Color) -> void:
	var fs: int = DrawUtil.pixel_to_font_size(pixel_size)
	var f: Font = DrawUtil.font
	var w: float = f.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	draw_string(f, Vector2(cx - w / 2.0, y + fs), text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, color)

func _draw_text_left(text: String, x: float, y: float, pixel_size: float, color: Color) -> void:
	var fs: int = DrawUtil.pixel_to_font_size(pixel_size)
	var f: Font = DrawUtil.font
	draw_string(f, Vector2(x, y + fs), text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, color)

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS

func _process(delta: float) -> void:
	time += delta
	if _locale_cooldown > 0.0:
		_locale_cooldown -= delta
	_stick_nav_cooldown = maxf(0.0, _stick_nav_cooldown - delta)
	queue_redraw()

func _draw() -> void:
	draw_rect(Rect2(0, 0, DrawUtil.vw, DrawUtil.vh), Color.BLACK)

	# Starfield
	var star_seed: int = 55
	for i: int in 30:
		star_seed = (star_seed * 1103515245 + 12345) & 0x7FFFFFFF
		var sx: float = float(star_seed % int(DrawUtil.vw))
		star_seed = (star_seed * 1103515245 + 12345) & 0x7FFFFFFF
		var sy: float = fmod(float(star_seed % int(DrawUtil.vh)) + time * 8.0 * (0.5 + float(i % 3) * 0.3), DrawUtil.vh)
		var brightness: float = 0.08 + float(i % 4) * 0.05
		draw_rect(Rect2(sx, sy, 2, 2), Color(brightness, brightness, brightness))

	_draw_text(tr("SETTINGS"), 360.0, 170.0, 5.0, Color.WHITE)
	draw_rect(Rect2(200, 210, 320, 1), Color(0.3, 0.3, 0.3))

	# BGM Volume
	_draw_volume_slider(tr("BGM"), 400.0, GameData.bgm_volume)
	if focus_index == 0:
		_draw_focus_border(Rect2(110, 365, 500, 60))

	# SE Volume
	_draw_volume_slider(tr("SE"), 530.0, GameData.se_volume)
	if focus_index == 1:
		_draw_focus_border(Rect2(110, 495, 500, 60))

	# Language selector
	_draw_language_selector(660.0)

	# BACK button
	draw_rect(Rect2(260, 1050, 200, 50), Color(0.12, 0.12, 0.12))
	draw_rect(Rect2(260, 1050, 200, 1), Color(0.4, 0.4, 0.4))
	draw_rect(Rect2(260, 1099, 200, 1), Color(0.4, 0.4, 0.4))
	draw_rect(Rect2(260, 1050, 1, 50), Color(0.4, 0.4, 0.4))
	draw_rect(Rect2(459, 1050, 1, 50), Color(0.4, 0.4, 0.4))
	_draw_text(tr("BACK"), 360.0, 1062.0, 3.0, Color.WHITE)
	if focus_index == 12:
		_draw_focus_border(Rect2(260, 1050, 200, 50))
	_draw_text(tr("SETTINGS_KEY_HINT"), 360.0, 1130.0, 1.3, Color(0.45, 0.45, 0.55))

func _draw_volume_slider(label: String, y: float, value: float) -> void:
	var slider_x: float = 120.0
	var slider_w: float = 480.0
	var slider_h: float = 8.0
	var knob_r: float = 16.0

	_draw_text_left(label, slider_x, y - 30.0, 3.0, Color(0.7, 0.7, 0.7))

	var pct: String = str(int(value * 100)) + "%"
	_draw_text(pct, slider_x + slider_w - 30.0, y - 30.0, 2.5, Color(0.5, 0.8, 1.0))

	draw_rect(Rect2(slider_x, y, slider_w, slider_h), Color(0.2, 0.2, 0.2))
	draw_rect(Rect2(slider_x, y, slider_w * value, slider_h), Color(0.3, 0.7, 1.0))

	var knob_x: float = slider_x + slider_w * value
	var knob_y: float = y + slider_h / 2.0
	draw_circle(Vector2(knob_x, knob_y), knob_r, Color(0.4, 0.8, 1.0))
	draw_circle(Vector2(knob_x, knob_y), knob_r - 3.0, Color(0.2, 0.5, 0.8))

func _get_lang_btn_rect(i: int, y: float) -> Rect2:
	var btn_w: float = 96.0
	var btn_h: float = 42.0
	var gap_x: float = 10.0
	var gap_y: float = 10.0
	var cols: int = 5
	var row: int = i / cols
	var col: int = i % cols
	var total_w: float = float(cols) * btn_w + float(cols - 1) * gap_x
	var start_x: float = (DrawUtil.vw - total_w) / 2.0
	var bx: float = start_x + float(col) * (btn_w + gap_x)
	var by: float = y + float(row) * (btn_h + gap_y)
	return Rect2(bx, by, btn_w, btn_h)

func _draw_language_selector(y: float) -> void:
	_draw_text(tr("LANGUAGE"), 360.0, y - 36.0, 3.0, Color(0.7, 0.7, 0.7))

	var current_locale: String = TranslationServer.get_locale()
	var current_idx: int = 0
	for i: int in LOCALE_LIST.size():
		if current_locale.begins_with(LOCALE_LIST[i]):
			current_idx = i
			break

	var neon_cyan: Color = Color(0.3, 0.85, 1.0)
	var neon_glow: Color = Color(0.1, 0.4, 0.6, 0.3)

	for i: int in LOCALE_LIST.size():
		var r: Rect2 = _get_lang_btn_rect(i, y)
		var is_current: bool = i == current_idx
		if is_current:
			# Glow behind selected button
			draw_rect(Rect2(r.position.x - 2, r.position.y - 2, r.size.x + 4, r.size.y + 4), neon_glow)
			draw_rect(r, Color(0.05, 0.12, 0.2))
			# Neon border
			draw_rect(Rect2(r.position.x, r.position.y, r.size.x, 2), neon_cyan)
			draw_rect(Rect2(r.position.x, r.position.y + r.size.y - 2, r.size.x, 2), neon_cyan)
			draw_rect(Rect2(r.position.x, r.position.y, 2, r.size.y), neon_cyan)
			draw_rect(Rect2(r.position.x + r.size.x - 2, r.position.y, 2, r.size.y), neon_cyan)
			_draw_text(LOCALE_LABELS[i], r.position.x + r.size.x / 2.0, r.position.y + 10.0, 2.5, neon_cyan)
		else:
			draw_rect(r, Color(0.06, 0.06, 0.08))
			# Subtle border
			draw_rect(Rect2(r.position.x, r.position.y, r.size.x, 1), Color(0.18, 0.18, 0.22))
			draw_rect(Rect2(r.position.x, r.position.y + r.size.y - 1, r.size.x, 1), Color(0.18, 0.18, 0.22))
			draw_rect(Rect2(r.position.x, r.position.y, 1, r.size.y), Color(0.18, 0.18, 0.22))
			draw_rect(Rect2(r.position.x + r.size.x - 1, r.position.y, 1, r.size.y), Color(0.18, 0.18, 0.22))
			_draw_text(LOCALE_LABELS[i], r.position.x + r.size.x / 2.0, r.position.y + 10.0, 2.5, Color(0.45, 0.45, 0.5))
		if focus_index == i + 2:
			_draw_focus_border(r)

func _input(event: InputEvent) -> void:
	if InputUtil.is_back(event):
		_leave_settings()
		get_viewport().set_input_as_handled()
		return
	if InputUtil.is_tab(event):
		focus_index = (focus_index + 1) % 13
		get_viewport().set_input_as_handled()
		return
	var direction: Vector2i = InputUtil.direction(event)
	if event is InputEventJoypadMotion and direction != Vector2i.ZERO:
		if _stick_nav_cooldown > 0.0:
			return
		_stick_nav_cooldown = 0.15
	if direction != Vector2i.ZERO:
		if focus_index <= 1 and direction.x != 0:
			_adjust_volume(focus_index, direction.x)
		else:
			_move_focus(direction)
		get_viewport().set_input_as_handled()
		return
	if InputUtil.is_confirm(event):
		if focus_index >= 2 and focus_index <= 11:
			_select_locale(focus_index - 2)
		elif focus_index == 12:
			_leave_settings()
		get_viewport().set_input_as_handled()
		return
	var slider_x: float = 120.0
	var slider_w: float = 480.0

	if event is InputEventMouseButton:
		var mb: InputEventMouseButton = event as InputEventMouseButton
		if mb.pressed:
			# BACK button
			if mb.position.x >= 260 and mb.position.x <= 460 and mb.position.y >= 1050 and mb.position.y <= 1100:
				_leave_settings()
				return
			# BGM slider
			if mb.position.y >= 380 and mb.position.y <= 430:
				focus_index = 0
				_dragging_bgm = true
				_update_bgm_volume(mb.position.x, slider_x, slider_w)
			# SE slider
			if mb.position.y >= 510 and mb.position.y <= 560:
				focus_index = 1
				_dragging_se = true
				_update_se_volume(mb.position.x, slider_x, slider_w)
			# Language buttons
			if _locale_cooldown <= 0.0:
				for i: int in LOCALE_LIST.size():
					var r: Rect2 = _get_lang_btn_rect(i, 660.0)
					if r.has_point(mb.position):
						focus_index = i + 2
						_select_locale(i)
						break
		else:
			if _dragging_bgm or _dragging_se:
				GameData.save_data()
			_dragging_bgm = false
			_dragging_se = false

	if event is InputEventMouseMotion:
		var mm: InputEventMouseMotion = event as InputEventMouseMotion
		if _dragging_bgm:
			_update_bgm_volume(mm.position.x, slider_x, slider_w)
		if _dragging_se:
			_update_se_volume(mm.position.x, slider_x, slider_w)

func _update_bgm_volume(mouse_x: float, slider_x: float, slider_w: float) -> void:
	GameData.bgm_volume = clampf((mouse_x - slider_x) / slider_w, 0.0, 1.0)
	BgmManager.apply_volume()

func _update_se_volume(mouse_x: float, slider_x: float, slider_w: float) -> void:
	GameData.se_volume = clampf((mouse_x - slider_x) / slider_w, 0.0, 1.0)

func _move_focus(direction: Vector2i) -> void:
	if focus_index == 12:
		if direction.y < 0:
			focus_index = 7
		return
	if focus_index <= 1:
		if direction.y > 0:
			focus_index = 2 if focus_index == 0 else 7
		return
	var locale_index: int = focus_index - 2
	var row: int = locale_index / 5
	var col: int = locale_index % 5
	if direction.x != 0:
		col = clampi(col + direction.x, 0, 4)
		focus_index = 2 + row * 5 + col
	elif direction.y > 0:
		focus_index = 7 + col if row == 0 else 12
	elif direction.y < 0:
		if row == 1:
			focus_index = 2 + col
		else:
			focus_index = 0 if col < 3 else 1

func _adjust_volume(slider_index: int, direction: int) -> void:
	if slider_index == 0:
		GameData.bgm_volume = clampf(GameData.bgm_volume + float(direction) * 0.05, 0.0, 1.0)
		BgmManager.apply_volume()
	else:
		GameData.se_volume = clampf(GameData.se_volume + float(direction) * 0.05, 0.0, 1.0)
	GameData.save_data()
	SfxManager.play_button()

func _select_locale(index: int) -> void:
	if _locale_cooldown > 0.0:
		return
	SfxManager.play_button()
	_locale_cooldown = 0.3
	GameData.locale = LOCALE_LIST[index]
	GameData.save_data()
	TranslationServer.set_locale(LOCALE_LIST[index])

func _leave_settings() -> void:
	SfxManager.play_back()
	GameData.save_data()
	if _from_pause:
		queue_free()
	else:
		get_tree().change_scene_to_file("res://scenes/title.tscn")

func _draw_focus_border(rect: Rect2) -> void:
	var color: Color = Color(0.4, 0.9, 1.0, 0.9)
	draw_rect(Rect2(rect.position.x, rect.position.y, rect.size.x, 3), color)
	draw_rect(Rect2(rect.position.x, rect.position.y + rect.size.y - 3, rect.size.x, 3), color)
	draw_rect(Rect2(rect.position.x, rect.position.y, 3, rect.size.y), color)
	draw_rect(Rect2(rect.position.x + rect.size.x - 3, rect.position.y, 3, rect.size.y), color)

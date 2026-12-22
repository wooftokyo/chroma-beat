extends Node2D

var title: Node2D = null

func _process(_delta: float) -> void:
	queue_redraw()

func _draw_text(text: String, cx: float, y: float, pixel_size: float, color: Color) -> void:
	var fs: int = DrawUtil.pixel_to_font_size(pixel_size)
	var f: Font = DrawUtil.font
	var w: float = f.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	draw_string(f, Vector2(cx - w / 2.0, y + fs), text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, color)

func _draw() -> void:
	if title == null:
		return

	if title.show_credits:
		_draw_credits_screen()
		return

	if title.show_skills:
		_draw_skill_guide()
		return

	var cx: float = 360.0


	# Rotating color orbs (unlocked stages → colors)
	var orb_colors: Array[Color] = [Color.WHITE]
	var num_cleared: int = GameData.unlocked_stages.size() - 1  # stage 1 is always unlocked
	for ci: int in num_cleared:
		if ci < GameData.ALL_COLORS.size():
			orb_colors.append(GameData.ALL_COLORS[ci])
	var all_cleared: bool = GameData.unlocked_stages.size() > 10  # stage 10 cleared
	var orb_count: int = orb_colors.size()
	for i: int in orb_count:
		var angle: float = TAU / float(orb_count) * float(i) + title.time * 0.3
		var radius: float = 80.0 + sin(title.time * 0.5 + float(i)) * 15.0
		var bx: float = cx + cos(angle) * radius
		var by: float = 820.0 + sin(angle) * radius * 0.4
		var orb_color: Color = orb_colors[i]
		draw_rect(Rect2(bx - 8, by - 8, 16, 16), Color(orb_color, 0.15))
		draw_rect(Rect2(bx - 6, by - 6, 12, 12), Color(orb_color, 0.3))
		draw_rect(Rect2(bx - 4, by - 4, 8, 8), orb_color)

	# All clear emblem (stage 10 cleared)
	if all_cleared:
		_draw_chroma_emblem(cx, 820.0, title.time)

	# Emblem tap effect
	if title.emblem_tapped:
		var et: float = 1.5 - title.emblem_effect_timer
		var expand: float = et * 300.0
		for ri: int in 24:
			var a: float = TAU / 24.0 * float(ri) + et * 5.0
			var rc: Color = Color.from_hsv(fmod(float(ri) / 24.0 + et * 0.5, 1.0), 1.0, 1.0, 1.0 - et / 1.5)
			var px: float = cx + cos(a) * expand
			var py: float = 820.0 + sin(a) * expand * 0.4
			draw_rect(Rect2(px - 4, py - 4, 8, 8), rc)

	# TAP TO START (blink)
	if title.show_text and not title.emblem_tapped:
		_draw_text(tr("START_HINT"), cx, 960, 2.5, Color(0.8, 0.8, 0.8))

	# Rainbow mode toggle
	if GameData.chroma_void_cleared:
		var rb_on: bool = GameData.rainbow_mode
		var rb_color: Color = Color.from_hsv(fmod(title.time * 0.3, 1.0), 0.9, 1.0) if rb_on else Color(0.3, 0.3, 0.3)
		var rb_text: String = tr("RAINBOW_MODE_ON") if rb_on else tr("RAINBOW_MODE_OFF")
		draw_rect(Rect2(210, 1010, 300, 50), Color(0.05, 0.05, 0.08))
		draw_rect(Rect2(210, 1010, 300, 2), rb_color)
		draw_rect(Rect2(210, 1058, 300, 2), rb_color)
		draw_rect(Rect2(210, 1010, 2, 50), rb_color)
		draw_rect(Rect2(508, 1010, 2, 50), rb_color)
		_draw_text(rb_text, 360.0, 1022.0, 2.5, rb_color)
		if _is_focused("rainbow"):
			_draw_focus_border(Rect2(210, 1010, 300, 50))

	# SKILLS button
	draw_rect(Rect2(20, 1190, 140, 50), Color(0.08, 0.08, 0.12))
	draw_rect(Rect2(20, 1190, 140, 2), Color(0.4, 0.4, 0.8))
	draw_rect(Rect2(20, 1238, 140, 2), Color(0.4, 0.4, 0.8))
	draw_rect(Rect2(20, 1190, 2, 50), Color(0.4, 0.4, 0.8))
	draw_rect(Rect2(158, 1190, 2, 50), Color(0.4, 0.4, 0.8))
	_draw_text(tr("SKILLS"), 90.0, 1203.0, 3.0, Color(0.7, 0.7, 1.0))
	if _is_focused("skills"):
		_draw_focus_border(Rect2(20, 1190, 140, 50))

	# CREDITS button
	draw_rect(Rect2(290, 1190, 140, 50), Color(0.08, 0.08, 0.12))
	draw_rect(Rect2(290, 1190, 140, 2), Color(0.4, 0.4, 0.8))
	draw_rect(Rect2(290, 1238, 140, 2), Color(0.4, 0.4, 0.8))
	draw_rect(Rect2(290, 1190, 2, 50), Color(0.4, 0.4, 0.8))
	draw_rect(Rect2(428, 1190, 2, 50), Color(0.4, 0.4, 0.8))
	_draw_text(tr("CREDITS"), 360.0, 1203.0, 3.0, Color(0.7, 0.7, 1.0))
	if _is_focused("credits"):
		_draw_focus_border(Rect2(290, 1190, 140, 50))

	# Gear icon
	_draw_gear(Vector2(660, 1210), 20.0, Color(0.5, 0.5, 0.5))
	if _is_focused("settings"):
		_draw_focus_border(Rect2(620, 1180, 80, 60))

	_draw_text(tr("MENU_HINT"), 360.0, 1135.0, 1.5, Color(0.45, 0.45, 0.55))
	if _is_focused("start"):
		_draw_focus_border(Rect2(100, 940, 520, 48))
	if _is_focused("emblem"):
		_draw_focus_border(Rect2(310, 770, 100, 100))


func _draw_credits_screen() -> void:
	draw_rect(Rect2(0, 0, DrawUtil.vw, DrawUtil.vh), Color(0.02, 0.02, 0.05))

	# BACK button
	draw_rect(Rect2(20, 20, 120, 45), Color(0.1, 0.1, 0.15))
	draw_rect(Rect2(20, 20, 120, 2), Color(0.5, 0.5, 1.0))
	draw_rect(Rect2(20, 63, 120, 2), Color(0.5, 0.5, 1.0))
	draw_rect(Rect2(20, 20, 2, 45), Color(0.5, 0.5, 1.0))
	draw_rect(Rect2(138, 20, 2, 45), Color(0.5, 0.5, 1.0))
	_draw_text(tr("BACK"), 80.0, 32.0, 2.5, Color(0.7, 0.7, 1.0))

	_draw_text("CHROMA BEAT", 360.0, 140.0, 5.0, Color.WHITE)
	_draw_text("WEB EDITION 1.0", 360.0, 215.0, 2.0, Color(0.6, 0.6, 0.6))

	_draw_text(tr("MUSIC"), 360.0, 290.0, 3.5, Color(0.7, 0.7, 1.0))
	_draw_text("Made with Suno", 360.0, 335.0, 2.0, Color(0.6, 0.6, 0.6))
	_draw_text("Rights held by woof inc.", 360.0, 370.0, 2.0, Color(0.6, 0.6, 0.6))

	_draw_text(tr("FONT"), 360.0, 435.0, 3.5, Color(0.3, 0.7, 1.0))
	_draw_text("Noto Sans CJK SC  (c) 2014-2021 Adobe", 360.0, 480.0, 2.0, Color(0.6, 0.6, 0.6))
	_draw_text("SIL Open Font License 1.1", 360.0, 515.0, 2.0, Color(0.6, 0.6, 0.6))

	_draw_text(tr("ENGINE"), 360.0, 580.0, 3.5, Color(0.0, 0.9, 0.4))
	_draw_text("Godot Engine  (MIT License)", 360.0, 625.0, 2.0, Color(0.6, 0.6, 0.6))

	_draw_text(tr("BUILT_WITH"), 360.0, 690.0, 3.5, Color(1.0, 0.6, 0.1))
	_draw_text("JetBrains Rider and Junie", 360.0, 735.0, 2.0, Color(0.6, 0.6, 0.6))

	_draw_text("(c) 2026 woof inc.", 360.0, 810.0, 2.0, Color(0.6, 0.6, 0.6))

func _draw_skill_guide() -> void:
	draw_rect(Rect2(0, 0, DrawUtil.vw, DrawUtil.vh), Color(0.02, 0.02, 0.05))

	# BACK button
	draw_rect(Rect2(20, 20, 120, 45), Color(0.1, 0.1, 0.15))
	draw_rect(Rect2(20, 20, 120, 2), Color(0.5, 0.5, 1.0))
	draw_rect(Rect2(20, 63, 120, 2), Color(0.5, 0.5, 1.0))
	draw_rect(Rect2(20, 20, 2, 45), Color(0.5, 0.5, 1.0))
	draw_rect(Rect2(138, 20, 2, 45), Color(0.5, 0.5, 1.0))
	_draw_text(tr("BACK"), 80.0, 32.0, 2.5, Color(0.7, 0.7, 1.0))

	# Title
	_draw_text(tr("SKILL_GUIDE"), 360.0, 30.0, 5.0, Color.WHITE)

	# Skill list
	var skills: Array[Dictionary] = [
		{"name": tr("SKILL_SHOT"), "desc": tr("GUIDE_SHOT"), "color": Color.WHITE},
		{"name": tr("SKILL_GUARD"), "desc": tr("GUIDE_GUARD"), "color": Color(0.3, 0.7, 1.0)},
		{"name": tr("SKILL_HOMING"), "desc": tr("GUIDE_HOMING"), "color": Color(1, 0.9, 0.2)},
		{"name": tr("SKILL_EXP_UP"), "desc": tr("GUIDE_EXP"), "color": Color(0, 0.9, 0.4)},
		{"name": tr("SKILL_SPEED"), "desc": tr("GUIDE_SPEED"), "color": Color(0.3, 0.7, 1.0)},
		{"name": tr("SKILL_MAGNET"), "desc": tr("GUIDE_MAGNET"), "color": Color.RED},
		{"name": tr("SKILL_REGEN"), "desc": tr("GUIDE_REGEN"), "color": Color(0, 0.9, 0.3)},
		{"name": tr("SKILL_PIERCE"), "desc": tr("GUIDE_PIERCE"), "color": Color.WHITE},
		{"name": tr("SKILL_LASER"), "desc": tr("GUIDE_LASER"), "color": Color(0.5, 0.9, 1.0)},
		{"name": tr("SKILL_BOMB"), "desc": tr("GUIDE_BOMB"), "color": Color(1, 0.6, 0.1)},
		{"name": tr("SKILL_SHIELD"), "desc": tr("GUIDE_SHIELD"), "color": Color(0.3, 0.7, 1.0)},
		{"name": tr("SKILL_LUCK"), "desc": tr("GUIDE_LUCK"), "color": Color(1, 0.85, 0.1)},
		{"name": tr("SKILL_SLOW"), "desc": tr("GUIDE_SLOW"), "color": Color(0.7, 0.3, 1.0)},
	]

	var scroll: float = title.skill_scroll
	var start_y: float = 100.0 - scroll
	var row_h: float = 90.0

	for si: int in skills.size():
		var sk: Dictionary = skills[si]
		var y: float = start_y + float(si) * row_h
		if y < 60 or y > DrawUtil.vh:
			continue
		draw_rect(Rect2(30, y, 660, row_h - 8), Color(0.06, 0.06, 0.1))
		draw_rect(Rect2(30, y, 4, row_h - 8), sk.color)
		_draw_text(sk.name, 160.0, y + 12.0, 3.5, sk.color)
		_draw_text(sk.desc, 400.0, y + 50.0, 2.0, Color(0.6, 0.6, 0.6))
		_draw_text(tr("MAX_LV5"), 620.0, y + 12.0, 1.5, Color(0.4, 0.4, 0.4))

	# Scroll hint
	if skills.size() * row_h > 1100:
		var hint_alpha: float = 0.3 + sin(title.time * 3.0) * 0.15
		_draw_text(tr("SKILL_SCROLL_HINT"), 360.0, 1240.0, 1.5, Color(0.5, 0.5, 0.5, hint_alpha))

func _is_focused(option: String) -> bool:
	if title == null:
		return false
	var options: Array[String] = title._get_menu_options()
	return options.has(option) and options.find(option) == title.focus_index

func _draw_focus_border(rect: Rect2) -> void:
	var color: Color = Color(0.4, 0.9, 1.0, 0.9)
	draw_rect(Rect2(rect.position.x, rect.position.y, rect.size.x, 3), color)
	draw_rect(Rect2(rect.position.x, rect.position.y + rect.size.y - 3, rect.size.x, 3), color)
	draw_rect(Rect2(rect.position.x, rect.position.y, 3, rect.size.y), color)
	draw_rect(Rect2(rect.position.x + rect.size.x - 3, rect.position.y, 3, rect.size.y), color)

func _draw_gear(center: Vector2, radius: float, color: Color) -> void:
	var teeth: int = 8
	for i: int in teeth:
		var angle: float = TAU / float(teeth) * float(i)
		var next_angle: float = TAU / float(teeth) * float(i + 1)
		var mid_angle: float = (angle + next_angle) / 2.0
		var outer: float = radius
		var inner: float = radius * 0.7
		var p1: Vector2 = center + Vector2.from_angle(angle + 0.1) * outer
		var p2: Vector2 = center + Vector2.from_angle(mid_angle - 0.1) * outer
		var p3: Vector2 = center + Vector2.from_angle(mid_angle + 0.1) * inner
		var p4: Vector2 = center + Vector2.from_angle(next_angle - 0.1) * inner
		draw_line(p1, p2, color, 3.0)
		draw_line(p2, p3, color, 3.0)
		draw_line(p3, p4, color, 3.0)
		draw_line(p4, center + Vector2.from_angle(next_angle + 0.1) * outer, color, 3.0)
	draw_arc(center, radius * 0.3, 0, TAU, 24, color, 2.0)

func _draw_chroma_emblem(cx: float, cy: float, t: float) -> void:
	# Pulsing glow
	var pulse: float = 0.6 + sin(t * 2.0) * 0.2
	var glow_r: float = 40.0 + sin(t * 1.5) * 5.0

	# Outer ring — rainbow cycle
	for ri: int in 36:
		var a: float = TAU / 36.0 * float(ri) + t * 0.5
		var rc: Color = Color.from_hsv(fmod(float(ri) / 36.0 + t * 0.1, 1.0), 0.9, 1.0, pulse * 0.4)
		var px: float = cx + cos(a) * glow_r
		var py: float = cy + sin(a) * glow_r * 0.4
		draw_rect(Rect2(px - 3, py - 3, 6, 6), rc)

	# Inner ring
	var inner_r: float = 22.0 + sin(t * 2.5) * 3.0
	for ri: int in 18:
		var a: float = TAU / 18.0 * float(ri) - t * 0.8
		var rc: Color = Color.from_hsv(fmod(float(ri) / 18.0 + t * 0.15, 1.0), 0.8, 1.0, pulse * 0.6)
		var px: float = cx + cos(a) * inner_r
		var py: float = cy + sin(a) * inner_r * 0.4
		draw_rect(Rect2(px - 2, py - 2, 4, 4), rc)

	# Center diamond — rotating, bright white core
	var da: float = t * 1.2
	var ds: float = 8.0 + sin(t * 3.0) * 2.0
	for di: int in 4:
		var angle: float = da + TAU / 4.0 * float(di)
		var dx: float = cx + cos(angle) * ds
		var dy: float = cy + sin(angle) * ds * 0.4
		draw_rect(Rect2(dx - 4, dy - 4, 8, 8), Color(1, 1, 1, pulse))
		draw_rect(Rect2(dx - 3, dy - 3, 6, 6), Color(1, 1, 1, pulse * 0.8))

	# Center bright pixel
	draw_rect(Rect2(cx - 3, cy - 3, 6, 6), Color(1, 1, 1, 0.9))
	draw_rect(Rect2(cx - 2, cy - 2, 4, 4), Color(1, 1, 1))

	# Sparkle rays
	for si: int in 4:
		var sa: float = TAU / 4.0 * float(si) + PI / 4.0 + t * 0.3
		var ray_len: float = 12.0 + sin(t * 4.0 + float(si)) * 4.0
		var sx: float = cx + cos(sa) * ray_len
		var sy: float = cy + sin(sa) * ray_len * 0.4
		draw_rect(Rect2(sx - 1, sy - 1, 2, 2), Color(1, 1, 1, 0.7))

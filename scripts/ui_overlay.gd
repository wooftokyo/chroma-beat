extends Node2D

var game: Node2D = null
var continue_used: bool = false
var _settings_node: Node2D = null
var _pause_focus_index: int = 0
var _stick_nav_cooldown: float = 0.0
const InputUtil = preload("res://scripts/input_util.gd")

func _draw_text(text: String, cx: float, y: float, pixel_size: float, color: Color) -> void:
	var fs: int = DrawUtil.pixel_to_font_size(pixel_size)
	var f: Font = DrawUtil.font
	var w: float = f.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	draw_string(f, Vector2(cx - w / 2.0, y + fs), text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, color)

func _draw_text_left(text: String, x: float, y: float, pixel_size: float, color: Color) -> void:
	var fs: int = DrawUtil.pixel_to_font_size(pixel_size)
	var f: Font = DrawUtil.font
	draw_string(f, Vector2(x, y + fs), text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, color)

const DEBUG: bool = false

func _process(delta: float) -> void:
	_stick_nav_cooldown = maxf(0.0, _stick_nav_cooldown - delta)
	queue_redraw()

func _draw() -> void:
	if game == null:
		return

	var gx: float = 0.0
	if game.glitch_offset > 0:
		gx = sin(game.glitch_offset * 40.0) * game.glitch_offset * 12.0

	# Score
	_draw_text(tr("SCORE"), 65.0 + gx, 14, 2.0, Color(0.5, 0.5, 0.5))
	_draw_text(str(GameData.score), 65.0 + gx, 34, 3.0, Color.WHITE)

	# HP bar
	var hp_bar_x: float = 560.0 + gx
	var hp_bar_y: float = 14.0
	var hp_bar_w: float = 140.0
	var hp_bar_h: float = 16.0
	draw_rect(Rect2(hp_bar_x, hp_bar_y, hp_bar_w, hp_bar_h), Color(0.12, 0.12, 0.12))
	var hp_ratio: float = float(GameData.hp) / float(GameData.max_hp)
	hp_ratio = clampf(hp_ratio, 0.0, 1.0)
	draw_rect(Rect2(hp_bar_x, hp_bar_y, hp_bar_w * hp_ratio, hp_bar_h), Color.RED)
	draw_rect(Rect2(hp_bar_x, hp_bar_y, hp_bar_w, 1), Color(0.4, 0.4, 0.4))
	draw_rect(Rect2(hp_bar_x, hp_bar_y + hp_bar_h - 1, hp_bar_w, 1), Color(0.4, 0.4, 0.4))
	draw_rect(Rect2(hp_bar_x, hp_bar_y, 1, hp_bar_h), Color(0.4, 0.4, 0.4))
	draw_rect(Rect2(hp_bar_x + hp_bar_w - 1, hp_bar_y, 1, hp_bar_h), Color(0.4, 0.4, 0.4))
	_draw_text(tr("HP"), hp_bar_x - 30.0, hp_bar_y + 1.0, 2.0, Color(0.7, 0.7, 0.7))

	# Coin count
	if GameData.coins > 0:
		_draw_text(tr("COIN") + " " + str(GameData.coins), 65.0 + gx, 60, 2.0, Color(1, 0.85, 0.1))

	# Stage
	_draw_text(tr("STAGE") % GameData.stage, 360.0 + gx, 18, 2.5, Color.WHITE)

	# Message
	if game.msg_timer > 0:
		var alpha: float = minf(1.0, game.msg_timer / 0.5)
		_draw_text(game.msg_text, 360.0 + gx, 590, 5.0, Color(1, 0, 0, alpha * 0.3))
		_draw_text(game.msg_text, 361.0 + gx, 589, 5.0, Color(1, 1, 1, alpha))
		if game.msg_sub != "":
			_draw_text(game.msg_sub, 360.0 + gx, 640, 3.0, Color(0.6, 0.6, 0.6, alpha))

	# Bomb cooldown indicator
	if GameData.skill_bomb > 0:
		var bomb_x: float = 560.0 + gx
		var bomb_y: float = 36.0
		_draw_text(tr("BOMB"), bomb_x + 10.0, bomb_y, 1.5, Color(0.6, 0.6, 0.6))
		var cd_max: float = maxf(3.0, 10.0 - float(GameData.skill_bomb) * 2.0 + 2.0)
		var cd_ratio: float = clampf(1.0 - game.bomb_timer / cd_max, 0.0, 1.0)
		draw_rect(Rect2(bomb_x + 50.0, bomb_y + 2.0, 80.0, 8.0), Color(0.15, 0.15, 0.15))
		draw_rect(Rect2(bomb_x + 50.0, bomb_y + 2.0, 80.0 * cd_ratio, 8.0), Color(1, 0.8, 0.2))

	# Bomb flash effect
	if game.bomb_flash > 0:
		draw_rect(Rect2(0, 0, DrawUtil.vw, DrawUtil.vh), Color(1, 1, 1, game.bomb_flash * 0.6))

	# Hit flash
	if game.hit_flash > 0:
		draw_rect(Rect2(0, 0, DrawUtil.vw, DrawUtil.vh), Color(1, 0, 0, game.hit_flash * 0.5))
		for gi: int in 5:
			var gy: float = fmod(float(gi) * 257.0 + game.hit_flash * 1000.0, DrawUtil.vh)
			draw_rect(Rect2(gx * 2.0, gy, DrawUtil.vw, 3), Color(1, 1, 1, game.hit_flash * 0.3))

	# === Stage Clear ===
	if game.stage_cleared:
		draw_rect(Rect2(0, 0, DrawUtil.vw, DrawUtil.vh), Color(0, 0, 0, 0.85))
		_draw_text(tr("STAGE_CLEAR"), 360.0, 420, 7.0, Color(0.3, 1.0, 0.5))
		_draw_text(tr("STAGE") % GameData.stage, 360.0, 490, 4.0, Color.WHITE)
		_draw_text(tr("SCORE") + " " + str(GameData.score), 360.0, 540, 3.0, Color(0.7, 0.7, 0.7))
		# CONTINUE button
		var sc_cx: float = 160.0
		var sc_cy: float = 600.0
		var sc_w: float = 400.0
		var sc_h: float = 60.0
		draw_rect(Rect2(sc_cx, sc_cy, sc_w, sc_h), Color(0.05, 0.05, 0.12))
		draw_rect(Rect2(sc_cx, sc_cy, sc_w, 2), Color(0.3, 0.7, 1.0))
		draw_rect(Rect2(sc_cx, sc_cy + sc_h - 2, sc_w, 2), Color(0.3, 0.7, 1.0))
		draw_rect(Rect2(sc_cx, sc_cy, 2, sc_h), Color(0.3, 0.7, 1.0))
		draw_rect(Rect2(sc_cx + sc_w - 2, sc_cy, 2, sc_h), Color(0.3, 0.7, 1.0))
		_draw_text(tr("CONTINUE"), sc_cx + sc_w / 2.0, sc_cy + 16.0, 3.5, Color(0.3, 0.7, 1.0))
		# QUIT button
		var sq_y: float = 680.0
		draw_rect(Rect2(sc_cx, sq_y, sc_w, sc_h), Color(0.08, 0.05, 0.05))
		draw_rect(Rect2(sc_cx, sq_y, sc_w, 2), Color(0.6, 0.3, 0.3))
		draw_rect(Rect2(sc_cx, sq_y + sc_h - 2, sc_w, 2), Color(0.6, 0.3, 0.3))
		draw_rect(Rect2(sc_cx, sq_y, 2, sc_h), Color(0.6, 0.3, 0.3))
		draw_rect(Rect2(sc_cx + sc_w - 2, sq_y, 2, sc_h), Color(0.6, 0.3, 0.3))
		_draw_text(tr("QUIT"), sc_cx + sc_w / 2.0, sq_y + 16.0, 3.5, Color(0.6, 0.3, 0.3))
		if game.end_menu_focus_quit:
			_draw_focus_border(Rect2(sc_cx, sq_y, sc_w, sc_h))
		else:
			_draw_focus_border(Rect2(sc_cx, sc_cy, sc_w, sc_h))
		_draw_text(tr("MENU_SELECT_HINT"), 360.0, 770.0, 1.5, Color(0.55, 0.55, 0.6))

	# === Game Over ===
	if game.game_over:
		draw_rect(Rect2(0, 0, DrawUtil.vw, DrawUtil.vh), Color(0, 0, 0, 0.85))
		_draw_text(tr("GAME_OVER"), 360.0, 420, 7.0, Color.RED)
		_draw_text(tr("SCORE") + " " + str(GameData.score), 360.0, 500, 4.0, Color.WHITE)

		# Continue button (once only)
		if not continue_used:
			var cb_x: float = 110.0
			var cb_y: float = 580.0
			var cb_w: float = 500.0
			var cb_h: float = 90.0
			draw_rect(Rect2(cb_x, cb_y, cb_w, cb_h), Color(0.05, 0.12, 0.05))
			draw_rect(Rect2(cb_x, cb_y, cb_w, 2), Color(0.3, 1.0, 0.3))
			draw_rect(Rect2(cb_x, cb_y + cb_h - 2, cb_w, 2), Color(0.3, 1.0, 0.3))
			draw_rect(Rect2(cb_x, cb_y, 2, cb_h), Color(0.3, 1.0, 0.3))
			draw_rect(Rect2(cb_x + cb_w - 2, cb_y, 2, cb_h), Color(0.3, 1.0, 0.3))
			# Play icon
			draw_rect(Rect2(cb_x + 20, cb_y + 22, 8, 46), Color(0.3, 1.0, 0.3))
			draw_rect(Rect2(cb_x + 28, cb_y + 28, 8, 34), Color(0.3, 1.0, 0.3))
			draw_rect(Rect2(cb_x + 36, cb_y + 34, 8, 22), Color(0.3, 1.0, 0.3))
			_draw_text(tr("CONTINUE"), cb_x + cb_w / 2.0 + 20.0, cb_y + 16.0, 4.0, Color(0.3, 1.0, 0.3))
			if not game.end_menu_focus_quit:
				_draw_focus_border(Rect2(cb_x, cb_y, cb_w, cb_h))

		# QUIT button
		var qb_x: float = 110.0
		var qb_y: float = 700.0
		var qb_w: float = 500.0
		var qb_h: float = 90.0
		draw_rect(Rect2(qb_x, qb_y, qb_w, qb_h), Color(0.08, 0.05, 0.05))
		draw_rect(Rect2(qb_x, qb_y, qb_w, 2), Color(0.6, 0.3, 0.3))
		draw_rect(Rect2(qb_x, qb_y + qb_h - 2, qb_w, 2), Color(0.6, 0.3, 0.3))
		draw_rect(Rect2(qb_x, qb_y, 2, qb_h), Color(0.6, 0.3, 0.3))
		draw_rect(Rect2(qb_x + qb_w - 2, qb_y, 2, qb_h), Color(0.6, 0.3, 0.3))
		_draw_text(tr("QUIT"), qb_x + qb_w / 2.0, qb_y + 26.0, 4.0, Color(0.6, 0.3, 0.3))
		if game.end_menu_focus_quit or continue_used:
			_draw_focus_border(Rect2(qb_x, qb_y, qb_w, qb_h))
		_draw_text(tr("MENU_SELECT_HINT"), 360.0, 810.0, 1.5, Color(0.55, 0.55, 0.6))

	# XP bar
	_draw_xp_bar(gx)

	# Level-up selection UI
	if game.paused_for_levelup:
		_draw_levelup_ui()

	# Virtual joystick
	if not game.game_over and not game.paused_for_levelup and not game.paused_menu:
		_draw_punycon()

	# Pause button
	if not game.game_over and not game.paused_for_levelup:
		_draw_pause_button()

	# AUTO button
	if not game.game_over and not game.paused_for_levelup and not game.paused_menu:
		_draw_auto_button()
		_draw_text(tr("AUTO_KEY_HINT"), 220.0, 1230.0, 1.5, Color(0.45, 0.45, 0.45))

	# Pause menu
	if game.paused_menu:
		_draw_pause_menu()

	# Debug UI
	if DEBUG:
		_draw_debug()

func _draw_punycon() -> void:
	var p: Area2D = game.player
	if not is_instance_valid(p) or not p.is_touching:
		return
	var base: Vector2 = p.touch_start
	var thumb: Vector2 = p.touch_current
	var drag: Vector2 = thumb - base
	var max_radius: float = 80.0

	draw_arc(base, max_radius, 0, TAU, 32, Color(1, 1, 1, 0.12), 2.0)
	draw_circle(base, max_radius, Color(1, 1, 1, 0.04))

	draw_rect(Rect2(base.x - max_radius, base.y - 0.5, max_radius * 2.0, 1), Color(1, 1, 1, 0.06))
	draw_rect(Rect2(base.x - 0.5, base.y - max_radius, 1, max_radius * 2.0), Color(1, 1, 1, 0.06))

	var thumb_display: Vector2 = base + drag.limit_length(max_radius)
	draw_circle(thumb_display, 24.0, Color(1, 1, 1, 0.15))
	draw_arc(thumb_display, 24.0, 0, TAU, 24, Color(1, 1, 1, 0.3), 1.5)

	draw_circle(base, 4.0, Color(1, 1, 1, 0.2))

func _draw_xp_bar(gx: float) -> void:
	var bar_x: float = 200.0 + gx
	var bar_y: float = 50.0
	var bar_w: float = 320.0
	var bar_h: float = 8.0
	draw_rect(Rect2(bar_x, bar_y, bar_w, bar_h), Color(0.15, 0.15, 0.15))
	var xp_ratio: float = float(GameData.xp) / float(GameData.xp_to_next_level())
	draw_rect(Rect2(bar_x, bar_y, bar_w * xp_ratio, bar_h), Color(0, 0.8, 0.4))
	draw_rect(Rect2(bar_x, bar_y, bar_w, 1), Color(0.4, 0.4, 0.4))
	draw_rect(Rect2(bar_x, bar_y + bar_h - 1, bar_w, 1), Color(0.4, 0.4, 0.4))
	_draw_text(tr("LV") + str(GameData.level), bar_x - 30.0, bar_y - 1.0, 1.5, Color(0, 0.8, 0.4))

func _draw_levelup_ui() -> void:
	draw_rect(Rect2(0, 0, DrawUtil.vw, DrawUtil.vh), Color(0, 0, 0, 0.75))
	_draw_owned_skills(300.0)
	_draw_text(tr("LEVEL_UP"), 360.0, 420.0, 5.0, Color(1, 1, 0))
	var sp_text: String = tr("SP_OF") % [GameData.total_skill_points(), GameData.MAX_SKILL_POINTS]
	_draw_text(sp_text, 360.0, 465.0, 2.5, Color(0.6, 0.6, 0.6))

	var card_count: int = game.levelup_choices.size()
	var card_w: float = 180.0
	var card_h: float = 220.0
	var gap: float = 20.0
	var total_w: float = float(card_count) * card_w + float(card_count - 1) * gap
	var start_x: float = 360.0 - total_w / 2.0
	var card_y: float = 500.0

	for ci: int in card_count:
		var cx: float = start_x + float(ci) * (card_w + gap)
		var skill_key: String = game.levelup_choices[ci]
		var skill_name: String = ""
		var skill_lv: int = 0
		var skill_desc: String = ""
		var skill_info: String = ""
		match skill_key:
			"shot_spread":
				skill_name = tr("SKILL_SHOT")
				skill_lv = GameData.skill_shot_spread
				skill_desc = tr("SKILL_RANGE_FMT") % [1 + skill_lv, 2 + skill_lv]
				skill_info = tr("DESC_SHOT")
			"guard_orbs":
				skill_name = tr("SKILL_GUARD")
				skill_lv = GameData.skill_guard_orbs
				skill_desc = tr("SKILL_RANGE_FMT") % [skill_lv, skill_lv + 1]
				skill_info = tr("DESC_GUARD")
			"homing":
				skill_name = tr("SKILL_HOMING")
				skill_lv = GameData.skill_homing
				skill_desc = tr("SKILL_LEVEL_FMT") % (skill_lv + 1)
				skill_info = tr("DESC_HOMING")
			"exp_up":
				skill_name = tr("SKILL_EXP_UP")
				skill_lv = GameData.skill_exp_up
				skill_desc = tr("SKILL_XP_FMT") % (skill_lv + 2)
				skill_info = tr("DESC_EXP_UP")
			"speed_up":
				skill_name = tr("SKILL_SPEED")
				skill_lv = GameData.skill_speed_up
				skill_desc = tr("SKILL_LEVEL_FMT") % (skill_lv + 1)
				skill_info = tr("DESC_SPEED")
			"magnet":
				skill_name = tr("SKILL_MAGNET")
				skill_lv = GameData.skill_magnet
				skill_desc = tr("SKILL_LEVEL_FMT") % (skill_lv + 1)
				skill_info = tr("DESC_MAGNET")
			"regen":
				skill_name = tr("SKILL_REGEN")
				skill_lv = GameData.skill_regen
				skill_desc = tr("SKILL_LEVEL_FMT") % (skill_lv + 1)
				skill_info = tr("DESC_REGEN")
			"piercing":
				skill_name = tr("SKILL_PIERCE")
				skill_lv = GameData.skill_piercing
				skill_desc = tr("SKILL_LEVEL_FMT") % (skill_lv + 1)
				skill_info = tr("DESC_PIERCE")
			"laser":
				skill_name = tr("SKILL_LASER")
				skill_lv = GameData.skill_laser
				skill_desc = tr("SKILL_LEVEL_FMT") % (skill_lv + 1)
				skill_info = tr("DESC_LASER")
			"bomb":
				skill_name = tr("SKILL_BOMB")
				skill_lv = GameData.skill_bomb
				var cd: float = maxf(3.0, 10.0 - float(skill_lv + 1) * 2.0 + 2.0)
				skill_desc = tr("SKILL_COOLDOWN_FMT") % int(cd)
				skill_info = tr("DESC_BOMB")
			"shield":
				skill_name = tr("SKILL_SHIELD")
				skill_lv = GameData.skill_shield
				var scd: float = maxf(5.0, 12.0 - float(skill_lv + 1) * 1.5)
				skill_desc = tr("SKILL_COOLDOWN_FMT") % int(scd)
				skill_info = tr("DESC_SHIELD")
			"luck":
				skill_name = tr("SKILL_LUCK")
				skill_lv = GameData.skill_luck
				skill_desc = tr("SKILL_DROP_FMT") % ((skill_lv + 1) * 5)
				skill_info = tr("DESC_LUCK")
			"slow":
				skill_name = tr("SKILL_SLOW")
				skill_lv = GameData.skill_slow
				skill_desc = tr("SKILL_SPEED_FMT") % (100 - (skill_lv + 1) * 6)
				skill_info = tr("DESC_SLOW")

		# Card BG
		draw_rect(Rect2(cx, card_y, card_w, card_h), Color(0.1, 0.1, 0.15))
		draw_rect(Rect2(cx, card_y, card_w, 2), Color(0.5, 0.5, 1.0))
		draw_rect(Rect2(cx, card_y + card_h - 2, card_w, 2), Color(0.5, 0.5, 1.0))
		draw_rect(Rect2(cx, card_y, 2, card_h), Color(0.5, 0.5, 1.0))
		draw_rect(Rect2(cx + card_w - 2, card_y, 2, card_h), Color(0.5, 0.5, 1.0))

		_draw_text(skill_name, cx + card_w / 2.0, card_y + 30.0, 3.0, Color.WHITE)
		for di: int in 5:
			var dx: float = cx + card_w / 2.0 - 30.0 + float(di) * 14.0
			var dy: float = card_y + 80.0
			if di < skill_lv:
				draw_rect(Rect2(dx, dy, 10, 10), Color(1, 1, 0))
			elif di == skill_lv:
				draw_rect(Rect2(dx, dy, 10, 10), Color(0, 1, 0))
			else:
				draw_rect(Rect2(dx, dy, 10, 10), Color(0.25, 0.25, 0.25))
		_draw_text(skill_desc, cx + card_w / 2.0, card_y + 110.0, 2.0, Color(0.7, 0.7, 0.7))
		_draw_text(skill_info, cx + card_w / 2.0, card_y + 130.0, 1.5, Color(0.5, 0.8, 1.0))
		# Icon area
		match skill_key:
			"shot_spread":
				_draw_card_icon_shot(cx + card_w / 2.0, card_y + 170.0)
			"guard_orbs":
				_draw_card_icon_guard(cx + card_w / 2.0, card_y + 170.0)
			"homing":
				_draw_card_icon_homing(cx + card_w / 2.0, card_y + 170.0)
			"exp_up":
				_draw_card_icon_exp(cx + card_w / 2.0, card_y + 170.0)
			"speed_up":
				_draw_card_icon_speed(cx + card_w / 2.0, card_y + 170.0)
			"magnet":
				_draw_card_icon_magnet(cx + card_w / 2.0, card_y + 170.0)
			"regen":
				_draw_card_icon_regen(cx + card_w / 2.0, card_y + 170.0)
			"piercing":
				_draw_card_icon_piercing(cx + card_w / 2.0, card_y + 170.0)
			"laser":
				_draw_card_icon_laser(cx + card_w / 2.0, card_y + 170.0)
			"bomb":
				_draw_card_icon_bomb(cx + card_w / 2.0, card_y + 170.0)
			"shield":
				_draw_card_icon_shield(cx + card_w / 2.0, card_y + 170.0)
			"luck":
				_draw_card_icon_luck(cx + card_w / 2.0, card_y + 170.0)
			"slow":
				_draw_card_icon_slow(cx + card_w / 2.0, card_y + 170.0)
		if game.selected_levelup_index == ci:
			_draw_focus_border(Rect2(cx, card_y, card_w, card_h))

	# Shuffle button
	if not game.levelup_shuffled:
		var sx: float = 260.0
		var sy: float = 740.0
		var sw: float = 200.0
		var sh: float = 50.0
		draw_rect(Rect2(sx, sy, sw, sh), Color(0.08, 0.05, 0.12))
		draw_rect(Rect2(sx, sy, sw, 2), Color(0.7, 0.4, 1.0))
		draw_rect(Rect2(sx, sy + sh - 2, sw, 2), Color(0.7, 0.4, 1.0))
		draw_rect(Rect2(sx, sy, 2, sh), Color(0.7, 0.4, 1.0))
		draw_rect(Rect2(sx + sw - 2, sy, 2, sh), Color(0.7, 0.4, 1.0))
		# Play icon
		draw_rect(Rect2(sx + 12, sy + 12, 6, 26), Color(0.7, 0.4, 1.0))
		draw_rect(Rect2(sx + 18, sy + 16, 6, 18), Color(0.7, 0.4, 1.0))
		draw_rect(Rect2(sx + 24, sy + 20, 6, 10), Color(0.7, 0.4, 1.0))
		_draw_text(tr("SHUFFLE"), sx + sw / 2.0 + 15.0, sy + 16.0, 2.5, Color(0.7, 0.4, 1.0))
		if game.selected_levelup_index == -1:
			_draw_focus_border(Rect2(sx, sy, sw, sh))
		_draw_text(tr("LEVELUP_KEY_HINT"), 360.0, 810.0, 1.5, Color(0.55, 0.55, 0.6))

func _draw_card_icon_shot(cx: float, cy: float) -> void:
	for i: int in 3:
		var angle: float = -PI / 2.0 + (float(i) - 1.0) * 0.3
		var dir: Vector2 = Vector2.from_angle(angle) * 20.0
		draw_rect(Rect2(cx + dir.x - 2, cy + dir.y - 2, 4, 4), Color.WHITE)
		var dir2: Vector2 = Vector2.from_angle(angle) * 10.0
		draw_rect(Rect2(cx + dir2.x - 1, cy + dir2.y - 1, 3, 3), Color(0.7, 0.7, 0.7))

func _draw_card_icon_guard(cx: float, cy: float) -> void:
	for i: int in 4:
		var a: float = TAU / 4.0 * float(i)
		var p: Vector2 = Vector2.from_angle(a) * 16.0
		draw_rect(Rect2(cx + p.x - 3, cy + p.y - 3, 6, 6), Color(0.3, 0.7, 1.0))
	draw_rect(Rect2(cx - 2, cy - 2, 4, 4), Color.WHITE)

func _draw_card_icon_homing(cx: float, cy: float) -> void:
	draw_rect(Rect2(cx - 3, cy - 8, 6, 16), Color(1, 0.9, 0.2))
	draw_rect(Rect2(cx - 5, cy + 4, 10, 4), Color(1, 0.7, 0.1))
	draw_rect(Rect2(cx - 2, cy + 8, 4, 3), Color(1, 0.3, 0, 0.7))

func _draw_card_icon_exp(cx: float, cy: float) -> void:
	draw_rect(Rect2(cx - 2, cy - 10, 4, 20), Color(0, 0.9, 0.4))
	draw_rect(Rect2(cx - 10, cy - 2, 20, 4), Color(0, 0.9, 0.4))
	draw_rect(Rect2(cx - 6, cy - 6, 4, 4), Color(0, 0.8, 0.3))
	draw_rect(Rect2(cx + 2, cy - 6, 4, 4), Color(0, 0.8, 0.3))
	draw_rect(Rect2(cx - 6, cy + 2, 4, 4), Color(0, 0.8, 0.3))
	draw_rect(Rect2(cx + 2, cy + 2, 4, 4), Color(0, 0.8, 0.3))

func _draw_card_icon_speed(cx: float, cy: float) -> void:
	draw_rect(Rect2(cx - 2, cy - 10, 4, 20), Color(0.3, 0.7, 1.0))
	draw_rect(Rect2(cx - 6, cy - 6, 4, 4), Color(0.3, 0.7, 1.0))
	draw_rect(Rect2(cx + 2, cy - 6, 4, 4), Color(0.3, 0.7, 1.0))
	draw_rect(Rect2(cx - 10, cy - 2, 4, 4), Color(0.3, 0.7, 1.0))
	draw_rect(Rect2(cx + 6, cy - 2, 4, 4), Color(0.3, 0.7, 1.0))

func _draw_card_icon_magnet(cx: float, cy: float) -> void:
	draw_rect(Rect2(cx - 10, cy - 12, 6, 16), Color.RED)
	draw_rect(Rect2(cx - 10, cy - 12, 6, 4), Color.WHITE)
	draw_rect(Rect2(cx + 4, cy - 12, 6, 16), Color.RED)
	draw_rect(Rect2(cx + 4, cy - 12, 6, 4), Color.WHITE)
	draw_rect(Rect2(cx - 10, cy + 4, 20, 6), Color.RED)

func _draw_card_icon_regen(cx: float, cy: float) -> void:
	draw_rect(Rect2(cx - 3, cy - 12, 6, 24), Color(0, 0.9, 0.3))
	draw_rect(Rect2(cx - 12, cy - 3, 24, 6), Color(0, 0.9, 0.3))

func _draw_card_icon_piercing(cx: float, cy: float) -> void:
	draw_rect(Rect2(cx - 2, cy - 14, 4, 28), Color.WHITE)
	draw_rect(Rect2(cx - 6, cy - 10, 4, 4), Color.WHITE)
	draw_rect(Rect2(cx + 2, cy - 10, 4, 4), Color.WHITE)
	draw_rect(Rect2(cx - 8, cy - 4, 16, 4), Color(1, 0.3, 0.3, 0.5))
	draw_rect(Rect2(cx - 8, cy + 4, 16, 4), Color(1, 0.3, 0.3, 0.5))

func _draw_card_icon_laser(cx: float, cy: float) -> void:
	draw_rect(Rect2(cx - 6, cy - 14, 12, 28), Color(0.3, 0.8, 1.0, 0.3))
	draw_rect(Rect2(cx - 3, cy - 14, 6, 28), Color(0.5, 0.9, 1.0, 0.6))
	draw_rect(Rect2(cx - 1, cy - 14, 2, 28), Color(1.0, 1.0, 1.0, 0.9))

func _draw_card_icon_bomb(cx: float, cy: float) -> void:
	draw_circle(Vector2(cx, cy + 2), 12.0, Color(0.4, 0.4, 0.4))
	draw_circle(Vector2(cx, cy + 2), 10.0, Color(0.6, 0.6, 0.6))
	draw_rect(Rect2(cx - 1, cy - 12, 2, 6), Color(0.8, 0.6, 0.2))
	draw_rect(Rect2(cx - 2, cy - 14, 4, 3), Color(1, 0.8, 0, 0.8))
	draw_rect(Rect2(cx - 1, cy - 16, 2, 2), Color(1, 1, 0.5))

func _draw_card_icon_luck(cx: float, cy: float) -> void:
	draw_rect(Rect2(cx - 2, cy - 12, 4, 24), Color(1, 0.85, 0.1))
	draw_rect(Rect2(cx - 12, cy - 2, 24, 4), Color(1, 0.85, 0.1))
	draw_rect(Rect2(cx - 6, cy - 6, 4, 4), Color(1, 0.9, 0.3))
	draw_rect(Rect2(cx + 2, cy - 6, 4, 4), Color(1, 0.9, 0.3))
	draw_rect(Rect2(cx - 6, cy + 2, 4, 4), Color(1, 0.9, 0.3))
	draw_rect(Rect2(cx + 2, cy + 2, 4, 4), Color(1, 0.9, 0.3))
	draw_rect(Rect2(cx - 1, cy - 1, 2, 2), Color(1, 1, 1))

func _draw_card_icon_slow(cx: float, cy: float) -> void:
	draw_arc(Vector2(cx, cy), 14.0, 0, TAU, 24, Color(0.7, 0.3, 1.0), 2.5)
	draw_rect(Rect2(cx - 1, cy - 10, 2, 10), Color(0.8, 0.5, 1.0))
	draw_rect(Rect2(cx, cy - 1, 8, 2), Color(0.8, 0.5, 1.0))
	draw_rect(Rect2(cx - 2, cy - 2, 4, 4), Color(1, 1, 1))

func _draw_card_icon_shield(cx: float, cy: float) -> void:
	draw_arc(Vector2(cx, cy), 14.0, 0, TAU, 24, Color(0.3, 0.7, 1.0), 3.0)
	draw_arc(Vector2(cx, cy), 11.0, 0, TAU, 24, Color(0.5, 0.85, 1.0, 0.5), 2.0)
	draw_circle(Vector2(cx, cy), 8.0, Color(0.2, 0.5, 1.0, 0.2))
	draw_rect(Rect2(cx - 2, cy - 2, 4, 4), Color(0.6, 0.9, 1.0))

func _input(event: InputEvent) -> void:
	if is_instance_valid(_settings_node):
		return
	if game == null:
		return
	if game.paused_menu:
		if InputUtil.is_pause(event) or InputUtil.is_back(event):
			_close_pause_menu()
			get_viewport().set_input_as_handled()
			return
		var menu_direction: Vector2i = InputUtil.direction(event)
		if event is InputEventJoypadMotion and menu_direction != Vector2i.ZERO:
			if _stick_nav_cooldown > 0.0:
				return
			_stick_nav_cooldown = 0.15
		if menu_direction.y != 0:
			_pause_focus_index = posmod(_pause_focus_index + menu_direction.y, 3)
			get_viewport().set_input_as_handled()
			return
		if InputUtil.is_confirm(event):
			get_viewport().set_input_as_handled()
			_activate_pause_option()
			return
		if not event is InputEventMouseButton or (event as InputEventMouseButton).button_index != MOUSE_BUTTON_LEFT:
			return
	if not game.game_over and not game.paused_for_levelup and not game.stage_cleared:
		if InputUtil.is_pause(event):
			_open_pause_menu()
			get_viewport().set_input_as_handled()
			return
		if InputUtil.is_toggle_auto(event):
			game.auto_play = not game.auto_play
			SfxManager.play_button()
			get_viewport().set_input_as_handled()
			return
	if event is InputEventMouseButton:
		var mb: InputEventMouseButton = event as InputEventMouseButton
		if mb.pressed:
			# AUTO button
			if not game.game_over and not game.paused_for_levelup and not game.paused_menu:
				if mb.position.x >= 10 and mb.position.x <= 90 and mb.position.y >= 1220 and mb.position.y <= 1260:
					SfxManager.play_button()
					game.auto_play = not game.auto_play
					get_viewport().set_input_as_handled()
					return
			# Pause button
			if not game.game_over and not game.paused_for_levelup:
				if mb.position.x >= 640 and mb.position.x <= 710 and mb.position.y >= 1210 and mb.position.y <= 1270:
					if game.paused_menu:
						game.paused_menu = false
						get_tree().paused = false
					else:
						_open_pause_menu()
					get_viewport().set_input_as_handled()
					return
			# Pause menu buttons
			if game.paused_menu:
				if mb.position.x >= 210 and mb.position.x <= 510:
					if mb.position.y >= 580 and mb.position.y <= 630:
						_pause_focus_index = 0
						SfxManager.play_button()
						game.paused_menu = false
						get_tree().paused = false
					elif mb.position.y >= 650 and mb.position.y <= 700:
						_pause_focus_index = 1
						SfxManager.play_button()
						_open_settings_from_pause()
					elif mb.position.y >= 720 and mb.position.y <= 770:
						_pause_focus_index = 2
						SfxManager.play_back()
						_stop_bgm_before_quit()
						game.paused_menu = false
						get_tree().paused = false
						get_tree().change_scene_to_file("res://scenes/title.tscn")
						return
				get_viewport().set_input_as_handled()
				return
			# Debug buttons
			if DEBUG and mb.position.y >= 1140 and mb.position.y <= 1175:
				# LV UP
				if mb.position.x >= 10 and mb.position.x <= 130:
					var leveled: bool = GameData.add_xp(GameData.xp_to_next_level() - GameData.xp)
					if leveled:
						game._show_levelup_choices()
				# CLEAR (stage 10 clear + unlock void)
				elif mb.position.x >= 140 and mb.position.x <= 260:
					GameData.chroma_void_unlocked = true
					game._final_stage_clear()
				# BOSS (spawn final boss)
				elif mb.position.x >= 270 and mb.position.x <= 390:
					GameData.stage = 10
					game.stage_manager.stage10_boss_index = 9
					game.stage_manager.wave_number = 3
					game.stage_manager._generate_stage10_wave()
				# ALL SKILLS
				elif mb.position.x >= 400 and mb.position.x <= 520:
					GameData.skill_shot_spread = 5
					GameData.skill_guard_orbs = 5
					GameData.skill_homing = 5
					GameData.skill_exp_up = 5
					GameData.skill_speed_up = 5
					GameData.skill_magnet = 5
					GameData.skill_regen = 5
					GameData.skill_piercing = 5
					GameData.skill_laser = 5
					GameData.skill_bomb = 5
					GameData.skill_shield = 5
					GameData.skill_luck = 5
					GameData.skill_slow = 5

func _draw_pixel_heart(pos: Vector2, color: Color) -> void:
	var s: float = 4.0
	draw_rect(Rect2(pos.x + s, pos.y, s * 2, s), color)
	draw_rect(Rect2(pos.x + s * 4, pos.y, s * 2, s), color)
	draw_rect(Rect2(pos.x, pos.y + s, s * 7, s), color)
	draw_rect(Rect2(pos.x, pos.y + s * 2, s * 7, s), color)
	draw_rect(Rect2(pos.x + s, pos.y + s * 3, s * 5, s), color)
	draw_rect(Rect2(pos.x + s * 2, pos.y + s * 4, s * 3, s), color)
	draw_rect(Rect2(pos.x + s * 3, pos.y + s * 5, s, s), color)
	if color.r > 0.5:
		draw_rect(Rect2(pos.x + s, pos.y + s, s, s), Color(1, 0.4, 0.4))

func _open_settings_from_pause() -> void:
	if _settings_node != null:
		return
	_settings_node = Node2D.new()
	_settings_node.set_script(load("res://scripts/settings.gd"))
	_settings_node.process_mode = Node.PROCESS_MODE_ALWAYS
	_settings_node._from_pause = true
	_settings_node.tree_exiting.connect(func() -> void:
		_settings_node = null
	)
	get_parent().add_child(_settings_node)

func _open_pause_menu() -> void:
	game.paused_menu = true
	_pause_focus_index = 0
	game.player.is_touching = false
	get_tree().paused = true

func _draw_auto_button() -> void:
	var ax: float = 10.0
	var ay: float = 1220.0
	var aw: float = 80.0
	var ah: float = 40.0
	if game.auto_play:
		draw_rect(Rect2(ax, ay, aw, ah), Color(0.0, 0.15, 0.1))
		draw_rect(Rect2(ax, ay, aw, 2), Color(0.0, 1.0, 0.5))
		draw_rect(Rect2(ax, ay + ah - 2, aw, 2), Color(0.0, 1.0, 0.5))
		draw_rect(Rect2(ax, ay, 2, ah), Color(0.0, 1.0, 0.5))
		draw_rect(Rect2(ax + aw - 2, ay, 2, ah), Color(0.0, 1.0, 0.5))
		_draw_text(tr("AUTO"), ax + aw / 2.0, ay + 10.0, 2.5, Color(0.0, 1.0, 0.5))
	else:
		draw_rect(Rect2(ax, ay, aw, ah), Color(0.08, 0.08, 0.08))
		draw_rect(Rect2(ax, ay, aw, 1), Color(0.3, 0.3, 0.3))
		draw_rect(Rect2(ax, ay + ah - 1, aw, 1), Color(0.3, 0.3, 0.3))
		draw_rect(Rect2(ax, ay, 1, ah), Color(0.3, 0.3, 0.3))
		draw_rect(Rect2(ax + aw - 1, ay, 1, ah), Color(0.3, 0.3, 0.3))
		_draw_text(tr("AUTO"), ax + aw / 2.0, ay + 10.0, 2.5, Color(0.4, 0.4, 0.4))

func _draw_pause_button() -> void:
	draw_rect(Rect2(655, 1220, 8, 30), Color(0.6, 0.6, 0.6))
	draw_rect(Rect2(669, 1220, 8, 30), Color(0.6, 0.6, 0.6))

func _draw_pause_menu() -> void:
	draw_rect(Rect2(0, 0, DrawUtil.vw, DrawUtil.vh), Color(0, 0, 0, 0.8))
	_draw_owned_skills(300.0)
	_draw_text(tr("PAUSED"), 360.0, 480.0, 6.0, Color.WHITE)
	# RESUME
	draw_rect(Rect2(210, 580, 300, 50), Color(0.15, 0.15, 0.2))
	draw_rect(Rect2(210, 580, 300, 2), Color(0.5, 0.5, 1.0))
	draw_rect(Rect2(210, 628, 300, 2), Color(0.5, 0.5, 1.0))
	draw_rect(Rect2(210, 580, 2, 50), Color(0.5, 0.5, 1.0))
	draw_rect(Rect2(508, 580, 2, 50), Color(0.5, 0.5, 1.0))
	_draw_text(tr("RESUME"), 360.0, 592.0, 3.5, Color.WHITE)
	# SETTINGS
	draw_rect(Rect2(210, 650, 300, 50), Color(0.12, 0.12, 0.15))
	draw_rect(Rect2(210, 650, 300, 2), Color(0.5, 0.7, 0.5))
	draw_rect(Rect2(210, 698, 300, 2), Color(0.5, 0.7, 0.5))
	draw_rect(Rect2(210, 650, 2, 50), Color(0.5, 0.7, 0.5))
	draw_rect(Rect2(508, 650, 2, 50), Color(0.5, 0.7, 0.5))
	_draw_text(tr("SETTINGS"), 360.0, 662.0, 3.5, Color(0.6, 0.9, 0.6))
	# QUIT
	draw_rect(Rect2(210, 720, 300, 50), Color(0.15, 0.1, 0.1))
	draw_rect(Rect2(210, 720, 300, 2), Color(1.0, 0.3, 0.3))
	draw_rect(Rect2(210, 768, 300, 2), Color(1.0, 0.3, 0.3))
	draw_rect(Rect2(210, 720, 2, 50), Color(1.0, 0.3, 0.3))
	draw_rect(Rect2(508, 720, 2, 50), Color(1.0, 0.3, 0.3))
	_draw_text(tr("QUIT"), 360.0, 732.0, 3.5, Color(1, 0.4, 0.4))
	if _pause_focus_index == 0:
		_draw_focus_border(Rect2(210, 580, 300, 50))
	elif _pause_focus_index == 1:
		_draw_focus_border(Rect2(210, 650, 300, 50))
	else:
		_draw_focus_border(Rect2(210, 720, 300, 50))
	_draw_text(tr("PAUSE_KEY_HINT"), 360.0, 800.0, 1.5, Color(0.55, 0.55, 0.6))

func _activate_pause_option() -> void:
	match _pause_focus_index:
		0:
			SfxManager.play_button()
			_close_pause_menu()
		1:
			SfxManager.play_button()
			_open_settings_from_pause()
		2:
			SfxManager.play_back()
			_stop_bgm_before_quit()
			game.paused_menu = false
			get_tree().paused = false
			get_tree().change_scene_to_file("res://scenes/title.tscn")

func _close_pause_menu() -> void:
	game.paused_menu = false
	get_tree().paused = false

func _stop_bgm_before_quit() -> void:
	BgmManager.stop_bgm()

func _draw_focus_border(rect: Rect2) -> void:
	var color: Color = Color(0.4, 0.9, 1.0, 0.9)
	draw_rect(Rect2(rect.position.x, rect.position.y, rect.size.x, 3), color)
	draw_rect(Rect2(rect.position.x, rect.position.y + rect.size.y - 3, rect.size.x, 3), color)
	draw_rect(Rect2(rect.position.x, rect.position.y, 3, rect.size.y), color)
	draw_rect(Rect2(rect.position.x + rect.size.x - 3, rect.position.y, 3, rect.size.y), color)

func _draw_owned_skills(base_y: float) -> void:
	var skills: Array[Array] = []
	if GameData.skill_shot_spread > 0:
		skills.append([tr("SKILL_SHOT"), GameData.skill_shot_spread])
	if GameData.skill_guard_orbs > 0:
		skills.append([tr("SKILL_GUARD"), GameData.skill_guard_orbs])
	if GameData.skill_homing > 0:
		skills.append([tr("SKILL_HOMING"), GameData.skill_homing])
	if GameData.skill_exp_up > 0:
		skills.append([tr("EXP"), GameData.skill_exp_up])
	if GameData.skill_speed_up > 0:
		skills.append([tr("SKILL_SPEED"), GameData.skill_speed_up])
	if GameData.skill_magnet > 0:
		skills.append([tr("SKILL_MAGNET"), GameData.skill_magnet])
	if GameData.skill_regen > 0:
		skills.append([tr("SKILL_REGEN"), GameData.skill_regen])
	if GameData.skill_piercing > 0:
		skills.append([tr("SKILL_PIERCE"), GameData.skill_piercing])
	if GameData.skill_laser > 0:
		skills.append([tr("SKILL_LASER"), GameData.skill_laser])
	if GameData.skill_bomb > 0:
		skills.append([tr("SKILL_BOMB"), GameData.skill_bomb])
	if GameData.skill_shield > 0:
		skills.append([tr("SKILL_SHIELD"), GameData.skill_shield])
	if GameData.skill_luck > 0:
		skills.append([tr("SKILL_LUCK"), GameData.skill_luck])
	if GameData.skill_slow > 0:
		skills.append([tr("SKILL_SLOW"), GameData.skill_slow])

	if skills.size() == 0:
		return

	_draw_text(tr("SKILLS"), 360.0, base_y, 2.0, Color(0.5, 0.5, 0.5))
	var cols: int = 4
	var item_w: float = 150.0
	var item_h: float = 20.0
	var gap: float = 8.0
	var sy: float = base_y + 22.0

	for i: int in skills.size():
		var row: int = i / cols
		var col: int = i % cols
		var cols_in_row: int = mini(cols, skills.size() - row * cols)
		var rw: float = float(cols_in_row) * item_w + float(cols_in_row - 1) * gap
		var rx: float = 360.0 - rw / 2.0
		var ix: float = rx + float(col) * (item_w + gap)
		var iy: float = sy + float(row) * (item_h + gap)
		_draw_text(skills[i][0], ix + 50.0, iy, 1.5, Color(0.7, 0.7, 0.7))
		var lv: int = skills[i][1]
		for di: int in 5:
			var dx: float = ix + 105.0 + float(di) * 8.0
			var dc: Color = Color(1, 1, 0) if di < lv else Color(0.25, 0.25, 0.25)
			draw_rect(Rect2(dx, iy + 2.0, 5, 5), dc)

func _draw_debug() -> void:
	var dbg_buttons: Array[Dictionary] = [
		{"label": "LV UP", "x": 10, "color": Color(0, 0.8, 1, 0.6)},
		{"label": "CLEAR", "x": 140, "color": Color(0, 1, 0.5, 0.6)},
		{"label": "BOSS", "x": 270, "color": Color(1, 0.3, 0.3, 0.6)},
		{"label": "SKILLS", "x": 400, "color": Color(1, 0.8, 0, 0.6)},
	]
	for btn: Dictionary in dbg_buttons:
		var bx: float = btn.x
		draw_rect(Rect2(bx, 1140, 120, 35), Color(0.0, 0.1, 0.15))
		draw_rect(Rect2(bx, 1140, 120, 1), btn.color * 0.7)
		draw_rect(Rect2(bx, 1174, 120, 1), btn.color * 0.7)
		draw_rect(Rect2(bx, 1140, 1, 35), btn.color * 0.7)
		draw_rect(Rect2(bx + 119, 1140, 1, 35), btn.color * 0.7)
		draw_string(ThemeDB.fallback_font, Vector2(bx + 15, 1164), btn.label, HORIZONTAL_ALIGNMENT_LEFT, -1, 16, btn.color)

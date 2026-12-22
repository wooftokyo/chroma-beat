extends Node2D

var time: float = 0.0
var blink_timer: float = 0.0
var grid_scroll: float = 0.0
var show_text: bool = true
var show_skills: bool = false
var show_credits: bool = false
var skill_scroll: float = 0.0
var emblem_tapped: bool = false
var emblem_effect_timer: float = 0.0
var focus_index: int = 0
var _stick_nav_cooldown: float = 0.0
var ui_canvas: CanvasLayer = null
var ui_node: Node2D = null
var logo_texture: Texture2D = null
var logo_glow_texture: Texture2D = null
const InputUtil = preload("res://scripts/input_util.gd")

func _ready() -> void:
	BgmManager.play_title_bgm()
	_load_logo()
	# UI用レイヤー
	ui_canvas = CanvasLayer.new()
	ui_canvas.layer = 102
	add_child(ui_canvas)
	ui_node = Node2D.new()
	ui_node.set_script(load("res://scripts/title_ui.gd"))
	ui_node.title = self
	ui_canvas.add_child(ui_node)

func _process(delta: float) -> void:
	time += delta
	_stick_nav_cooldown = maxf(0.0, _stick_nav_cooldown - delta)
	grid_scroll += delta * 60.0
	blink_timer += delta
	if blink_timer > 0.6:
		blink_timer = 0.0
		show_text = not show_text
	if emblem_tapped:
		emblem_effect_timer -= delta
		if emblem_effect_timer <= 0:
			emblem_tapped = false
			GameData.chroma_void_unlocked = true
			GameData.save_data()
			get_tree().change_scene_to_file("res://scenes/stage_select.tscn")
	queue_redraw()

func _draw() -> void:
	# === Synthwave / Vaporwave 背景 ===
	var horizon_y: float = DrawUtil.vh / 2.0

	# --- 空: 3色グラデーション（黒→深紫→ホットピンク→オレンジ） ---
	var sky_colors: Array[Color] = [
		Color(0.02, 0.0, 0.06),   # 最上部: ほぼ黒
		Color(0.06, 0.0, 0.14),   # 暗い紫
		Color(0.12, 0.0, 0.22),   # 紫
		Color(0.22, 0.0, 0.30),   # ディープパープル
		Color(0.40, 0.0, 0.35),   # マゼンタ寄り
		Color(0.60, 0.05, 0.30),  # ホットピンク
		Color(0.80, 0.15, 0.20),  # ピンクオレンジ
		Color(0.95, 0.30, 0.15),  # オレンジ（地平線近く）
	]
	var band_count: int = sky_colors.size() - 1
	for gi: int in 64:
		var gy: float = float(gi) * (horizon_y / 64.0)
		var t: float = float(gi) / 63.0
		# どのバンドにいるか
		var band_f: float = t * float(band_count)
		var band_idx: int = mini(int(band_f), band_count - 1)
		var band_t: float = band_f - float(band_idx)
		var c: Color = sky_colors[band_idx].lerp(sky_colors[band_idx + 1], band_t)
		draw_rect(Rect2(0, gy, DrawUtil.vw, horizon_y / 64.0 + 1), c)

	# --- レトロサン（円＋横ストライプカットアウト） ---
	var sun_cx: float = DrawUtil.vw / 2.0
	var sun_cy: float = horizon_y - 80.0
	var sun_radius: float = 120.0
	# 太陽のグロー（大きめの柔らかい光）
	for glow_i: int in 8:
		var glow_r: float = sun_radius + 30.0 + float(glow_i) * 15.0
		var glow_a: float = 0.04 * (1.0 - float(glow_i) / 8.0)
		# 擬似円: 縦スライスで描画
		for sx_i: int in 40:
			var sx_t: float = float(sx_i) / 39.0
			var sx_x: float = sun_cx - glow_r + sx_t * glow_r * 2.0
			var dx: float = (sx_x - sun_cx) / glow_r
			if absf(dx) >= 1.0:
				continue
			var half_h: float = glow_r * sqrt(1.0 - dx * dx)
			var sy_top: float = sun_cy - half_h
			var sy_bot: float = minf(sun_cy + half_h, horizon_y)
			if sy_bot > sy_top:
				draw_rect(Rect2(sx_x, sy_top, glow_r * 2.0 / 39.0 + 1, sy_bot - sy_top), Color(1.0, 0.3, 0.5, glow_a))
	# 太陽本体（縦スライスで円を描画、横ストライプでカットアウト）
	var slice_w: float = 2.0
	var num_slices: int = int(sun_radius * 2.0 / slice_w) + 1
	for si: int in num_slices:
		var sx_x: float = sun_cx - sun_radius + float(si) * slice_w
		var dx: float = (sx_x - sun_cx) / sun_radius
		if absf(dx) >= 1.0:
			continue
		var half_h: float = sun_radius * sqrt(1.0 - dx * dx)
		var sy_top: float = sun_cy - half_h
		var sy_bot: float = minf(sun_cy + half_h, horizon_y)
		if sy_bot <= sy_top:
			continue
		# 上部：黄色→オレンジ、下部：オレンジ→マゼンタ のグラデ
		var scan_h: float = 3.0
		var scan_y: float = sy_top
		while scan_y < sy_bot:
			var sh: float = minf(scan_h, sy_bot - scan_y)
			# 太陽内の縦位置 0(上)→1(下)
			var vert_t: float = clampf((scan_y - (sun_cy - sun_radius)) / (sun_radius * 2.0), 0.0, 1.0)
			# 横ストライプカットアウト（下半分、間隔が下に行くほど広がる）
			var is_stripe: bool = false
			if vert_t > 0.5:
				var stripe_zone: float = (vert_t - 0.5) * 2.0  # 0→1
				var stripe_width: float = 2.0 + stripe_zone * 8.0
				var stripe_gap: float = 4.0 + stripe_zone * 6.0
				var stripe_period: float = stripe_width + stripe_gap
				var local_y: float = fmod(scan_y - sun_cy, stripe_period)
				if local_y < 0:
					local_y += stripe_period
				if local_y > stripe_width:
					is_stripe = true
			if not is_stripe:
				var sun_r: float = lerpf(1.0, 1.0, vert_t)
				var sun_g: float = lerpf(0.85, 0.15, vert_t)
				var sun_b: float = lerpf(0.2, 0.4, vert_t)
				draw_rect(Rect2(sx_x, scan_y, slice_w, sh), Color(sun_r, sun_g, sun_b))
			scan_y += scan_h

	# --- 地面: 暗い紫 ---
	draw_rect(Rect2(0, horizon_y, DrawUtil.vw, DrawUtil.vh - horizon_y), Color(0.03, 0.0, 0.05))

	# --- パースペクティブグリッド（ゴリゴリネオン紫） ---
	var vanish_x: float = DrawUtil.vw / 2.0
	var grid_pulse: float = 0.85 + 0.15 * sin(time * 3.5)
	# 横線（スクロール）— 太く明るく
	var line_count: int = 24
	for i: int in line_count:
		var lt: float = fmod(float(i) / float(line_count) + grid_scroll / DrawUtil.vh, 1.0)
		var y: float = horizon_y + (DrawUtil.vh - horizon_y) * lt * lt
		var spread: float = lt * 1.8
		var x1: float = vanish_x - 400.0 * spread
		var x2: float = vanish_x + 400.0 * spread
		var alpha: float = lt * 0.7 * grid_pulse
		# グロー（太い半透明の下地）
		draw_line(Vector2(x1, y), Vector2(x2, y), Color(0.8, 0.0, 1.0, alpha * 0.3), 5.0)
		# コアライン
		draw_line(Vector2(x1, y), Vector2(x2, y), Color(0.9, 0.3, 1.0, alpha), 2.0)
		# 白コア（手前の線ほど明るい）
		if lt > 0.3:
			draw_line(Vector2(x1, y), Vector2(x2, y), Color(1.0, 0.7, 1.0, alpha * 0.4), 1.0)

	# 縦線（消失点から放射）— 同様にネオン化
	for i: int in 15:
		var lt: float = (float(i) - 7.0) / 7.0
		var bottom_x: float = vanish_x + lt * 700.0
		# グロー
		draw_line(Vector2(vanish_x, horizon_y), Vector2(bottom_x, DrawUtil.vh), Color(0.7, 0.0, 1.0, 0.15 * grid_pulse), 4.0)
		# コア
		draw_line(Vector2(vanish_x, horizon_y), Vector2(bottom_x, DrawUtil.vh), Color(0.9, 0.3, 1.0, 0.3 * grid_pulse), 1.5)

	# 水平線ネオングロー（ギラギラ）
	var neon_pulse: float = 0.8 + 0.2 * sin(time * 4.0)
	var neon_flicker: float = 0.9 + 0.1 * sin(time * 17.0)  # 高速フリッカー
	var neon_i: float = neon_pulse * neon_flicker
	# 広範囲グロー（上方向）
	for glow_i: int in 40:
		var glow_a: float = 0.5 * neon_i * pow(1.0 - float(glow_i) / 40.0, 1.5)
		var glow_y: float = horizon_y - float(glow_i) * 2.5
		draw_rect(Rect2(0, glow_y, DrawUtil.vw, 3), Color(1.0, 0.0, 0.8, glow_a))
	# 広範囲グロー（下方向）
	for glow_i: int in 25:
		var glow_a: float = 0.4 * neon_i * pow(1.0 - float(glow_i) / 25.0, 1.5)
		var glow_y: float = horizon_y + float(glow_i) * 2.5
		draw_rect(Rect2(0, glow_y, DrawUtil.vw, 3), Color(0.9, 0.0, 1.0, glow_a))
	# 中間グロー（シアン混ぜ）
	for glow_i: int in 10:
		var glow_a: float = 0.2 * neon_i * pow(1.0 - float(glow_i) / 10.0, 2.0)
		draw_rect(Rect2(0, horizon_y - float(glow_i) * 1.5 - 2, DrawUtil.vw, 2), Color(0.3, 0.8, 1.0, glow_a))
		draw_rect(Rect2(0, horizon_y + float(glow_i) * 1.5 + 2, DrawUtil.vw, 2), Color(0.3, 0.8, 1.0, glow_a * 0.7))
	# コアライン（白飛びするくらい明るく）
	draw_line(Vector2(0, horizon_y), Vector2(DrawUtil.vw, horizon_y), Color(1.0, 1.0, 1.0, neon_i), 4.0)
	draw_line(Vector2(0, horizon_y - 1), Vector2(DrawUtil.vw, horizon_y - 1), Color(1.0, 0.5, 1.0, 0.8 * neon_i), 2.0)
	draw_line(Vector2(0, horizon_y + 1), Vector2(DrawUtil.vw, horizon_y + 1), Color(1.0, 0.5, 1.0, 0.8 * neon_i), 2.0)
	draw_line(Vector2(0, horizon_y - 3), Vector2(DrawUtil.vw, horizon_y - 3), Color(1.0, 0.2, 0.8, 0.4 * neon_i), 1.0)
	draw_line(Vector2(0, horizon_y + 3), Vector2(DrawUtil.vw, horizon_y + 3), Color(1.0, 0.2, 0.8, 0.4 * neon_i), 1.0)

	# --- 星（上部のみ、瞬き） ---
	var star_seed: int = 77
	for i: int in 40:
		star_seed = (star_seed * 1103515245 + 12345) & 0x7FFFFFFF
		var sx: float = float(star_seed % int(DrawUtil.vw))
		star_seed = (star_seed * 1103515245 + 12345) & 0x7FFFFFFF
		var sy: float = float(star_seed % maxi(int(horizon_y - 150), 1))
		var twinkle: float = 0.4 + 0.6 * sin(time * 1.5 + float(i) * 2.1)
		var brightness: float = (0.15 + float(i % 4) * 0.08) * twinkle
		var star_size: float = 1.0 + float(i % 3)
		draw_rect(Rect2(sx, sy, star_size, star_size), Color(brightness, brightness * 0.85, brightness * 1.2))

	# --- CHROMA BEATロゴ（太陽の上に配置） ---
	if logo_texture:
		var logo_w: float = 580.0
		var logo_h: float = logo_w * (float(logo_texture.get_height()) / float(logo_texture.get_width()))
		var logo_x: float = (DrawUtil.vw - logo_w) / 2.0
		var logo_y: float = horizon_y - 80.0 - logo_h - 160.0
		# ネオングロー（シアン系、ロゴ枠の色に合わせる）
		if logo_glow_texture:
			var logo_pulse: float = 0.75 + 0.25 * sin(time * 3.0)
			var logo_flicker: float = 0.9 + 0.1 * sin(time * 13.0)
			var ni: float = logo_pulse * logo_flicker
			var glow_layers: Array[Dictionary] = [
				{"spread": 50.0, "color": Color(0.0, 0.9, 1.0, 0.06 * ni)},
				{"spread": 40.0, "color": Color(0.0, 0.9, 1.0, 0.10 * ni)},
				{"spread": 30.0, "color": Color(0.0, 1.0, 1.0, 0.14 * ni)},
				{"spread": 22.0, "color": Color(0.1, 1.0, 1.0, 0.18 * ni)},
				{"spread": 15.0, "color": Color(0.2, 1.0, 1.0, 0.22 * ni)},
				{"spread": 10.0, "color": Color(0.3, 1.0, 1.0, 0.25 * ni)},
				{"spread": 5.0, "color": Color(0.5, 1.0, 1.0, 0.20 * ni)},
			]
			for gl: Dictionary in glow_layers:
				var sp: float = float(gl["spread"])
				var gc: Color = gl["color"] as Color
				draw_texture_rect(logo_glow_texture, Rect2(logo_x - sp, logo_y - sp * 0.5, logo_w + sp * 2.0, logo_h + sp), false, gc)
		# ロゴ本体
		draw_texture_rect(logo_texture, Rect2(logo_x, logo_y, logo_w, logo_h), false)

func _load_logo() -> void:
	var tex: Texture2D = load("res://assets/title_logo.png")
	if tex:
		logo_texture = tex
	var glow_tex: Texture2D = load("res://assets/title_logo_glow.png")
	if glow_tex:
		logo_glow_texture = glow_tex

func _unhandled_input(event: InputEvent) -> void:
	if show_credits:
		if InputUtil.is_back(event) or InputUtil.is_confirm(event):
			SfxManager.play_back()
			show_credits = false
		elif event is InputEventMouseButton:
			var credits_click: InputEventMouseButton = event as InputEventMouseButton
			if credits_click.pressed and credits_click.button_index == MOUSE_BUTTON_LEFT \
				and credits_click.position.x >= 20 and credits_click.position.x <= 140 \
				and credits_click.position.y >= 20 and credits_click.position.y <= 70:
				SfxManager.play_back()
				show_credits = false
		get_viewport().set_input_as_handled()
		return
	if show_skills:
		if InputUtil.is_back(event) or InputUtil.is_confirm(event):
			SfxManager.play_back()
			show_skills = false
			get_viewport().set_input_as_handled()
			return
		var scroll_direction: Vector2i = InputUtil.direction(event)
		if event is InputEventJoypadMotion and scroll_direction != Vector2i.ZERO:
			if _stick_nav_cooldown > 0.0:
				return
			_stick_nav_cooldown = 0.18
		if scroll_direction.y != 0:
			skill_scroll = clampf(skill_scroll + float(scroll_direction.y) * 60.0, 0.0, 800.0)
			get_viewport().set_input_as_handled()
			return
		if event is InputEventMouseButton:
			var wheel: InputEventMouseButton = event as InputEventMouseButton
			if wheel.pressed and wheel.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]:
				var scroll_sign: float = -1.0 if wheel.button_index == MOUSE_BUTTON_WHEEL_UP else 1.0
				skill_scroll = clampf(skill_scroll + scroll_sign * 60.0, 0.0, 800.0)
				get_viewport().set_input_as_handled()
				return
	if not show_skills:
		var direction: Vector2i = InputUtil.direction(event)
		if event is InputEventJoypadMotion and direction != Vector2i.ZERO:
			if _stick_nav_cooldown > 0.0:
				return
			_stick_nav_cooldown = 0.18
		if direction != Vector2i.ZERO or InputUtil.is_tab(event):
			var options: Array[String] = _get_menu_options()
			if options.size() > 0:
				var step: int = 1 if direction.x >= 0 and direction.y >= 0 else -1
				focus_index = posmod(focus_index + step, options.size())
				get_viewport().set_input_as_handled()
			return
		if InputUtil.is_confirm(event):
			_activate_menu_option()
			get_viewport().set_input_as_handled()
			return
	if event is InputEventMouseButton:
		var mb: InputEventMouseButton = event as InputEventMouseButton
		if mb.pressed:
			if show_skills:
				# BACK button
				if mb.position.x >= 20 and mb.position.x <= 140 and mb.position.y >= 20 and mb.position.y <= 70:
					SfxManager.play_back()
					show_skills = false
					return
				return
			# 歯車アイコン（右下）
			if mb.position.x >= DrawUtil.vw - 80 and mb.position.x <= DrawUtil.vw - 20 and mb.position.y >= 1190 and mb.position.y <= 1250:
				SfxManager.play_button()
				get_tree().change_scene_to_file("res://scenes/settings.tscn")
				return
			# SKILLSボタン（左下）
			if mb.position.x >= 20 and mb.position.x <= 160 and mb.position.y >= 1190 and mb.position.y <= 1250:
				SfxManager.play_button()
				show_skills = true
				skill_scroll = 0.0
				return
			# CREDITSボタン
			if mb.position.x >= 290 and mb.position.x <= 430 and mb.position.y >= 1190 and mb.position.y <= 1240:
				SfxManager.play_button()
				show_credits = true
				return
			# Emblem tap (all clear → unlock CHROMA VOID)
			if GameData.is_all_stages_cleared() and not GameData.chroma_void_unlocked and not emblem_tapped:
				var dx: float = mb.position.x - DrawUtil.vw / 2.0
				var dy: float = mb.position.y - 820.0
				if dx * dx + dy * dy < 50.0 * 50.0:
					SfxManager.play_button()
					emblem_tapped = true
					emblem_effect_timer = 1.5
					return
			# Rainbow mode toggle
			if GameData.chroma_void_cleared:
				if mb.position.x >= 210 and mb.position.x <= 510 and mb.position.y >= 1010 and mb.position.y <= 1060:
					SfxManager.play_button()
					GameData.rainbow_mode = not GameData.rainbow_mode
					GameData.save_data()
					return
			SfxManager.play_button()
			if GameData.intro_seen:
				get_tree().change_scene_to_file("res://scenes/stage_select.tscn")
			else:
				get_tree().change_scene_to_file("res://scenes/intro.tscn")
	# スキル図鑑スクロール
	if show_skills and event is InputEventMouseMotion:
		var mm: InputEventMouseMotion = event as InputEventMouseMotion
		if Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
			skill_scroll -= mm.relative.y
			skill_scroll = clampf(skill_scroll, 0.0, 800.0)

func _get_menu_options() -> Array[String]:
	var options: Array[String] = ["start", "skills", "credits", "settings"]
	if GameData.is_all_stages_cleared() and not GameData.chroma_void_unlocked:
		options.append("emblem")
	if GameData.chroma_void_cleared:
		options.append("rainbow")
	return options

func _activate_menu_option() -> void:
	var options: Array[String] = _get_menu_options()
	if options.is_empty():
		return
	focus_index = clampi(focus_index, 0, options.size() - 1)
	match options[focus_index]:
		"start":
			SfxManager.play_button()
			if GameData.intro_seen:
				get_tree().change_scene_to_file("res://scenes/stage_select.tscn")
			else:
				get_tree().change_scene_to_file("res://scenes/intro.tscn")
		"skills":
			SfxManager.play_button()
			show_skills = true
			skill_scroll = 0.0
		"credits":
			SfxManager.play_button()
			show_credits = true
		"settings":
			SfxManager.play_button()
			get_tree().change_scene_to_file("res://scenes/settings.tscn")
		"emblem":
			SfxManager.play_button()
			emblem_tapped = true
			emblem_effect_timer = 1.5
		"rainbow":
			SfxManager.play_button()
			GameData.rainbow_mode = not GameData.rainbow_mode
			GameData.save_data()

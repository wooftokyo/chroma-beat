extends Area2D

signal defeated(pos: Vector2)
signal shoot_request(pos: Vector2, pattern: String)

@export var max_hp: int = 200
@export var boss_name: String = "SHADOW"

var hp: int = 200
var time_alive: float = 0.0
var phase: int = 0
var shoot_timer: float = 0.0
var move_timer: float = 0.0
var target_pos: Vector2
var is_dying: bool = false
var death_timer: float = 0.0
var flash_timer: float = 0.0
var boss_stage: int = 1

# Stage1 16x16 skull (left half, mirrored)
var skull_rows: Array[Array] = [
	[0,0,0,0,0,0,1,1],  # row 0
	[0,0,0,0,1,1,1,1],  # row 1
	[0,0,0,1,1,1,1,1],  # row 2
	[0,0,1,1,1,1,1,1],  # row 3
	[0,1,1,1,1,1,1,1],  # row 4
	[0,1,1,2,2,1,1,1],  # row 5 - eyes
	[0,1,1,2,2,1,1,1],  # row 6
	[0,1,1,1,1,1,1,1],  # row 7
	[0,0,1,1,1,1,1,1],  # row 8
	[0,0,1,1,0,1,0,1],  # row 9 - teeth
	[0,0,1,0,1,0,1,0],  # row 10 - teeth
	[0,0,1,1,1,1,1,1],  # row 11
	[0,1,2,1,1,1,1,0],  # row 12
	[1,2,0,0,1,1,0,0],  # row 13
	[2,0,0,0,0,1,0,0],  # row 14
	[0,0,0,0,0,0,0,0],  # row 15
]

# Stage2 16x16 Leviathan (left half, mirrored)
var leviathan_rows: Array[Array] = [
	[0,0,0,0,0,0,0,1],
	[0,0,0,0,0,1,1,1],
	[0,0,0,0,1,1,1,1],
	[0,0,0,1,1,1,1,1],
	[0,0,1,1,1,1,1,1],
	[0,1,1,2,2,1,1,1],
	[1,1,1,2,2,1,1,1],
	[1,1,1,1,1,1,1,1],
	[1,1,1,1,1,1,1,1],
	[0,1,1,1,1,1,1,1],
	[0,0,1,1,0,1,1,1],
	[0,0,0,1,1,0,1,1],
	[0,0,1,1,0,1,0,1],
	[0,1,0,0,1,0,0,0],
	[1,0,0,0,0,0,0,0],
	[0,0,0,0,0,0,0,0],
]

# Stage3 16x16 Treant/Plant boss (left half, mirrored)
var treant_rows: Array[Array] = [
	[0,0,0,1,0,1,0,1],
	[0,0,1,1,1,1,1,1],
	[0,0,1,1,1,1,1,1],
	[0,1,1,1,1,1,1,1],
	[0,1,1,1,1,1,1,1],
	[1,1,2,2,1,1,1,1],
	[1,1,2,2,1,1,1,1],
	[0,1,1,1,1,1,1,1],
	[0,1,1,1,1,1,1,1],
	[0,0,1,1,1,1,1,0],
	[0,0,0,1,1,1,0,0],
	[0,0,1,0,1,0,1,0],
	[0,1,0,0,1,0,0,0],
	[1,0,0,0,0,1,0,0],
	[0,0,0,0,0,0,0,0],
	[0,0,0,0,0,0,0,0],
]

# Stage4 16x16 Sphinx boss (left half, mirrored)
var sphinx_rows: Array[Array] = [
	[0,0,0,0,0,1,1,1],
	[0,0,0,0,1,1,1,1],
	[0,0,0,1,1,1,1,1],
	[0,0,1,1,1,1,1,1],
	[0,0,1,2,2,1,1,1],
	[0,0,1,2,2,1,1,1],
	[0,1,1,1,1,1,1,1],
	[0,1,1,1,1,1,1,1],
	[1,1,1,1,1,1,1,1],
	[1,1,1,1,1,1,1,1],
	[1,1,1,1,1,1,1,0],
	[1,1,0,1,1,1,0,0],
	[1,0,0,0,1,0,0,0],
	[1,0,0,0,1,0,0,0],
	[1,1,0,0,1,1,0,0],
	[0,0,0,0,0,0,0,0],
]

# Stage5 16x16 Void Wraith boss (left half, mirrored)
var wraith_rows: Array[Array] = [
	[0,0,0,0,0,0,0,1],
	[0,0,0,0,0,0,1,1],
	[0,0,0,0,1,1,1,1],
	[0,0,0,1,1,1,1,1],
	[0,0,1,1,1,1,1,1],
	[0,1,1,2,2,1,1,1],
	[0,1,2,2,1,1,1,1],
	[1,1,1,1,1,1,1,1],
	[1,1,1,1,1,1,1,1],
	[0,1,1,1,1,1,1,0],
	[0,0,1,1,1,1,0,0],
	[0,1,0,1,1,0,1,0],
	[1,0,0,1,0,0,0,1],
	[0,0,1,0,0,1,0,0],
	[0,1,0,0,0,0,0,0],
	[0,0,0,0,0,0,0,0],
]

# Stage6 16x16 Frost Titan boss (left half, mirrored)
var frost_rows: Array[Array] = [
	[0,0,0,0,1,0,0,1],
	[0,0,0,1,1,0,1,1],
	[0,0,0,1,1,1,1,1],
	[0,0,1,1,1,1,1,1],
	[0,1,1,1,1,1,1,1],
	[0,1,2,2,1,1,1,1],
	[1,1,2,2,1,1,1,1],
	[1,1,1,1,1,1,1,1],
	[0,1,1,1,1,1,1,1],
	[0,1,1,1,1,1,1,1],
	[0,0,1,1,1,1,1,0],
	[0,0,1,0,1,0,1,0],
	[0,1,0,0,0,0,0,1],
	[1,0,0,0,0,0,0,0],
	[0,0,0,0,0,0,0,0],
	[0,0,0,0,0,0,0,0],
]

# Stage7 16x16 Solar Phoenix boss (left half, mirrored)
var phoenix_rows: Array[Array] = [
	[0,0,0,0,0,0,1,1],
	[0,0,0,0,0,1,1,1],
	[0,0,0,0,1,1,1,1],
	[0,0,0,1,1,1,1,1],
	[0,0,1,1,1,1,1,1],
	[0,1,1,2,2,1,1,1],
	[0,1,2,2,1,1,1,1],
	[1,1,1,1,1,1,1,1],
	[1,1,1,1,1,1,1,0],
	[0,1,1,1,1,1,0,0],
	[0,0,1,1,1,0,1,0],
	[0,1,0,1,0,1,0,0],
	[1,0,0,0,1,0,0,0],
	[0,0,0,1,0,0,0,0],
	[0,0,1,0,0,0,0,0],
	[0,0,0,0,0,0,0,0],
]

# Stage8 16x16 Neon Hydra boss (left half, mirrored)
var hydra_rows: Array[Array] = [
	[0,0,0,1,0,0,0,1],
	[0,0,1,1,0,0,1,1],
	[0,0,1,1,1,1,1,1],
	[0,1,1,1,1,1,1,1],
	[0,1,1,1,1,1,1,1],
	[1,1,2,2,1,1,1,1],
	[1,1,2,2,1,1,1,1],
	[0,1,1,1,1,1,1,1],
	[0,1,1,1,1,1,1,1],
	[0,0,1,1,1,1,1,1],
	[0,0,0,1,1,1,1,0],
	[0,0,1,0,1,0,0,0],
	[0,1,0,0,0,1,0,0],
	[1,0,0,0,0,0,1,0],
	[0,0,0,0,0,0,0,0],
	[0,0,0,0,0,0,0,0],
]

# Stage9 16x16 Dark Matter Entity boss (left half, mirrored)
var darkmatter_rows: Array[Array] = [
	[0,0,0,0,0,0,0,0],
	[0,0,0,0,0,1,1,1],
	[0,0,0,1,1,1,1,1],
	[0,0,1,1,1,1,1,1],
	[0,1,1,1,1,1,1,1],
	[0,1,1,2,2,1,1,1],
	[1,1,2,2,2,1,1,1],
	[1,1,1,2,1,1,1,1],
	[1,1,1,1,1,1,1,1],
	[0,1,1,1,1,1,1,1],
	[0,0,1,1,1,1,1,0],
	[0,0,0,1,1,1,0,0],
	[0,0,0,0,1,0,0,0],
	[0,0,0,0,0,0,0,0],
	[0,0,0,0,0,0,0,0],
	[0,0,0,0,0,0,0,0],
]

# Stage10 16x16 CHROMA CORE boss (left half, mirrored) - crystalline prism
var chroma_rows: Array[Array] = [
	[0,0,0,0,0,0,0,1],
	[0,0,0,0,0,0,1,1],
	[0,0,0,0,0,1,1,1],
	[0,0,0,0,1,1,1,1],
	[0,0,0,1,1,1,1,1],
	[0,0,1,1,2,2,1,1],
	[0,1,1,2,2,1,1,1],
	[1,1,1,1,1,1,1,1],
	[1,1,1,1,1,1,1,1],
	[0,1,1,2,2,1,1,1],
	[0,0,1,1,2,2,1,1],
	[0,0,0,1,1,1,1,1],
	[0,0,0,0,1,1,1,1],
	[0,0,0,0,0,1,1,1],
	[0,0,0,0,0,0,1,1],
	[0,0,0,0,0,0,0,1],
]

func _ready() -> void:
	add_to_group("enemy")
	collision_layer = 8
	collision_mask = 4
	hp = max_hp
	position = Vector2(360, -100)
	target_pos = Vector2(360, 160)

func _process(delta: float) -> void:
	time_alive += delta

	if is_dying:
		death_timer -= delta
		if death_timer <= 0:
			defeated.emit(position)
			queue_free()
		queue_redraw()
		return

	var hp_ratio: float = float(hp) / float(max_hp)
	if hp_ratio < 0.3:
		phase = 2
	elif hp_ratio < 0.6:
		phase = 1
	else:
		phase = 0

	move_timer += delta

	if boss_stage == 11:
		_move_stage10(delta)
	elif boss_stage == 10:
		_move_stage10(delta)
	elif boss_stage == 9:
		_move_stage9(delta)
	elif boss_stage == 8:
		_move_stage8(delta)
	elif boss_stage == 7:
		_move_stage7(delta)
	elif boss_stage == 6:
		_move_stage6(delta)
	elif boss_stage == 5:
		_move_stage5(delta)
	elif boss_stage == 4:
		_move_stage4(delta)
	elif boss_stage == 3:
		_move_stage3(delta)
	elif boss_stage == 2:
		_move_stage2(delta)
	else:
		_move_stage1(delta)

	shoot_timer -= delta
	if shoot_timer <= 0 and position.y > 100:
		var cooldown: float
		var pattern: String
		if boss_stage == 11:
			cooldown = [0.25, 0.12, 0.05][phase]
			pattern = _get_phase_pattern_s10()
		elif boss_stage == 10:
			cooldown = [0.3, 0.15, 0.07][phase]
			pattern = _get_phase_pattern_s10()
		elif boss_stage == 9:
			cooldown = [0.35, 0.2, 0.09][phase]
			pattern = _get_phase_pattern_s9()
		elif boss_stage == 8:
			cooldown = [0.4, 0.22, 0.1][phase]
			pattern = _get_phase_pattern_s8()
		elif boss_stage == 7:
			cooldown = [0.45, 0.25, 0.12][phase]
			pattern = _get_phase_pattern_s7()
		elif boss_stage == 6:
			cooldown = [0.5, 0.28, 0.13][phase]
			pattern = _get_phase_pattern_s6()
		elif boss_stage == 5:
			cooldown = [0.55, 0.3, 0.15][phase]
			pattern = _get_phase_pattern_s5()
		elif boss_stage == 4:
			cooldown = [0.6, 0.35, 0.18][phase]
			pattern = _get_phase_pattern_s4()
		elif boss_stage == 3:
			cooldown = [0.7, 0.4, 0.2][phase]
			pattern = _get_phase_pattern_s3()
		elif boss_stage == 2:
			cooldown = [0.8, 0.5, 0.25][phase]
			pattern = _get_phase_pattern_s2()
		else:
			cooldown = [1.0, 0.6, 0.3][phase]
			pattern = _get_phase_pattern()
		shoot_timer = cooldown
		shoot_request.emit(position, pattern)

	if flash_timer > 0:
		flash_timer -= delta

	queue_redraw()

func _draw() -> void:
	if is_dying:
		var alpha: float = death_timer / 1.0
		var sz: float = 60.0 * (1.0 - alpha) + 40.0
		draw_circle(Vector2.ZERO, sz, Color(1, 1, 1, alpha))
		for i: int in 8:
			var angle: float = TAU / 8 * i + time_alive
			var p: Vector2 = Vector2.from_angle(angle) * sz * 0.8
			draw_circle(p, 10, Color(1, 0, 0, alpha))
		return

	var art_rows: Array[Array] = skull_rows
	var accent: Color = Color.RED
	if boss_stage == 11:
		art_rows = chroma_rows
		# Faster rainbow cycling for VOID PRISM
		var hue: float = fmod(time_alive * 0.6, 1.0)
		accent = Color.from_hsv(hue, 1.0, 1.0)
	elif boss_stage == 10:
		art_rows = chroma_rows
		# Rainbow cycling accent
		var hue: float = fmod(time_alive * 0.3, 1.0)
		accent = Color.from_hsv(hue, 0.8, 1.0)
	elif boss_stage == 9:
		art_rows = darkmatter_rows
		accent = Color(0.4, 0.4, 0.6)
	elif boss_stage == 8:
		art_rows = hydra_rows
		accent = Color(1, 0, 0.8)
	elif boss_stage == 7:
		art_rows = phoenix_rows
		accent = Color(1, 0.3, 0.1)
	elif boss_stage == 6:
		art_rows = frost_rows
		accent = Color(0.5, 0.9, 1.0)
	elif boss_stage == 5:
		art_rows = wraith_rows
		accent = Color(0.7, 0.2, 1.0)
	elif boss_stage == 4:
		art_rows = sphinx_rows
		accent = Color(1, 0.8, 0)
	elif boss_stage == 3:
		art_rows = treant_rows
		accent = Color(0, 0.8, 0.3)
	elif boss_stage == 2:
		art_rows = leviathan_rows
		accent = Color(0, 0.4, 1.0)

	# Pulsing aura/glow
	var pulse: float = 0.3 + 0.2 * sin(time_alive * 3.0)
	var aura_s: float = 6.0
	var aura_ox: float = -8.0 * aura_s
	var aura_oy: float = -8.0 * aura_s
	for row: int in art_rows.size():
		var cols: Array = art_rows[row]
		for col: int in 8:
			var val: int = cols[col]
			if val == 0:
				continue
			draw_rect(Rect2(aura_ox + float(col) * aura_s - 2, aura_oy + float(row) * aura_s - 2, aura_s + 4, aura_s + 4), Color(accent, pulse * 0.15))
			draw_rect(Rect2(aura_ox + float(15 - col) * aura_s - 2, aura_oy + float(row) * aura_s - 2, aura_s + 4, aura_s + 4), Color(accent, pulse * 0.15))

	# Draw dot art
	var s: float = 5.0
	var ox: float = -8.0 * s
	var oy: float = -8.0 * s
	var c: Color = Color.WHITE if flash_timer > 0 else Color(0.9, 0.9, 0.9)

	for row: int in art_rows.size():
		var cols: Array = art_rows[row]
		for col: int in 8:
			var val: int = cols[col]
			if val == 0:
				continue
			var pixel_color: Color = c if val == 1 else accent
			draw_rect(Rect2(ox + float(col) * s, oy + float(row) * s, s, s), pixel_color)
			draw_rect(Rect2(ox + float(15 - col) * s, oy + float(row) * s, s, s), pixel_color)

	# HP bar
	var bar_w: float = 120.0
	var hp_ratio: float = float(hp) / float(max_hp)
	draw_rect(Rect2(-bar_w / 2, -56, bar_w, 8), Color(0.15, 0.15, 0.15))
	var bar_color: Color = accent if phase >= 2 else Color(0.8, 0.8, 0.8)
	draw_rect(Rect2(-bar_w / 2, -56, bar_w * hp_ratio, 8), bar_color)

	# Phase dots
	for i: int in 3:
		var dot_color: Color = Color.RED if i <= phase else Color(0.3, 0.3, 0.3)
		draw_circle(Vector2(-10 + i * 10, 50), 3, dot_color)

func take_damage(amount: int) -> void:
	hp -= amount
	flash_timer = 0.08
	if hp <= 0 and not is_dying:
		is_dying = true
		death_timer = 1.0
		if boss_stage == 10 or boss_stage == 11:
			SfxManager.play_final_boss_destroy()
		else:
			SfxManager.play_boss_destroy()
		collision_layer = 0
		collision_mask = 0

func _move_stage1(delta: float) -> void:
	position = position.move_toward(target_pos, 100 * delta)
	if phase >= 1:
		target_pos.x = 360 + sin(move_timer * 1.5) * 200
	if phase >= 2:
		target_pos.y = 160 + sin(move_timer * 0.8) * 60

func _move_stage2(delta: float) -> void:
	# リヴァイアサン: 突進+蛇行パターン
	if phase == 0:
		# ゆったり8の字移動
		target_pos.x = 360 + sin(move_timer * 1.0) * 250
		target_pos.y = 180 + cos(move_timer * 0.6) * 80
		position = position.move_toward(target_pos, 120 * delta)
	elif phase == 1:
		# 高速左右突進（3秒ごとに方向転換）
		var dash_cycle: float = fmod(move_timer, 3.0)
		if dash_cycle < 0.5:
			target_pos = Vector2(80, 150)
		elif dash_cycle < 1.5:
			target_pos = Vector2(640, 200)
		elif dash_cycle < 2.0:
			target_pos = Vector2(640, 200)
		else:
			target_pos = Vector2(80, 150)
		position = position.move_toward(target_pos, 250 * delta)
	else:
		# フェーズ3: 中央で渦巻き回転
		var orbit_r: float = 120.0 + sin(move_timer * 0.5) * 50.0
		target_pos.x = 360 + cos(move_timer * 2.0) * orbit_r
		target_pos.y = 200 + sin(move_timer * 2.0) * orbit_r * 0.5
		position = position.move_toward(target_pos, 300 * delta)

func _move_stage9(delta: float) -> void:
	# ダークマター: 重力で引き寄せるような不気味な動き
	if phase == 0:
		# 中央でゆっくり脈動（膨張収縮するような揺れ）
		var pulse: float = sin(move_timer * 0.8) * 0.5 + 0.5
		target_pos.x = 360 + sin(move_timer * 0.6) * (100 + pulse * 80)
		target_pos.y = 180 + cos(move_timer * 0.4) * 40
		position = position.move_toward(target_pos, 70 * delta)
	elif phase == 1:
		# 画面端から端へ重力スイング
		var swing_cycle: float = fmod(move_timer, 5.0)
		if swing_cycle < 2.0:
			target_pos = Vector2(80 + sin(move_timer * 3.0) * 40, 200)
		elif swing_cycle < 3.5:
			target_pos = Vector2(640 - sin(move_timer * 3.0) * 40, 160)
		else:
			target_pos = Vector2(360, 280)
		position = position.move_toward(target_pos, 320 * delta)
	else:
		# フェーズ3: 全てを飲み込む渦（高速回転しながら追尾）
		var players: Array[Node] = get_tree().get_nodes_in_group("player")
		if players.size() > 0 and is_instance_valid(players[0]):
			var p: Node2D = players[0] as Node2D
			var center: Vector2 = Vector2(p.position.x, minf(p.position.y - 100, 350))
			var r: float = 100.0 + sin(move_timer * 0.5) * 50.0
			target_pos.x = center.x + cos(move_timer * 4.0) * r
			target_pos.y = center.y + sin(move_timer * 4.0) * r * 0.5
		position = position.move_toward(target_pos, 400 * delta)

func _get_phase_pattern_s9() -> String:
	match phase:
		0:
			return ["boss_spiral", "boss_circle", "boss_aimed", "boss_cross"][int(time_alive * 2.5) % 4]
		1:
			return ["boss_rage", "boss_spiral", "boss_cross", "boss_rage", "boss_aimed"][int(time_alive * 5) % 5]
		2:
			return ["boss_rage", "boss_rage", "boss_spiral", "boss_rage", "boss_cross", "boss_rage", "boss_rage"][int(time_alive * 8) % 7]
	return "boss_circle"

func _move_stage8(delta: float) -> void:
	# ネオンヒドラ: テレポート＋多方向攻撃
	if phase == 0:
		# ネオンサイン的に左右にスライド
		target_pos.x = 360 + sin(move_timer * 1.8) * 250
		target_pos.y = 160 + cos(move_timer * 0.6) * 30
		position = position.move_toward(target_pos, 180 * delta)
	elif phase == 1:
		# 四隅をテレポート的に高速移動
		var tp_cycle: float = fmod(move_timer, 4.0)
		if tp_cycle < 1.0:
			target_pos = Vector2(140, 130)
		elif tp_cycle < 2.0:
			target_pos = Vector2(580, 250)
		elif tp_cycle < 3.0:
			target_pos = Vector2(580, 130)
		else:
			target_pos = Vector2(140, 250)
		position = position.move_toward(target_pos, 500 * delta)
	else:
		# フェーズ3: プレイヤー追尾＋ランダムダッシュ
		var chase_cycle: float = fmod(move_timer, 2.0)
		if chase_cycle < 1.5:
			var players: Array[Node] = get_tree().get_nodes_in_group("player")
			if players.size() > 0 and is_instance_valid(players[0]):
				var p: Node2D = players[0] as Node2D
				target_pos.x = p.position.x + sin(move_timer * 4.0) * 120
				target_pos.y = minf(p.position.y - 180, 300)
			position = position.move_toward(target_pos, 280 * delta)
		else:
			target_pos = Vector2(360 + cos(move_timer * 5.0) * 300, 150)
			position = position.move_toward(target_pos, 500 * delta)

func _get_phase_pattern_s8() -> String:
	match phase:
		0:
			return ["boss_spiral", "boss_cross", "boss_aimed"][int(time_alive * 3) % 3]
		1:
			return ["boss_rage", "boss_cross", "boss_spiral", "boss_rage", "boss_aimed"][int(time_alive * 5) % 5]
		2:
			return ["boss_rage", "boss_rage", "boss_cross", "boss_rage", "boss_spiral", "boss_rage"][int(time_alive * 8) % 6]
	return "boss_circle"

func _move_stage7(delta: float) -> void:
	# ソーラーフェニックス: 上空から急降下＋炎の軌道
	if phase == 0:
		# 上部を大きく横移動（翼を広げて滑空）
		target_pos.x = 360 + sin(move_timer * 1.2) * 280
		target_pos.y = 130 + sin(move_timer * 0.5) * 30
		position = position.move_toward(target_pos, 150 * delta)
	elif phase == 1:
		# 急降下→上昇（Vの字パターン）
		var dive_cycle: float = fmod(move_timer, 3.0)
		if dive_cycle < 1.0:
			target_pos = Vector2(360 + sin(move_timer * 2.0) * 200, 450)
			position = position.move_toward(target_pos, 400 * delta)
		elif dive_cycle < 2.0:
			target_pos = Vector2(360 + cos(move_timer * 1.5) * 250, 100)
			position = position.move_toward(target_pos, 350 * delta)
		else:
			target_pos.x = 360 + sin(move_timer * 3.0) * 150
			target_pos.y = 180
			position = position.move_toward(target_pos, 200 * delta)
	else:
		# フェーズ3: 8の字高速飛行
		target_pos.x = 360 + sin(move_timer * 3.0) * 280
		target_pos.y = 220 + sin(move_timer * 6.0) * 120
		position = position.move_toward(target_pos, 380 * delta)

func _get_phase_pattern_s7() -> String:
	match phase:
		0:
			return ["boss_aimed", "boss_spiral", "boss_circle"][int(time_alive * 2.5) % 3]
		1:
			return ["boss_rage", "boss_aimed", "boss_cross", "boss_spiral"][int(time_alive * 4) % 4]
		2:
			return ["boss_rage", "boss_rage", "boss_cross", "boss_spiral", "boss_rage", "boss_aimed"][int(time_alive * 7) % 6]
	return "boss_circle"

func _move_stage6(delta: float) -> void:
	# フロストタイタン: 重厚で遅いが突然の氷結突進
	if phase == 0:
		# ゆっくり横移動（氷山のように）
		target_pos.x = 360 + sin(move_timer * 0.4) * 200
		target_pos.y = 160
		position = position.move_toward(target_pos, 50 * delta)
	elif phase == 1:
		# 停止→急加速パターン（2秒停止→1秒突進）
		var freeze_cycle: float = fmod(move_timer, 3.0)
		if freeze_cycle < 2.0:
			# 停止中（微震動）
			position.x += sin(move_timer * 20.0) * 0.5
		else:
			# 突進
			var players: Array[Node] = get_tree().get_nodes_in_group("player")
			if players.size() > 0 and is_instance_valid(players[0]):
				var p: Node2D = players[0] as Node2D
				target_pos = Vector2(p.position.x, minf(p.position.y - 120, 280))
			position = position.move_toward(target_pos, 500 * delta)
	else:
		# フェーズ3: 画面全体を使った円軌道＋突進
		var orbit_cycle: float = fmod(move_timer, 4.0)
		if orbit_cycle < 3.0:
			target_pos.x = 360 + cos(move_timer * 2.5) * 250
			target_pos.y = 200 + sin(move_timer * 2.5) * 100
			position = position.move_toward(target_pos, 250 * delta)
		else:
			target_pos = Vector2(360, 400)
			position = position.move_toward(target_pos, 450 * delta)

func _get_phase_pattern_s6() -> String:
	match phase:
		0:
			return ["boss_circle", "boss_cross", "boss_aimed"][int(time_alive * 2) % 3]
		1:
			return ["boss_rage", "boss_spiral", "boss_cross", "boss_aimed"][int(time_alive * 4) % 4]
		2:
			return ["boss_rage", "boss_cross", "boss_rage", "boss_spiral", "boss_rage", "boss_circle"][int(time_alive * 7) % 6]
	return "boss_circle"

func _move_stage5(delta: float) -> void:
	# ヴォイドレイス: 不規則で予測困難な動き
	if phase == 0:
		# フラフラと漂う（不規則な揺れ）
		target_pos.x = 360 + sin(move_timer * 1.3) * 150 + cos(move_timer * 0.7) * 80
		target_pos.y = 170 + sin(move_timer * 0.9) * 50 + cos(move_timer * 1.6) * 30
		position = position.move_toward(target_pos, 100 * delta)
	elif phase == 1:
		# 消えて再出現（ランダムポイントへ瞬間移動風）
		var blink_cycle: float = fmod(move_timer, 2.5)
		if blink_cycle < 0.3:
			# 高速で次のポイントへ
			target_pos = Vector2(
				180 + sin(move_timer * 3.7) * 180,
				120 + absf(cos(move_timer * 2.3)) * 160
			)
			position = position.move_toward(target_pos, 600 * delta)
		else:
			# ゆっくり漂う
			target_pos.x += sin(move_timer * 2.0) * 2.0
			target_pos.y += cos(move_timer * 1.5) * 1.5
			position = position.move_toward(target_pos, 80 * delta)
	else:
		# フェーズ3: プレイヤーの周囲を高速旋回
		var players: Array[Node] = get_tree().get_nodes_in_group("player")
		if players.size() > 0 and is_instance_valid(players[0]):
			var p: Node2D = players[0] as Node2D
			var orbit_center: Vector2 = Vector2(p.position.x, minf(p.position.y - 150, 350))
			var orbit_r: float = 150.0 + sin(move_timer * 0.8) * 60.0
			target_pos.x = orbit_center.x + cos(move_timer * 3.5) * orbit_r
			target_pos.y = orbit_center.y + sin(move_timer * 3.5) * orbit_r * 0.4
		position = position.move_toward(target_pos, 350 * delta)

func _get_phase_pattern_s5() -> String:
	match phase:
		0:
			return ["boss_spiral", "boss_aimed", "boss_circle"][int(time_alive * 2.5) % 3]
		1:
			return ["boss_rage", "boss_cross", "boss_spiral", "boss_aimed"][int(time_alive * 4) % 4]
		2:
			return ["boss_rage", "boss_spiral", "boss_rage", "boss_cross", "boss_circle", "boss_rage"][int(time_alive * 6) % 6]
	return "boss_spiral"

func _move_stage4(delta: float) -> void:
	# スフィンクス: 威圧的な動き
	if phase == 0:
		# 中央に鎮座、微妙に揺れる
		target_pos.x = 360 + sin(move_timer * 0.5) * 80
		target_pos.y = 150 + sin(move_timer * 0.3) * 20
		position = position.move_toward(target_pos, 60 * delta)
	elif phase == 1:
		# 三角移動（ピラミッドパターン）
		var tri_cycle: float = fmod(move_timer, 5.0)
		if tri_cycle < 1.6:
			target_pos = Vector2(360, 100)
		elif tri_cycle < 3.3:
			target_pos = Vector2(120, 280)
		else:
			target_pos = Vector2(600, 280)
		position = position.move_toward(target_pos, 280 * delta)
	else:
		# フェーズ3: 高速ジグザグ突進
		var zag_cycle: float = fmod(move_timer, 2.0)
		if zag_cycle < 0.5:
			target_pos = Vector2(100, 120)
		elif zag_cycle < 1.0:
			target_pos = Vector2(620, 250)
		elif zag_cycle < 1.5:
			target_pos = Vector2(100, 250)
		else:
			target_pos = Vector2(620, 120)
		position = position.move_toward(target_pos, 400 * delta)

func _get_phase_pattern_s4() -> String:
	match phase:
		0:
			return ["boss_circle", "boss_aimed", "boss_cross"][int(time_alive * 2) % 3]
		1:
			return ["boss_spiral", "boss_cross", "boss_rage", "boss_aimed"][int(time_alive * 3) % 4]
		2:
			return ["boss_rage", "boss_cross", "boss_spiral", "boss_rage", "boss_aimed"][int(time_alive * 6) % 5]
	return "boss_circle"

func _move_stage3(delta: float) -> void:
	# トレント: 瞬間移動+根っこ攻撃パターン
	if phase == 0:
		# ゆっくり左右揺れ（木が揺れる感じ）
		target_pos.x = 360 + sin(move_timer * 0.7) * 180
		target_pos.y = 160 + sin(move_timer * 0.4) * 40
		position = position.move_toward(target_pos, 80 * delta)
	elif phase == 1:
		# 3箇所をワープ的に高速移動
		var warp_cycle: float = fmod(move_timer, 4.0)
		if warp_cycle < 1.3:
			target_pos = Vector2(180, 160)
		elif warp_cycle < 2.6:
			target_pos = Vector2(540, 200)
		else:
			target_pos = Vector2(360, 120)
		position = position.move_toward(target_pos, 350 * delta)
	else:
		# フェーズ3: プレイヤー追尾しながら渦巻き
		var players: Array[Node] = get_tree().get_nodes_in_group("player")
		if players.size() > 0 and is_instance_valid(players[0]):
			var p: Node2D = players[0] as Node2D
			target_pos.x = p.position.x + cos(move_timer * 3.0) * 100
			target_pos.y = minf(p.position.y - 200, 300)
		position = position.move_toward(target_pos, 200 * delta)

func _get_phase_pattern_s3() -> String:
	match phase:
		0:
			return ["boss_circle", "boss_aimed", "boss_spiral"][int(time_alive * 2) % 3]
		1:
			return ["boss_cross", "boss_spiral", "boss_aimed", "boss_circle"][int(time_alive * 3) % 4]
		2:
			return ["boss_rage", "boss_cross", "boss_rage", "boss_spiral", "boss_aimed"][int(time_alive * 5) % 5]
	return "boss_circle"

func _get_phase_pattern_s2() -> String:
	match phase:
		0:
			# 扇状 + 渦巻き交互
			return ["boss_aimed", "boss_spiral"][int(time_alive * 2) % 2]
		1:
			# 突進中に十字 + 狙い撃ち
			return ["boss_cross", "boss_aimed", "boss_circle"][int(time_alive * 3) % 3]
		2:
			# 回転しながら全方位 + レイジ
			return ["boss_rage", "boss_spiral", "boss_rage", "boss_cross"][int(time_alive * 5) % 4]
	return "boss_circle"

func _get_phase_pattern() -> String:
	match phase:
		0:
			return ["boss_circle", "boss_aimed"][int(time_alive * 2) % 2]
		1:
			return ["boss_spiral", "boss_cross", "boss_aimed"][int(time_alive * 3) % 3]
		2:
			return ["boss_rage", "boss_spiral", "boss_cross"][int(time_alive * 4) % 3]
	return "boss_circle"

func _move_stage10(delta: float) -> void:
	# CHROMA CORE: 全パターンの集大成
	if phase == 0:
		# ゆっくり円軌道＋脈動
		var pulse: float = sin(move_timer * 0.6) * 0.5 + 0.5
		target_pos.x = 360 + sin(move_timer * 1.0) * (200 + pulse * 80)
		target_pos.y = 160 + cos(move_timer * 0.5) * 50
		position = position.move_toward(target_pos, 120 * delta)
	elif phase == 1:
		# テレポート＋追尾の複合
		var cycle: float = fmod(move_timer, 4.0)
		if cycle < 1.0:
			target_pos = Vector2(100, 120)
		elif cycle < 2.0:
			target_pos = Vector2(620, 250)
		elif cycle < 3.0:
			var players: Array[Node] = get_tree().get_nodes_in_group("player")
			if players.size() > 0 and is_instance_valid(players[0]):
				var p: Node2D = players[0] as Node2D
				target_pos = Vector2(p.position.x, minf(p.position.y - 150, 300))
		else:
			target_pos = Vector2(360 + cos(move_timer * 5.0) * 280, 180)
		position = position.move_toward(target_pos, 450 * delta)
	else:
		# フェーズ3: 全てを超越した高速8の字＋プレイヤー追尾
		var players: Array[Node] = get_tree().get_nodes_in_group("player")
		if players.size() > 0 and is_instance_valid(players[0]):
			var p: Node2D = players[0] as Node2D
			var center: Vector2 = Vector2(p.position.x, minf(p.position.y - 120, 350))
			target_pos.x = center.x + sin(move_timer * 4.0) * 250
			target_pos.y = center.y + sin(move_timer * 8.0) * 100
		position = position.move_toward(target_pos, 500 * delta)

func _get_phase_pattern_s10() -> String:
	match phase:
		0:
			return ["boss_spiral", "boss_circle", "boss_cross", "boss_aimed"][int(time_alive * 3) % 4]
		1:
			return ["boss_rage", "boss_spiral", "boss_cross", "boss_rage", "boss_aimed", "boss_circle"][int(time_alive * 6) % 6]
		2:
			return ["boss_rage", "boss_rage", "boss_spiral", "boss_rage", "boss_cross", "boss_rage", "boss_rage", "boss_circle"][int(time_alive * 10) % 8]
	return "boss_circle"

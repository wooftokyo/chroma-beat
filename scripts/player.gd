extends Area2D

signal player_hit()

@export var speed: float = 400.0
@export var shoot_interval: float = 0.08
@export var hitbox_radius: float = 10.0

var shoot_timer: float = 0.0
var is_touching: bool = false
var touch_start: Vector2 = Vector2.ZERO  # タッチ開始位置
var touch_current: Vector2 = Vector2.ZERO  # 現在のタッチ位置
var player_start: Vector2 = Vector2.ZERO  # タッチ開始時のプレイヤー位置
var invincible: bool = false
var invincible_timer: float = 0.0
var blink_timer: float = 0.0
var show_laser: float = 0.0
var show_laser_width: float = 30.0
var bomb_effect: float = 0.0
var bomb_effect_radius: float = 200.0
var show_shield: bool = false
var shield_break_flash: float = 0.0

var bullet_scene: PackedScene = preload("res://scenes/bullet.tscn")
var shot_count: int = 1  # 放射数（最大5）

# Guard orbs
var orb_angle: float = 0.0
const ORB_RADIUS: float = 60.0
const ORB_SPEED: float = 3.0
const ORB_HIT_RADIUS: float = 15.0

# Homing missiles
var homing_timer: float = 0.0
const HOMING_INTERVAL: float = 1.5

func _ready() -> void:
	position = Vector2(DrawUtil.vw / 2.0, DrawUtil.vh - 180.0)
	add_to_group("player")
	collision_layer = 1
	collision_mask = 2
	speed = GameData.SHIP_SPEED[GameData.selected_ship]

func _process(delta: float) -> void:
	# ぷにこん方式: タッチのドラッグ量をそのままプレイヤー位置に反映
	if is_touching and not auto_play:
		var drag: Vector2 = touch_current - touch_start
		position = player_start + drag
	elif not auto_play:
		position += _get_movement_input() * speed * delta

	position.x = clampf(position.x, 20, DrawUtil.vw - 20.0)
	position.y = clampf(position.y, 100, DrawUtil.vh - 20.0)

	shot_count = 1 + GameData.skill_shot_spread

	shoot_timer -= delta
	if shoot_timer <= 0:
		shoot_timer = shoot_interval
		_shoot()

	# Guard orbs rotation
	if GameData.skill_guard_orbs > 0:
		orb_angle += ORB_SPEED * delta

	# Bomb effect
	if bomb_effect > 0:
		bomb_effect -= delta * 2.0
	# Shield break flash
	if shield_break_flash > 0:
		shield_break_flash -= delta

	# Homing missiles (interval: 1.5 → 1.3 → 1.1 → 0.9 → 0.7 → 0.5)
	if GameData.skill_homing > 0:
		homing_timer -= delta
		if homing_timer <= 0:
			homing_timer = maxf(0.5, HOMING_INTERVAL - float(GameData.skill_homing) * 0.2)
			_spawn_homing()

	if invincible:
		invincible_timer -= delta
		blink_timer -= delta
		if invincible_timer <= 0:
			invincible = false
			modulate.a = 1.0
			collision_layer = 1
			collision_mask = 2
		elif blink_timer <= 0:
			blink_timer = 0.08
			modulate.a = 0.3 if modulate.a > 0.5 else 1.0

	queue_redraw()

func _shoot() -> void:
	SfxManager.play_shoot()
	var speed: float = 800.0
	var angle_step: float = deg_to_rad(10.0)
	# 常に中央弾 + 左右交互に追加
	# Lv1: 中央, Lv2: 中央+左, Lv3: 中央+左+右, Lv4: 中央+左+右+左2, ...
	_spawn_bullet(Vector2(0, -1) * speed)
	for i: int in range(1, shot_count):
		var pair: int = (i + 1) / 2  # 1,1,2,2,3,3...
		var side: float = -1.0 if i % 2 == 1 else 1.0  # 左,右,左,右...
		var angle: float = -PI / 2.0 + side * angle_step * float(pair)
		_spawn_bullet(Vector2.from_angle(angle) * speed)

func _spawn_bullet(vel: Vector2) -> void:
	var b: Area2D = bullet_scene.instantiate()
	b.position = position + Vector2(0, -20)
	b.velocity = vel
	b.is_player_bullet = true
	b.pierce_count = GameData.skill_piercing
	if GameData.rainbow_mode:
		b.bullet_color = Color.from_hsv(fmod(Time.get_ticks_msec() * 0.002 + randf() * 0.2, 1.0), 0.9, 1.0)
	b.collision_layer = 4
	b.collision_mask = 8
	get_parent().add_child(b)

func add_shot() -> void:
	if shot_count < 5:
		shot_count += 1

func _draw() -> void:
	# Laser beam
	if show_laser > 0:
		var hw: float = show_laser_width / 2.0
		var beam_alpha: float = minf(1.0, show_laser / 0.1)
		# Outer glow
		draw_rect(Rect2(-hw * 1.5, -1300, hw * 3.0, 1300), Color(0.3, 0.8, 1.0, 0.1 * beam_alpha))
		# Main beam
		draw_rect(Rect2(-hw, -1300, hw * 2.0, 1300), Color(0.5, 0.9, 1.0, 0.3 * beam_alpha))
		# Core
		draw_rect(Rect2(-hw * 0.4, -1300, hw * 0.8, 1300), Color(1.0, 1.0, 1.0, 0.6 * beam_alpha))

	var s: float = 3.0
	var ox: float = -8.0 * s
	var oy: float = -8.0 * s
	var c: Color = Color.WHITE
	var ship_id: int = GameData.selected_ship
	var accent: Color = GameData.get_ship_color(ship_id)
	var rows: Array[Array] = _get_ship_art(ship_id)

	for row: int in rows.size():
		var cols: Array = rows[row]
		for col: int in 8:
			var val: int = cols[col]
			if val == 0:
				continue
			var pixel_color: Color = c if val == 1 else accent
			draw_rect(Rect2(ox + float(col) * s, oy + float(row) * s, s, s), pixel_color)
			draw_rect(Rect2(ox + float(15 - col) * s, oy + float(row) * s, s, s), pixel_color)

	# エンジン噴射
	var flame_alpha: float = 0.5 + sin(Time.get_ticks_msec() * 0.02) * 0.3
	draw_rect(Rect2(ox + 6.0 * s, oy + 14.0 * s, s, s), Color(accent.r, accent.g * 0.5, accent.b * 0.3, flame_alpha))
	draw_rect(Rect2(ox + 9.0 * s, oy + 14.0 * s, s, s), Color(accent.r, accent.g * 0.5, accent.b * 0.3, flame_alpha))
	draw_rect(Rect2(ox + 6.0 * s, oy + 15.0 * s, s, s), Color(accent.r * 0.8, accent.g * 0.3, accent.b * 0.2, flame_alpha * 0.6))
	draw_rect(Rect2(ox + 9.0 * s, oy + 15.0 * s, s, s), Color(accent.r * 0.8, accent.g * 0.3, accent.b * 0.2, flame_alpha * 0.6))

	# ヒットボックス表示
	draw_circle(Vector2.ZERO, hitbox_radius, Color(1, 1, 1, 0.4))

	# Shield barrier
	if show_shield:
		var pulse: float = 0.6 + sin(Time.get_ticks_msec() * 0.005) * 0.2
		draw_arc(Vector2.ZERO, 35.0, 0, TAU, 32, Color(0.2, 0.6, 1.0, pulse * 0.5), 3.0)
		draw_arc(Vector2.ZERO, 33.0, 0, TAU, 32, Color(0.4, 0.8, 1.0, pulse * 0.3), 1.5)
		draw_circle(Vector2.ZERO, 34.0, Color(0.3, 0.7, 1.0, 0.06))
	if shield_break_flash > 0:
		var ba: float = shield_break_flash / 0.3
		draw_arc(Vector2.ZERO, 35.0 + (1.0 - ba) * 20.0, 0, TAU, 32, Color(1, 1, 1, ba * 0.6), 2.0)

	# Bomb explosion effect
	if bomb_effect > 0:
		var t: float = 1.0 - bomb_effect  # 0→1に広がる
		var r: float = bomb_effect_radius * t
		var alpha: float = bomb_effect * 0.8
		# 外側のリング（広がる）
		for ri: int in 3:
			var ring_r: float = r - float(ri) * 8.0
			if ring_r > 0:
				var ring_a: float = alpha * (1.0 - float(ri) * 0.25)
				draw_arc(Vector2.ZERO, ring_r, 0, TAU, 48, Color(1, 0.6, 0.1, ring_a), 4.0 - float(ri))
		# 内側の塗り（フェードアウト）
		var fill_alpha: float = alpha * 0.2
		draw_circle(Vector2.ZERO, r * 0.8, Color(1, 0.4, 0, fill_alpha))
		draw_circle(Vector2.ZERO, r * 0.5, Color(1, 0.7, 0.2, fill_alpha * 1.5))
		draw_circle(Vector2.ZERO, r * 0.2, Color(1, 1, 0.5, fill_alpha * 2.0))

	# Guard orbs
	var orb_count: int = GameData.skill_guard_orbs
	if orb_count > 0:
		for oi: int in orb_count:
			var a: float = orb_angle + TAU / float(orb_count) * float(oi)
			var opos: Vector2 = Vector2.from_angle(a) * ORB_RADIUS
			# グロー
			draw_circle(opos, 10.0, Color(0, 0.5, 1, 0.15))
			draw_circle(opos, 7.0, Color(0, 0.6, 1, 0.3))
			# コア
			draw_rect(Rect2(opos.x - 4, opos.y - 4, 8, 8), Color(0.3, 0.7, 1.0))
			draw_rect(Rect2(opos.x - 3, opos.y - 3, 6, 6), Color(0.6, 0.9, 1.0))
			draw_rect(Rect2(opos.x - 2, opos.y - 2, 4, 4), Color.WHITE)

func get_orb_positions() -> Array[Vector2]:
	var positions: Array[Vector2] = []
	var orb_count: int = GameData.skill_guard_orbs
	for oi: int in orb_count:
		var a: float = orb_angle + TAU / float(orb_count) * float(oi)
		positions.append(position + Vector2.from_angle(a) * ORB_RADIUS)
	return positions

func _spawn_homing() -> void:
	var count: int = GameData.skill_homing
	for i: int in count:
		var b: Area2D = bullet_scene.instantiate()
		var angle_offset: float = (float(i) - float(count - 1) / 2.0) * 0.3
		b.position = position + Vector2(0, -20)
		b.velocity = Vector2(sin(angle_offset) * 150, -300)
		b.is_player_bullet = true
		b.is_homing = true
		b.homing_damage = 1
		b.pierce_count = GameData.skill_piercing
		b.collision_layer = 4
		b.collision_mask = 8
		get_parent().add_child(b)

var auto_play: bool = false

func _unhandled_input(event: InputEvent) -> void:
	if auto_play:
		return
	if event is InputEventMouseButton:
		var mb: InputEventMouseButton = event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_LEFT and mb.pressed:
			is_touching = true
			touch_start = mb.position
			touch_current = mb.position
			player_start = position
		elif mb.button_index == MOUSE_BUTTON_LEFT:
			is_touching = false
	elif event is InputEventMouseMotion and is_touching:
		var mm: InputEventMouseMotion = event as InputEventMouseMotion
		touch_current = mm.position

func _get_movement_input() -> Vector2:
	var direction: Vector2 = Vector2.ZERO
	if Input.is_action_pressed("ui_left") or Input.is_key_pressed(KEY_A):
		direction.x -= 1.0
	if Input.is_action_pressed("ui_right") or Input.is_key_pressed(KEY_D):
		direction.x += 1.0
	if Input.is_action_pressed("ui_up") or Input.is_key_pressed(KEY_W):
		direction.y -= 1.0
	if Input.is_action_pressed("ui_down") or Input.is_key_pressed(KEY_S):
		direction.y += 1.0
	for joypad: int in Input.get_connected_joypads():
		var axis: Vector2 = Vector2(Input.get_joy_axis(joypad, JOY_AXIS_LEFT_X), Input.get_joy_axis(joypad, JOY_AXIS_LEFT_Y))
		if absf(axis.x) < 0.2:
			axis.x = 0.0
		if absf(axis.y) < 0.2:
			axis.y = 0.0
		direction += axis
		if Input.is_joy_button_pressed(joypad, JOY_BUTTON_DPAD_LEFT):
			direction.x -= 1.0
		if Input.is_joy_button_pressed(joypad, JOY_BUTTON_DPAD_RIGHT):
			direction.x += 1.0
		if Input.is_joy_button_pressed(joypad, JOY_BUTTON_DPAD_UP):
			direction.y -= 1.0
		if Input.is_joy_button_pressed(joypad, JOY_BUTTON_DPAD_DOWN):
			direction.y += 1.0
	return direction.normalized() if direction.length_squared() > 1.0 else direction

func _get_ship_art(ship_id: int) -> Array[Array]:
	match ship_id:
		1:  # SHARK - sleek aggressive
			return [
				[0,0,0,0,0,0,0,1],
				[0,0,0,0,0,0,1,1],
				[0,0,0,0,0,1,1,1],
				[0,0,0,0,1,1,1,1],
				[0,0,0,1,1,1,1,1],
				[0,0,0,1,2,1,1,1],
				[0,0,1,1,2,1,1,1],
				[0,0,1,1,1,1,1,1],
				[0,1,1,1,1,1,1,1],
				[1,1,1,1,1,1,1,1],
				[1,1,0,0,1,1,1,1],
				[1,0,0,0,0,1,1,1],
				[0,0,0,0,0,0,1,1],
				[0,0,0,0,0,0,2,1],
				[0,0,0,0,0,0,2,0],
				[0,0,0,0,0,0,0,0],
			]
		2:  # MANTIS - insect-like
			return [
				[0,0,0,0,0,0,1,1],
				[0,0,0,0,0,1,1,1],
				[0,0,0,0,1,1,1,1],
				[0,0,0,1,1,1,1,1],
				[0,0,1,1,1,1,1,1],
				[0,1,1,2,1,1,1,1],
				[1,1,1,2,1,1,1,1],
				[0,1,1,1,1,1,1,1],
				[0,0,1,1,1,1,1,1],
				[1,0,0,1,1,1,1,1],
				[1,1,0,0,1,1,1,0],
				[0,1,0,0,0,1,1,0],
				[0,0,0,0,0,1,1,1],
				[0,0,0,0,0,0,2,1],
				[0,0,0,0,0,0,2,0],
				[0,0,0,0,0,0,0,0],
			]
		3:  # PHOENIX - broad wings
			return [
				[0,0,0,0,0,0,0,1],
				[0,0,0,0,0,0,1,1],
				[0,0,0,0,0,1,1,1],
				[0,0,0,0,1,1,1,1],
				[0,0,0,0,1,2,1,1],
				[0,0,0,1,1,2,1,1],
				[0,0,1,1,1,1,1,1],
				[0,1,1,1,1,1,1,1],
				[1,1,1,1,1,1,1,1],
				[1,1,1,1,1,1,1,1],
				[1,1,1,0,1,1,1,1],
				[1,1,0,0,0,1,1,1],
				[1,0,0,0,0,0,1,1],
				[0,0,0,0,0,0,2,1],
				[0,0,0,0,0,0,2,0],
				[0,0,0,0,0,0,0,0],
			]
		4:  # WRAITH - angular stealth
			return [
				[0,0,0,0,0,0,0,1],
				[0,0,0,0,0,0,1,1],
				[0,0,0,0,0,0,1,1],
				[0,0,0,0,0,1,1,1],
				[0,0,0,0,1,1,1,1],
				[0,0,0,0,1,2,1,1],
				[0,0,0,1,1,2,1,1],
				[0,0,1,1,1,1,1,1],
				[0,1,1,1,1,1,1,1],
				[1,1,1,1,1,1,1,1],
				[1,0,1,1,1,1,1,0],
				[0,0,0,1,1,1,1,0],
				[0,0,0,0,1,1,1,1],
				[0,0,0,0,0,1,2,1],
				[0,0,0,0,0,0,2,0],
				[0,0,0,0,0,0,0,0],
			]
		5:  # PRISM - crystalline
			return [
				[0,0,0,0,0,0,0,1],
				[0,0,0,0,0,0,1,2],
				[0,0,0,0,0,1,2,1],
				[0,0,0,0,0,1,1,1],
				[0,0,0,0,1,2,1,1],
				[0,0,0,1,1,1,2,1],
				[0,0,1,1,2,1,1,1],
				[0,1,1,2,1,1,1,1],
				[1,1,1,1,1,1,1,1],
				[1,1,2,1,1,1,1,1],
				[1,0,0,1,2,1,1,1],
				[0,0,0,0,1,2,1,1],
				[0,0,0,0,0,1,1,1],
				[0,0,0,0,0,0,2,1],
				[0,0,0,0,0,0,2,0],
				[0,0,0,0,0,0,0,0],
			]
	# Default: VIPER
	return [
		[0,0,0,0,0,0,0,1],
		[0,0,0,0,0,0,1,1],
		[0,0,0,0,0,1,1,1],
		[0,0,0,0,0,1,1,1],
		[0,0,0,0,1,1,1,1],
		[0,0,0,1,1,1,1,1],
		[0,0,1,1,2,1,1,1],
		[0,1,1,1,2,1,1,1],
		[1,1,1,1,1,1,1,1],
		[1,1,1,1,1,1,1,1],
		[1,1,0,1,1,1,1,1],
		[1,0,0,0,1,1,1,1],
		[0,0,0,0,1,1,1,1],
		[0,0,0,0,0,1,2,1],
		[0,0,0,0,0,0,2,0],
		[0,0,0,0,0,0,0,0],
	]

func take_hit() -> void:
	if invincible:
		return
	invincible = true
	invincible_timer = 1.0
	collision_layer = 0
	collision_mask = 0
	GameData.hp -= 20
	GameData.hit_flash = 0.3
	print("PLAYER HIT! HP: ", GameData.hp)
	player_hit.emit()

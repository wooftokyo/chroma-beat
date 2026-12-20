extends Area2D

signal defeated(pos: Vector2)
signal shoot_request(pos: Vector2, pattern: String)

@export var max_hp: int = 30
@export var move_speed: float = 60.0

var hp: int = 30
var time_alive: float = 0.0
var shoot_timer: float = 0.0
var shoot_cooldown: float = 1.2
var pattern_index: int = 0
var is_dying: bool = false
var death_timer: float = 0.0
var target_pos: Vector2

var enemy_color: Color = Color(0.85, 0.85, 0.85)
var flash_timer: float = 0.0
var is_midboss: bool = false
var chase_player: bool = false
var enemy_type: int = 0  # 0=stage1, 1=stage2, ..., 8=stage9, 9=stage10
var wave_id: int = 0

var bullet_scene: PackedScene = preload("res://scenes/bullet.tscn")

# Stage1 中ボス（左半分、反転）
var midboss_rows_s1: Array[Array] = [
	[0,0,0,0,0,1,1,1],
	[0,0,0,1,1,1,1,1],
	[0,0,1,1,1,1,1,1],
	[0,1,1,1,2,1,1,1],
	[0,1,1,2,2,1,1,1],
	[0,1,1,1,2,1,1,1],
	[0,1,1,1,1,1,1,1],
	[1,1,1,1,1,1,1,1],
	[1,1,1,1,1,1,1,1],
	[0,1,1,1,1,1,1,1],
	[0,1,1,1,1,1,1,0],
	[0,0,1,1,1,1,0,0],
	[0,0,0,1,1,0,0,0],
	[0,0,0,0,0,0,0,0],
	[0,0,0,0,0,0,0,0],
	[0,0,0,0,0,0,0,0],
]

# Stage2 雑魚（魚型エイリアン・左半分）
var enemy_rows_s2: Array[Array] = [
	[0,0,0,0,0,0,0,0],
	[0,0,0,0,0,0,1,0],
	[0,0,0,0,1,1,1,1],
	[0,0,0,1,1,1,1,1],
	[1,0,1,1,2,1,1,1],
	[1,1,1,1,1,1,1,1],
	[1,1,1,1,1,1,1,1],
	[1,0,1,1,1,1,1,1],
	[0,0,0,1,1,1,1,1],
	[0,0,0,0,1,1,1,1],
	[0,0,0,0,0,0,1,0],
	[0,0,0,0,0,0,0,0],
	[0,0,0,0,0,0,0,0],
	[0,0,0,0,0,0,0,0],
	[0,0,0,0,0,0,0,0],
	[0,0,0,0,0,0,0,0],
]

# Stage3 雑魚（蟲型エイリアン・左半分）
var enemy_rows_s3: Array[Array] = [
	[0,0,0,0,0,0,0,0],
	[0,0,0,0,0,1,0,0],
	[0,0,0,0,1,1,1,0],
	[0,0,1,1,1,2,1,1],
	[0,1,1,1,1,1,1,1],
	[1,1,0,1,1,1,1,1],
	[0,1,1,1,1,1,1,1],
	[0,0,1,1,1,2,1,1],
	[0,0,0,0,1,1,1,0],
	[0,0,0,1,0,1,0,0],
	[0,0,1,0,0,0,0,0],
	[0,0,0,0,0,0,0,0],
	[0,0,0,0,0,0,0,0],
	[0,0,0,0,0,0,0,0],
	[0,0,0,0,0,0,0,0],
	[0,0,0,0,0,0,0,0],
]

# Stage3 中ボス（植物型・左半分）
var midboss_rows_s3: Array[Array] = [
	[0,0,0,0,1,0,1,0],
	[0,0,0,1,1,1,1,1],
	[0,0,1,1,1,1,1,1],
	[0,1,1,1,1,1,1,1],
	[0,1,1,2,1,1,1,1],
	[1,1,1,2,2,1,1,1],
	[1,1,1,2,1,1,1,1],
	[0,1,1,1,1,1,1,1],
	[0,1,1,1,1,1,1,1],
	[0,0,1,1,1,1,1,0],
	[0,0,0,1,0,1,0,0],
	[0,0,1,0,0,0,1,0],
	[0,1,0,0,0,0,0,0],
	[0,0,0,0,0,0,0,0],
	[0,0,0,0,0,0,0,0],
	[0,0,0,0,0,0,0,0],
]

# Stage2 中ボス（クラゲ型・左半分）
var midboss_rows_s2: Array[Array] = [
	[0,0,0,0,0,1,1,1],
	[0,0,0,1,1,1,1,1],
	[0,0,1,1,1,1,1,1],
	[0,1,1,1,1,1,1,1],
	[0,1,1,2,2,1,1,1],
	[0,1,1,2,2,1,1,1],
	[0,1,1,1,1,1,1,1],
	[1,1,1,1,1,1,1,1],
	[0,1,0,1,0,1,0,1],
	[0,1,0,1,0,1,0,0],
	[0,0,0,1,0,0,0,0],
	[0,1,0,0,0,1,0,0],
	[0,0,0,0,0,0,0,0],
	[0,0,0,0,0,0,0,0],
	[0,0,0,0,0,0,0,0],
	[0,0,0,0,0,0,0,0],
]

# Stage4 雑魚（スカラベ型・左半分）
var enemy_rows_s4: Array[Array] = [
	[0,0,0,0,0,0,0,0],
	[0,0,0,0,1,1,0,0],
	[0,0,0,1,1,1,1,0],
	[0,0,1,1,1,1,1,1],
	[0,1,1,2,1,1,1,1],
	[0,1,1,1,1,1,1,1],
	[1,1,1,1,1,1,1,1],
	[0,1,0,1,1,1,1,1],
	[0,1,0,1,1,1,1,0],
	[0,0,1,0,1,1,0,0],
	[0,0,0,1,0,0,0,0],
	[0,0,0,0,0,0,0,0],
	[0,0,0,0,0,0,0,0],
	[0,0,0,0,0,0,0,0],
	[0,0,0,0,0,0,0,0],
	[0,0,0,0,0,0,0,0],
]

# Stage4 中ボス（ゴーレム型・左半分）
var midboss_rows_s4: Array[Array] = [
	[0,0,0,0,0,0,1,1],
	[0,0,0,0,1,1,1,1],
	[0,0,0,1,1,1,1,1],
	[0,0,1,1,1,1,1,1],
	[0,1,1,2,2,1,1,1],
	[0,1,1,2,2,1,1,1],
	[0,1,1,1,1,1,1,1],
	[0,0,1,1,1,1,1,1],
	[0,1,1,1,1,1,1,1],
	[1,1,1,1,1,1,1,1],
	[1,1,0,0,1,1,1,0],
	[1,0,0,0,0,1,0,0],
	[0,0,0,0,0,0,0,0],
	[0,0,0,0,0,0,0,0],
	[0,0,0,0,0,0,0,0],
	[0,0,0,0,0,0,0,0],
]

# Stage5 雑魚（虚空の眼・左半分）
var enemy_rows_s5: Array[Array] = [
	[0,0,0,0,0,0,0,0],
	[0,0,0,0,0,0,0,0],
	[0,0,0,0,0,1,1,0],
	[0,0,0,1,1,1,1,1],
	[0,0,1,1,2,1,1,1],
	[0,1,1,2,2,1,1,1],
	[1,1,1,1,1,1,1,1],
	[0,1,1,1,1,1,1,1],
	[0,0,1,1,1,1,1,1],
	[0,0,0,1,1,1,1,0],
	[0,0,0,0,0,1,0,0],
	[0,0,0,0,0,0,0,0],
	[0,0,0,0,0,0,0,0],
	[0,0,0,0,0,0,0,0],
	[0,0,0,0,0,0,0,0],
	[0,0,0,0,0,0,0,0],
]

# Stage5 中ボス（ボルテックス型・左半分）
var midboss_rows_s5: Array[Array] = [
	[0,0,0,0,1,0,0,1],
	[0,0,0,1,1,1,1,1],
	[0,0,1,1,1,1,1,1],
	[0,1,1,1,1,1,1,1],
	[1,1,1,2,2,1,1,1],
	[1,1,2,2,2,1,1,1],
	[0,1,1,2,1,1,1,1],
	[0,1,1,1,1,1,1,1],
	[0,0,1,1,1,1,1,1],
	[0,0,1,1,1,1,1,0],
	[0,1,0,1,0,1,0,0],
	[1,0,0,0,1,0,0,0],
	[0,0,0,0,0,0,0,0],
	[0,0,0,0,0,0,0,0],
	[0,0,0,0,0,0,0,0],
	[0,0,0,0,0,0,0,0],
]

# Stage6 雑魚（氷結晶型・左半分）
var enemy_rows_s6: Array[Array] = [
	[0,0,0,0,0,0,0,0],
	[0,0,0,0,0,0,1,0],
	[0,0,0,0,0,1,1,0],
	[0,0,0,1,1,1,1,1],
	[0,0,1,1,1,1,1,1],
	[0,1,1,1,2,1,1,1],
	[1,1,1,2,1,1,1,1],
	[0,1,1,1,1,1,1,1],
	[0,0,1,1,1,1,1,1],
	[0,0,0,1,1,1,1,0],
	[0,0,0,0,0,1,0,0],
	[0,0,0,0,0,0,0,0],
	[0,0,0,0,0,0,0,0],
	[0,0,0,0,0,0,0,0],
	[0,0,0,0,0,0,0,0],
	[0,0,0,0,0,0,0,0],
]

# Stage6 中ボス（氷巨人型・左半分）
var midboss_rows_s6: Array[Array] = [
	[0,0,0,0,0,0,0,1],
	[0,0,0,0,0,1,1,1],
	[0,0,0,1,1,1,1,1],
	[0,0,1,1,1,1,1,1],
	[0,1,1,2,2,1,1,1],
	[0,1,1,2,1,1,1,1],
	[1,1,1,1,1,1,1,1],
	[1,1,1,1,1,1,1,1],
	[0,1,1,1,1,1,1,1],
	[0,0,1,1,1,1,1,1],
	[0,0,1,0,1,1,0,0],
	[0,1,0,0,0,1,0,0],
	[0,0,0,0,0,0,0,0],
	[0,0,0,0,0,0,0,0],
	[0,0,0,0,0,0,0,0],
	[0,0,0,0,0,0,0,0],
]

# Stage7 雑魚（炎蛾型・左半分）
var enemy_rows_s7: Array[Array] = [
	[0,0,0,0,0,0,0,0],
	[0,0,0,0,0,1,0,0],
	[0,0,0,1,1,1,1,0],
	[0,0,1,1,1,1,1,1],
	[0,1,1,1,2,1,1,1],
	[1,1,1,1,1,1,1,1],
	[0,1,1,1,1,1,1,1],
	[0,0,1,1,1,1,1,0],
	[0,1,0,0,1,1,0,0],
	[1,0,0,0,0,1,0,0],
	[0,0,0,0,0,0,0,0],
	[0,0,0,0,0,0,0,0],
	[0,0,0,0,0,0,0,0],
	[0,0,0,0,0,0,0,0],
	[0,0,0,0,0,0,0,0],
	[0,0,0,0,0,0,0,0],
]

# Stage7 中ボス（溶岩獣型・左半分）
var midboss_rows_s7: Array[Array] = [
	[0,0,0,0,0,1,0,1],
	[0,0,0,0,1,1,1,1],
	[0,0,1,1,1,1,1,1],
	[0,1,1,1,1,1,1,1],
	[0,1,2,2,1,1,1,1],
	[1,1,2,1,1,1,1,1],
	[1,1,1,1,1,1,1,1],
	[0,1,1,1,1,1,1,1],
	[0,1,1,1,1,1,1,0],
	[0,0,1,1,1,1,0,0],
	[0,1,0,1,0,1,0,0],
	[1,0,0,0,0,0,0,0],
	[0,0,0,0,0,0,0,0],
	[0,0,0,0,0,0,0,0],
	[0,0,0,0,0,0,0,0],
	[0,0,0,0,0,0,0,0],
]

# Stage8 雑魚（ネオンドローン型・左半分）
var enemy_rows_s8: Array[Array] = [
	[0,0,0,0,0,0,0,0],
	[0,0,0,0,0,0,0,0],
	[0,0,0,0,1,1,1,0],
	[0,0,0,1,1,1,1,1],
	[0,0,1,1,2,1,1,1],
	[0,1,1,1,1,1,1,1],
	[1,1,1,1,1,1,1,1],
	[0,1,1,1,1,1,1,1],
	[0,0,1,1,1,1,1,0],
	[0,0,0,1,0,1,0,0],
	[0,0,0,0,0,0,0,0],
	[0,0,0,0,0,0,0,0],
	[0,0,0,0,0,0,0,0],
	[0,0,0,0,0,0,0,0],
	[0,0,0,0,0,0,0,0],
	[0,0,0,0,0,0,0,0],
]

# Stage8 中ボス（ネオンサーペント型・左半分）
var midboss_rows_s8: Array[Array] = [
	[0,0,0,0,0,0,0,1],
	[0,0,0,0,0,1,1,1],
	[0,0,0,0,1,1,1,1],
	[0,0,1,1,1,1,1,1],
	[0,1,1,2,2,1,1,1],
	[1,1,1,2,1,1,1,1],
	[1,1,1,1,1,1,1,1],
	[0,1,1,1,1,1,1,1],
	[0,0,1,1,1,1,1,1],
	[0,0,0,1,1,1,1,0],
	[0,0,1,0,0,1,0,0],
	[0,1,0,0,0,0,1,0],
	[0,0,0,0,0,0,0,0],
	[0,0,0,0,0,0,0,0],
	[0,0,0,0,0,0,0,0],
	[0,0,0,0,0,0,0,0],
]

# Stage9 雑魚（暗黒粒子型・左半分）
var enemy_rows_s9: Array[Array] = [
	[0,0,0,0,0,0,0,0],
	[0,0,0,0,0,0,0,0],
	[0,0,0,0,1,1,0,0],
	[0,0,0,1,1,1,1,0],
	[0,0,1,1,2,1,1,1],
	[0,1,1,2,2,1,1,1],
	[0,1,1,1,1,1,1,1],
	[1,1,1,1,1,1,1,1],
	[0,1,1,1,1,1,1,0],
	[0,0,1,1,1,1,0,0],
	[0,0,0,1,1,0,0,0],
	[0,0,0,0,0,0,0,0],
	[0,0,0,0,0,0,0,0],
	[0,0,0,0,0,0,0,0],
	[0,0,0,0,0,0,0,0],
	[0,0,0,0,0,0,0,0],
]

# Stage9 中ボス（ブラックホール型・左半分）
var midboss_rows_s9: Array[Array] = [
	[0,0,0,0,0,0,1,0],
	[0,0,0,0,1,1,1,1],
	[0,0,0,1,1,1,1,1],
	[0,0,1,1,1,1,1,1],
	[0,1,1,1,1,1,1,1],
	[1,1,2,2,1,1,1,1],
	[1,2,2,1,1,1,1,1],
	[1,1,1,1,1,1,1,1],
	[0,1,1,1,1,1,1,1],
	[0,0,1,1,1,1,1,1],
	[0,0,0,1,1,1,1,0],
	[0,0,0,0,1,0,0,0],
	[0,0,0,0,0,0,0,0],
	[0,0,0,0,0,0,0,0],
	[0,0,0,0,0,0,0,0],
	[0,0,0,0,0,0,0,0],
]

# Stage10 雑魚（クロマプリズム型・左半分）
var enemy_rows_s10: Array[Array] = [
	[0,0,0,0,0,0,0,0],
	[0,0,0,0,0,0,1,0],
	[0,0,0,0,0,1,1,1],
	[0,0,0,0,1,1,1,1],
	[0,0,0,1,1,2,1,1],
	[0,0,1,1,2,2,1,1],
	[0,1,1,1,1,1,1,1],
	[1,1,1,1,1,1,1,1],
	[0,1,1,1,1,1,1,1],
	[0,0,1,1,1,1,1,0],
	[0,0,0,1,1,1,0,0],
	[0,0,0,0,1,0,0,0],
	[0,0,0,0,0,0,0,0],
	[0,0,0,0,0,0,0,0],
	[0,0,0,0,0,0,0,0],
	[0,0,0,0,0,0,0,0],
]

# Stage10 中ボス（クロマガーディアン型・左半分）
var midboss_rows_s10: Array[Array] = [
	[0,0,0,0,0,0,0,1],
	[0,0,0,0,0,1,1,1],
	[0,0,0,0,1,1,1,1],
	[0,0,0,1,1,1,1,1],
	[0,0,1,1,2,2,1,1],
	[0,1,1,2,2,1,1,1],
	[1,1,1,1,1,1,1,1],
	[1,1,1,1,1,1,1,1],
	[0,1,1,1,1,1,1,1],
	[0,0,1,1,1,1,1,1],
	[0,0,0,1,1,1,1,0],
	[0,0,0,0,1,1,0,0],
	[0,0,0,0,0,0,0,0],
	[0,0,0,0,0,0,0,0],
	[0,0,0,0,0,0,0,0],
	[0,0,0,0,0,0,0,0],
]

func _ready() -> void:
	add_to_group("enemy")
	# Enemy: layer 8, detect layer 4 (player bullets)
	collision_layer = 8
	collision_mask = 4

func init(p_max_hp: int, p_cooldown: float, p_target: Vector2) -> void:
	max_hp = p_max_hp
	hp = max_hp
	shoot_cooldown = p_cooldown
	target_pos = p_target

func _process(delta: float) -> void:
	time_alive += delta

	if is_dying:
		death_timer -= delta
		if death_timer <= 0:
			queue_free()
		queue_redraw()
		return

	# 画面外に長時間いたら自動消滅（ウェーブ進行のため）
	if time_alive > 2.0 and (position.x < -20.0 or position.x > DrawUtil.vw + 20.0 or position.y < -20.0 or position.y > DrawUtil.vh + 20.0):
		is_dying = true
		death_timer = 0.01
		collision_layer = 0
		collision_mask = 0
		defeated.emit(position)
		return

	if chase_player:
		var players: Array[Node] = get_tree().get_nodes_in_group("player")
		if players.size() > 0 and is_instance_valid(players[0]):
			var p: Node2D = players[0] as Node2D
			position = position.move_toward(p.position, move_speed * delta)
		# 他の敵と重ならないよう押し出す
		var nearby: Array[Node] = get_tree().get_nodes_in_group("enemy")
		for other in nearby:
			if other == self or not is_instance_valid(other):
				continue
			var diff: Vector2 = position - (other as Node2D).position
			var dist: float = diff.length()
			if dist < 60.0 and dist > 0.1:
				position += diff.normalized() * (60.0 - dist) * 0.3
		position.x = clampf(position.x, 20.0, DrawUtil.vw - 20.0)
		position.y = clampf(position.y, 20.0, DrawUtil.vh - 20.0)
	elif position.distance_to(target_pos) > 5:
		position = position.move_toward(target_pos, move_speed * delta)

	shoot_timer -= delta
	if shoot_timer <= 0:
		shoot_timer = shoot_cooldown
		# 画面内の敵だけ攻撃する
		if position.x >= 0.0 and position.x <= DrawUtil.vw and position.y >= 0.0 and position.y <= DrawUtil.vh:
			shoot_request.emit(position, _get_pattern())
			pattern_index += 1

	if flash_timer > 0:
		flash_timer -= delta

	queue_redraw()

func _draw() -> void:
	if is_dying:
		var alpha: float = death_timer / 0.3
		var expand: float = (1.0 - alpha) * 12.0
		for di: int in 8:
			var angle: float = TAU / 8.0 * float(di) + death_timer * 10.0
			var dpos: Vector2 = Vector2.from_angle(angle) * expand * 3.0
			draw_rect(Rect2(dpos.x - 2, dpos.y - 2, 4, 4), Color(1, 1, 1, alpha))
			draw_rect(Rect2(dpos.x - 1, dpos.y - 1, 2, 2), Color(1, 0, 0, alpha))
		return

	if is_midboss:
		_draw_midboss()
	elif enemy_type == 9:
		_draw_typed_enemy(enemy_rows_s10, Color(1, 1, 1))
	elif enemy_type == 8:
		_draw_typed_enemy(enemy_rows_s9, Color(0.4, 0.4, 0.6))
	elif enemy_type == 7:
		_draw_typed_enemy(enemy_rows_s8, Color(1, 0, 0.8))
	elif enemy_type == 6:
		_draw_typed_enemy(enemy_rows_s7, Color(1, 0.3, 0.1))
	elif enemy_type == 5:
		_draw_typed_enemy(enemy_rows_s6, Color(0.5, 0.9, 1.0))
	elif enemy_type == 4:
		_draw_typed_enemy(enemy_rows_s5, Color(0.7, 0.2, 1.0))
	elif enemy_type == 3:
		_draw_typed_enemy(enemy_rows_s4, Color(1, 0.8, 0))
	elif enemy_type == 2:
		_draw_typed_enemy(enemy_rows_s3, Color(0, 0.8, 0.3))
	elif enemy_type == 1:
		_draw_typed_enemy(enemy_rows_s2, Color(0, 0.4, 1.0))
	else:
		_draw_normal_enemy()

func _draw_normal_enemy() -> void:
	var s: float = 3.0  # ピクセルサイズ（3x拡大で48x48表示）
	var ox: float = -8.0 * s  # 中心オフセット
	var oy: float = -8.0 * s
	var c: Color = Color.WHITE if flash_timer > 0 else enemy_color

	# 16x16 左右対称ドットデザイン（左半分定義、右は反転）
	# インベーダー風エイリアン
	var rows: Array[Array] = [
		[0,0,0,0,0,1,1,0],  # row 0
		[0,0,0,1,1,1,1,0],  # row 1
		[0,0,1,1,1,1,1,1],  # row 2
		[0,1,1,2,1,1,2,1],  # row 3
		[0,1,1,1,1,1,1,1],  # row 4
		[1,1,1,1,1,1,1,1],  # row 5
		[1,1,1,1,1,1,1,1],  # row 6
		[1,0,1,1,1,1,1,0],  # row 7
		[1,0,1,1,1,1,0,0],  # row 8
		[1,0,0,1,1,0,0,0],  # row 9
		[0,0,1,1,1,1,0,0],  # row 10
		[0,1,1,0,0,1,1,0],  # row 11
		[0,1,0,0,0,0,1,0],  # row 12
		[1,0,0,0,0,0,0,0],  # row 13
		[0,0,0,0,0,0,0,0],  # row 14
		[0,0,0,0,0,0,0,0],  # row 15
	]

	for row: int in rows.size():
		var cols: Array = rows[row]
		for col: int in 8:
			var val: int = cols[col]
			if val == 0:
				continue
			var pixel_color: Color = c if val == 1 else Color.RED
			# 左半分
			draw_rect(Rect2(ox + float(col) * s, oy + float(row) * s, s, s), pixel_color)
			# 右半分（反転）
			draw_rect(Rect2(ox + float(15 - col) * s, oy + float(row) * s, s, s), pixel_color)

	# HPバー
	var bar_w: float = 16.0 * s
	var hp_ratio: float = float(hp) / float(max_hp)
	draw_rect(Rect2(ox, oy - 6, bar_w, 4), Color(0.2, 0.2, 0.2))
	draw_rect(Rect2(ox, oy - 6, bar_w * hp_ratio, 4), Color.RED)

func _draw_typed_enemy(rows: Array[Array], accent: Color) -> void:
	var s: float = 3.0
	var ox: float = -8.0 * s
	var oy: float = -8.0 * s
	var c: Color = Color.WHITE if flash_timer > 0 else enemy_color

	for row: int in rows.size():
		var cols: Array = rows[row]
		for col: int in 8:
			var val: int = cols[col]
			if val == 0:
				continue
			var pixel_color: Color = c if val == 1 else accent
			draw_rect(Rect2(ox + float(col) * s, oy + float(row) * s, s, s), pixel_color)
			draw_rect(Rect2(ox + float(15 - col) * s, oy + float(row) * s, s, s), pixel_color)

	var bar_w: float = 16.0 * s
	var hp_ratio: float = float(hp) / float(max_hp)
	draw_rect(Rect2(ox, oy - 6, bar_w, 4), Color(0.2, 0.2, 0.2))
	draw_rect(Rect2(ox, oy - 6, bar_w * hp_ratio, 4), accent)

func _draw_midboss() -> void:
	var s: float = 4.0
	var ox: float = -8.0 * s
	var oy: float = -8.0 * s
	var c: Color = Color.WHITE if flash_timer > 0 else enemy_color
	var rows: Array[Array] = midboss_rows_s1
	var accent: Color = Color.RED
	if enemy_type == 9:
		rows = midboss_rows_s10
		accent = Color(1, 1, 1)
	elif enemy_type == 8:
		rows = midboss_rows_s9
		accent = Color(0.4, 0.4, 0.6)
	elif enemy_type == 7:
		rows = midboss_rows_s8
		accent = Color(1, 0, 0.8)
	elif enemy_type == 6:
		rows = midboss_rows_s7
		accent = Color(1, 0.3, 0.1)
	elif enemy_type == 5:
		rows = midboss_rows_s6
		accent = Color(0.5, 0.9, 1.0)
	elif enemy_type == 4:
		rows = midboss_rows_s5
		accent = Color(0.7, 0.2, 1.0)
	elif enemy_type == 3:
		rows = midboss_rows_s4
		accent = Color(1, 0.8, 0)
	elif enemy_type == 2:
		rows = midboss_rows_s3
		accent = Color(0, 0.8, 0.3)
	elif enemy_type == 1:
		rows = midboss_rows_s2
		accent = Color(0, 0.4, 1.0)

	for row: int in rows.size():
		var cols: Array = rows[row]
		for col: int in 8:
			var val: int = cols[col]
			if val == 0:
				continue
			var pixel_color: Color = c if val == 1 else accent
			draw_rect(Rect2(ox + float(col) * s, oy + float(row) * s, s, s), pixel_color)
			draw_rect(Rect2(ox + float(15 - col) * s, oy + float(row) * s, s, s), pixel_color)

	var bar_w: float = 16.0 * s
	var hp_ratio: float = float(hp) / float(max_hp)
	draw_rect(Rect2(ox, oy - 8, bar_w, 6), Color(0.2, 0.2, 0.2))
	draw_rect(Rect2(ox, oy - 8, bar_w * hp_ratio, 6), accent)

func take_damage(amount: int) -> void:
	hp -= amount
	flash_timer = 0.1
	if hp <= 0 and not is_dying:
		is_dying = true
		death_timer = 0.3
		SfxManager.play_destroy()
		collision_layer = 0
		collision_mask = 0
		defeated.emit(position)

func _get_pattern() -> String:
	var patterns: Array[String] = ["circle", "aimed", "spiral"]
	return patterns[pattern_index % patterns.size()]

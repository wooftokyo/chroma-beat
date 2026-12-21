extends Node2D

@onready var player: Area2D = $Player
@onready var stage_manager: Node = $StageManager

var bullet_scene: PackedScene = preload("res://scenes/bullet.tscn")
var item_scene: PackedScene = preload("res://scenes/item.tscn")

var enemies: Array[Node2D] = []
var enemy_bullets: Array[Node2D] = []
var items: Array[Node2D] = []
var boss: Node2D = null
var game_over: bool = false

var msg_text: String = ""
var msg_sub: String = ""
var msg_timer: float = 0.0

var hit_flash: float = 0.0
var damage_invincible: float = 0.0
var glitch_offset: float = 0.0
var regen_timer: float = 0.0
var laser_timer: float = 0.0
var laser_active: float = 0.0
var bomb_timer: float = 15.0
var bomb_flash: float = 0.0
var shield_active: bool = false
var shield_cooldown: float = 0.0
var auto_play: bool = false
var _autotest_elapsed: float = 0.0
var _autotest_finished: bool = false
var selected_levelup_index: int = 0
var end_menu_focus_quit: bool = false
var _stick_nav_cooldown: float = 0.0
var _nuke_kill_queue: Array[Node2D] = []
var _nuke_kill_delay: float = 0.0
const InputUtil = preload("res://scripts/input_util.gd")

# Level-up system
var paused_for_levelup: bool = false
var paused_menu: bool = false
var stage_cleared: bool = false
var _stage_clear_shown: bool = false
var levelup_choices: Array[String] = []  # 3 skill keys to choose from
var levelup_shuffled: bool = false  # シャッフル済みか
var grid_scroll: float = 0.0
var bullet_canvas: CanvasLayer = null
var game_objects_canvas: CanvasLayer = null
var ui_canvas: CanvasLayer = null
var ui_node: Node2D = null

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	if GameData.autotest:
		auto_play = true
	# ゲームオブジェクト用レイヤー
	game_objects_canvas = CanvasLayer.new()
	game_objects_canvas.layer = 101
	game_objects_canvas.process_mode = Node.PROCESS_MODE_PAUSABLE
	add_child(game_objects_canvas)
	bullet_canvas = game_objects_canvas
	# UI用レイヤー（最前面）
	ui_canvas = CanvasLayer.new()
	ui_canvas.layer = 102
	add_child(ui_canvas)
	ui_node = Node2D.new()
	ui_node.set_script(load("res://scripts/ui_overlay.gd"))
	ui_node.game = self
	ui_node.process_mode = Node.PROCESS_MODE_ALWAYS
	ui_canvas.add_child(ui_node)
	# プレイヤーをフィルター外へ移動
	var player_parent: Node = player.get_parent()
	player_parent.remove_child(player)
	game_objects_canvas.add_child(player)
	player.position = Vector2(360, 1100)
	stage_manager.process_mode = Node.PROCESS_MODE_PAUSABLE
	stage_manager.wave_spawn.connect(_on_wave_spawn)
	stage_manager.boss_spawn.connect(_on_boss_spawn)
	stage_manager.message_show.connect(_on_message_show)
	stage_manager.start_stage(GameData.stage)
	BgmManager.play_stage_bgm()

func _process(delta: float) -> void:
	if _autotest_finished:
		return
	grid_scroll += delta * 80.0
	_stick_nav_cooldown = maxf(0.0, _stick_nav_cooldown - delta)
	if GameData.autotest:
		_autotest_elapsed += delta
		if paused_for_levelup:
			_autotest_choose_levelup()
		if game_over:
			_autotest_finish("GAME_OVER")
			return
		if stage_cleared:
			_autotest_finish("CLEAR")
			return
		if _autotest_elapsed >= 120.0:
			_autotest_finish("TIME")
			return

	if game_over or paused_for_levelup or paused_menu or stage_cleared:
		queue_redraw()
		return

	if hit_flash > 0:
		hit_flash -= delta

	if glitch_offset > 0:
		glitch_offset -= delta * 3.0

	if damage_invincible > 0:
		damage_invincible -= delta

	# 敵弾との距離チェック
	var valid_bullets: Array[Node2D] = []
	for eb: Node2D in enemy_bullets:
		if is_instance_valid(eb):
			valid_bullets.append(eb)
	enemy_bullets = valid_bullets

	# Auto-play: 自動回避
	if auto_play:
		player.auto_play = true
		player.is_touching = false
		_auto_play_move(delta)
	else:
		player.auto_play = false

	if damage_invincible <= 0:
		var ppos: Vector2 = player.position
		var i: int = 0
		while i < enemy_bullets.size():
			var eb: Node2D = enemy_bullets[i]
			var dist: float = eb.position.distance_to(ppos)
			if dist < 30.0:
				enemy_bullets.remove_at(i)
				eb.queue_free()
				if shield_active:
					shield_active = false
					shield_cooldown = maxf(5.0, 12.0 - float(GameData.skill_shield) * 1.5)
					player.shield_break_flash = 0.3
					damage_invincible = 0.3
				else:
					GameData.hp -= 20
					SfxManager.play_player_hit()
					hit_flash = 0.3
					glitch_offset = 1.0
					damage_invincible = 1.0
				break
			i += 1

	# 敵本体との接触ダメージ
	if damage_invincible <= 0:
		var ppos3: Vector2 = player.position
		for e: Node2D in enemies:
			if not is_instance_valid(e):
				continue
			if e.position.distance_to(ppos3) < 40.0:
				if shield_active:
					shield_active = false
					shield_cooldown = maxf(5.0, 12.0 - float(GameData.skill_shield) * 1.5)
					player.shield_break_flash = 0.3
					damage_invincible = 0.3
				else:
					GameData.hp -= 20
					SfxManager.play_player_hit()
					hit_flash = 0.3
					glitch_offset = 1.0
					damage_invincible = 1.0
				break
		# ボスとの接触
		if damage_invincible <= 0 and is_instance_valid(boss):
			if boss.position.distance_to(ppos3) < 50.0:
				if shield_active:
					shield_active = false
					shield_cooldown = maxf(5.0, 12.0 - float(GameData.skill_shield) * 1.5)
					player.shield_break_flash = 0.3
					damage_invincible = 0.3
				else:
					GameData.hp -= 20
					SfxManager.play_player_hit()
					hit_flash = 0.3
					glitch_offset = 1.0
					damage_invincible = 1.0

	if damage_invincible > 0:
		player.modulate.a = 0.3 if fmod(damage_invincible, 0.16) > 0.08 else 1.0
	else:
		player.modulate.a = 1.0

	if GameData.hp <= 0 and not game_over:
		game_over = true
		end_menu_focus_quit = false
		BgmManager.stop_bgm()
		SfxManager.play_game_over()
		get_tree().paused = true
		stage_manager.stop()
		_clear_all_bullets()
		GameData.finalize_session()

	if msg_timer > 0:
		msg_timer -= delta

	var valid_enemies: Array[Node2D] = []
	for e: Node2D in enemies:
		if is_instance_valid(e):
			valid_enemies.append(e)
	enemies = valid_enemies

	# 敵同士の分離（異なるウェーブ間のみ）
	var sep_radius: float = 60.0
	for i2: int in enemies.size():
		var ea: Node2D = enemies[i2]
		if ea.get("is_dying"):
			continue
		for j: int in range(i2 + 1, enemies.size()):
			var eb2: Node2D = enemies[j]
			if eb2.get("is_dying"):
				continue
			# 同じウェーブなら重なりOK
			if ea.get("wave_id") == eb2.get("wave_id"):
				continue
			var diff: Vector2 = ea.position - eb2.position
			var dist: float = diff.length()
			if dist < sep_radius and dist > 0.1:
				var overlap: float = (sep_radius - dist) * 0.5
				var push_dir: Vector2 = diff.normalized()
				ea.position += push_dir * overlap
				eb2.position -= push_dir * overlap
			elif dist <= 0.1:
				ea.position += Vector2(randf_range(-20, 20), randf_range(-20, 20))
	# 分離後に画面内にクランプ
	for e: Node2D in enemies:
		if not e.get("is_dying"):
			e.position.x = clampf(e.position.x, 20.0, DrawUtil.vw - 20.0)
			e.position.y = clampf(e.position.y, 10.0, 600.0)

	# 実際の生存敵数をstage_managerに毎フレーム同期（死亡中の敵を除外）
	var alive_count: int = 0
	for e: Node2D in enemies:
		if not e.get("is_dying"):
			alive_count += 1
	stage_manager.actual_enemy_count = alive_count
	stage_manager.auto_play_active = auto_play

	# Guard orb vs enemy & bullet collision
	if GameData.skill_guard_orbs > 0:
		var orb_positions: Array[Vector2] = player.get_orb_positions()
		for opos: Vector2 in orb_positions:
			# vs enemies
			var ei: int = 0
			while ei < enemies.size():
				var e: Node2D = enemies[ei]
				if is_instance_valid(e) and opos.distance_to(e.position) < 30.0:
					if e.has_method("take_damage"):
						e.take_damage(2)
				ei += 1
			# vs enemy bullets
			var bi: int = 0
			while bi < enemy_bullets.size():
				var eb: Node2D = enemy_bullets[bi]
				if is_instance_valid(eb) and opos.distance_to(eb.position) < 20.0:
					eb.queue_free()
					enemy_bullets.remove_at(bi)
				else:
					bi += 1

	# アイテム拾得チェック
	var ppos2: Vector2 = player.position
	var pickup_radius: float = 30.0
	var magnet_radius: float = 80.0 + float(GameData.skill_magnet) * 60.0
	var magnet_speed: float = 200.0 + float(GameData.skill_magnet) * 80.0
	var valid_items: Array[Node2D] = []
	for item: Node2D in items:
		if not is_instance_valid(item):
			continue
		var dist: float = item.position.distance_to(ppos2)
		if dist < pickup_radius:
			_pickup_item(item)
			item.queue_free()
		else:
			if GameData.skill_magnet > 0 and dist < magnet_radius:
				var dir: Vector2 = (ppos2 - item.position).normalized()
				item.position += dir * magnet_speed * delta
			valid_items.append(item)
	items = valid_items

	# Regen
	if GameData.skill_regen > 0:
		regen_timer -= delta
		if regen_timer <= 0:
			regen_timer = 8.0 - float(GameData.skill_regen) * 1.0
			if GameData.hp < GameData.max_hp:
				GameData.hp = mini(GameData.hp + 10, GameData.max_hp)

	# Laser（貫通：ビーム中は全敵に継続ダメージ）
	if GameData.skill_laser > 0:
		if laser_active > 0:
			laser_active -= delta
			var half_w: float = 20.0 + float(GameData.skill_laser) * 10.0
			var ppos_l: Vector2 = player.position
			var laser_targets: Array[Node2D] = enemies.duplicate()
			if is_instance_valid(boss):
				laser_targets.append(boss)
			for e: Node2D in laser_targets:
				if not is_instance_valid(e):
					continue
				if e.position.y < ppos_l.y and absf(e.position.x - ppos_l.x) < half_w:
					if e.has_method("take_damage"):
						e.take_damage(GameData.skill_laser)
			if laser_active <= 0:
				laser_active = 0.0
		else:
			laser_timer -= delta
			if laser_timer <= 0:
				laser_timer = 3.0 - float(GameData.skill_laser) * 0.3
				laser_active = 0.8
				SfxManager.play_laser()
		# Update player laser visuals
		player.show_laser = laser_active
		player.show_laser_width = 40.0 + float(GameData.skill_laser) * 20.0
	else:
		player.show_laser = 0.0

	# Bomb（自動発動・インターバル: 10s → 8s → 6s → 4s → 3s）
	if GameData.skill_bomb > 0:
		bomb_timer -= delta
		if bomb_timer <= 0:
			bomb_timer = maxf(3.0, 10.0 - float(GameData.skill_bomb) * 2.0 + 2.0)
			bomb_flash = 0.5
			_activate_bomb()

	# Shield recharge
	if GameData.skill_shield > 0:
		if not shield_active:
			shield_cooldown -= delta
			if shield_cooldown <= 0:
				shield_active = true
		player.show_shield = shield_active

	# Bomb ring damage
	_process_bomb_ring(delta)

	# Bomb flash
	if bomb_flash > 0:
		bomb_flash -= delta

	# Nuke staggered kills
	if _nuke_kill_queue.size() > 0:
		_nuke_kill_delay -= delta
		if _nuke_kill_delay <= 0:
			var e: Node2D = _nuke_kill_queue.pop_front()
			if is_instance_valid(e) and e.has_method("take_damage"):
				e.take_damage(99999)
			_nuke_kill_delay = 0.03

	queue_redraw()

func _draw() -> void:
	# グリッチオフセット
	var gx: float = 0.0
	if glitch_offset > 0:
		gx = sin(glitch_offset * 40.0) * glitch_offset * 12.0

	# ステージ別背景
	if GameData.stage == 10:
		_draw_stage10_bg(gx)
	elif GameData.stage == 9:
		_draw_stage9_bg(gx)
	elif GameData.stage == 8:
		_draw_stage8_bg(gx)
	elif GameData.stage == 7:
		_draw_stage7_bg(gx)
	elif GameData.stage == 6:
		_draw_stage6_bg(gx)
	elif GameData.stage == 5:
		_draw_stage5_bg(gx)
	elif GameData.stage == 4:
		_draw_stage4_bg(gx)
	elif GameData.stage == 3:
		_draw_stage3_bg(gx)
	elif GameData.stage == 2:
		_draw_stage2_bg(gx)
	else:
		_draw_stage1_bg(gx)

func _draw_stage1_bg(gx: float) -> void:
	draw_rect(Rect2(0, 0, DrawUtil.vw, DrawUtil.vh), Color.BLACK)
	_draw_perspective_grid(gx)

	var star_seed: int = 42
	var t_ms: float = float(Time.get_ticks_msec())
	for i: int in 60:
		star_seed = (star_seed * 1103515245 + 12345) & 0x7FFFFFFF
		var sx: float = float(star_seed % int(DrawUtil.vw))
		star_seed = (star_seed * 1103515245 + 12345) & 0x7FFFFFFF
		var base_y: float = float(star_seed % int(DrawUtil.vh))
		var layer: int = i % 3
		var speed: float = 0.02 + float(layer) * 0.04
		var sy: float = fmod(base_y + t_ms * speed, DrawUtil.vh)
		var brightness: float = 0.15 + float(layer) * 0.25
		var size: float = 1.0 + float(layer)
		draw_rect(Rect2(sx + gx, sy, size, size), Color(brightness, brightness, brightness))

	draw_rect(Rect2(0, 0, 2, DrawUtil.vh), Color(1, 0, 0, 0.2))
	draw_rect(Rect2(DrawUtil.vw - 2, 0, 2, DrawUtil.vh), Color(1, 0, 0, 0.2))
	draw_rect(Rect2(0, 0, DrawUtil.vw, 1), Color(1, 1, 1, 0.15))

func _draw_stage2_bg(gx: float) -> void:
	# 深海背景（上→下で暗い青から深い紺へグラデ）
	for gi: int in 16:
		var gy: float = float(gi) * 80.0
		var depth: float = float(gi) / 15.0
		var bg_color: Color = Color(0.0, 0.04 - depth * 0.03, 0.12 - depth * 0.06)
		draw_rect(Rect2(0, gy, DrawUtil.vw, 82), bg_color)

	# パースグリッド（青・vaporwave風）
	var horizon_y: float = 200.0
	var vanish_x: float = 360.0 + gx

	var line_count: int = 20
	for i: int in line_count:
		var t: float = fmod(float(i) / float(line_count) + grid_scroll / DrawUtil.vh, 1.0)
		var y: float = horizon_y + (DrawUtil.vh - horizon_y) * t * t
		var spread: float = t * 1.5
		var x1: float = vanish_x - 360.0 * spread
		var x2: float = vanish_x + 360.0 * spread
		var alpha: float = t * 0.12
		draw_line(Vector2(x1, y), Vector2(x2, y), Color(0, 0.3, 0.8, alpha), 1.0)

	for i: int in 9:
		var t: float = (float(i) - 4.0) / 4.0
		var bottom_x: float = vanish_x + t * 500.0
		draw_line(Vector2(vanish_x, horizon_y), Vector2(bottom_x, DrawUtil.vh), Color(0, 0.2, 0.6, 0.06), 1.0)

	var t_ms: float = float(Time.get_ticks_msec())

	# 海藻（画面下部に揺れるライン）
	var seaweed_seed: int = 33
	for i: int in 12:
		seaweed_seed = (seaweed_seed * 1103515245 + 12345) & 0x7FFFFFFF
		var sw_x: float = float(seaweed_seed % int(DrawUtil.vw))
		var sw_h: float = 80.0 + float(i % 4) * 40.0
		var sw_base: float = DrawUtil.vh
		var segments: int = 8
		for seg: int in segments:
			var seg_t: float = float(seg) / float(segments)
			var sway: float = sin(t_ms * 0.0015 + float(i) * 1.5 + seg_t * 2.0) * (10.0 + seg_t * 15.0)
			var sy1: float = sw_base - sw_h * seg_t
			var sy2: float = sw_base - sw_h * (seg_t + 1.0 / float(segments))
			var sx1: float = sw_x + sway
			var sx2: float = sw_x + sin(t_ms * 0.0015 + float(i) * 1.5 + (seg_t + 0.125) * 2.0) * (10.0 + (seg_t + 0.125) * 15.0)
			var sa: float = 0.08 + (1.0 - seg_t) * 0.06
			draw_line(Vector2(sx1, sy1), Vector2(sx2, sy2), Color(0, 0.3, 0.15, sa), 2.0)

	# 泡パーティクル（ゆらゆら上昇）
	var bubble_seed: int = 55
	for i: int in 40:
		bubble_seed = (bubble_seed * 1103515245 + 12345) & 0x7FFFFFFF
		var bx: float = float(bubble_seed % int(DrawUtil.vw))
		bubble_seed = (bubble_seed * 1103515245 + 12345) & 0x7FFFFFFF
		var base_y: float = float(bubble_seed % int(DrawUtil.vh))
		var bspeed: float = 0.01 + float(i % 3) * 0.015
		var by: float = fmod(base_y - t_ms * bspeed + 5000.0, DrawUtil.vh + 120.0) - 60.0
		var bx_sway: float = sin(t_ms * 0.002 + float(i) * 0.7) * 8.0
		var bsize: float = 1.5 + float(i % 4) * 1.2
		var balpha: float = 0.04 + float(i % 3) * 0.03
		# 泡の輪郭（リング）
		draw_arc(Vector2(bx + gx + bx_sway, by), bsize, 0, TAU, 8, Color(0.3, 0.6, 1.0, balpha), 1.0)
		# 泡のハイライト
		draw_rect(Rect2(bx + gx + bx_sway - 1, by - bsize + 1, 2, 2), Color(0.6, 0.8, 1.0, balpha * 0.8))

	# 光の筋（上からの光芒・コースティクス風）
	for i: int in 5:
		var ray_x: float = 100.0 + float(i) * 140.0 + sin(t_ms * 0.0008 + float(i)) * 40.0
		var ray_w: float = 20.0 + sin(t_ms * 0.001 + float(i) * 2.0) * 10.0
		var ray_a: float = 0.015 + sin(t_ms * 0.0012 + float(i) * 1.3) * 0.01
		draw_rect(Rect2(ray_x + gx, 0, ray_w, 800), Color(0.2, 0.5, 1.0, ray_a))

	# 画面端ライン（青）
	draw_rect(Rect2(0, 0, 2, DrawUtil.vh), Color(0, 0.3, 1, 0.2))
	draw_rect(Rect2(DrawUtil.vw - 2, 0, 2, DrawUtil.vh), Color(0, 0.3, 1, 0.2))
	draw_rect(Rect2(0, 0, DrawUtil.vw, 1), Color(0.3, 0.5, 1.0, 0.15))

	# CRTビネット
	for vi: int in 8:
		var va: float = (8.0 - float(vi)) / 8.0 * 0.15
		draw_rect(Rect2(0, float(vi) * 2, DrawUtil.vw, 2), Color(0, 0, 0, va))
		draw_rect(Rect2(0, DrawUtil.vh - float(vi) * 2 - 2, DrawUtil.vw, 2), Color(0, 0, 0, va))


func _draw_stage3_bg(gx: float) -> void:
	# 毒の森背景（上:暗い紫緑 → 下:深い暗緑）
	for gi: int in 16:
		var gy: float = float(gi) * 80.0
		var depth: float = float(gi) / 15.0
		var bg_color: Color = Color(0.02 - depth * 0.01, 0.06 - depth * 0.02, 0.02)
		draw_rect(Rect2(0, gy, DrawUtil.vw, 82), bg_color)

	# パースグリッド（緑・vaporwave風）
	var horizon_y: float = 200.0
	var vanish_x: float = 360.0 + gx

	var line_count: int = 20
	for i: int in line_count:
		var t: float = fmod(float(i) / float(line_count) + grid_scroll / DrawUtil.vh, 1.0)
		var y: float = horizon_y + (DrawUtil.vh - horizon_y) * t * t
		var spread: float = t * 1.5
		var x1: float = vanish_x - 360.0 * spread
		var x2: float = vanish_x + 360.0 * spread
		var alpha: float = t * 0.12
		draw_line(Vector2(x1, y), Vector2(x2, y), Color(0, 0.6, 0.2, alpha), 1.0)

	for i: int in 9:
		var t: float = (float(i) - 4.0) / 4.0
		var bottom_x: float = vanish_x + t * 500.0
		draw_line(Vector2(vanish_x, horizon_y), Vector2(bottom_x, DrawUtil.vh), Color(0, 0.5, 0.15, 0.06), 1.0)

	var t_ms: float = float(Time.get_ticks_msec())

	# 木の幹（左右に暗いシルエット）
	var trunk_seed: int = 88
	for i: int in 8:
		trunk_seed = (trunk_seed * 1103515245 + 12345) & 0x7FFFFFFF
		var tx: float
		if i < 4:
			tx = float(trunk_seed % 80) - 20.0
		else:
			tx = 660.0 + float(trunk_seed % 80)
		trunk_seed = (trunk_seed * 1103515245 + 12345) & 0x7FFFFFFF
		var tw: float = 8.0 + float(trunk_seed % 12)
		var sway: float = sin(t_ms * 0.0005 + float(i) * 2.0) * 3.0
		# 幹
		draw_rect(Rect2(tx + sway, 0, tw, DrawUtil.vh), Color(0.02, 0.04, 0.01, 0.3))
		# 枝（数本）
		for bi: int in 3:
			var by: float = 200.0 + float(bi) * 300.0 + float(i % 3) * 100.0
			var bdir: float = 1.0 if tx < 360 else -1.0
			var blen: float = 30.0 + float(bi % 2) * 20.0
			var bsway: float = sin(t_ms * 0.001 + float(i) + float(bi)) * 5.0
			draw_line(
				Vector2(tx + tw / 2.0 + sway, by),
				Vector2(tx + tw / 2.0 + sway + bdir * blen + bsway, by - 20.0),
				Color(0.02, 0.04, 0.01, 0.2), 2.0)

	# 毒霧（画面下部にゆらめく霧）
	for fi: int in 6:
		var fog_y: float = 1000.0 + float(fi) * 50.0
		var fog_sway: float = sin(t_ms * 0.0006 + float(fi) * 1.2) * 50.0
		var fog_w: float = 300.0 + float(fi % 3) * 100.0
		var fog_x: float = 100.0 + float(fi) * 100.0 + fog_sway + gx
		var fog_a: float = 0.04 + float(fi % 3) * 0.02
		draw_rect(Rect2(fog_x - fog_w / 2.0, fog_y, fog_w, 30), Color(0.1, 0.3, 0.05, fog_a))

	# 胞子パーティクル（緑の光点がゆっくり漂う）
	var spore_seed: int = 77
	for i: int in 35:
		spore_seed = (spore_seed * 1103515245 + 12345) & 0x7FFFFFFF
		var sx: float = float(spore_seed % int(DrawUtil.vw))
		spore_seed = (spore_seed * 1103515245 + 12345) & 0x7FFFFFFF
		var base_y: float = float(spore_seed % int(DrawUtil.vh))
		var sspeed: float = 0.008 + float(i % 3) * 0.01
		var sy: float = fmod(base_y - t_ms * sspeed + 5000.0, DrawUtil.vh + 120.0) - 60.0
		var ssize: float = 1.5 + float(i % 3) * 1.5
		var salpha: float = 0.06 + float(i % 4) * 0.04 + sin(t_ms * 0.002 + float(i)) * 0.03
		draw_circle(Vector2(sx + gx + sin(t_ms * 0.001 + float(i)) * 10.0, sy), ssize, Color(0.3, 1.0, 0.4, salpha))

	# 蛍（黄緑のチカチカ光る点）
	var fly_seed: int = 44
	for i: int in 15:
		fly_seed = (fly_seed * 1103515245 + 12345) & 0x7FFFFFFF
		var fx: float = float(fly_seed % int(DrawUtil.vw))
		fly_seed = (fly_seed * 1103515245 + 12345) & 0x7FFFFFFF
		var fy: float = float(fly_seed % 1000) + 100.0
		var foff: float = sin(t_ms * 0.003 + float(i) * 3.7)
		fx += sin(t_ms * 0.001 + float(i) * 2.1) * 20.0
		fy += cos(t_ms * 0.0008 + float(i) * 1.9) * 15.0
		var fa: float = maxf(0.0, foff) * 0.15
		if fa > 0.01:
			draw_circle(Vector2(fx + gx, fy), 3.0, Color(0.5, 1.0, 0.2, fa))
			draw_circle(Vector2(fx + gx, fy), 6.0, Color(0.3, 0.8, 0.1, fa * 0.3))

	# 画面端ライン（緑）
	draw_rect(Rect2(0, 0, 2, DrawUtil.vh), Color(0, 0.6, 0.2, 0.2))
	draw_rect(Rect2(DrawUtil.vw - 2, 0, 2, DrawUtil.vh), Color(0, 0.6, 0.2, 0.2))
	draw_rect(Rect2(0, 0, DrawUtil.vw, 1), Color(0.2, 0.8, 0.3, 0.15))

	# CRTビネット
	for vi: int in 8:
		var va: float = (8.0 - float(vi)) / 8.0 * 0.15
		draw_rect(Rect2(0, float(vi) * 2, DrawUtil.vw, 2), Color(0, 0, 0, va))
		draw_rect(Rect2(0, DrawUtil.vh - float(vi) * 2 - 2, DrawUtil.vw, 2), Color(0, 0, 0, va))

func _draw_stage10_bg(gx: float) -> void:
	# CHROMA CORE背景（黒基調＋虹色プリズム）
	draw_rect(Rect2(0, 0, DrawUtil.vw, DrawUtil.vh), Color(0.02, 0.02, 0.04))

	# パースグリッド（白に虹色のライン）
	var horizon_y: float = 200.0
	var vanish_x: float = 360.0 + gx
	var line_count: int = 20
	var t_ms: float = float(Time.get_ticks_msec())
	for i: int in line_count:
		var t: float = fmod(float(i) / float(line_count) + grid_scroll / DrawUtil.vh, 1.0)
		var y: float = horizon_y + (DrawUtil.vh - horizon_y) * t * t
		var spread: float = t * 1.5
		var x1: float = vanish_x - 360.0 * spread
		var x2: float = vanish_x + 360.0 * spread
		var alpha: float = t * 0.15
		var hue: float = fmod(float(i) / float(line_count) + t_ms * 0.0001, 1.0)
		var line_color: Color = Color.from_hsv(hue, 0.6, 0.9, alpha)
		draw_line(Vector2(x1, y), Vector2(x2, y), line_color, 1.0)
	for i: int in 9:
		var t: float = (float(i) - 4.0) / 4.0
		var bottom_x: float = vanish_x + t * 500.0
		var hue: float = fmod(float(i) / 9.0 + t_ms * 0.00005, 1.0)
		draw_line(Vector2(vanish_x, horizon_y), Vector2(bottom_x, DrawUtil.vh), Color.from_hsv(hue, 0.5, 0.8, 0.06), 1.0)

	# プリズム光線（中央から放射状に虹色の光）
	var prism_x: float = 360.0 + sin(t_ms * 0.0003) * 30.0
	var prism_y: float = 400.0 + cos(t_ms * 0.0002) * 20.0
	for i: int in 12:
		var angle: float = TAU / 12.0 * float(i) + t_ms * 0.0002
		var ray_len: float = 300.0 + sin(t_ms * 0.001 + float(i)) * 80.0
		var hue: float = fmod(float(i) / 12.0 + t_ms * 0.0001, 1.0)
		var end_x: float = prism_x + cos(angle) * ray_len
		var end_y: float = prism_y + sin(angle) * ray_len
		draw_line(Vector2(prism_x, prism_y), Vector2(end_x, end_y), Color.from_hsv(hue, 0.4, 0.9, 0.06), 2.0)

	# 浮遊するクロマパーティクル（虹色の光点）
	var chroma_seed: int = 101
	for i: int in 40:
		chroma_seed = (chroma_seed * 1103515245 + 12345) & 0x7FFFFFFF
		var cx: float = float(chroma_seed % int(DrawUtil.vw))
		chroma_seed = (chroma_seed * 1103515245 + 12345) & 0x7FFFFFFF
		var base_y: float = float(chroma_seed % int(DrawUtil.vh))
		var cspeed: float = 0.006 + float(i % 3) * 0.008
		var cy: float = fmod(base_y - t_ms * cspeed + 5000.0, DrawUtil.vh + 120.0) - 60.0
		cx += sin(t_ms * 0.001 + float(i) * 1.7) * 15.0
		var csize: float = 1.5 + float(i % 3) * 1.5
		var hue: float = fmod(float(i) / 40.0 + t_ms * 0.0003, 1.0)
		var calpha: float = 0.08 + float(i % 4) * 0.04
		draw_circle(Vector2(cx + gx, cy), csize, Color.from_hsv(hue, 0.6, 1.0, calpha))

	# ダイヤモンド型のキラキラ
	for i: int in 10:
		var flash_p: float = sin(t_ms * 0.004 + float(i) * 4.3)
		if flash_p > 0.85:
			var fa: float = (flash_p - 0.85) / 0.15 * 0.15
			chroma_seed = (chroma_seed * 1103515245 + 12345) & 0x7FFFFFFF
			var fx: float = float(chroma_seed % int(DrawUtil.vw))
			chroma_seed = (chroma_seed * 1103515245 + 12345) & 0x7FFFFFFF
			var fy: float = float(chroma_seed % int(DrawUtil.vh))
			var hue: float = fmod(float(i) / 10.0 + t_ms * 0.0005, 1.0)
			# ダイヤモンド形（4つの三角で構成）
			var ds: float = 4.0
			draw_line(Vector2(fx, fy - ds), Vector2(fx + ds, fy), Color.from_hsv(hue, 0.5, 1.0, fa), 1.5)
			draw_line(Vector2(fx + ds, fy), Vector2(fx, fy + ds), Color.from_hsv(hue, 0.5, 1.0, fa), 1.5)
			draw_line(Vector2(fx, fy + ds), Vector2(fx - ds, fy), Color.from_hsv(hue, 0.5, 1.0, fa), 1.5)
			draw_line(Vector2(fx - ds, fy), Vector2(fx, fy - ds), Color.from_hsv(hue, 0.5, 1.0, fa), 1.5)

	# 画面端ライン（虹色グラデ）
	var edge_hue: float = fmod(t_ms * 0.0002, 1.0)
	draw_rect(Rect2(0, 0, 2, DrawUtil.vh), Color.from_hsv(edge_hue, 0.6, 0.9, 0.2))
	draw_rect(Rect2(DrawUtil.vw - 2, 0, 2, DrawUtil.vh), Color.from_hsv(edge_hue + 0.5, 0.6, 0.9, 0.2))
	draw_rect(Rect2(0, 0, DrawUtil.vw, 1), Color(0.5, 0.5, 0.7, 0.15))

	# CRTビネット
	for vi: int in 8:
		var va: float = (8.0 - float(vi)) / 8.0 * 0.15
		draw_rect(Rect2(0, float(vi) * 2, DrawUtil.vw, 2), Color(0, 0, 0, va))
		draw_rect(Rect2(0, DrawUtil.vh - float(vi) * 2 - 2, DrawUtil.vw, 2), Color(0, 0, 0, va))

func _draw_stage9_bg(gx: float) -> void:
	# ダークマター背景（ほぼ真っ暗）
	draw_rect(Rect2(0, 0, DrawUtil.vw, DrawUtil.vh), Color(0.01, 0.01, 0.02))

	# パースグリッド（暗い灰紫・かすかに見える）
	var horizon_y: float = 200.0
	var vanish_x: float = 360.0 + gx
	var line_count: int = 20
	for i: int in line_count:
		var t: float = fmod(float(i) / float(line_count) + grid_scroll / DrawUtil.vh, 1.0)
		var y: float = horizon_y + (DrawUtil.vh - horizon_y) * t * t
		var spread: float = t * 1.5
		var x1: float = vanish_x - 360.0 * spread
		var x2: float = vanish_x + 360.0 * spread
		var alpha: float = t * 0.08
		draw_line(Vector2(x1, y), Vector2(x2, y), Color(0.4, 0.4, 0.6, alpha), 1.0)
	for i: int in 9:
		var t: float = (float(i) - 4.0) / 4.0
		var bottom_x: float = vanish_x + t * 500.0
		draw_line(Vector2(vanish_x, horizon_y), Vector2(bottom_x, DrawUtil.vh), Color(0.3, 0.3, 0.5, 0.04), 1.0)

	var t_ms: float = float(Time.get_ticks_msec())

	# ブラックホール（画面中央付近に巨大な歪み）
	var bh_x: float = 360.0 + sin(t_ms * 0.0002) * 50.0
	var bh_y: float = 500.0 + cos(t_ms * 0.00015) * 30.0
	# 降着円盤（回転するリング群）
	for ri: int in 6:
		var r: float = 60.0 + float(ri) * 30.0
		var rot: float = t_ms * 0.001 * (1.0 - float(ri) * 0.1)
		var ra: float = 0.03 - float(ri) * 0.003
		draw_arc(Vector2(bh_x, bh_y), r, rot, rot + TAU, 24, Color(0.4, 0.3, 0.6, ra), 1.5)
	# 事象の地平線（暗い円）
	draw_circle(Vector2(bh_x, bh_y), 40, Color(0, 0, 0, 0.3))
	draw_circle(Vector2(bh_x, bh_y), 25, Color(0, 0, 0, 0.5))

	# 歪む星（ブラックホールに引かれる光の筋）
	var warp_seed: int = 66
	for i: int in 20:
		warp_seed = (warp_seed * 1103515245 + 12345) & 0x7FFFFFFF
		var wx: float = float(warp_seed % int(DrawUtil.vw))
		warp_seed = (warp_seed * 1103515245 + 12345) & 0x7FFFFFFF
		var wy: float = float(warp_seed % int(DrawUtil.vh))
		var to_bh: Vector2 = Vector2(bh_x - wx, bh_y - wy)
		var dist: float = to_bh.length()
		if dist < 50 or dist > 500:
			continue
		var pull: float = 200.0 / dist
		var streak_len: float = 3.0 + pull * 15.0
		var dir: Vector2 = to_bh.normalized()
		var wa: float = 0.04 + pull * 0.06
		var end: Vector2 = Vector2(wx, wy) + dir * streak_len
		draw_line(Vector2(wx, wy), end, Color(0.5, 0.4, 0.7, wa), 1.0)

	# 暗黒パーティクル（暗い色でゆっくり渦巻く）
	var dark_seed: int = 88
	for i: int in 30:
		dark_seed = (dark_seed * 1103515245 + 12345) & 0x7FFFFFFF
		var dx: float = float(dark_seed % int(DrawUtil.vw))
		dark_seed = (dark_seed * 1103515245 + 12345) & 0x7FFFFFFF
		var base_y: float = float(dark_seed % int(DrawUtil.vh))
		var dspeed: float = 0.004 + float(i % 3) * 0.005
		var dy: float = fmod(base_y + t_ms * dspeed, DrawUtil.vh + 120.0) - 60.0
		dx += sin(t_ms * 0.001 + float(i) * 2.1) * 20.0
		var dsize: float = 1.5 + float(i % 2)
		var dalpha: float = 0.04 + float(i % 3) * 0.02
		draw_rect(Rect2(dx + gx, dy, dsize, dsize), Color(0.4, 0.35, 0.55, dalpha))

	# 時折光る粒子（ダークエネルギーの放出）
	for i: int in 8:
		var flash_p: float = sin(t_ms * 0.006 + float(i) * 5.7)
		if flash_p > 0.9:
			var fa: float = (flash_p - 0.9) / 0.1 * 0.12
			warp_seed = (warp_seed * 1103515245 + 12345) & 0x7FFFFFFF
			var fx: float = float(warp_seed % int(DrawUtil.vw))
			warp_seed = (warp_seed * 1103515245 + 12345) & 0x7FFFFFFF
			var fy: float = float(warp_seed % int(DrawUtil.vh))
			draw_circle(Vector2(fx, fy), 2.0, Color(0.6, 0.5, 0.8, fa))
			draw_circle(Vector2(fx, fy), 5.0, Color(0.4, 0.3, 0.6, fa * 0.3))

	# 画面端ライン
	draw_rect(Rect2(0, 0, 2, DrawUtil.vh), Color(0.3, 0.3, 0.5, 0.15))
	draw_rect(Rect2(DrawUtil.vw - 2, 0, 2, DrawUtil.vh), Color(0.3, 0.3, 0.5, 0.15))
	draw_rect(Rect2(0, 0, DrawUtil.vw, 1), Color(0.4, 0.4, 0.6, 0.1))

	# CRTビネット（より暗く）
	for vi: int in 10:
		var va: float = (10.0 - float(vi)) / 10.0 * 0.2
		draw_rect(Rect2(0, float(vi) * 2, DrawUtil.vw, 2), Color(0, 0, 0, va))
		draw_rect(Rect2(0, DrawUtil.vh - float(vi) * 2 - 2, DrawUtil.vw, 2), Color(0, 0, 0, va))

func _draw_stage8_bg(gx: float) -> void:
	# ネオンシティ背景（真っ暗な夜）
	draw_rect(Rect2(0, 0, DrawUtil.vw, DrawUtil.vh), Color(0.02, 0.0, 0.03))

	# パースグリッド（マゼンタ）
	var horizon_y: float = 200.0
	var vanish_x: float = 360.0 + gx
	var line_count: int = 20
	for i: int in line_count:
		var t: float = fmod(float(i) / float(line_count) + grid_scroll / DrawUtil.vh, 1.0)
		var y: float = horizon_y + (DrawUtil.vh - horizon_y) * t * t
		var spread: float = t * 1.5
		var x1: float = vanish_x - 360.0 * spread
		var x2: float = vanish_x + 360.0 * spread
		var alpha: float = t * 0.15
		draw_line(Vector2(x1, y), Vector2(x2, y), Color(1, 0, 0.8, alpha), 1.0)
	for i: int in 9:
		var t: float = (float(i) - 4.0) / 4.0
		var bottom_x: float = vanish_x + t * 500.0
		draw_line(Vector2(vanish_x, horizon_y), Vector2(bottom_x, DrawUtil.vh), Color(0.8, 0, 0.6, 0.08), 1.0)

	var t_ms: float = float(Time.get_ticks_msec())

	# ネオンビル群（左右にシルエット＋光るライン）
	var bld_seed: int = 42
	for i: int in 14:
		bld_seed = (bld_seed * 1103515245 + 12345) & 0x7FFFFFFF
		var bx: float
		if i < 7:
			bx = float(bld_seed % 120) - 30.0
		else:
			bx = 630.0 + float(bld_seed % 120)
		bld_seed = (bld_seed * 1103515245 + 12345) & 0x7FFFFFFF
		var bw: float = 20.0 + float(bld_seed % 30)
		bld_seed = (bld_seed * 1103515245 + 12345) & 0x7FFFFFFF
		var bh: float = 300.0 + float(bld_seed % 600)
		var by: float = DrawUtil.vh - bh
		# ビルシルエット
		draw_rect(Rect2(bx, by, bw, bh), Color(0.03, 0.01, 0.04, 0.5))
		# ネオンライン（ビルの縁）
		var neon_colors: Array[Color] = [Color(1, 0, 0.8), Color(0, 1, 1), Color(1, 0.2, 0.5)]
		var nc: Color = neon_colors[i % 3]
		var na: float = 0.08 + sin(t_ms * 0.003 + float(i) * 2.0) * 0.04
		draw_rect(Rect2(bx, by, bw, 2), Color(nc, na))
		draw_rect(Rect2(bx, by, 1, bh), Color(nc, na * 0.5))
		draw_rect(Rect2(bx + bw - 1, by, 1, bh), Color(nc, na * 0.5))
		# 窓の光（点々）
		for wi: int in int(bh / 40.0):
			var wy: float = by + 20.0 + float(wi) * 40.0
			var wa: float = 0.04 + sin(t_ms * 0.005 + float(i) + float(wi) * 1.3) * 0.03
			if wa > 0.03:
				draw_rect(Rect2(bx + 4, wy, 4, 3), Color(nc, wa))
				draw_rect(Rect2(bx + bw - 8, wy, 4, 3), Color(nc, wa))

	# ネオンサイン（浮遊する光の看板）
	for si: int in 4:
		var sign_x: float = 150.0 + float(si) * 140.0 + sin(t_ms * 0.0004 + float(si) * 1.5) * 30.0
		var sign_y: float = 250.0 + float(si) * 200.0
		var sign_w: float = 40.0 + float(si % 2) * 20.0
		var sign_h: float = 8.0
		var sc: Color = Color(1, 0, 0.8) if si % 2 == 0 else Color(0, 1, 1)
		var sa: float = 0.06 + sin(t_ms * 0.004 + float(si) * 3.0) * 0.03
		draw_rect(Rect2(sign_x, sign_y, sign_w, sign_h), Color(sc, sa))
		# グロー
		draw_rect(Rect2(sign_x - 3, sign_y - 3, sign_w + 6, sign_h + 6), Color(sc, sa * 0.3))

	# ネオンパーティクル（マゼンタとシアン交互）
	var neon_seed: int = 99
	for i: int in 35:
		neon_seed = (neon_seed * 1103515245 + 12345) & 0x7FFFFFFF
		var nx: float = float(neon_seed % int(DrawUtil.vw))
		neon_seed = (neon_seed * 1103515245 + 12345) & 0x7FFFFFFF
		var base_y: float = float(neon_seed % int(DrawUtil.vh))
		var nspeed: float = 0.008 + float(i % 3) * 0.006
		var ny: float = fmod(base_y + t_ms * nspeed, DrawUtil.vh + 120.0) - 60.0
		nx += sin(t_ms * 0.002 + float(i) * 1.9) * 10.0
		var nsize: float = 1.5 + float(i % 2)
		var nalpha: float = 0.06 + float(i % 3) * 0.03
		var pc: Color = Color(1, 0, 0.8, nalpha) if i % 2 == 0 else Color(0, 1, 1, nalpha)
		draw_rect(Rect2(nx + gx, ny, nsize, nsize), pc)

	# 画面端ライン
	draw_rect(Rect2(0, 0, 2, DrawUtil.vh), Color(1, 0, 0.8, 0.25))
	draw_rect(Rect2(DrawUtil.vw - 2, 0, 2, DrawUtil.vh), Color(0, 1, 1, 0.25))
	draw_rect(Rect2(0, 0, DrawUtil.vw, 1), Color(1, 0, 0.8, 0.15))

	# CRTビネット
	for vi: int in 8:
		var va: float = (8.0 - float(vi)) / 8.0 * 0.18
		draw_rect(Rect2(0, float(vi) * 2, DrawUtil.vw, 2), Color(0, 0, 0, va))
		draw_rect(Rect2(0, DrawUtil.vh - float(vi) * 2 - 2, DrawUtil.vw, 2), Color(0, 0, 0, va))

func _draw_stage7_bg(gx: float) -> void:
	# 紅蓮の太陽背景（暗い赤黒→深紅）
	for gi: int in 16:
		var gy: float = float(gi) * 80.0
		var depth: float = float(gi) / 15.0
		var bg_color: Color = Color(0.08 - depth * 0.03, 0.01, 0.0)
		draw_rect(Rect2(0, gy, DrawUtil.vw, 82), bg_color)

	# パースグリッド（オレンジ赤）
	var horizon_y: float = 200.0
	var vanish_x: float = 360.0 + gx
	var line_count: int = 20
	for i: int in line_count:
		var t: float = fmod(float(i) / float(line_count) + grid_scroll / DrawUtil.vh, 1.0)
		var y: float = horizon_y + (DrawUtil.vh - horizon_y) * t * t
		var spread: float = t * 1.5
		var x1: float = vanish_x - 360.0 * spread
		var x2: float = vanish_x + 360.0 * spread
		var alpha: float = t * 0.12
		draw_line(Vector2(x1, y), Vector2(x2, y), Color(1, 0.3, 0.1, alpha), 1.0)
	for i: int in 9:
		var t: float = (float(i) - 4.0) / 4.0
		var bottom_x: float = vanish_x + t * 500.0
		draw_line(Vector2(vanish_x, horizon_y), Vector2(bottom_x, DrawUtil.vh), Color(0.8, 0.2, 0.05, 0.06), 1.0)

	var t_ms: float = float(Time.get_ticks_msec())

	# 巨大な太陽（背景上部に円＋揺らめくコロナ）
	var sun_x: float = 360.0 + sin(t_ms * 0.0002) * 30.0
	var sun_y: float = 150.0
	# コロナ（外側の揺らぎ）
	for ci: int in 16:
		var angle: float = TAU / 16.0 * float(ci) + t_ms * 0.0005
		var flare_len: float = 80.0 + sin(t_ms * 0.003 + float(ci) * 1.5) * 30.0
		var fa: float = 0.03 + sin(t_ms * 0.004 + float(ci)) * 0.015
		var p1: Vector2 = Vector2(sun_x + cos(angle) * 50, sun_y + sin(angle) * 50)
		var p2: Vector2 = Vector2(sun_x + cos(angle) * flare_len, sun_y + sin(angle) * flare_len)
		draw_line(p1, p2, Color(1, 0.5, 0.1, fa), 2.0)
	# 太陽本体
	draw_circle(Vector2(sun_x, sun_y), 50, Color(1, 0.3, 0.05, 0.06))
	draw_circle(Vector2(sun_x, sun_y), 35, Color(1, 0.4, 0.1, 0.08))
	draw_circle(Vector2(sun_x, sun_y), 20, Color(1, 0.6, 0.2, 0.1))

	# 溶岩の川（画面下部を横に流れる）
	for li: int in 4:
		var lava_y: float = 1050.0 + float(li) * 55.0
		var lava_sway: float = sin(t_ms * 0.0008 + float(li) * 1.5) * 30.0
		draw_rect(Rect2(0, lava_y + lava_sway, DrawUtil.vw, 8), Color(1, 0.3, 0, 0.06))
		draw_rect(Rect2(0, lava_y + lava_sway + 2, DrawUtil.vw, 4), Color(1, 0.5, 0.1, 0.04))

	# 火の粉パーティクル（上昇）
	var ember_seed: int = 55
	for i: int in 40:
		ember_seed = (ember_seed * 1103515245 + 12345) & 0x7FFFFFFF
		var ex: float = float(ember_seed % int(DrawUtil.vw))
		ember_seed = (ember_seed * 1103515245 + 12345) & 0x7FFFFFFF
		var base_y: float = float(ember_seed % int(DrawUtil.vh))
		var espeed: float = 0.015 + float(i % 3) * 0.012
		var ey: float = fmod(base_y - t_ms * espeed + 6000.0, DrawUtil.vh + 120.0) - 60.0
		ex += sin(t_ms * 0.002 + float(i) * 2.3) * 12.0
		var esize: float = 1.0 + float(i % 3)
		var ealpha: float = 0.06 + float(i % 3) * 0.03
		var ec: Color = Color(1, 0.5, 0.1, ealpha) if i % 2 == 0 else Color(1, 0.2, 0, ealpha)
		draw_rect(Rect2(ex + gx, ey, esize, esize), ec)

	# 画面端ライン
	draw_rect(Rect2(0, 0, 2, DrawUtil.vh), Color(1, 0.2, 0, 0.2))
	draw_rect(Rect2(DrawUtil.vw - 2, 0, 2, DrawUtil.vh), Color(1, 0.2, 0, 0.2))
	draw_rect(Rect2(0, 0, DrawUtil.vw, 1), Color(1, 0.4, 0.1, 0.15))

	# CRTビネット
	for vi: int in 8:
		var va: float = (8.0 - float(vi)) / 8.0 * 0.18
		draw_rect(Rect2(0, float(vi) * 2, DrawUtil.vw, 2), Color(0, 0, 0, va))
		draw_rect(Rect2(0, DrawUtil.vh - float(vi) * 2 - 2, DrawUtil.vw, 2), Color(0, 0, 0, va))

func _draw_stage6_bg(gx: float) -> void:
	# 氷結コア背景（深い青白）
	for gi: int in 16:
		var gy: float = float(gi) * 80.0
		var depth: float = float(gi) / 15.0
		var bg_color: Color = Color(0.02 + depth * 0.01, 0.04 + depth * 0.02, 0.08 + depth * 0.03)
		draw_rect(Rect2(0, gy, DrawUtil.vw, 82), bg_color)

	# パースグリッド（水色）
	var horizon_y: float = 200.0
	var vanish_x: float = 360.0 + gx
	var line_count: int = 20
	for i: int in line_count:
		var t: float = fmod(float(i) / float(line_count) + grid_scroll / DrawUtil.vh, 1.0)
		var y: float = horizon_y + (DrawUtil.vh - horizon_y) * t * t
		var spread: float = t * 1.5
		var x1: float = vanish_x - 360.0 * spread
		var x2: float = vanish_x + 360.0 * spread
		var alpha: float = t * 0.12
		draw_line(Vector2(x1, y), Vector2(x2, y), Color(0.5, 0.9, 1.0, alpha), 1.0)
	for i: int in 9:
		var t: float = (float(i) - 4.0) / 4.0
		var bottom_x: float = vanish_x + t * 500.0
		draw_line(Vector2(vanish_x, horizon_y), Vector2(bottom_x, DrawUtil.vh), Color(0.3, 0.7, 0.9, 0.06), 1.0)

	var t_ms: float = float(Time.get_ticks_msec())

	# 氷柱（上から垂れる鍾乳石風）
	var icicle_seed: int = 44
	for i: int in 10:
		icicle_seed = (icicle_seed * 1103515245 + 12345) & 0x7FFFFFFF
		var ix: float = float(icicle_seed % int(DrawUtil.vw))
		icicle_seed = (icicle_seed * 1103515245 + 12345) & 0x7FFFFFFF
		var ih: float = 60.0 + float(icicle_seed % 80)
		var iw: float = 4.0 + float(i % 3) * 3.0
		var ia: float = 0.08 + float(i % 3) * 0.04
		# 三角形の氷柱
		draw_rect(Rect2(ix - iw / 2.0, 0, iw, ih * 0.6), Color(0.5, 0.85, 1.0, ia))
		draw_rect(Rect2(ix - iw / 4.0, ih * 0.6, iw / 2.0, ih * 0.3), Color(0.6, 0.9, 1.0, ia * 0.8))
		draw_rect(Rect2(ix - 1, ih * 0.9, 2, ih * 0.1), Color(0.7, 0.95, 1.0, ia * 0.6))

	# 氷の結晶パーティクル（ゆっくり降る）
	var crystal_seed: int = 77
	for i: int in 35:
		crystal_seed = (crystal_seed * 1103515245 + 12345) & 0x7FFFFFFF
		var cx: float = float(crystal_seed % int(DrawUtil.vw))
		crystal_seed = (crystal_seed * 1103515245 + 12345) & 0x7FFFFFFF
		var base_y: float = float(crystal_seed % int(DrawUtil.vh))
		var cspeed: float = 0.006 + float(i % 3) * 0.008
		var cy: float = fmod(base_y + t_ms * cspeed, DrawUtil.vh + 120.0) - 60.0
		cx += sin(t_ms * 0.001 + float(i) * 1.7) * 15.0
		var csize: float = 1.5 + float(i % 3)
		var calpha: float = 0.06 + float(i % 3) * 0.03
		# ダイヤ形（十字）
		draw_rect(Rect2(cx - 1, cy - csize, 2, csize * 2), Color(0.6, 0.95, 1.0, calpha))
		draw_rect(Rect2(cx - csize, cy - 1, csize * 2, 2), Color(0.6, 0.95, 1.0, calpha))

	# 凍結ひび割れ（画面下部）
	var crack_seed: int = 33
	for i: int in 8:
		crack_seed = (crack_seed * 1103515245 + 12345) & 0x7FFFFFFF
		var crx: float = float(crack_seed % int(DrawUtil.vw))
		var cry: float = 1100.0 + float(i % 3) * 60.0
		var ca: float = 0.06 + float(i % 2) * 0.03
		crack_seed = (crack_seed * 1103515245 + 12345) & 0x7FFFFFFF
		var dx: float = float(crack_seed % 60) - 30.0
		draw_line(Vector2(crx, cry), Vector2(crx + dx, cry - 40), Color(0.5, 0.9, 1.0, ca), 1.0)
		draw_line(Vector2(crx + dx, cry - 40), Vector2(crx + dx * 1.5, cry - 70), Color(0.4, 0.8, 1.0, ca * 0.7), 1.0)

	# 光の反射（キラキラ）
	var sparkle_seed: int = 111
	for i: int in 10:
		sparkle_seed = (sparkle_seed * 1103515245 + 12345) & 0x7FFFFFFF
		var spx: float = float(sparkle_seed % int(DrawUtil.vw))
		sparkle_seed = (sparkle_seed * 1103515245 + 12345) & 0x7FFFFFFF
		var spy: float = float(sparkle_seed % int(DrawUtil.vh))
		var sparkle_phase: float = sin(t_ms * 0.005 + float(i) * 5.3)
		var spa: float = maxf(0.0, sparkle_phase) * 0.18
		if spa > 0.02:
			draw_rect(Rect2(spx - 1, spy - 2, 2, 4), Color(0.8, 0.95, 1.0, spa))
			draw_rect(Rect2(spx - 2, spy - 1, 4, 2), Color(0.8, 0.95, 1.0, spa))

	# 画面端ライン
	draw_rect(Rect2(0, 0, 2, DrawUtil.vh), Color(0.3, 0.7, 0.9, 0.2))
	draw_rect(Rect2(DrawUtil.vw - 2, 0, 2, DrawUtil.vh), Color(0.3, 0.7, 0.9, 0.2))
	draw_rect(Rect2(0, 0, DrawUtil.vw, 1), Color(0.5, 0.9, 1.0, 0.15))

	# CRTビネット
	for vi: int in 8:
		var va: float = (8.0 - float(vi)) / 8.0 * 0.15
		draw_rect(Rect2(0, float(vi) * 2, DrawUtil.vw, 2), Color(0, 0, 0, va))
		draw_rect(Rect2(0, DrawUtil.vh - float(vi) * 2 - 2, DrawUtil.vw, 2), Color(0, 0, 0, va))

func _draw_stage5_bg(gx: float) -> void:
	# ヴォイドストーム背景（深い紫黒）
	for gi: int in 16:
		var gy: float = float(gi) * 80.0
		var depth: float = float(gi) / 15.0
		var bg_color: Color = Color(0.03 + depth * 0.01, 0.0, 0.05 + depth * 0.02)
		draw_rect(Rect2(0, gy, DrawUtil.vw, 82), bg_color)

	# パースグリッド（紫・vaporwave風）
	var horizon_y: float = 200.0
	var vanish_x: float = 360.0 + gx

	var line_count: int = 20
	for i: int in line_count:
		var t: float = fmod(float(i) / float(line_count) + grid_scroll / DrawUtil.vh, 1.0)
		var y: float = horizon_y + (DrawUtil.vh - horizon_y) * t * t
		var spread: float = t * 1.5
		var x1: float = vanish_x - 360.0 * spread
		var x2: float = vanish_x + 360.0 * spread
		var alpha: float = t * 0.12
		draw_line(Vector2(x1, y), Vector2(x2, y), Color(0.7, 0.2, 1.0, alpha), 1.0)

	for i: int in 9:
		var t: float = (float(i) - 4.0) / 4.0
		var bottom_x: float = vanish_x + t * 500.0
		draw_line(Vector2(vanish_x, horizon_y), Vector2(bottom_x, DrawUtil.vh), Color(0.5, 0.1, 0.8, 0.06), 1.0)

	var t_ms: float = float(Time.get_ticks_msec())

	# 渦巻く虚空の嵐（回転する紫のライン群）
	var storm_cx: float = 360.0 + sin(t_ms * 0.0003) * 100.0
	var storm_cy: float = 400.0 + cos(t_ms * 0.0004) * 80.0
	for si: int in 12:
		var angle: float = TAU / 12.0 * float(si) + t_ms * 0.001
		var arm_len: float = 200.0 + sin(t_ms * 0.002 + float(si)) * 60.0
		var sa: float = 0.04 + sin(t_ms * 0.003 + float(si) * 1.5) * 0.02
		var start_p: Vector2 = Vector2(storm_cx + cos(angle) * 30, storm_cy + sin(angle) * 30)
		var end_p: Vector2 = Vector2(storm_cx + cos(angle + 0.8) * arm_len, storm_cy + sin(angle + 0.8) * arm_len * 0.6)
		draw_line(start_p, end_p, Color(0.6, 0.15, 0.9, sa), 1.5)

	# 稲妻エフェクト（ランダムに瞬く紫の線）
	var lightning_seed: int = 55
	for i: int in 6:
		lightning_seed = (lightning_seed * 1103515245 + 12345) & 0x7FFFFFFF
		var lx: float = float(lightning_seed % int(DrawUtil.vw))
		var flash_phase: float = sin(t_ms * 0.005 + float(i) * 7.3)
		if flash_phase > 0.85:
			var la: float = (flash_phase - 0.85) / 0.15 * 0.25
			var ly1: float = 0.0
			var ly2: float = 400.0 + float(i % 3) * 200.0
			# ジグザグ
			var prev_x: float = lx
			var prev_y: float = ly1
			var seg_count: int = 6
			for seg: int in seg_count:
				var next_y: float = ly1 + (ly2 - ly1) * float(seg + 1) / float(seg_count)
				lightning_seed = (lightning_seed * 1103515245 + 12345) & 0x7FFFFFFF
				var next_x: float = lx + float(lightning_seed % 60) - 30.0
				draw_line(Vector2(prev_x, prev_y), Vector2(next_x, next_y), Color(0.8, 0.4, 1.0, la), 1.5)
				draw_line(Vector2(prev_x, prev_y), Vector2(next_x, next_y), Color(0.5, 0.1, 0.8, la * 0.3), 4.0)
				prev_x = next_x
				prev_y = next_y

	# 虚空パーティクル（紫の光点が渦を巻く）
	var void_seed: int = 88
	for i: int in 40:
		void_seed = (void_seed * 1103515245 + 12345) & 0x7FFFFFFF
		var vx: float = float(void_seed % int(DrawUtil.vw))
		void_seed = (void_seed * 1103515245 + 12345) & 0x7FFFFFFF
		var base_y: float = float(void_seed % int(DrawUtil.vh))
		var vspeed: float = 0.005 + float(i % 4) * 0.008
		var vy: float = fmod(base_y + t_ms * vspeed, DrawUtil.vh + 120.0) - 60.0
		vx += sin(t_ms * 0.0015 + float(i) * 1.3) * 25.0
		var vsize: float = 1.0 + float(i % 3) * 1.0
		var valpha: float = 0.05 + float(i % 3) * 0.03
		var vc: Color = Color(0.7, 0.3, 1.0, valpha) if i % 2 == 0 else Color(0.4, 0.1, 0.8, valpha)
		draw_circle(Vector2(vx + gx, vy), vsize, vc)

	# 歪みリング（虚空の裂け目）
	for ri: int in 3:
		var rx: float = 180.0 + float(ri) * 180.0 + sin(t_ms * 0.0006 + float(ri) * 2.0) * 60.0
		var ry: float = 300.0 + float(ri) * 250.0 + cos(t_ms * 0.0005 + float(ri)) * 40.0
		var rr: float = 30.0 + sin(t_ms * 0.002 + float(ri) * 3.0) * 15.0
		var ra: float = 0.04 + sin(t_ms * 0.003 + float(ri) * 1.7) * 0.02
		draw_arc(Vector2(rx, ry), rr, 0, TAU, 16, Color(0.7, 0.2, 1.0, ra), 1.5)
		draw_arc(Vector2(rx, ry), rr * 1.5, 0, TAU, 16, Color(0.5, 0.1, 0.8, ra * 0.4), 1.0)

	# 画面端ライン（紫）
	draw_rect(Rect2(0, 0, 2, DrawUtil.vh), Color(0.5, 0.1, 0.8, 0.2))
	draw_rect(Rect2(DrawUtil.vw - 2, 0, 2, DrawUtil.vh), Color(0.5, 0.1, 0.8, 0.2))
	draw_rect(Rect2(0, 0, DrawUtil.vw, 1), Color(0.7, 0.3, 1.0, 0.15))

	# CRTビネット
	for vi: int in 8:
		var va: float = (8.0 - float(vi)) / 8.0 * 0.18
		draw_rect(Rect2(0, float(vi) * 2, DrawUtil.vw, 2), Color(0, 0, 0, va))
		draw_rect(Rect2(0, DrawUtil.vh - float(vi) * 2 - 2, DrawUtil.vw, 2), Color(0, 0, 0, va))

func _draw_stage4_bg(gx: float) -> void:
	# 黄金遺跡背景（暗い砂色→深い茶）
	for gi: int in 16:
		var gy: float = float(gi) * 80.0
		var depth: float = float(gi) / 15.0
		var bg_color: Color = Color(0.06 - depth * 0.02, 0.04 - depth * 0.02, 0.01)
		draw_rect(Rect2(0, gy, DrawUtil.vw, 82), bg_color)

	# パースグリッド（金色・vaporwave風）
	var horizon_y: float = 200.0
	var vanish_x: float = 360.0 + gx

	var line_count: int = 20
	for i: int in line_count:
		var t: float = fmod(float(i) / float(line_count) + grid_scroll / DrawUtil.vh, 1.0)
		var y: float = horizon_y + (DrawUtil.vh - horizon_y) * t * t
		var spread: float = t * 1.5
		var x1: float = vanish_x - 360.0 * spread
		var x2: float = vanish_x + 360.0 * spread
		var alpha: float = t * 0.12
		draw_line(Vector2(x1, y), Vector2(x2, y), Color(1, 0.8, 0, alpha), 1.0)

	for i: int in 9:
		var t: float = (float(i) - 4.0) / 4.0
		var bottom_x: float = vanish_x + t * 500.0
		draw_line(Vector2(vanish_x, horizon_y), Vector2(bottom_x, DrawUtil.vh), Color(0.8, 0.6, 0, 0.06), 1.0)

	var t_ms: float = float(Time.get_ticks_msec())

	# 石柱シルエット（左右に遺跡の柱）
	var pillar_positions: Array[float] = [-10.0, 60.0, 640.0, 710.0]
	for pi: int in pillar_positions.size():
		var px: float = pillar_positions[pi]
		var pw: float = 30.0 + float(pi % 2) * 15.0
		# 柱本体
		draw_rect(Rect2(px, 100, pw, 1180), Color(0.06, 0.04, 0.02, 0.4))
		# 柱頭の装飾
		draw_rect(Rect2(px - 5, 100, pw + 10, 15), Color(0.08, 0.06, 0.02, 0.35))
		draw_rect(Rect2(px - 3, 115, pw + 6, 8), Color(0.07, 0.05, 0.02, 0.3))
		# ひび割れライン
		for ci: int in 3:
			var cy: float = 300.0 + float(ci) * 300.0 + float(pi) * 80.0
			draw_line(Vector2(px + pw * 0.3, cy), Vector2(px + pw * 0.7, cy + 40), Color(0.03, 0.02, 0.01, 0.3), 1.0)

	# ヒエログリフ的なドット模様（柱の上に薄く）
	var hiero_seed: int = 123
	for i: int in 20:
		hiero_seed = (hiero_seed * 1103515245 + 12345) & 0x7FFFFFFF
		var hx: float
		if i < 10:
			hx = 5.0 + float(hiero_seed % 70)
		else:
			hx = 645.0 + float(hiero_seed % 70)
		hiero_seed = (hiero_seed * 1103515245 + 12345) & 0x7FFFFFFF
		var hy: float = 200.0 + float(hiero_seed % 900)
		var ha: float = 0.06 + sin(t_ms * 0.001 + float(i)) * 0.03
		# 小さなシンボル（2x3ドット）
		draw_rect(Rect2(hx, hy, 4, 6), Color(1, 0.8, 0.2, ha))
		draw_rect(Rect2(hx + 2, hy + 2, 4, 4), Color(1, 0.7, 0.1, ha * 0.7))

	# 砂塵パーティクル（横に流れる）
	var dust_seed: int = 66
	for i: int in 40:
		dust_seed = (dust_seed * 1103515245 + 12345) & 0x7FFFFFFF
		var dx: float = float(dust_seed % int(DrawUtil.vw))
		dust_seed = (dust_seed * 1103515245 + 12345) & 0x7FFFFFFF
		var base_y: float = float(dust_seed % int(DrawUtil.vh))
		var dspeed: float = 0.02 + float(i % 3) * 0.015
		var dy: float = base_y + sin(t_ms * 0.001 + float(i)) * 30.0
		dx = fmod(dx + t_ms * dspeed + 3000.0, 800.0) - 40.0
		var dsize: float = 1.0 + float(i % 3)
		var dalpha: float = 0.04 + float(i % 3) * 0.02
		draw_rect(Rect2(dx + gx, dy, dsize, dsize), Color(1, 0.85, 0.5, dalpha))

	# 金色の光の粒（キラキラ）
	var sparkle_seed: int = 99
	for i: int in 12:
		sparkle_seed = (sparkle_seed * 1103515245 + 12345) & 0x7FFFFFFF
		var spx: float = float(sparkle_seed % int(DrawUtil.vw))
		sparkle_seed = (sparkle_seed * 1103515245 + 12345) & 0x7FFFFFFF
		var spy: float = float(sparkle_seed % int(DrawUtil.vh))
		var sparkle_phase: float = sin(t_ms * 0.004 + float(i) * 4.1)
		var spa: float = maxf(0.0, sparkle_phase) * 0.2
		if spa > 0.02:
			draw_rect(Rect2(spx - 1, spy - 3, 2, 6), Color(1, 0.9, 0.4, spa))
			draw_rect(Rect2(spx - 3, spy - 1, 6, 2), Color(1, 0.9, 0.4, spa))

	# 画面端ライン（金色）
	draw_rect(Rect2(0, 0, 2, DrawUtil.vh), Color(0.8, 0.6, 0, 0.2))
	draw_rect(Rect2(DrawUtil.vw - 2, 0, 2, DrawUtil.vh), Color(0.8, 0.6, 0, 0.2))
	draw_rect(Rect2(0, 0, DrawUtil.vw, 1), Color(1, 0.8, 0.3, 0.15))

	# CRTビネット
	for vi: int in 8:
		var va: float = (8.0 - float(vi)) / 8.0 * 0.15
		draw_rect(Rect2(0, float(vi) * 2, DrawUtil.vw, 2), Color(0, 0, 0, va))
		draw_rect(Rect2(0, DrawUtil.vh - float(vi) * 2 - 2, DrawUtil.vw, 2), Color(0, 0, 0, va))

func _draw_perspective_grid(gx: float) -> void:
	var horizon_y: float = 200.0
	var vanish_x: float = 360.0 + gx

	# 横線（パース付き・白）
	var line_count: int = 20
	for i: int in line_count:
		var t: float = fmod(float(i) / float(line_count) + grid_scroll / DrawUtil.vh, 1.0)
		var y: float = horizon_y + (DrawUtil.vh - horizon_y) * t * t
		var spread: float = t * 1.5
		var x1: float = vanish_x - 360.0 * spread
		var x2: float = vanish_x + 360.0 * spread
		var alpha: float = t * 0.15
		draw_line(Vector2(x1, y), Vector2(x2, y), Color(1, 1, 1, alpha), 1.0)

	# 縦線（消失点から放射）
	for i: int in 9:
		var t: float = (float(i) - 4.0) / 4.0
		var bottom_x: float = vanish_x + t * 500.0
		draw_line(Vector2(vanish_x, horizon_y), Vector2(bottom_x, DrawUtil.vh), Color(1, 1, 1, 0.08), 1.0)

func _unhandled_input(event: InputEvent) -> void:
	if paused_for_levelup and not event is InputEventMouseButton:
		if event is InputEventKey:
			var key: InputEventKey = event as InputEventKey
			var keycode: int = key.keycode if key.keycode != KEY_NONE else key.physical_keycode
			if key.pressed and not key.echo and keycode in [KEY_1, KEY_2, KEY_3]:
				var choice_index: int = 0
				match keycode:
					KEY_1:
						choice_index = 0
					KEY_2:
						choice_index = 1
					KEY_3:
						choice_index = 2
				selected_levelup_index = choice_index
				_select_levelup_choice(choice_index)
				get_viewport().set_input_as_handled()
				return
		var levelup_direction: Vector2i = InputUtil.direction(event)
		if event is InputEventJoypadMotion and levelup_direction != Vector2i.ZERO:
			if _stick_nav_cooldown > 0.0:
				return
			_stick_nav_cooldown = 0.15
		if levelup_direction.x < 0:
			selected_levelup_index = maxi(0, selected_levelup_index - 1)
		elif levelup_direction.x > 0:
			selected_levelup_index = mini(levelup_choices.size() - 1, selected_levelup_index + 1)
		elif levelup_direction.y > 0 and not levelup_shuffled:
			selected_levelup_index = -1
		elif levelup_direction.y < 0:
			selected_levelup_index = clampi(selected_levelup_index, 0, maxi(levelup_choices.size() - 1, 0))
		elif InputUtil.is_confirm(event):
			if selected_levelup_index == -1 and not levelup_shuffled:
				SfxManager.play_button()
				levelup_shuffled = true
				_reshuffle_levelup_choices()
				selected_levelup_index = 0
			else:
				_select_levelup_choice(selected_levelup_index)
		get_viewport().set_input_as_handled()
		return
	if stage_cleared and not event is InputEventMouseButton:
		_handle_end_menu_input(event, false)
		get_viewport().set_input_as_handled()
		return
	if game_over and not event is InputEventMouseButton:
		_handle_end_menu_input(event, true)
		get_viewport().set_input_as_handled()
		return
	if paused_for_levelup and event is InputEventMouseButton:
		var mb: InputEventMouseButton = event as InputEventMouseButton
		if mb.pressed:
			# Check which card was tapped
			var card_count: int = levelup_choices.size()
			var card_w: float = 180.0
			var card_h: float = 220.0
			var gap: float = 20.0
			var total_w: float = float(card_count) * card_w + float(card_count - 1) * gap
			var start_x: float = 360.0 - total_w / 2.0
			var card_y: float = 500.0
			# シャッフルボタン（カードの下）
			if not levelup_shuffled:
				var shuffle_x: float = 260.0
				var shuffle_y: float = 740.0
				var shuffle_w: float = 200.0
				var shuffle_h: float = 50.0
				if mb.position.x >= shuffle_x and mb.position.x <= shuffle_x + shuffle_w and mb.position.y >= shuffle_y and mb.position.y <= shuffle_y + shuffle_h:
					SfxManager.play_button()
					levelup_shuffled = true
					_reshuffle_levelup_choices()
					selected_levelup_index = 0
					get_viewport().set_input_as_handled()
					return
			for ci: int in card_count:
				var cx: float = start_x + float(ci) * (card_w + gap)
				if mb.position.x >= cx and mb.position.x <= cx + card_w and mb.position.y >= card_y and mb.position.y <= card_y + card_h:
					_select_levelup_choice(ci)
					break
			get_viewport().set_input_as_handled()
			return
	if stage_cleared and event is InputEventMouseButton:
		var mb_sc: InputEventMouseButton = event as InputEventMouseButton
		if mb_sc.pressed:
			# CONTINUE ボタン
			if mb_sc.position.x >= 160 and mb_sc.position.x <= 560 and mb_sc.position.y >= 600 and mb_sc.position.y <= 660:
				SfxManager.play_button()
				stage_cleared = false
				get_tree().paused = false
				stage_manager.is_running = true
				BgmManager.play_stage_bgm()
				return
			# QUIT ボタン
			if mb_sc.position.x >= 160 and mb_sc.position.x <= 560 and mb_sc.position.y >= 680 and mb_sc.position.y <= 740:
				SfxManager.play_back()
				_quit_to_title()
				return
		get_viewport().set_input_as_handled()
		return
	if game_over and event is InputEventMouseButton:
		var mb: InputEventMouseButton = event as InputEventMouseButton
		if mb.pressed:
			# CONTINUE ボタン
			if not ui_node.continue_used:
				if mb.position.x >= 110 and mb.position.x <= 610 and mb.position.y >= 580 and mb.position.y <= 670:
					SfxManager.play_button()
					ui_node.continue_used = true
					_continue_game()
					return
			# QUIT ボタン
			if mb.position.x >= 110 and mb.position.x <= 610 and mb.position.y >= 700 and mb.position.y <= 790:
				SfxManager.play_back()
				_quit_to_title()
				return

func _handle_end_menu_input(event: InputEvent, is_game_over: bool) -> void:
	if is_game_over and ui_node.continue_used:
		end_menu_focus_quit = true
	var direction: Vector2i = InputUtil.direction(event)
	if event is InputEventJoypadMotion and direction != Vector2i.ZERO:
		if _stick_nav_cooldown > 0.0:
			return
		_stick_nav_cooldown = 0.15
	if direction.y != 0:
		if not is_game_over or not ui_node.continue_used:
			end_menu_focus_quit = direction.y > 0
	elif InputUtil.is_confirm(event):
		if end_menu_focus_quit or (is_game_over and ui_node.continue_used):
			SfxManager.play_back()
			_quit_to_title()
		elif is_game_over:
			SfxManager.play_button()
			ui_node.continue_used = true
			_continue_game()
		else:
			SfxManager.play_button()
			stage_cleared = false
			get_tree().paused = false
			stage_manager.is_running = true
			BgmManager.play_stage_bgm()

func _select_levelup_choice(index: int) -> void:
	if index < 0 or index >= levelup_choices.size():
		return
	SfxManager.play_button()
	_apply_skill(levelup_choices[index])
	paused_for_levelup = false
	get_tree().paused = false
	levelup_choices = []

func _quit_to_title() -> void:
	BgmManager.stop_bgm()
	get_tree().paused = false
	get_tree().change_scene_to_file("res://scenes/title.tscn")

# === Stage Manager callbacks ===

func _on_wave_spawn(data: Dictionary) -> void:
	var count: int = data.get("count", 3)
	var formation: String = data.get("formation", "line")
	var enter_from: String = data.get("enter_from", "top")
	var positions: Array[Vector2] = _get_formation_positions(count, formation, enter_from)
	var target_positions: Array[Vector2] = _get_target_positions(count, formation, enter_from)
	# ポジション数に合わせてクランプ（escortなど最大3体）
	count = mini(count, mini(positions.size(), target_positions.size()))
	# 既存の敵＋今回のウェーブ内で重ならないようにターゲット位置を補正
	target_positions = _separate_targets(target_positions)

	for i: int in count:
		var enemy_node: Area2D = Area2D.new()
		enemy_node.set_script(load("res://scripts/enemy_base.gd"))
		enemy_node.position = positions[i]

		var shape: CollisionShape2D = CollisionShape2D.new()
		var circle: CircleShape2D = CircleShape2D.new()
		circle.radius = 20.0
		shape.shape = circle
		enemy_node.add_child(shape)

		# ステージ別敵タイプ
		if GameData.stage == 11:
			if data.get("is_midboss", false):
				enemy_node.enemy_type = randi() % 10
			else:
				enemy_node.enemy_type = randi() % 10
			enemy_node.enemy_color = Color.from_hsv(randf(), 0.9, 1.0)
		elif GameData.stage == 10:
			if data.get("is_midboss", false):
				enemy_node.enemy_type = 9
			else:
				# All enemy types equally distributed
				enemy_node.enemy_type = randi() % 10
			enemy_node.enemy_color = Color(0.95, 0.95, 1.0)
		elif GameData.stage == 9:
			if data.get("is_midboss", false):
				enemy_node.enemy_type = 8
			else:
				var roll: float = randf()
				if roll < 0.30:
					enemy_node.enemy_type = 8
				elif roll < 0.42:
					enemy_node.enemy_type = 7
				elif roll < 0.54:
					enemy_node.enemy_type = 6
				elif roll < 0.64:
					enemy_node.enemy_type = 5
				elif roll < 0.74:
					enemy_node.enemy_type = 4
				elif roll < 0.82:
					enemy_node.enemy_type = 3
				elif roll < 0.89:
					enemy_node.enemy_type = 2
				elif roll < 0.95:
					enemy_node.enemy_type = 1
				else:
					enemy_node.enemy_type = 0
			enemy_node.enemy_color = Color(0.7, 0.7, 0.8)
		elif GameData.stage == 8:
			if data.get("is_midboss", false):
				enemy_node.enemy_type = 7
			else:
				var roll: float = randf()
				if roll < 0.30:
					enemy_node.enemy_type = 7
				elif roll < 0.45:
					enemy_node.enemy_type = 6
				elif roll < 0.58:
					enemy_node.enemy_type = 5
				elif roll < 0.70:
					enemy_node.enemy_type = 4
				elif roll < 0.80:
					enemy_node.enemy_type = 3
				elif roll < 0.88:
					enemy_node.enemy_type = 2
				elif roll < 0.95:
					enemy_node.enemy_type = 1
				else:
					enemy_node.enemy_type = 0
			enemy_node.enemy_color = Color(1.0, 0.8, 0.95)
		elif GameData.stage == 7:
			if data.get("is_midboss", false):
				enemy_node.enemy_type = 6
			else:
				var roll: float = randf()
				if roll < 0.35:
					enemy_node.enemy_type = 6
				elif roll < 0.50:
					enemy_node.enemy_type = 5
				elif roll < 0.65:
					enemy_node.enemy_type = 4
				elif roll < 0.78:
					enemy_node.enemy_type = 3
				elif roll < 0.88:
					enemy_node.enemy_type = 2
				elif roll < 0.95:
					enemy_node.enemy_type = 1
				else:
					enemy_node.enemy_type = 0
			enemy_node.enemy_color = Color(1.0, 0.85, 0.8)
		elif GameData.stage == 6:
			if data.get("is_midboss", false):
				enemy_node.enemy_type = 5
			else:
				var roll: float = randf()
				if roll < 0.35:
					enemy_node.enemy_type = 5
				elif roll < 0.50:
					enemy_node.enemy_type = 4
				elif roll < 0.65:
					enemy_node.enemy_type = 3
				elif roll < 0.80:
					enemy_node.enemy_type = 2
				elif roll < 0.90:
					enemy_node.enemy_type = 1
				else:
					enemy_node.enemy_type = 0
			enemy_node.enemy_color = Color(0.8, 0.95, 1.0)
		elif GameData.stage == 5:
			if data.get("is_midboss", false):
				enemy_node.enemy_type = 4
			else:
				var roll: float = randf()
				if roll < 0.35:
					enemy_node.enemy_type = 4
				elif roll < 0.55:
					enemy_node.enemy_type = 3
				elif roll < 0.7:
					enemy_node.enemy_type = 2
				elif roll < 0.85:
					enemy_node.enemy_type = 1
				else:
					enemy_node.enemy_type = 0
			enemy_node.enemy_color = Color(0.85, 0.75, 1.0)
		elif GameData.stage == 4:
			if data.get("is_midboss", false):
				enemy_node.enemy_type = 3
			else:
				var roll: float = randf()
				if roll < 0.4:
					enemy_node.enemy_type = 3
				elif roll < 0.6:
					enemy_node.enemy_type = 2
				elif roll < 0.8:
					enemy_node.enemy_type = 1
				else:
					enemy_node.enemy_type = 0
			enemy_node.enemy_color = Color(1.0, 0.9, 0.7)
		elif GameData.stage == 3:
			if data.get("is_midboss", false):
				enemy_node.enemy_type = 2
			else:
				var roll: float = randf()
				if roll < 0.5:
					enemy_node.enemy_type = 2
				elif roll < 0.75:
					enemy_node.enemy_type = 1
				else:
					enemy_node.enemy_type = 0
			enemy_node.enemy_color = Color(0.7, 1.0, 0.8)
		elif GameData.stage == 2:
			if data.get("is_midboss", false):
				enemy_node.enemy_type = 1
			elif randf() < 0.7:
				enemy_node.enemy_type = 1
			else:
				enemy_node.enemy_type = 0
			enemy_node.enemy_color = Color(0.7, 0.85, 1.0)
		if data.get("is_midboss", false):
			enemy_node.is_midboss = true
			circle.radius = 30.0
		if data.get("chase_player", false):
			enemy_node.chase_player = true
			enemy_node.move_speed = 120.0

		game_objects_canvas.add_child(enemy_node)
		enemy_node.init(data.get("hp", 10), data.get("cooldown", 1.5), target_positions[i])

		var pattern: String = data.get("pattern", "aimed")
		var etype: int = enemy_node.enemy_type
		enemy_node.shoot_request.connect(func(pos: Vector2, _p: String) -> void:
			_on_enemy_shoot(pos, pattern, etype)
		)
		enemy_node.defeated.connect(_on_enemy_defeated)

		if data.get("is_elite", false):
			enemy_node.enemy_color = Color(1.0, 0.9, 0.9)

		enemy_node.wave_id = stage_manager.wave_number
		enemies.append(enemy_node)


func _on_boss_spawn(data: Dictionary) -> void:
	boss = Area2D.new()
	boss.set_script(load("res://scripts/boss.gd"))

	var shape: CollisionShape2D = CollisionShape2D.new()
	var circle: CircleShape2D = CircleShape2D.new()
	circle.radius = 40.0
	shape.shape = circle
	boss.add_child(shape)

	boss.max_hp = data.get("hp", 200)
	boss.boss_name = data.get("name", "BOSS")
	boss.boss_stage = data.get("boss_stage", GameData.stage)
	game_objects_canvas.add_child(boss)
	boss.defeated.connect(_on_boss_defeated)
	BgmManager.play_boss_bgm()
	var boss_etype: int = boss.boss_stage - 1
	boss.shoot_request.connect(func(pos: Vector2, p: String) -> void:
		_on_enemy_shoot(pos, p, boss_etype)
	)

func _on_message_show(text: String, sub: String, duration: float) -> void:
	msg_text = text
	msg_sub = sub
	msg_timer = duration

func _on_stage_clear() -> void:
	pass

func _calc_spacing(ideal: float, count: int, margin: float) -> float:
	# 画面幅からmargin*2を引いた範囲に収まる間隔を計算
	var max_spread: float = DrawUtil.vw - margin * 2.0
	if count <= 1:
		return 0.0
	return minf(ideal, max_spread / float(count - 1))

func _separate_targets(targets: Array[Vector2]) -> Array[Vector2]:
	const MIN_DIST: float = 70.0
	# 既存の生存敵のターゲット位置を集める
	var occupied: Array[Vector2] = []
	for e: Node2D in enemies:
		if is_instance_valid(e) and not e.get("is_dying"):
			occupied.append(e.get("target_pos") if e.get("target_pos") != null else e.position)
	# 全ターゲットをまとめて反復的に押し出す
	var result: Array[Vector2] = []
	for t: Vector2 in targets:
		result.append(t)
	for _iter: int in 30:
		var any_pushed: bool = false
		for i: int in result.size():
			var push: Vector2 = Vector2.ZERO
			# 既存の敵との衝突
			for o: Vector2 in occupied:
				var diff: Vector2 = result[i] - o
				var dist: float = diff.length()
				if dist < MIN_DIST and dist > 0.1:
					push += diff.normalized() * (MIN_DIST - dist)
			# 同ウェーブ内の他ターゲットとの衝突
			for j: int in result.size():
				if i == j:
					continue
				var diff: Vector2 = result[i] - result[j]
				var dist: float = diff.length()
				if dist < MIN_DIST and dist > 0.1:
					push += diff.normalized() * (MIN_DIST - dist) * 0.5
			if push.length() > 0.5:
				result[i] += push * 0.4
				result[i].x = clampf(result[i].x, 50.0, 670.0)
				result[i].y = clampf(result[i].y, 60.0, 500.0)
				any_pushed = true
		if not any_pushed:
			break
	return result

func _get_formation_positions(count: int, formation: String, enter_from: String) -> Array[Vector2]:
	var pos: Array[Vector2] = []
	var cx: float = 360.0
	match formation:
		"line":
			match enter_from:
				"left":
					var sp: float = _calc_spacing(60.0, count, 40.0)
					for i: int in count:
						pos.append(Vector2(30, 300 + (float(i) - float(count - 1) / 2.0) * sp))
				"right":
					var sp: float = _calc_spacing(60.0, count, 40.0)
					for i: int in count:
						pos.append(Vector2(690, 300 + (float(i) - float(count - 1) / 2.0) * sp))
				_:
					var sp: float = _calc_spacing(80.0, count, 50.0)
					for i: int in count:
						pos.append(Vector2(cx + (float(i) - float(count - 1) / 2.0) * sp, 10))
		"v":
			var sp: float = _calc_spacing(60.0, count, 50.0)
			for i: int in count:
				var offset: float = (float(i) - float(count - 1) / 2.0) * sp
				pos.append(Vector2(cx + offset, 10))
		"center":
			var sp: float = _calc_spacing(70.0, count, 50.0)
			for i: int in count:
				pos.append(Vector2(cx + (float(i) - float(count - 1) / 2.0) * sp, 10))
		"spread":
			match enter_from:
				"left":
					var sp: float = _calc_spacing(70.0, count, 40.0)
					for i: int in count:
						pos.append(Vector2(30, 200 + (float(i) - float(count - 1) / 2.0) * sp))
				"right":
					var sp: float = _calc_spacing(70.0, count, 40.0)
					for i: int in count:
						pos.append(Vector2(690, 200 + (float(i) - float(count - 1) / 2.0) * sp))
				_:
					var sp: float = _calc_spacing(70.0, count, 50.0)
					for i: int in count:
						pos.append(Vector2(cx + (float(i) - float(count - 1) / 2.0) * sp, 10))
		"escort":
			pos.append(Vector2(cx, 10))
			for ei: int in range(1, count):
				var side: float = -1.0 if ei % 2 == 1 else 1.0
				var escort_sp: float = minf(120.0, (DrawUtil.vw - 100.0) / float(count))
				pos.append(Vector2(cx + side * escort_sp * ceilf(float(ei) / 2.0), 10))
		_:
			var sp: float = _calc_spacing(80.0, count, 50.0)
			for i: int in count:
				pos.append(Vector2(cx + (float(i) - float(count - 1) / 2.0) * sp, 10))
	return pos

func _get_target_positions(count: int, formation: String, enter_from: String) -> Array[Vector2]:
	var pos: Array[Vector2] = []
	var cx: float = 360.0
	match formation:
		"line":
			match enter_from:
				"left", "right":
					var sp: float = _calc_spacing(60.0, count, 60.0)
					var sp_y: float = minf(30.0, 400.0 / maxf(float(count), 1.0))
					for i: int in count:
						pos.append(Vector2(cx + (float(i) - float(count - 1) / 2.0) * sp, 180 + float(i) * sp_y))
				_:
					var sp: float = _calc_spacing(80.0, count, 60.0)
					for i: int in count:
						pos.append(Vector2(cx + (float(i) - float(count - 1) / 2.0) * sp, 200))
		"v":
			var sp: float = _calc_spacing(60.0, count, 60.0)
			for i: int in count:
				var offset: float = (float(i) - float(count - 1) / 2.0) * sp
				pos.append(Vector2(cx + offset, 180 + absf(offset) * 0.3))
		"center":
			var sp: float = _calc_spacing(70.0, count, 60.0)
			for i: int in count:
				pos.append(Vector2(cx + (float(i) - float(count - 1) / 2.0) * sp, 180))
		"spread":
			match enter_from:
				"left":
					var sp: float = minf(30.0, 500.0 / maxf(float(count), 1.0))
					for i: int in count:
						pos.append(Vector2(clampf(cx - 60 + float(i) * sp, 50.0, 670.0), 160 + float(i) * minf(40.0, 500.0 / maxf(float(count), 1.0))))
				"right":
					var sp: float = minf(30.0, 500.0 / maxf(float(count), 1.0))
					for i: int in count:
						pos.append(Vector2(clampf(cx + 60 - float(i) * sp, 50.0, 670.0), 160 + float(i) * minf(40.0, 500.0 / maxf(float(count), 1.0))))
				_:
					var sp: float = _calc_spacing(70.0, count, 60.0)
					for i: int in count:
						pos.append(Vector2(cx + (float(i) - float(count - 1) / 2.0) * sp, 180))
		"escort":
			pos.append(Vector2(cx, 160))
			for ei: int in range(1, count):
				var side: float = -1.0 if ei % 2 == 1 else 1.0
				var escort_sp: float = minf(100.0, (DrawUtil.vw - 120.0) / float(count))
				pos.append(Vector2(cx + side * escort_sp * ceilf(float(ei) / 2.0), 200))
		_:
			var sp: float = _calc_spacing(80.0, count, 60.0)
			for i: int in count:
				pos.append(Vector2(cx + (float(i) - float(count - 1) / 2.0) * sp, 200))
	return pos

# === Combat ===

func _on_enemy_defeated(pos: Vector2) -> void:
	if game_over:
		return
	GameData.score += 100 * GameData.stage
	_check_stage_clear()
	# XP付与（MANTIS: +50%）
	var xp_gain: int = 1 + GameData.skill_exp_up
	# ステージ倍率（後半ステージでEXP UPの価値を維持）
	if GameData.stage >= 5:
		xp_gain = int(ceilf(float(xp_gain) * (1.0 + float(GameData.stage - 4) * 0.2)))
	if GameData.selected_ship == 2:
		xp_gain = int(ceilf(float(xp_gain) * 1.5))
	var leveled_up: bool = GameData.add_xp(xp_gain)
	if leveled_up:
		_show_levelup_choices()
	# アイテムドロップ（LUCK補正: +3%/Lv）
	var luck_bonus: float = float(GameData.skill_luck) * 0.05
	var drop_roll: float = randf()
	if drop_roll < 0.002 + luck_bonus * 0.1:
		call_deferred("_spawn_item", pos, "nuke")
	elif drop_roll < 0.06 + luck_bonus:
		call_deferred("_spawn_item", pos, "heart")
	elif drop_roll < 0.36 + luck_bonus:
		call_deferred("_spawn_item", pos, "coin")

func _spawn_item(pos: Vector2, type: String = "heart") -> void:
	var item: Area2D = item_scene.instantiate()
	item.position = pos
	item.item_type = type
	game_objects_canvas.add_child(item)
	items.append(item)

func _pickup_item(item: Node2D) -> void:
	match item.item_type:
		"heart":
			SfxManager.play_heal()
			if GameData.hp < GameData.max_hp:
				GameData.hp = mini(GameData.hp + 15, GameData.max_hp)
			else:
				GameData.score += 500
		"coin":
			GameData.coins += 1
			SfxManager.play_coin()
		"nuke":
			_activate_nuke()

func _reshuffle_levelup_choices() -> void:
	var all_skills: Array[String] = ["shot_spread", "guard_orbs", "homing", "exp_up", "speed_up", "magnet", "regen", "piercing", "laser", "bomb", "shield", "luck", "slow"]
	var available: Array[String] = []
	for sk: String in all_skills:
		if _get_skill_level(sk) < 5 and not levelup_choices.has(sk):
			available.append(sk)
	if available.size() == 0:
		return
	levelup_choices = []
	for i2: int in available.size():
		var j2: int = randi() % available.size()
		var tmp2: String = available[i2]
		available[i2] = available[j2]
		available[j2] = tmp2
	var pick2: int = mini(3, available.size())
	for i2: int in pick2:
		levelup_choices.append(available[i2])

func _show_levelup_choices() -> void:
	SfxManager.play_levelup()
	paused_for_levelup = true
	selected_levelup_index = 0
	levelup_shuffled = false
	get_tree().paused = true
	levelup_choices = []
	# スキルポイント上限チェック
	if GameData.total_skill_points() >= GameData.MAX_SKILL_POINTS:
		paused_for_levelup = false
		get_tree().paused = false
		return
	var all_skills: Array[String] = ["shot_spread", "guard_orbs", "homing", "exp_up", "speed_up", "magnet", "regen", "piercing", "laser", "bomb", "shield", "luck", "slow"]
	var available: Array[String] = []
	for sk: String in all_skills:
		var lv: int = _get_skill_level(sk)
		if lv < 5:
			available.append(sk)
	if available.size() == 0:
		paused_for_levelup = false
		get_tree().paused = false
		return
	# Pick up to 3 unique from available
	var shuffled: Array[String] = available.duplicate()
	# Simple shuffle
	for i: int in shuffled.size():
		var j: int = randi() % shuffled.size()
		var tmp: String = shuffled[i]
		shuffled[i] = shuffled[j]
		shuffled[j] = tmp
	var pick_count: int = mini(3, shuffled.size())
	for i: int in pick_count:
		levelup_choices.append(shuffled[i])

func _get_skill_level(skill: String) -> int:
	match skill:
		"shot_spread":
			return GameData.skill_shot_spread
		"guard_orbs":
			return GameData.skill_guard_orbs
		"homing":
			return GameData.skill_homing
		"exp_up":
			return GameData.skill_exp_up
		"speed_up":
			return GameData.skill_speed_up
		"magnet":
			return GameData.skill_magnet
		"regen":
			return GameData.skill_regen
		"piercing":
			return GameData.skill_piercing
		"laser":
			return GameData.skill_laser
		"bomb":
			return GameData.skill_bomb
		"shield":
			return GameData.skill_shield
		"luck":
			return GameData.skill_luck
		"slow":
			return GameData.skill_slow
	return 0

func _apply_skill(skill: String) -> void:
	match skill:
		"shot_spread":
			GameData.skill_shot_spread = mini(GameData.skill_shot_spread + 1, 5)
		"guard_orbs":
			GameData.skill_guard_orbs = mini(GameData.skill_guard_orbs + 1, 5)
		"homing":
			GameData.skill_homing = mini(GameData.skill_homing + 1, 5)
		"exp_up":
			GameData.skill_exp_up = mini(GameData.skill_exp_up + 1, 5)
		"speed_up":
			GameData.skill_speed_up = mini(GameData.skill_speed_up + 1, 5)
		"magnet":
			GameData.skill_magnet = mini(GameData.skill_magnet + 1, 5)
		"regen":
			GameData.skill_regen = mini(GameData.skill_regen + 1, 5)
		"piercing":
			GameData.skill_piercing = mini(GameData.skill_piercing + 1, 5)
		"laser":
			GameData.skill_laser = mini(GameData.skill_laser + 1, 5)
		"bomb":
			GameData.skill_bomb = mini(GameData.skill_bomb + 1, 5)
		"shield":
			GameData.skill_shield = mini(GameData.skill_shield + 1, 5)
			shield_active = true
			shield_cooldown = 0.0
		"luck":
			GameData.skill_luck = mini(GameData.skill_luck + 1, 5)
		"slow":
			GameData.skill_slow = mini(GameData.skill_slow + 1, 5)

func _autotest_choose_levelup() -> void:
	if levelup_choices.is_empty():
		return
	_apply_skill(levelup_choices[0])
	paused_for_levelup = false
	get_tree().paused = false

func _autotest_finish(outcome: String) -> void:
	if _autotest_finished:
		return
	_autotest_finished = true
	get_tree().paused = true
	stage_manager.stop()
	player.set_process(false)
	player.set_physics_process(false)
	var continue_prompt: bool = game_over or stage_cleared
	print("AUTOTEST PROMPTS continue=%s ad=false" % str(continue_prompt))
	print("AUTOTEST RESULT score=%d hp=%d level=%d wave=%d outcome=%s" % [GameData.score, GameData.hp, GameData.level, stage_manager.wave_number, outcome])
	print("AUTOTEST SKILLS points=%d shot_spread=%d guard_orbs=%d homing=%d exp_up=%d speed_up=%d magnet=%d regen=%d piercing=%d laser=%d bomb=%d shield=%d luck=%d slow=%d" % [GameData.total_skill_points(), GameData.skill_shot_spread, GameData.skill_guard_orbs, GameData.skill_homing, GameData.skill_exp_up, GameData.skill_speed_up, GameData.skill_magnet, GameData.skill_regen, GameData.skill_piercing, GameData.skill_laser, GameData.skill_bomb, GameData.skill_shield, GameData.skill_luck, GameData.skill_slow])
	print("AUTOTEST DONE")
	BgmManager.cleanup()
	SfxManager.cleanup()
	var wait_until: int = Time.get_ticks_msec() + 1000
	while Time.get_ticks_msec() < wait_until:
		await get_tree().process_frame
	get_tree().quit()

func _on_boss_defeated(pos: Vector2) -> void:
	if game_over:
		return
	GameData.score += 5000 * GameData.stage
	# ステージ10: CHROMA CORE（最終ボス）撃破でクリア
	if GameData.stage == 10 and stage_manager.stage10_boss_index >= 10:
		_final_stage_clear()
		boss = null
		stage_manager.on_boss_died()
		return
	# ステージ11 (CHROMA VOID): ボス撃破でクリア → PRISM機体 + レインボーモード解放
	if GameData.stage == 11:
		GameData.chroma_void_cleared = true
		var has_prism: bool = false
		for uid: Variant in GameData.unlocked_ships:
			if int(uid) == 5:
				has_prism = true
				break
		if not has_prism:
			GameData.unlocked_ships.append(5)
		_final_stage_clear()
		boss = null
		stage_manager.on_boss_died()
		return
	_check_stage_clear()
	boss = null
	if not stage_cleared and not game_over:
		BgmManager.play_stage_bgm()
	stage_manager.on_boss_died()

func _on_enemy_shoot(pos: Vector2, pattern: String, etype: int = -1) -> void:
	var bullet_color: Color = Color.WHITE
	if GameData.rainbow_mode:
		bullet_color = Color.from_hsv(fmod(Time.get_ticks_msec() * 0.001 + randf() * 0.3, 1.0), 0.8, 1.0)
	elif etype == 10:
		bullet_color = Color.from_hsv(fmod(Time.get_ticks_msec() * 0.001, 1.0), 0.9, 1.0)
	elif etype == 9:
		# CHROMA CORE: randomly cycle through all stage colors
		var all_colors: Array[Color] = [
			Color(1.0, 0.3, 0.3), Color(0.3, 0.6, 1.0), Color(0.3, 1.0, 0.4),
			Color(1.0, 0.85, 0.2), Color(0.7, 0.3, 1.0), Color(0.5, 0.9, 1.0),
			Color(1.0, 0.4, 0.15), Color(1.0, 0.2, 0.9), Color(0.5, 0.45, 0.7),
		]
		bullet_color = all_colors[randi() % all_colors.size()]
	elif etype == 0:
		bullet_color = Color(1.0, 0.3, 0.3)
	elif etype == 1 and GameData.stage >= 2:
		bullet_color = Color(0.3, 0.6, 1.0)
	elif etype == 2:
		bullet_color = Color(0.3, 1.0, 0.4)
	elif etype == 3:
		bullet_color = Color(1.0, 0.85, 0.2)
	elif etype == 4:
		bullet_color = Color(0.7, 0.3, 1.0)
	elif etype == 5:
		bullet_color = Color(0.5, 0.9, 1.0)
	elif etype == 6:
		bullet_color = Color(1.0, 0.4, 0.15)
	elif etype == 7:
		bullet_color = Color(1.0, 0.2, 0.9)
	elif etype == 8:
		bullet_color = Color(0.5, 0.45, 0.7)

	var player_pos: Vector2 = player.position
	var aim_angle: float = pos.angle_to_point(player_pos)

	var bullets_data: Array[Dictionary] = []

	match pattern:
		"aimed_slow":
			bullets_data = _make_arc(pos, 2, 120, aim_angle, 0.2, bullet_color)
		"aimed":
			bullets_data = _make_arc(pos, 3, 180, aim_angle, 0.3, bullet_color)
		"circle_small":
			bullets_data = _make_circle(pos, 8, 100, bullet_color, 0.0)
		"circle":
			bullets_data = _make_circle(pos, 12, 120, bullet_color, 0.0)
		"spiral":
			bullets_data = _make_circle(pos, 8, 110, bullet_color, fmod(Time.get_ticks_msec() / 100.0, TAU))
		"boss_circle":
			bullets_data = _make_circle(pos, 24, 100, bullet_color, 0.0)
		"boss_aimed":
			bullets_data = _make_arc(pos, 7, 160, aim_angle, 0.8, bullet_color)
		"boss_spiral":
			bullets_data = _make_circle(pos, 16, 130, bullet_color, fmod(Time.get_ticks_msec() / 200.0, TAU))
		"boss_cross":
			for i: int in 4:
				var angle: float = TAU / 4 * i + fmod(Time.get_ticks_msec() / 500.0, TAU)
				bullets_data.append_array(_make_arc(pos, 5, 110, angle, 0.4, bullet_color))
		"boss_rage":
			bullets_data = _make_circle(pos, 32, 90, bullet_color, randf() * TAU)
			bullets_data.append_array(_make_arc(pos, 5, 200, aim_angle, 0.5, Color.RED))

	# SLOW: 敵弾速度低下（Lv1: 90%, Lv2: 80%, ... Lv5: 50%）
	var slow_mult: float = 1.0 - float(GameData.skill_slow) * 0.06
	for bd: Dictionary in bullets_data:
		var b: Area2D = bullet_scene.instantiate()
		b.position = bd.pos
		b.velocity = bd.vel * slow_mult
		b.is_player_bullet = false
		b.collision_layer = 2
		b.collision_mask = 1
		b.modulate = bd.color
		bullet_canvas.add_child(b)
		enemy_bullets.append(b)

func _make_circle(pos: Vector2, count: int, speed: float, color: Color, angle_offset: float) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	var step: float = TAU / count
	for i: int in count:
		var angle: float = step * i + angle_offset
		result.append({"pos": pos, "vel": Vector2.from_angle(angle) * speed, "color": color})
	return result

func _make_arc(pos: Vector2, count: int, speed: float, center_angle: float, arc_width: float, color: Color) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	if count <= 1:
		result.append({"pos": pos, "vel": Vector2.from_angle(center_angle) * speed, "color": color})
		return result
	var start: float = center_angle - arc_width / 2.0
	var step: float = arc_width / (count - 1)
	for i: int in count:
		var angle: float = start + step * i
		result.append({"pos": pos, "vel": Vector2.from_angle(angle) * speed, "color": color})
	return result

var bomb_expanding: bool = false
var bomb_expand_radius: float = 0.0
var bomb_max_radius: float = 200.0
var bomb_damage_amount: int = 20
var bomb_hit_set: Array[Node2D] = []

func _activate_bomb() -> void:
	# エフェクト発動（ダメージはリング拡大中に判定）
	SfxManager.play_bomb()
	var bomb_radius: float = 150.0 + float(GameData.skill_bomb) * 50.0
	player.bomb_effect = 1.0
	player.bomb_effect_radius = bomb_radius
	bomb_expanding = true
	bomb_expand_radius = 0.0
	bomb_max_radius = bomb_radius
	bomb_damage_amount = 15 + GameData.skill_bomb * 10
	bomb_hit_set = []

func _process_bomb_ring(delta: float) -> void:
	if not bomb_expanding:
		return
	var expand_speed: float = bomb_max_radius * 2.0  # 0.5秒で最大半径
	bomb_expand_radius += expand_speed * delta
	var ppos_b: Vector2 = player.position
	var ring_inner: float = maxf(0.0, bomb_expand_radius - 40.0)
	var ring_outer: float = bomb_expand_radius
	# リングに触れた敵弾を消す
	var remaining_bullets: Array[Node2D] = []
	for eb: Node2D in enemy_bullets:
		if not is_instance_valid(eb):
			continue
		var d: float = eb.position.distance_to(ppos_b)
		if d >= ring_inner and d <= ring_outer:
			eb.queue_free()
		else:
			remaining_bullets.append(eb)
	enemy_bullets = remaining_bullets
	# リングに触れた敵にダメージ（1回だけ）
	for e: Node2D in enemies:
		if not is_instance_valid(e) or not e.has_method("take_damage"):
			continue
		var already: bool = false
		for h: Node2D in bomb_hit_set:
			if h == e:
				already = true
				break
		if already:
			continue
		var d: float = e.position.distance_to(ppos_b)
		if d <= ring_outer:
			e.take_damage(bomb_damage_amount)
			bomb_hit_set.append(e)
	# ボス
	if is_instance_valid(boss) and boss.has_method("take_damage"):
		var boss_hit: bool = false
		for h: Node2D in bomb_hit_set:
			if h == boss:
				boss_hit = true
				break
		if not boss_hit:
			var d: float = boss.position.distance_to(ppos_b)
			if d <= ring_outer:
				boss.take_damage(bomb_damage_amount)
				bomb_hit_set.append(boss)
	# 終了判定
	if bomb_expand_radius >= bomb_max_radius:
		bomb_expanding = false
		bomb_hit_set = []

func _activate_nuke() -> void:
	# 全画面即死（全敵+ボス）— 順番に倒してXP洪水を防ぐ
	SfxManager.play_nuke()
	bomb_flash = 0.8
	# 全敵弾消去
	for eb: Node2D in enemy_bullets:
		if is_instance_valid(eb):
			eb.queue_free()
	enemy_bullets = []
	if game_objects_canvas:
		for child: Node in game_objects_canvas.get_children():
			if child is Area2D and child.is_in_group("bullet") and not child.get("is_player_bullet"):
				child.queue_free()
	# 敵をキューに入れて順番に倒す（爆発エフェクト後に1体ずつ）
	_nuke_kill_queue = []
	for e: Node2D in enemies:
		if is_instance_valid(e) and e.has_method("take_damage"):
			_nuke_kill_queue.append(e)
	if is_instance_valid(boss) and boss.has_method("take_damage"):
		_nuke_kill_queue.append(boss)
	_nuke_kill_delay = 0.3  # 爆発エフェクト後に開始

func _clear_all_bullets() -> void:
	if game_objects_canvas:
		for child: Node in game_objects_canvas.get_children():
			if child is Area2D and child.is_in_group("bullet"):
				child.queue_free()

# === Continue ===

func _continue_game() -> void:
	# HP回復して復活
	get_tree().paused = false
	GameData.hp = GameData.max_hp
	game_over = false
	end_menu_focus_quit = false
	damage_invincible = 3.0
	# 敵弾を全消去
	for eb: Node2D in enemy_bullets:
		if is_instance_valid(eb):
			eb.queue_free()
	enemy_bullets = []
	_clear_all_bullets()
	# ステージ再開
	stage_manager.is_running = true
	# BGM再開
	if is_instance_valid(boss):
		BgmManager.play_boss_bgm()
	else:
		BgmManager.play_stage_bgm()


func _final_stage_clear() -> void:
	if stage_cleared or game_over:
		return
	stage_cleared = true
	end_menu_focus_quit = false
	_stage_clear_shown = true
	# ステージ11をアンロック（全クリフラグとして使用）
	var already_unlocked: bool = false
	for uid: Variant in GameData.unlocked_stages:
		if int(uid) == 11:
			already_unlocked = true
			break
	if not already_unlocked:
		GameData.unlocked_stages.append(11)
	BgmManager.stop_bgm()
	SfxManager.play_stage_clear()
	get_tree().paused = true
	stage_manager.stop()
	_clear_all_bullets()
	GameData.finalize_session()

func _check_stage_clear() -> void:
	if stage_cleared or game_over or _stage_clear_shown:
		return
	# 現ステージのクリアスコアに到達したらステージクリア
	var stage_idx: int = GameData.stage - 1
	if stage_idx >= GameData.STAGE_CLEAR_SCORES.size():
		return  # ステージ10はボス撃破でクリア
	var clear_score: int = GameData.STAGE_CLEAR_SCORES[stage_idx]
	if GameData.score >= clear_score:
		stage_cleared = true
		end_menu_focus_quit = false
		_stage_clear_shown = true
		# 次のステージを解放
		var next_stage: int = GameData.stage + 1
		var already_unlocked: bool = false
		for uid: Variant in GameData.unlocked_stages:
			if int(uid) == next_stage:
				already_unlocked = true
				break
		if not already_unlocked:
			GameData.unlocked_stages.append(next_stage)
		BgmManager.stop_bgm()
		SfxManager.play_stage_clear()
		get_tree().paused = true
		stage_manager.stop()
		_clear_all_bullets()
		GameData.finalize_session()

func _auto_play_move(delta: float) -> void:
	var ppos: Vector2 = player.position
	var move_dir: Vector2 = Vector2.ZERO
	var danger_radius: float = 120.0

	# 弾からの反発力（近い弾だけ強く避ける）
	for eb: Node2D in enemy_bullets:
		if not is_instance_valid(eb):
			continue
		var diff: Vector2 = ppos - eb.position
		var dist: float = diff.length()
		if dist < danger_radius and dist > 1.0:
			var strength: float = (danger_radius - dist) / danger_radius
			move_dir += diff.normalized() * strength * strength * 4.0

	# 画面内かつ到着済みの敵のX座標に寄る（攻撃するため）
	var target_x: float = 360.0
	var has_target: bool = false
	var nearest_dist: float = 99999.0
	for e: Node2D in enemies:
		if not is_instance_valid(e) or e.get("is_dying"):
			continue
		# 到着前の敵は無視（画面端の敵もターゲットする）
		if e.position.y < 50.0:
			continue
		var d: float = ppos.distance_to(e.position)
		if d < nearest_dist:
			nearest_dist = d
			target_x = e.position.x
			has_target = true
	if is_instance_valid(boss) and boss.position.y >= 50.0:
		target_x = boss.position.x
		has_target = true
	# X軸を敵に合わせる引力（ターゲットがある時だけ）
	if has_target:
		move_dir.x += (target_x - ppos.x) * 0.02

	# 敵に近すぎたらY軸だけ逃げる（画面内の敵のみ）
	for e: Node2D in enemies:
		if not is_instance_valid(e):
			continue
		if e.position.y < 50.0:
			continue
		var dist: float = ppos.distance_to(e.position)
		if dist < 120.0 and dist > 1.0:
			move_dir.y += 1.0

	# ボスに近すぎたらY軸だけ逃げる
	if is_instance_valid(boss) and boss.position.y >= 50.0:
		var dist: float = ppos.distance_to(boss.position)
		if dist < 180.0 and dist > 1.0:
			move_dir.y += 1.5

	# Y軸のホームポジション（下部）
	var home_y: float = 950.0
	move_dir.y += (home_y - ppos.y) * 0.003

	# 壁際の反発
	if ppos.x < 60.0:
		move_dir.x += (60.0 - ppos.x) * 0.05
	elif ppos.x > 660.0:
		move_dir.x -= (ppos.x - 660.0) * 0.05
	if ppos.y < 200.0:
		move_dir.y += (200.0 - ppos.y) * 0.05
	elif ppos.y > 1200.0:
		move_dir.y -= (ppos.y - 1200.0) * 0.05

	# 移動実行
	if move_dir.length() > 0.1:
		var spd: float = player.speed
		player.position += move_dir.normalized() * spd * delta
		player.position.x = clampf(player.position.x, 20.0, DrawUtil.vw - 20.0)
		player.position.y = clampf(player.position.y, 100.0, DrawUtil.vh - 20.0)

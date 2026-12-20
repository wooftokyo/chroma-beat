extends Node

## ステージの進行を管理する（エンドレスランダム生成）

signal wave_spawn(data: Dictionary)
signal boss_spawn(data: Dictionary)
signal message_show(text: String, sub: String, duration: float)

var is_running: bool = false
var auto_play_active: bool = false

var boss_alive: bool = false

# ウェーブ間の短い待機
var wave_delay: float = 0.0
var waiting_for_kills: bool = false
var waiting_timer: float = 0.0

# 実際の敵数を外部から毎フレーム更新
var actual_enemy_count: int = 0

# エンドレス進行
var wave_number: int = 0
var stage10_boss_index: int = 0  # 0-8: recalled bosses, 9: final boss

# ランダム生成用プール
const FORMATIONS: Array[String] = ["line", "v", "center", "spread", "escort"]
const ENTER_DIRS: Array[String] = ["top", "left", "right"]
const PATTERNS: Array[String] = ["aimed_slow", "aimed", "circle_small", "circle", "spiral"]

const STAGE_NAME_KEYS: Array[String] = [
	"STAGE_1", "STAGE_2", "STAGE_3", "STAGE_4", "STAGE_5",
	"STAGE_6", "STAGE_7", "STAGE_8", "STAGE_9", "STAGE_10",
	"STAGE_11",
]

const BOSS_NAME_KEYS: Array[String] = [
	"BOSS_1", "BOSS_2", "BOSS_3", "BOSS_4", "BOSS_5",
	"BOSS_6", "BOSS_7", "BOSS_8", "BOSS_9",
]

func start_stage(_stage_num: int) -> void:
	is_running = true
	boss_alive = false
	waiting_for_kills = false
	waiting_timer = 0.0
	wave_number = 0
	actual_enemy_count = 0
	stage10_boss_index = 0
	var sname: String = tr(STAGE_NAME_KEYS[clampi(_stage_num - 1, 0, 10)])
	message_show.emit(tr("STAGE") % _stage_num, sname, 2.0)
	wave_delay = 2.5

func stop() -> void:
	is_running = false

func on_boss_died() -> void:
	boss_alive = false

func _process(delta: float) -> void:
	if not is_running:
		return

	if waiting_for_kills:
		waiting_timer += delta
		if actual_enemy_count <= 0 and not boss_alive:
			waiting_for_kills = false
			wave_delay = 0.3 if auto_play_active else 1.0
			waiting_timer = 0.0
		elif waiting_timer > 30.0:
			waiting_for_kills = false
			wave_delay = 1.0
			waiting_timer = 0.0
		return

	if wave_delay > 0:
		wave_delay -= delta
		return

	_generate_endless_wave()

# === 難易度スケーリング ===

func _difficulty() -> float:
	var base: float = float(wave_number) / 10.0
	return base + base * base * 0.1

func _scaled_hp(base: int) -> int:
	return int(float(base) * (1.0 + _difficulty() * 0.5))

func _scaled_cooldown(base: float) -> float:
	return maxf(0.25, base * (1.0 / (1.0 + _difficulty() * 0.4)))

func _enemy_count() -> int:
	return clampi(3 + int(_difficulty() * 2.0) + randi() % 3, 3, 16)

# === エンドレスウェーブ生成 ===

func _generate_endless_wave() -> void:
	wave_number += 1

	# Stage 11 (CHROMA VOID): endless with all enemy types + super boss
	if GameData.stage == 11:
		_generate_chroma_void_wave()
		return
	# Stage 10: special wave generation with recalled bosses
	if GameData.stage == 10:
		_generate_stage10_wave()
		return

	var cycle_pos: int = wave_number % 25

	if cycle_pos == 0 and wave_number > 0:
		_spawn_boss_wave()
		return
	if cycle_pos == 12:
		_spawn_midboss_wave()
		return
	if cycle_pos == 5 or cycle_pos == 10 or cycle_pos == 18:
		_spawn_bonus_wave()
		return
	if wave_number > 3 and randf() < 0.3:
		_spawn_surprise_wave()
		return

	_spawn_random_wave()

func _spawn_random_wave() -> void:
	var count: int = _enemy_count()
	var formation: String = FORMATIONS[randi() % FORMATIONS.size()]
	var enter: String = ENTER_DIRS[randi() % ENTER_DIRS.size()]
	var pattern_max: int = clampi(2 + int(_difficulty()), 0, PATTERNS.size() - 1)
	var pattern: String = PATTERNS[randi() % (pattern_max + 1)]

	wave_spawn.emit({
		"count": count,
		"formation": formation,
		"hp": _scaled_hp(8 + randi() % 6),
		"pattern": pattern,
		"cooldown": _scaled_cooldown(1.5 - randf() * 0.3),
		"enter_from": enter,
	})
	waiting_for_kills = true

func _spawn_surprise_wave() -> void:
	var surprise_type: int = randi() % 4
	match surprise_type:
		0:
			message_show.emit(tr("RUSH"), "", 1.0)
			wave_delay = 1.0
			wave_spawn.emit({
				"count": clampi(12 + int(_difficulty() * 3.0), 12, 20),
				"formation": "spread",
				"hp": _scaled_hp(4),
				"pattern": "aimed_slow",
				"cooldown": _scaled_cooldown(2.0),
				"enter_from": "top",
			})
			waiting_for_kills = true
		1:
			message_show.emit(tr("PINCER"), "", 1.0)
			wave_delay = 1.0
			var side_count: int = clampi(4 + int(_difficulty()), 4, 8)
			wave_spawn.emit({
				"count": side_count,
				"formation": "line",
				"hp": _scaled_hp(12),
				"pattern": "aimed",
				"cooldown": _scaled_cooldown(1.2),
				"enter_from": "left",
			})
			wave_spawn.emit({
				"count": side_count,
				"formation": "line",
				"hp": _scaled_hp(12),
				"pattern": "aimed",
				"cooldown": _scaled_cooldown(1.2),
				"enter_from": "right",
			})
			waiting_for_kills = true
		2:
			message_show.emit(tr("HEAVY"), "", 1.0)
			wave_delay = 1.0
			wave_spawn.emit({
				"count": clampi(3 + int(_difficulty() * 0.5), 3, 6),
				"formation": "center",
				"hp": _scaled_hp(30),
				"pattern": "circle",
				"cooldown": _scaled_cooldown(0.8),
				"enter_from": "top",
			})
			waiting_for_kills = true
		3:
			message_show.emit(tr("BARRAGE"), "", 1.0)
			wave_delay = 1.0
			wave_spawn.emit({
				"count": clampi(7 + int(_difficulty() * 2.0), 7, 14),
				"formation": "v",
				"hp": _scaled_hp(10),
				"pattern": "spiral",
				"cooldown": _scaled_cooldown(0.8),
				"enter_from": "top",
			})
			waiting_for_kills = true

func _spawn_bonus_wave() -> void:
	message_show.emit(tr("BONUS"), tr("XP_CHANCE"), 1.5)
	wave_delay = 1.5
	wave_spawn.emit({
		"count": clampi(40 + int(_difficulty() * 5.0), 40, 60),
		"formation": "spread",
		"hp": 3,
		"pattern": "aimed_slow",
		"cooldown": 999.0,
		"enter_from": "top",
		"chase_player": true,
	})
	waiting_for_kills = true

func _spawn_midboss_wave() -> void:
	message_show.emit(tr("DANGER"), tr("ELITE_APPROACHING"), 2.0)
	wave_delay = 2.0
	wave_spawn.emit({
		"count": 1,
		"formation": "center",
		"hp": _scaled_hp(150),
		"pattern": "spiral",
		"cooldown": _scaled_cooldown(0.5),
		"enter_from": "top",
		"is_elite": true,
		"is_midboss": true,
	})
	var escort_count: int = clampi(1 + int(_difficulty() * 0.5), 1, 3)
	wave_spawn.emit({
		"count": escort_count,
		"formation": "escort",
		"hp": _scaled_hp(10),
		"pattern": "aimed",
		"cooldown": _scaled_cooldown(1.5),
		"enter_from": "top",
	})
	waiting_for_kills = true

func _generate_stage10_wave() -> void:
	if wave_number % 3 == 0:
		if stage10_boss_index < 9:
			var recalled_stage: int = stage10_boss_index + 1
			var boss_name: String = tr(BOSS_NAME_KEYS[stage10_boss_index])
			message_show.emit(tr("RECALL"), boss_name, 2.0)
			wave_delay = 2.0
			boss_alive = true
			var recalled_hp: int = 200 + recalled_stage * 50
			boss_spawn.emit({
				"name": boss_name,
				"hp": _scaled_hp(recalled_hp),
				"boss_stage": recalled_stage,
			})
			stage10_boss_index += 1
			waiting_for_kills = true
			return
		else:
			# Final CHROMA CORE boss
			message_show.emit(tr("FINAL"), tr("STAGE_10"), 3.0)
			wave_delay = 3.0
			boss_alive = true
			boss_spawn.emit({
				"name": tr("STAGE_10"),
				"hp": _scaled_hp(700),
				"boss_stage": 10,
			})
			stage10_boss_index += 1
			waiting_for_kills = true
			return
	_spawn_random_wave()

func _generate_chroma_void_wave() -> void:
	# Every 20 waves: VOID PRISM boss
	if wave_number % 20 == 0 and wave_number > 0:
		message_show.emit(tr("WARNING"), tr("BOSS_11"), 3.0)
		wave_delay = 3.0
		boss_alive = true
		boss_spawn.emit({
			"name": tr("BOSS_11"),
			"hp": _scaled_hp(1000),
			"boss_stage": 11,
		})
		waiting_for_kills = true
		return
	# Mix of all enemy types with high intensity
	if wave_number % 5 == 0:
		_spawn_bonus_wave()
		return
	if wave_number % 7 == 0:
		_spawn_midboss_wave()
		return
	if randf() < 0.4:
		_spawn_surprise_wave()
		return
	_spawn_random_wave()

func _spawn_boss_wave() -> void:
	message_show.emit(tr("WARNING"), tr("BOSS_APPROACHING"), 3.0)
	wave_delay = 3.0
	boss_alive = true
	var boss_idx: int = clampi(GameData.stage - 1, 0, 8)
	var bname: String = tr(BOSS_NAME_KEYS[boss_idx]) if GameData.stage <= 9 else tr("STAGE_10")
	var boss_base_hp: int = 200 + GameData.stage * 50
	boss_spawn.emit({
		"name": bname,
		"hp": _scaled_hp(boss_base_hp),
	})
	waiting_for_kills = true

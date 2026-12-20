extends RefCounted
class_name StageData

## ステージのイベントを時系列で定義するデータクラス

class WaveEvent:
	var time: float          # 秒
	var type: String         # "wave", "boss", "wait", "message"
	var data: Dictionary

	func _init(t: float, tp: String, d: Dictionary = {}) -> void:
		time = t
		type = tp
		data = d

static func get_stage(stage_num: int) -> Array:
	match stage_num:
		1:
			return _stage_1()
		_:
			return _stage_1()  # TODO: more stages

static func _stage_1() -> Array:
	var events: Array = []

	# === OPENING (0:00 - 0:30) 静かな導入 ===
	events.append(WaveEvent.new(1.0, "message", {
		"text": "STAGE 1",
		"sub": "THE SHADOW AWAKENS",
		"duration": 2.0,
	}))

	# Wave 1: まっすぐ飛んでくる雑魚（チュートリアル的）
	events.append(WaveEvent.new(4.0, "wave", {
		"count": 3,
		"formation": "line",    # 横一列
		"hp": 8,
		"pattern": "aimed_slow",
		"cooldown": 2.0,
		"enter_from": "top",
	}))

	# Wave 2: 少し増える
	events.append(WaveEvent.new(18.0, "wave", {
		"count": 4,
		"formation": "v",       # V字編隊
		"hp": 10,
		"pattern": "circle_small",
		"cooldown": 1.8,
		"enter_from": "top",
	}))

	# === MIDDLE A (0:30 - 1:30) テンポアップ ===
	events.append(WaveEvent.new(32.0, "message", {
		"text": "WARNING",
		"duration": 1.5,
	}))

	# Wave 3: 左右から挟み撃ち
	events.append(WaveEvent.new(35.0, "wave", {
		"count": 3,
		"formation": "line",
		"hp": 12,
		"pattern": "aimed",
		"cooldown": 1.5,
		"enter_from": "left",
	}))
	events.append(WaveEvent.new(35.5, "wave", {
		"count": 3,
		"formation": "line",
		"hp": 12,
		"pattern": "aimed",
		"cooldown": 1.5,
		"enter_from": "right",
	}))

	# Wave 4: 円形弾の雑魚が中央に
	events.append(WaveEvent.new(55.0, "wave", {
		"count": 2,
		"formation": "center",
		"hp": 20,
		"pattern": "circle",
		"cooldown": 1.2,
		"enter_from": "top",
	}))

	# Wave 5: 大量の弱い敵（弾幕感を出す）
	events.append(WaveEvent.new(70.0, "wave", {
		"count": 6,
		"formation": "spread",
		"hp": 6,
		"pattern": "aimed_slow",
		"cooldown": 1.5,
		"enter_from": "top",
	}))

	# === MIDDLE B (1:30 - 2:30) 中ボス ===
	events.append(WaveEvent.new(95.0, "message", {
		"text": "DANGER",
		"sub": "ELITE APPROACHING",
		"duration": 2.0,
	}))

	# 中ボス: 硬い敵1体 + 護衛
	events.append(WaveEvent.new(98.0, "wave", {
		"count": 1,
		"formation": "center",
		"hp": 60,
		"pattern": "spiral",
		"cooldown": 0.8,
		"enter_from": "top",
		"is_elite": true,
		"is_midboss": true,
	}))
	events.append(WaveEvent.new(100.0, "wave", {
		"count": 2,
		"formation": "escort",
		"hp": 10,
		"pattern": "aimed",
		"cooldown": 1.5,
		"enter_from": "top",
	}))

	# === INTENSE (2:30 - 3:30) 激化 ===
	events.append(WaveEvent.new(150.0, "wave", {
		"count": 5,
		"formation": "v",
		"hp": 14,
		"pattern": "circle",
		"cooldown": 1.2,
		"enter_from": "top",
	}))

	events.append(WaveEvent.new(170.0, "wave", {
		"count": 4,
		"formation": "spread",
		"hp": 12,
		"pattern": "spiral",
		"cooldown": 1.0,
		"enter_from": "left",
	}))

	events.append(WaveEvent.new(185.0, "wave", {
		"count": 4,
		"formation": "spread",
		"hp": 12,
		"pattern": "aimed",
		"cooldown": 1.0,
		"enter_from": "right",
	}))

	# === CALM BEFORE STORM (3:30 - 4:00) 小休止 ===
	events.append(WaveEvent.new(210.0, "wait", {
		"duration": 5.0,
	}))

	events.append(WaveEvent.new(215.0, "message", {
		"text": "= WARNING =",
		"sub": "BOSS APPROACHING",
		"duration": 3.0,
	}))

	# === BOSS (4:00 - 5:00) ===
	events.append(WaveEvent.new(240.0, "boss", {
		"name": "SHADOW KING",
		"hp": 250,
	}))

	return events

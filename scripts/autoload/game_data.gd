extends Node

const SAVE_PATH: String = "user://save_data.json"

# 永続データ（セーブ対象）
var high_score: int = 0
var total_coins: int = 0
var total_points: int = 0
var intro_seen: bool = false
var selected_ship: int = 0
var unlocked_ships: Array = [0]
var unlocked_stages: Array = [1]
var control_side: int = 1  # 0=左手, 1=右手
var bgm_volume: float = 1.0  # 0.0〜1.0
var se_volume: float = 1.0   # 0.0〜1.0
var locale: String = "en"  # 初回起動は英語
var stage_high_scores: Dictionary = {}  # {1: 12345, 2: 0, ...}
var chroma_void_unlocked: bool = false  # エンブレムタップで解放
var chroma_void_cleared: bool = false   # CHROMA VOIDクリアで解放
var rainbow_mode: bool = false          # レインボーモードON/OFF
var autotest: bool = false

# 各ステージのクリアスコア（そのステージ内で達成すれば次が解放）
const STAGE_CLEAR_SCORES: Array[int] = [80000, 100000, 120000, 150000, 180000, 200000, 250000, 300000, 350000]

# Ship system
const SHIP_NAMES: Array[String] = ["VIPER", "SHARK", "MANTIS", "PHOENIX", "WRAITH", "PRISM"]
const SHIP_COSTS: Array[int] = [0, 600, 1200, 2500, 5000, 0]
const SHIP_HP: Array[int] = [100, 80, 100, 140, 70, 100]
const SHIP_SPEED: Array[float] = [400.0, 500.0, 400.0, 360.0, 440.0, 420.0]
const SHIP_DESC: Array[String] = ["BALANCED", "HIGH SPEED", "XP BOOST", "HIGH HP", "DUAL SHOT", "ALL SKILLS"]

func get_ship_color(idx: int) -> Color:
	match idx:
		1: return Color(0.3, 0.6, 1.0)
		2: return Color(0, 0.8, 0.3)
		3: return Color(1, 0.5, 0.1)
		4: return Color(0.7, 0.3, 1.0)
		5: return Color.from_hsv(fmod(Time.get_ticks_msec() * 0.0003, 1.0), 0.9, 1.0)
	return Color.RED

func is_all_stages_cleared() -> bool:
	for uid: Variant in unlocked_stages:
		if int(uid) == 11:
			return true
	return false

# セッションデータ（ゲームごとにリセット）
var score: int = 0
var coins: int = 0
var stage: int = 1
var hp: int = 100
var max_hp: int = 100
var hit_flash: float = 0.0

# Level-up system
var xp: int = 0
var level: int = 1
var skill_shot_spread: int = 0   # 0-5 (0=1 shot default)
var skill_guard_orbs: int = 0    # 0-5
var skill_homing: int = 0       # 0-5
var skill_exp_up: int = 0       # 0-5 (XP倍率アップ)
var skill_speed_up: int = 0     # 0-5 (射撃速度アップ)
var skill_magnet: int = 0       # 0-5
var skill_regen: int = 0        # 0-5
var skill_piercing: int = 0    # 0-5
var skill_laser: int = 0       # 0-5
var skill_bomb: int = 0        # 0-5
var skill_shield: int = 0     # 0-5
var skill_luck: int = 0       # 0-5 (ドロップ率UP)
var skill_slow: int = 0       # 0-5 (敵弾速度低下)
var bomb_stock: int = 0

const MAX_SKILL_POINTS: int = 30

func total_skill_points() -> int:
	return skill_shot_spread + skill_guard_orbs + skill_homing + skill_exp_up + skill_speed_up + skill_magnet + skill_regen + skill_piercing + skill_laser + skill_bomb + skill_shield + skill_luck + skill_slow

func xp_to_next_level() -> int:
	return 10 + (level - 1) * 8

func add_xp(amount: int) -> bool:
	xp += amount
	if xp >= xp_to_next_level():
		xp -= xp_to_next_level()
		level += 1
		return true
	return false

# Chroma unlocked by defeating bosses
var unlocked_colors: Array[Color] = []

const ALL_COLORS: Array[Color] = [
	Color.RED,            # Stage 1 クリア
	Color(0, 0.4, 1.0),  # Stage 2 クリア（青）
	Color(0, 0.8, 0.3),  # Stage 3 クリア（緑）
	Color(1, 0.8, 0),    # Stage 4 クリア（黄）
	Color(0.7, 0.2, 1.0),# Stage 5 クリア（紫）
	Color(0.5, 0.9, 1.0),# Stage 6 クリア（水色）
	Color(1, 0.3, 0.1),  # Stage 7 クリア（オレンジ）
	Color(1, 0, 0.8),    # Stage 8 クリア（ピンク）
	Color(0.4, 0.4, 0.6),# Stage 9 クリア（灰紫）
]

func unlock_next_color() -> Color:
	if unlocked_colors.size() < ALL_COLORS.size():
		var c: Color = ALL_COLORS[unlocked_colors.size()]
		unlocked_colors.append(c)
		return c
	return Color.WHITE

func _ready() -> void:
	autotest = OS.get_cmdline_user_args().has("--autotest")
	if autotest:
		seed(20261220)
		selected_ship = 0
		stage = 1
		max_hp = SHIP_HP[selected_ship]
		hp = max_hp
	else:
		load_data()
	if locale != "":
		TranslationServer.set_locale(locale)

func finalize_session() -> void:
	if autotest:
		return
	# セッション終了時にハイスコア・コイン・ポイントを永続化
	if score > high_score:
		high_score = score
	var stage_key: String = str(stage)
	if score > int(stage_high_scores.get(stage_key, 0)):
		stage_high_scores[stage_key] = score
	total_coins += coins
	total_points += score
	coins = 0  # 二重加算防止
	save_data()

func reset() -> void:
	finalize_session()
	# セッションリセット
	score = 0
	stage = 1
	max_hp = SHIP_HP[selected_ship]
	hp = max_hp
	hit_flash = 0.0
	xp = 0
	level = 1
	skill_shot_spread = 0
	skill_guard_orbs = 0
	skill_homing = 0
	skill_exp_up = 0
	skill_speed_up = 0
	skill_magnet = 0
	skill_regen = 0
	skill_piercing = 0
	skill_laser = 0
	skill_bomb = 0
	skill_shield = 0
	skill_luck = 0
	skill_slow = 0
	bomb_stock = 0
	coins = 0
	# WRAITH: start with Shot Spread Lv1
	if selected_ship == 4:
		skill_shot_spread = 1
	# PRISM: start with all skills at Lv3
	if selected_ship == 5:
		skill_shot_spread = 3
		skill_guard_orbs = 3
		skill_homing = 3
		skill_exp_up = 3
		skill_speed_up = 3
		skill_magnet = 3
		skill_regen = 3
		skill_piercing = 3
		skill_laser = 3
		skill_bomb = 3
		skill_shield = 3
		skill_luck = 3
		skill_slow = 3

func save_data() -> void:
	if autotest:
		return
	var data: Dictionary = {
		"high_score": high_score,
		"total_coins": total_coins,
		"total_points": total_points,
		"intro_seen": intro_seen,
		"selected_ship": selected_ship,
		"unlocked_ships": unlocked_ships,
		"unlocked_stages": unlocked_stages,
		"control_side": control_side,
		"bgm_volume": bgm_volume,
		"se_volume": se_volume,
		"locale": locale,
		"stage_high_scores": stage_high_scores,
		"chroma_void_unlocked": chroma_void_unlocked,
		"chroma_void_cleared": chroma_void_cleared,
		"rainbow_mode": rainbow_mode,
	}
	var file: FileAccess = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file:
		file.store_string(JSON.stringify(data))
		file.close()

func load_data() -> void:
	if autotest:
		return
	if not FileAccess.file_exists(SAVE_PATH):
		return
	var file: FileAccess = FileAccess.open(SAVE_PATH, FileAccess.READ)
	if not file:
		return
	var text: String = file.get_as_text()
	file.close()
	var json: JSON = JSON.new()
	if json.parse(text) != OK:
		return
	var data: Variant = json.data
	if data is Dictionary:
		high_score = int(data.get("high_score", 0))
		total_coins = int(data.get("total_coins", 0))
		total_points = int(data.get("total_points", 0))
		intro_seen = bool(data.get("intro_seen", false))
		selected_ship = int(data.get("selected_ship", 0))
		var stages_raw: Variant = data.get("unlocked_stages", [1])
		unlocked_stages = []
		if stages_raw is Array:
			for s: Variant in stages_raw:
				unlocked_stages.append(int(s))
		else:
			unlocked_stages = [1]
		control_side = int(data.get("control_side", 1))
		bgm_volume = float(data.get("bgm_volume", 1.0))
		se_volume = float(data.get("se_volume", 1.0))
		locale = str(data.get("locale", "en"))
		if locale.is_empty():
			locale = "en"
		var shs: Variant = data.get("stage_high_scores", {})
		stage_high_scores = {}
		if shs is Dictionary:
			for k: Variant in shs:
				stage_high_scores[str(k)] = int(shs[k])
		chroma_void_unlocked = bool(data.get("chroma_void_unlocked", false))
		chroma_void_cleared = bool(data.get("chroma_void_cleared", false))
		rainbow_mode = bool(data.get("rainbow_mode", false))
		var ships_raw: Variant = data.get("unlocked_ships", [0])
		unlocked_ships = []
		if ships_raw is Array:
			for s: Variant in ships_raw:
				unlocked_ships.append(int(s))
		else:
			unlocked_ships = [0]

extends Node

# === BGM Manager ===
# ステージBGMの再生・フェードアウト・ループ管理

var _player: AudioStreamPlayer = null
var _fade_duration: float = 3.0  # フェードアウト秒数
var _fade_timer: float = 0.0
var _fading: bool = false
var _song_length: float = 0.0
var _base_volume_db: float = -6.0
var _current_path: String = ""

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_create_player()

func _create_player() -> void:
	_player = AudioStreamPlayer.new()
	_player.bus = "Master"
	_player.finished.connect(_on_bgm_finished)
	add_child(_player)

func _on_bgm_finished() -> void:
	if is_instance_valid(_player) and not _fading and _current_path != "":
		_player.play()

func _get_bgm_db() -> float:
	if GameData.bgm_volume <= 0.0:
		return -80.0
	return _base_volume_db + linear_to_db(GameData.bgm_volume)

func apply_volume() -> void:
	if is_instance_valid(_player) and _player.playing and not _fading:
		_player.volume_db = _get_bgm_db()

func _play_bgm(path: String) -> void:
	if not is_instance_valid(_player):
		_create_player()
	# 同じBGMが再生中ならスキップ
	if _current_path == path and _player.playing:
		return
	var stream: AudioStream = load(path)
	if stream == null:
		push_warning("BGM file not found: " + path)
		return
	_current_path = path
	_player.stream = stream
	_player.volume_db = _get_bgm_db()
	_song_length = stream.get_length()
	_fading = false
	_fade_timer = 0.0
	_player.play()

func play_stage_bgm() -> void:
	_play_bgm("res://assets/audio/pixel_drift_armada.mp3")

func play_title_bgm() -> void:
	_play_bgm("res://assets/audio/new_orbit_startup.mp3")

func play_boss_bgm() -> void:
	_play_bgm("res://assets/audio/final_wave.mp3")

func stop_bgm() -> void:
	if is_instance_valid(_player):
		_player.stop()
	_fading = false
	_current_path = ""

func stop() -> void:
	stop_bgm()

func cleanup() -> void:
	stop_bgm()
	if not is_instance_valid(_player):
		return
	_player.stream = null
	_player.queue_free()
	_player = null

func pause() -> void:
	if is_instance_valid(_player) and _player.playing:
		_player.stream_paused = true

func resume() -> void:
	if is_instance_valid(_player) and _player.stream_paused:
		_player.stream_paused = false

func _process(delta: float) -> void:
	if not is_instance_valid(_player) or not _player.playing:
		return
	var pos: float = _player.get_playback_position()
	var fade_start: float = _song_length - _fade_duration
	# フェードアウト開始
	if pos >= fade_start and not _fading:
		_fading = true
		_fade_timer = 0.0
	if _fading:
		_fade_timer += delta
		var fade_progress: float = clampf(_fade_timer / _fade_duration, 0.0, 1.0)
		# リニアフェードアウト → dB変換
		var vol: float = 1.0 - fade_progress
		if vol <= 0.01:
			# フェード完了 → ループ再開
			_player.stop()
			_player.volume_db = _get_bgm_db()
			_fading = false
			_fade_timer = 0.0
			_player.play()
		else:
			_player.volume_db = _get_bgm_db() + linear_to_db(vol)

extends Node

const SCENE_PATHS: Array[String] = [
	"res://scenes/splash.tscn",
	"res://scenes/intro.tscn",
	"res://scenes/title.tscn",
	"res://scenes/stage_select.tscn",
	"res://scenes/hangar.tscn",
	"res://scenes/settings.tscn",
	"res://scenes/game.tscn",
]

const AUDIO_PATHS: Array[String] = [
	"res://assets/audio/new_orbit_startup.mp3",
	"res://assets/audio/pixel_drift_armada.mp3",
	"res://assets/audio/final_wave.mp3",
]

var failures: int = 0

func _ready() -> void:
	await _run_tests()

func _run_tests() -> void:
	var save_before: Dictionary = _save_snapshot()
	for scene_path: String in SCENE_PATHS:
		var packed_scene: PackedScene = load(scene_path) as PackedScene
		if packed_scene == null:
			_report("scene=" + scene_path, false)
			continue
		var instance: Node = packed_scene.instantiate()
		add_child(instance)
		for _frame: int in 60:
			await get_tree().process_frame
		instance.queue_free()
		await get_tree().process_frame
		await get_tree().process_frame
		_report("scene=" + scene_path, true)

	BgmManager.stop_bgm()
	BgmManager._player.stream = null

	for audio_path: String in AUDIO_PATHS:
		var audio_stream: Resource = ResourceLoader.load(audio_path)
		_report("audio=" + audio_path, audio_stream is AudioStream)
		audio_stream = null
	for _frame: int in 10:
		await get_tree().process_frame

	var compatibility: bool = ProjectSettings.get_setting("rendering/renderer/rendering_method") == "gl_compatibility"
	compatibility = compatibility and ProjectSettings.get_setting("rendering/renderer/rendering_method.mobile") == "gl_compatibility"
	_report("renderer=Compatibility", compatibility)
	_report("save_data unchanged", _save_snapshot() == save_before)
	_report("Web preset excludes tests and export", _web_preset_excludes_local_files())
	print("SMOKE TESTS failures=%d" % failures)
	get_tree().quit()

func _save_snapshot() -> Dictionary:
	var exists: bool = FileAccess.file_exists(GameData.SAVE_PATH)
	var contents: String = ""
	if exists:
		var file: FileAccess = FileAccess.open(GameData.SAVE_PATH, FileAccess.READ)
		if file:
			contents = file.get_as_text()
			file.close()
	return {"exists": exists, "contents": contents}

func _web_preset_excludes_local_files() -> bool:
	var config: ConfigFile = ConfigFile.new()
	if config.load("res://export_presets.cfg") != OK:
		return false
	var exclude_filter: String = str(config.get_value("preset.0", "exclude_filter", ""))
	var exclude_patterns: PackedStringArray = exclude_filter.split(",", false)
	var include_filter: String = str(config.get_value("preset.0", "include_filter", ""))
	var options_section: String = "preset.0.options"
	return config.get_value("preset.0", "name", "") == "Web" \
		and config.get_value("preset.0", "platform", "") == "Web" \
		and config.get_value("preset.0", "export_path", "") == "export/web/index.html" \
		and config.get_value(options_section, "variant/thread_support", true) == false \
		and config.get_value(options_section, "variant/extensions_support", true) == false \
		and config.get_value(options_section, "html/canvas_resize_policy", 0) == 2 \
		and config.get_value(options_section, "html/focus_canvas_on_start", false) == true \
		and include_filter.is_empty() \
		and exclude_patterns.has("tests/*") \
		and exclude_patterns.has("export/*")

func _report(check_name: String, passed: bool) -> void:
	if passed:
		print("SMOKE TEST %s PASS" % check_name)
	else:
		failures += 1
		print("SMOKE TEST %s FAIL" % check_name)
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
		if scene_path == "res://scenes/game.tscn":
			await _test_game_actions(instance as Node2D)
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
	_report("AdManager autoload and AdMob add-on removed", _ad_manager_and_addon_removed())
	_report("AdMob APIs absent from scripts", _scripts_have_no_ad_references("res://scripts"))
	_report("stretch aspect=keep", ProjectSettings.get_setting("display/window/stretch/aspect") == "keep")
	_report("fresh locale=en without save access", _fresh_locale_is_english())
	_report("save_data unchanged", _save_snapshot() == save_before)
	_report("Web preset excludes tests and export", _web_preset_excludes_local_files())
	print("SMOKE TESTS failures=%d" % failures)
	get_tree().quit()

func _ad_manager_and_addon_removed() -> bool:
	var config: ConfigFile = ConfigFile.new()
	if config.load("res://project.godot") != OK:
		return false
	var ad_manager_autoload: bool = config.has_section_key("autoload", "AdManager")
	var admob_addon: bool = DirAccess.dir_exists_absolute(ProjectSettings.globalize_path("res://addons/admob"))
	return not ad_manager_autoload and not admob_addon

func _scripts_have_no_ad_references(directory: String) -> bool:
	var dir: DirAccess = DirAccess.open(directory)
	if dir == null:
		return false
	for file_name: String in dir.get_files():
		if not file_name.ends_with(".gd"):
			continue
		var source: String = FileAccess.get_file_as_string(directory.path_join(file_name))
		if source.contains("AdManager") or source.contains("admob") or source.contains("RewardedAd") or source.contains("MobileAds"):
			return false
	for child_name: String in dir.get_directories():
		if not _scripts_have_no_ad_references(directory.path_join(child_name)):
			return false
	return true

func _fresh_locale_is_english() -> bool:
	var game_data_script: Script = load("res://scripts/autoload/game_data.gd") as Script
	if game_data_script == null:
		return false
	var fresh_game_data: Node = game_data_script.new() as Node
	if fresh_game_data == null:
		return false
	var is_english: bool = fresh_game_data.get("locale") == "en"
	fresh_game_data.free()
	return is_english

func _test_game_actions(game: Node2D) -> void:
	var ui: Node2D = game.get("ui_node") as Node2D
	if ui == null:
		_report("CONTINUE works once without ads", false)
		_report("AUTO toggles immediately", false)
		_report("SHUFFLE works once per level-up", false)
		return

	game.set("game_over", true)
	ui.set("continue_used", false)
	GameData.hp = 0
	game.call("_unhandled_input", _mouse_press(Vector2(360.0, 620.0)))
	var continued: bool = game.get("game_over") == false and GameData.hp == GameData.max_hp and ui.get("continue_used") == true
	game.set("game_over", true)
	GameData.hp = 0
	game.call("_unhandled_input", _mouse_press(Vector2(360.0, 620.0)))
	var second_continue_blocked: bool = game.get("game_over") == true and GameData.hp == 0 and ui.get("continue_used") == true
	_report("CONTINUE works once without ads", continued and second_continue_blocked)

	game.set("game_over", false)
	game.set("auto_play", false)
	ui.call("_input", _mouse_press(Vector2(50.0, 1240.0)))
	var auto_enabled: bool = game.get("auto_play") == true
	ui.call("_input", _mouse_press(Vector2(50.0, 1240.0)))
	var auto_disabled: bool = game.get("auto_play") == false
	_report("AUTO toggles immediately", auto_enabled and auto_disabled)

	for skill_name: String in ["skill_shot_spread", "skill_guard_orbs", "skill_homing", "skill_exp_up", "skill_speed_up", "skill_magnet", "skill_regen", "skill_piercing", "skill_laser", "skill_bomb", "skill_shield", "skill_luck", "skill_slow"]:
		GameData.set(skill_name, 0)
	game.set("paused_for_levelup", true)
	game.set("levelup_shuffled", false)
	game.set("levelup_choices", ["shot_spread", "guard_orbs", "homing"])
	var original_choices: Array = game.get("levelup_choices")
	game.call("_unhandled_input", _mouse_press(Vector2(360.0, 760.0)))
	var shuffled_once: bool = game.get("levelup_shuffled") == true and game.get("levelup_choices") != original_choices
	var shuffled_choices: Array = (game.get("levelup_choices") as Array).duplicate()
	game.call("_unhandled_input", _mouse_press(Vector2(360.0, 760.0)))
	var second_shuffle_blocked: bool = game.get("levelup_shuffled") == true and game.get("levelup_choices") == shuffled_choices
	_report("SHUFFLE works once per level-up", shuffled_once and second_shuffle_blocked)

func _mouse_press(position: Vector2) -> InputEventMouseButton:
	var event: InputEventMouseButton = InputEventMouseButton.new()
	event.button_index = MOUSE_BUTTON_LEFT
	event.pressed = true
	event.position = position
	return event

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
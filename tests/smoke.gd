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
		if scene_path == "res://scenes/title.tscn":
			_test_title_navigation(instance as Node2D)
			_test_title_credits(instance as Node2D)
		elif scene_path == "res://scenes/stage_select.tscn":
			_test_stage_select_navigation(instance as Node2D)
		elif scene_path == "res://scenes/hangar.tscn":
			_test_hangar_navigation(instance as Node2D)
		elif scene_path == "res://scenes/settings.tscn":
			_test_settings_navigation(instance as Node2D)
		elif scene_path == "res://scenes/game.tscn":
			await _test_game_actions(instance as Node2D)
		instance.queue_free()
		await get_tree().process_frame
		await get_tree().process_frame
		_report("scene=" + scene_path, true)

	BgmManager.cleanup()
	SfxManager.cleanup()

	for audio_path: String in AUDIO_PATHS:
		var audio_stream: Resource = ResourceLoader.load(audio_path)
		_report("audio=" + audio_path, audio_stream is AudioStream)
		audio_stream = null
	for _frame: int in 10:
		await get_tree().process_frame
	var audio_clean: bool = BgmManager._player == null and SfxManager._pool.is_empty()
	for player: AudioStreamPlayer in SfxManager._pool:
		audio_clean = audio_clean and player.stream == null and not player.playing
	_report("audio managers release playback streams", audio_clean)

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

func _test_title_navigation(title: Node2D) -> void:
	title.set("show_skills", false)
	title.set("focus_index", 0)
	title.call("_unhandled_input", _key_press(KEY_DOWN))
	var down_moved_focus: bool = title.get("focus_index") == 1
	title.call("_unhandled_input", _key_press(KEY_TAB))
	var tab_moved_focus: bool = title.get("focus_index") == 2
	title.set("show_skills", true)
	title.set("skill_scroll", 100.0)
	title.call("_unhandled_input", _key_press(KEY_DOWN))
	var skills_scroll_with_keyboard: bool = title.get("skill_scroll") > 100.0
	title.set("show_skills", false)
	_report("title keyboard focus and skill scrolling", down_moved_focus and tab_moved_focus and skills_scroll_with_keyboard)

func _test_title_credits(title: Node2D) -> void:
	var original_show_skills: bool = title.get("show_skills")
	var original_show_credits: bool = title.get("show_credits")
	var original_focus_index: int = title.get("focus_index")
	var original_skill_scroll: float = title.get("skill_scroll")
	title.set("show_skills", false)
	title.set("show_credits", false)
	title.set("focus_index", 0)
	var options: Array[String] = title.call("_get_menu_options")
	var menu_order_correct: bool = options.size() >= 4 and options[0] == "start" and options[1] == "skills" \
		and options[2] == "credits" and options[3] == "settings"
	title.call("_unhandled_input", _key_press(KEY_DOWN))
	title.call("_unhandled_input", _key_press(KEY_DOWN))
	var credits_focused: bool = title.get("focus_index") == 2 and options[title.get("focus_index")] == "credits"
	title.call("_unhandled_input", _key_press(KEY_ENTER))
	var keyboard_opened: bool = title.get("show_credits") == true
	var focus_while_open: int = title.get("focus_index")
	title.call("_unhandled_input", _key_press(KEY_DOWN))
	title.call("_unhandled_input", _joy_button(JOY_BUTTON_DPAD_DOWN))
	var credits_locked_focus: bool = title.get("focus_index") == focus_while_open
	title.call("_unhandled_input", _key_press(KEY_ESCAPE))
	var keyboard_closed: bool = title.get("show_credits") == false
	_report("title credits keyboard navigation and close", menu_order_correct and credits_focused and keyboard_opened and keyboard_closed)
	_report("title credits blocks navigation while open", credits_locked_focus)

	title.call("_unhandled_input", _mouse_press(Vector2(360.0, 1215.0)))
	var mouse_opened: bool = title.get("show_credits") == true
	title.call("_unhandled_input", _mouse_press(Vector2(80.0, 42.0)))
	var mouse_closed: bool = title.get("show_credits") == false
	_report("title credits mouse open and BACK close", mouse_opened and mouse_closed)
	title.set("show_skills", original_show_skills)
	title.set("show_credits", original_show_credits)
	title.set("focus_index", original_focus_index)
	title.set("skill_scroll", original_skill_scroll)

func _test_stage_select_navigation(stage_select: Node2D) -> void:
	stage_select.set("focus_index", 2)
	stage_select.call("_unhandled_input", _key_press(KEY_DOWN))
	var moved_down: bool = stage_select.get("focus_index") == 4
	stage_select.call("_unhandled_input", _joy_axis(JOY_AXIS_LEFT_Y, -1.0))
	var stick_moved_up: bool = stage_select.get("focus_index") == 2
	_report("stage select keyboard and stick navigation", moved_down and stick_moved_up)

func _test_hangar_navigation(hangar: Node2D) -> void:
	hangar.set("focus_index", 0)
	hangar.call("_unhandled_input", _key_press(KEY_DOWN))
	var moved_to_first_ship: bool = hangar.get("focus_index") == 1
	hangar.call("_unhandled_input", _key_press(KEY_UP))
	_report("hangar keyboard navigation", moved_to_first_ship and hangar.get("focus_index") == 0)

func _test_settings_navigation(settings: Node2D) -> void:
	settings.call("_input", _key_press(KEY_DOWN))
	var moved_to_language: bool = settings.get("focus_index") == 2
	settings.call("_input", _key_press(KEY_RIGHT))
	_report("settings keyboard grid navigation", moved_to_language and settings.get("focus_index") == 3)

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
	game.set("game_over", true)
	ui.set("continue_used", false)
	GameData.hp = 0
	game.call("_unhandled_input", _key_press(KEY_ENTER))
	var keyboard_continue_works: bool = game.get("game_over") == false and GameData.hp == GameData.max_hp and ui.get("continue_used") == true
	_report("CONTINUE works with keyboard", keyboard_continue_works)

	game.set("game_over", false)
	game.set("auto_play", false)
	ui.call("_input", _mouse_press(Vector2(50.0, 1240.0)))
	var auto_enabled: bool = game.get("auto_play") == true
	ui.call("_input", _mouse_press(Vector2(50.0, 1240.0)))
	var auto_disabled: bool = game.get("auto_play") == false
	_report("AUTO toggles immediately", auto_enabled and auto_disabled)
	ui.call("_input", _key_press(KEY_F))
	var auto_enabled_by_key: bool = game.get("auto_play") == true
	ui.call("_input", _joy_button(JOY_BUTTON_Y))
	var auto_disabled_by_pad: bool = game.get("auto_play") == false
	_report("AUTO keyboard and controller toggles", auto_enabled_by_key and auto_disabled_by_pad)

	var player: Area2D = game.get("player") as Area2D
	var start_position: Vector2 = player.position
	Input.action_press("ui_right")
	player.call("_process", 0.1)
	Input.action_release("ui_right")
	var keyboard_moved: bool = player.position.x > start_position.x
	player.position = start_position
	player.auto_play = true
	Input.action_press("ui_left")
	player.call("_process", 0.1)
	Input.action_release("ui_left")
	var auto_ignored_input: bool = player.position == start_position
	player.auto_play = false
	var touch_start: Vector2 = player.position
	player.call("_unhandled_input", _mouse_press(touch_start))
	var drag: InputEventMouseMotion = InputEventMouseMotion.new()
	drag.position = touch_start + Vector2(30.0, 0.0)
	player.call("_unhandled_input", drag)
	player.auto_play = true
	player.call("_process", 0.01)
	var auto_ignored_touch: bool = player.position == touch_start
	player.auto_play = false
	player.call("_process", 0.01)
	var mouse_drag_moved: bool = player.position.x > touch_start.x
	var release: InputEventMouseButton = _mouse_press(touch_start)
	release.pressed = false
	player.call("_unhandled_input", release)
	_report("player keyboard movement, AUTO guard and mouse drag", keyboard_moved and auto_ignored_input and auto_ignored_touch and mouse_drag_moved)

	ui.call("_input", _key_press(KEY_ESCAPE))
	var pause_opened: bool = game.get("paused_menu") == true and get_tree().paused
	ui.call("_input", _key_press(KEY_DOWN))
	var pause_focus_moved: bool = ui.get("_pause_focus_index") == 1
	ui.call("_input", _joy_button(JOY_BUTTON_B))
	var pause_closed: bool = game.get("paused_menu") == false and not get_tree().paused
	_report("pause keyboard and controller actions", pause_opened and pause_focus_moved and pause_closed)
	player.is_touching = true
	ui.call("_input", _key_press(KEY_ESCAPE))
	var drag_released_on_pause: bool = game.get("paused_menu") == true and player.is_touching == false
	ui.call("_input", _key_press(KEY_ESCAPE))
	_report("pause stops active player drag", drag_released_on_pause)

	ui.call("_input", _mouse_press(Vector2(675.0, 1240.0)))
	var pause_button_opened: bool = game.get("paused_menu") == true and ui.get("_pause_focus_index") == 0
	ui.call("_input", _mouse_press(Vector2(675.0, 1240.0)))
	var pause_button_closed: bool = game.get("paused_menu") == false and not get_tree().paused
	_report("pause button mouse toggles", pause_button_opened and pause_button_closed)
	if game.get("paused_menu"):
		ui.call("_input", _key_press(KEY_ESCAPE))
	ui.call("_input", _key_press(KEY_ESCAPE))
	ui.call("_input", _mouse_press(Vector2(360.0, 605.0)))
	var mouse_resume_works: bool = game.get("paused_menu") == false and not get_tree().paused
	_report("pause RESUME mouse click", mouse_resume_works)

	ui.call("_input", _key_press(KEY_ESCAPE))
	ui.call("_input", _mouse_press(Vector2(360.0, 675.0)))
	var settings_opened_from_pause: bool = is_instance_valid(ui.get("_settings_node")) and game.get("paused_menu") == true
	var settings_node: Node2D = ui.get("_settings_node") as Node2D
	if is_instance_valid(settings_node):
		var original_autotest: bool = GameData.autotest
		GameData.autotest = true
		settings_node.call("_input", _key_press(KEY_ESCAPE))
		GameData.autotest = original_autotest
		await get_tree().process_frame
	var settings_closed_to_pause: bool = not is_instance_valid(ui.get("_settings_node")) and game.get("paused_menu") == true and get_tree().paused
	ui.call("_input", _mouse_press(Vector2(360.0, 605.0)))
	var resumed_after_settings: bool = game.get("paused_menu") == false and not get_tree().paused
	_report("pause SETTINGS mouse open and return", settings_opened_from_pause and settings_closed_to_pause and resumed_after_settings)

	ui.call("_input", _key_press(KEY_ESCAPE))
	var other_pause_clicks_ignored: bool = true
	for option_y: float in [605.0, 675.0, 745.0]:
		for button_index: int in [MOUSE_BUTTON_RIGHT, MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]:
			ui.call("_input", _mouse_press(Vector2(360.0, option_y), button_index))
			other_pause_clicks_ignored = other_pause_clicks_ignored and game.get("paused_menu") == true and not is_instance_valid(ui.get("_settings_node"))
	ui.call("_input", _mouse_press(Vector2(360.0, 605.0)))
	var ignored_clicks_resumed: bool = game.get("paused_menu") == false and not get_tree().paused
	_report("pause ignores right-click and wheel", other_pause_clicks_ignored and ignored_clicks_resumed)
	BgmManager.play_stage_bgm()
	ui.call("_stop_bgm_before_quit")
	_report("pause QUIT stops BGM without error", not BgmManager._player.playing)

	for skill_name: String in ["skill_shot_spread", "skill_guard_orbs", "skill_homing", "skill_exp_up", "skill_speed_up", "skill_magnet", "skill_regen", "skill_piercing", "skill_laser", "skill_bomb", "skill_shield", "skill_luck", "skill_slow"]:
		GameData.set(skill_name, 0)
	game.set("paused_for_levelup", true)
	game.set("levelup_shuffled", false)
	var shuffle_test_choices: Array[String] = ["shot_spread", "guard_orbs", "homing"]
	game.set("levelup_choices", shuffle_test_choices)
	var original_choices: Array = game.get("levelup_choices")
	game.call("_unhandled_input", _mouse_press(Vector2(360.0, 760.0)))
	var shuffled_once: bool = game.get("levelup_shuffled") == true and game.get("levelup_choices") != original_choices
	var shuffled_choices: Array = (game.get("levelup_choices") as Array).duplicate()
	game.call("_unhandled_input", _mouse_press(Vector2(360.0, 760.0)))
	var second_shuffle_blocked: bool = game.get("levelup_shuffled") == true and game.get("levelup_choices") == shuffled_choices
	_report("SHUFFLE works once per level-up", shuffled_once and second_shuffle_blocked)

	game.set("levelup_shuffled", false)
	game.set("paused_for_levelup", true)
	var number_test_choices: Array[String] = ["shot_spread", "guard_orbs", "homing"]
	game.set("levelup_choices", number_test_choices)
	game.set("selected_levelup_index", 0)
	game.call("_unhandled_input", _key_press(KEY_RIGHT))
	var card_focus_moved: bool = game.get("selected_levelup_index") == 1
	var number_event: InputEventKey = _key_press(KEY_2)
	game.call("_unhandled_input", number_event)
	var keyboard_card_selected: bool = game.get("paused_for_levelup") == false and GameData.skill_guard_orbs == 1
	_report("level-up keyboard focus", card_focus_moved)
	_report("level-up number-key selection", keyboard_card_selected)

	game.set("stage_cleared", true)
	game.set("end_menu_focus_quit", false)
	game.call("_unhandled_input", _key_press(KEY_DOWN))
	var stage_clear_focus_moved: bool = game.get("end_menu_focus_quit") == true
	game.call("_unhandled_input", _key_press(KEY_UP))
	var stage_clear_focus_returned: bool = game.get("end_menu_focus_quit") == false
	game.set("stage_cleared", false)
	game.set("game_over", true)
	ui.set("continue_used", false)
	game.set("end_menu_focus_quit", false)
	game.call("_unhandled_input", _key_press(KEY_DOWN))
	var game_over_focus_moved: bool = game.get("end_menu_focus_quit") == true
	game.set("game_over", false)
	_report("stage clear and game over keyboard selection", stage_clear_focus_moved and stage_clear_focus_returned and game_over_focus_moved)

func _mouse_press(position: Vector2, button_index: int = MOUSE_BUTTON_LEFT) -> InputEventMouseButton:
	var event: InputEventMouseButton = InputEventMouseButton.new()
	event.button_index = button_index
	event.pressed = true
	event.position = position
	return event

func _key_press(keycode: int) -> InputEventKey:
	var event: InputEventKey = InputEventKey.new()
	event.keycode = keycode
	event.physical_keycode = keycode
	event.pressed = true
	return event

func _joy_button(button_index: int) -> InputEventJoypadButton:
	var event: InputEventJoypadButton = InputEventJoypadButton.new()
	event.button_index = button_index
	event.pressed = true
	return event

func _joy_axis(axis: int, value: float) -> InputEventJoypadMotion:
	var event: InputEventJoypadMotion = InputEventJoypadMotion.new()
	event.axis = axis
	event.axis_value = value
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
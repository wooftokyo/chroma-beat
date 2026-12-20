extends Node2D

const InputUtil = preload("res://scripts/input_util.gd")

var scroll_y: float = DrawUtil.vh
var scroll_speed: float = 60.0
var skip_timer: float = 0.5
var lines: Array[String] = []
var ui_canvas: CanvasLayer = null
var ui_node: Node2D = null

func _ready() -> void:
	_setup_ui()
	_setup_text()

func _setup_ui() -> void:
	ui_canvas = CanvasLayer.new()
	ui_canvas.layer = 102
	add_child(ui_canvas)
	ui_node = Node2D.new()
	ui_node.set_script(load("res://scripts/intro_ui.gd"))
	ui_node.intro = self
	ui_canvas.add_child(ui_node)

func _setup_text() -> void:
	lines = [
		"",
		tr("INTRO_1_1"),
		"",
		"",
		tr("INTRO_1_2"),
		"",
		tr("INTRO_2_1"),
		tr("INTRO_2_2"),
		tr("INTRO_2_3"),
		"",
		"",
		tr("INTRO_3_1"),
		tr("INTRO_3_2"),
		"",
		"",
		tr("INTRO_4_1"),
		tr("INTRO_4_2"),
		"",
		tr("INTRO_5_1"),
		tr("INTRO_5_2"),
		tr("INTRO_5_3"),
		"",
		"",
		"",
		tr("INTRO_6"),
		"",
		"",
		"",
		"",
	]

func _process(delta: float) -> void:
	skip_timer -= delta
	scroll_y -= scroll_speed * delta
	queue_redraw()

	var total_height: float = float(lines.size()) * 40.0
	if scroll_y < -total_height:
		_start_game()

func _draw() -> void:
	draw_rect(Rect2(0, 0, DrawUtil.vw, DrawUtil.vh), Color.BLACK)

func _unhandled_input(event: InputEvent) -> void:
	if skip_timer > 0:
		return
	if InputUtil.is_confirm(event) or InputUtil.is_back(event):
		SfxManager.play_button()
		_start_game()
	elif event is InputEventMouseButton:
		var mb: InputEventMouseButton = event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_LEFT and mb.pressed:
			SfxManager.play_button()
			_start_game()

func _start_game() -> void:
	GameData.intro_seen = true
	GameData.save_data()
	get_tree().change_scene_to_file("res://scenes/stage_select.tscn")

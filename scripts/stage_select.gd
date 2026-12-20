extends Node2D

var time: float = 0.0
var focus_index: int = 2
var _stick_nav_cooldown: float = 0.0
var ui_canvas: CanvasLayer = null
var ui_node: Node2D = null
const InputUtil = preload("res://scripts/input_util.gd")

func _ready() -> void:
	for unlocked_stage: Variant in GameData.unlocked_stages:
		if int(unlocked_stage) <= 10:
			focus_index = maxi(focus_index, int(unlocked_stage) + 1)
	if GameData.chroma_void_unlocked:
		focus_index = 12
	ui_canvas = CanvasLayer.new()
	ui_canvas.layer = 102
	add_child(ui_canvas)
	ui_node = Node2D.new()
	ui_node.set_script(load("res://scripts/stage_select_ui.gd"))
	ui_node.stage_select = self
	ui_canvas.add_child(ui_node)

func _process(delta: float) -> void:
	time += delta
	_stick_nav_cooldown = maxf(0.0, _stick_nav_cooldown - delta)
	queue_redraw()

func _draw() -> void:
	draw_rect(Rect2(0, 0, DrawUtil.vw, DrawUtil.vh), Color.BLACK)

	# Starfield
	var star_seed: int = 99
	for i: int in 40:
		star_seed = (star_seed * 1103515245 + 12345) & 0x7FFFFFFF
		var sx: float = float(star_seed % int(DrawUtil.vw))
		star_seed = (star_seed * 1103515245 + 12345) & 0x7FFFFFFF
		var sy: float = fmod(float(star_seed % int(DrawUtil.vh)) + time * 10.0 * (0.5 + float(i % 3) * 0.3), DrawUtil.vh)
		var brightness: float = 0.1 + float(i % 4) * 0.06
		draw_rect(Rect2(sx, sy, 2, 2), Color(brightness, brightness, brightness))

func _unhandled_input(event: InputEvent) -> void:
	if InputUtil.is_back(event):
		SfxManager.play_back()
		get_tree().change_scene_to_file("res://scenes/title.tscn")
		get_viewport().set_input_as_handled()
		return
	var direction: Vector2i = InputUtil.direction(event)
	if event is InputEventJoypadMotion and direction != Vector2i.ZERO:
		if _stick_nav_cooldown > 0.0:
			return
		_stick_nav_cooldown = 0.18
	if direction != Vector2i.ZERO:
		_move_focus(direction)
		get_viewport().set_input_as_handled()
		return
	if InputUtil.is_confirm(event):
		_activate_focus()
		get_viewport().set_input_as_handled()
		return
	if event is InputEventMouseButton:
		var mb: InputEventMouseButton = event as InputEventMouseButton
		if mb.pressed:
			# BACKボタン
			if mb.position.x >= 20 and mb.position.x <= 140 and mb.position.y >= 20 and mb.position.y <= 65:
				SfxManager.play_back()
				get_tree().change_scene_to_file("res://scenes/title.tscn")
				return
			# HANGARボタン
			if mb.position.x >= 560 and mb.position.x <= 700 and mb.position.y >= 20 and mb.position.y <= 65:
				SfxManager.play_button()
				get_tree().change_scene_to_file("res://scenes/hangar.tscn")
				return
			# ステージボタン判定
			var col_count: int = 2
			var btn_w: float = 280.0
			var btn_h: float = 120.0
			var gap_x: float = 40.0
			var gap_y: float = 30.0
			var start_x: float = (DrawUtil.vw - (btn_w * float(col_count) + gap_x * float(col_count - 1))) / 2.0
			var start_y: float = 200.0
			for si: int in 10:
				var col: int = si % col_count
				var row: int = si / col_count
				var bx: float = start_x + float(col) * (btn_w + gap_x)
				var by: float = start_y + float(row) * (btn_h + gap_y)
				if mb.position.x >= bx and mb.position.x <= bx + btn_w and mb.position.y >= by and mb.position.y <= by + btn_h:
					_activate_stage(si + 1)
					return
			# CHROMA VOID button
			if GameData.chroma_void_unlocked:
				var void_y: float = start_y + 5.0 * (btn_h + gap_y) + 20.0
				var void_w: float = 600.0
				var void_x: float = (DrawUtil.vw - void_w) / 2.0
				var void_h: float = 100.0
				if mb.position.x >= void_x and mb.position.x <= void_x + void_w and mb.position.y >= void_y and mb.position.y <= void_y + void_h:
					_activate_stage(11)
					return

func _move_focus(direction: Vector2i) -> void:
	if focus_index <= 1:
		if direction.x != 0:
			focus_index = 1 - focus_index
		elif direction.y > 0:
			focus_index = 2 + focus_index
		return
	if focus_index == 12:
		if direction.y < 0:
			focus_index = 11
		return
	if direction.x != 0:
		var target: int = focus_index + direction.x
		if target >= 2 and target <= 11:
			focus_index = target
		return
	var row: int = (focus_index - 2) / 2
	if direction.y < 0:
		focus_index = focus_index - 2 if row > 0 else (focus_index - 2) % 2
	elif direction.y > 0:
		if row < 4:
			focus_index += 2
		elif GameData.chroma_void_unlocked:
			focus_index = 12

func _activate_focus() -> void:
	if focus_index == 0:
		SfxManager.play_back()
		get_tree().change_scene_to_file("res://scenes/title.tscn")
	elif focus_index == 1:
		SfxManager.play_button()
		get_tree().change_scene_to_file("res://scenes/hangar.tscn")
	elif focus_index == 12:
		if GameData.chroma_void_unlocked:
			_activate_stage(11)
	else:
		_activate_stage(focus_index - 1)

func _activate_stage(stage_num: int) -> void:
	var unlocked: bool = stage_num == 11 and GameData.chroma_void_unlocked
	if stage_num >= 1 and stage_num <= 10:
		for uid: Variant in GameData.unlocked_stages:
			if int(uid) == stage_num:
				unlocked = true
				break
	if not unlocked:
		return
	SfxManager.play_button()
	GameData.reset()
	GameData.stage = stage_num
	get_tree().change_scene_to_file("res://scenes/game.tscn")

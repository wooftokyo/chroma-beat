extends Node2D

var time: float = 0.0
var ui_canvas: CanvasLayer = null
var ui_node: Node2D = null

func _ready() -> void:
	ui_canvas = CanvasLayer.new()
	ui_canvas.layer = 102
	add_child(ui_canvas)
	ui_node = Node2D.new()
	ui_node.set_script(load("res://scripts/hangar_ui.gd"))
	ui_node.hangar = self
	ui_canvas.add_child(ui_node)

func _process(delta: float) -> void:
	time += delta
	queue_redraw()

func _draw() -> void:
	draw_rect(Rect2(0, 0, DrawUtil.vw, DrawUtil.vh), Color.BLACK)

	# Starfield
	var star_seed: int = 77
	for i: int in 40:
		star_seed = (star_seed * 1103515245 + 12345) & 0x7FFFFFFF
		var sx: float = float(star_seed % int(DrawUtil.vw))
		star_seed = (star_seed * 1103515245 + 12345) & 0x7FFFFFFF
		var sy: float = fmod(float(star_seed % int(DrawUtil.vh)) + time * 10.0 * (0.5 + float(i % 3) * 0.3), DrawUtil.vh)
		var brightness: float = 0.1 + float(i % 4) * 0.06
		draw_rect(Rect2(sx, sy, 2, 2), Color(brightness, brightness, brightness))

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		var mb: InputEventMouseButton = event as InputEventMouseButton
		if mb.pressed:
			# BACKボタン
			if mb.position.x >= 20 and mb.position.x <= 140 and mb.position.y >= 20 and mb.position.y <= 65:
				SfxManager.play_back()
				get_tree().change_scene_to_file("res://scenes/stage_select.tscn")
				return
			# Ship cards
			var ship_count: int = 6 if GameData.chroma_void_cleared else 5
			var start_y: float = 200.0
			var card_h: float = 160.0 if ship_count > 5 else 180.0
			var gap: float = 12.0 if ship_count > 5 else 20.0
			for i: int in ship_count:
				var cy: float = start_y + float(i) * (card_h + gap)
				# Button area (right side)
				var btn_x: float = 500.0
				var btn_y: float = cy + card_h - 55.0
				var btn_w: float = 180.0
				var btn_h: float = 40.0
				if mb.position.x >= btn_x and mb.position.x <= btn_x + btn_w and mb.position.y >= btn_y and mb.position.y <= btn_y + btn_h:
					SfxManager.play_button()
					var is_unlocked: bool = false
					for uid: Variant in GameData.unlocked_ships:
						if int(uid) == i:
							is_unlocked = true
							break
					if is_unlocked:
						GameData.selected_ship = i
						GameData.save_data()
					else:
						var cost: int = GameData.SHIP_COSTS[i]
						if GameData.total_coins >= cost:
							GameData.total_coins -= cost
							GameData.unlocked_ships.append(i)
							GameData.selected_ship = i
							GameData.save_data()
					return

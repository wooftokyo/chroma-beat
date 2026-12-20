extends Node2D

var hangar: Node2D = null

const SHIP_NAME_KEYS: Array[String] = ["SHIP_VIPER", "SHIP_SHARK", "SHIP_MANTIS", "SHIP_PHOENIX", "SHIP_WRAITH", "SHIP_PRISM"]
const SHIP_DESC_KEYS: Array[String] = ["SHIP_DESC_0", "SHIP_DESC_1", "SHIP_DESC_2", "SHIP_DESC_3", "SHIP_DESC_4", "SHIP_DESC_5"]

# Ship dot art (same as player.gd, for preview)
const SHIP_ART: Array[Array] = [
	# 0: VIPER
	[
		[0,0,0,0,0,0,0,1],[0,0,0,0,0,0,1,1],[0,0,0,0,0,1,1,1],[0,0,0,0,0,1,1,1],
		[0,0,0,0,1,1,1,1],[0,0,0,1,1,1,1,1],[0,0,1,1,2,1,1,1],[0,1,1,1,2,1,1,1],
		[1,1,1,1,1,1,1,1],[1,1,1,1,1,1,1,1],[1,1,0,1,1,1,1,1],[1,0,0,0,1,1,1,1],
		[0,0,0,0,1,1,1,1],[0,0,0,0,0,1,2,1],[0,0,0,0,0,0,2,0],[0,0,0,0,0,0,0,0],
	],
	# 1: SHARK
	[
		[0,0,0,0,0,0,0,1],[0,0,0,0,0,0,1,1],[0,0,0,0,0,1,1,1],[0,0,0,0,1,1,1,1],
		[0,0,0,1,1,1,1,1],[0,0,0,1,2,1,1,1],[0,0,1,1,2,1,1,1],[0,0,1,1,1,1,1,1],
		[0,1,1,1,1,1,1,1],[1,1,1,1,1,1,1,1],[1,1,0,0,1,1,1,1],[1,0,0,0,0,1,1,1],
		[0,0,0,0,0,0,1,1],[0,0,0,0,0,0,2,1],[0,0,0,0,0,0,2,0],[0,0,0,0,0,0,0,0],
	],
	# 2: MANTIS
	[
		[0,0,0,0,0,0,1,1],[0,0,0,0,0,1,1,1],[0,0,0,0,1,1,1,1],[0,0,0,1,1,1,1,1],
		[0,0,1,1,1,1,1,1],[0,1,1,2,1,1,1,1],[1,1,1,2,1,1,1,1],[0,1,1,1,1,1,1,1],
		[0,0,1,1,1,1,1,1],[1,0,0,1,1,1,1,1],[1,1,0,0,1,1,1,0],[0,1,0,0,0,1,1,0],
		[0,0,0,0,0,1,1,1],[0,0,0,0,0,0,2,1],[0,0,0,0,0,0,2,0],[0,0,0,0,0,0,0,0],
	],
	# 3: PHOENIX
	[
		[0,0,0,0,0,0,0,1],[0,0,0,0,0,0,1,1],[0,0,0,0,0,1,1,1],[0,0,0,0,1,1,1,1],
		[0,0,0,0,1,2,1,1],[0,0,0,1,1,2,1,1],[0,0,1,1,1,1,1,1],[0,1,1,1,1,1,1,1],
		[1,1,1,1,1,1,1,1],[1,1,1,1,1,1,1,1],[1,1,1,0,1,1,1,1],[1,1,0,0,0,1,1,1],
		[1,0,0,0,0,0,1,1],[0,0,0,0,0,0,2,1],[0,0,0,0,0,0,2,0],[0,0,0,0,0,0,0,0],
	],
	# 4: WRAITH
	[
		[0,0,0,0,0,0,0,1],[0,0,0,0,0,0,1,1],[0,0,0,0,0,0,1,1],[0,0,0,0,0,1,1,1],
		[0,0,0,0,1,1,1,1],[0,0,0,0,1,2,1,1],[0,0,0,1,1,2,1,1],[0,0,1,1,1,1,1,1],
		[0,1,1,1,1,1,1,1],[1,1,1,1,1,1,1,1],[1,0,1,1,1,1,1,0],[0,0,0,1,1,1,1,0],
		[0,0,0,0,1,1,1,1],[0,0,0,0,0,1,2,1],[0,0,0,0,0,0,2,0],[0,0,0,0,0,0,0,0],
	],
	# 5: PRISM
	[
		[0,0,0,0,0,0,0,1],[0,0,0,0,0,0,1,2],[0,0,0,0,0,1,2,1],[0,0,0,0,0,1,1,1],
		[0,0,0,0,1,2,1,1],[0,0,0,1,1,1,2,1],[0,0,1,1,2,1,1,1],[0,1,1,2,1,1,1,1],
		[1,1,1,1,1,1,1,1],[1,1,2,1,1,1,1,1],[1,0,0,1,2,1,1,1],[0,0,0,0,1,2,1,1],
		[0,0,0,0,0,1,1,1],[0,0,0,0,0,0,2,1],[0,0,0,0,0,0,2,0],[0,0,0,0,0,0,0,0],
	],
]

func _draw_text(text: String, cx: float, y: float, pixel_size: float, color: Color) -> void:
	var fs: int = DrawUtil.pixel_to_font_size(pixel_size)
	var f: Font = DrawUtil.font
	var w: float = f.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	draw_string(f, Vector2(cx - w / 2.0, y + fs), text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, color)

func _draw_text_left(text: String, x: float, y: float, pixel_size: float, color: Color) -> void:
	var fs: int = DrawUtil.pixel_to_font_size(pixel_size)
	var f: Font = DrawUtil.font
	draw_string(f, Vector2(x, y + fs), text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, color)

func _process(_delta: float) -> void:
	queue_redraw()

func _draw() -> void:
	if hangar == null:
		return

	# BACK button
	draw_rect(Rect2(20, 20, 120, 45), Color(0.1, 0.1, 0.15))
	draw_rect(Rect2(20, 20, 120, 2), Color(0.5, 0.5, 1.0))
	draw_rect(Rect2(20, 63, 120, 2), Color(0.5, 0.5, 1.0))
	draw_rect(Rect2(20, 20, 2, 45), Color(0.5, 0.5, 1.0))
	draw_rect(Rect2(138, 20, 2, 45), Color(0.5, 0.5, 1.0))
	_draw_text(tr("BACK"), 80.0, 32.0, 2.5, Color(0.7, 0.7, 1.0))
	if hangar.focus_index == 0:
		_draw_focus_border(Rect2(20, 20, 120, 45))

	# Title
	_draw_text(tr("HANGAR"), 360.0, 90.0, 5.0, Color.WHITE)

	# Coins display
	_draw_text(tr("COINS") + " " + str(GameData.total_coins), 280.0, 150.0, 2.5, Color(1, 0.85, 0.2))

	# Ship cards
	var ship_count: int = 6 if GameData.chroma_void_cleared else 5
	var start_y: float = 200.0
	var card_h: float = 160.0 if ship_count > 5 else 180.0
	var gap: float = 12.0 if ship_count > 5 else 20.0
	var card_w: float = 680.0
	var card_x: float = 20.0
	for i: int in ship_count:
		var cy: float = start_y + float(i) * (card_h + gap)
		var ship_color: Color = GameData.get_ship_color(i)
		var is_unlocked: bool = false
		for uid: Variant in GameData.unlocked_ships:
			if int(uid) == i:
				is_unlocked = true
				break
		var is_selected: bool = GameData.selected_ship == i

		# Card background
		if is_selected:
			draw_rect(Rect2(card_x, cy, card_w, card_h), Color(0.06, 0.08, 0.14))
		else:
			draw_rect(Rect2(card_x, cy, card_w, card_h), Color(0.05, 0.05, 0.08))

		# Border
		var border_color: Color = ship_color if is_selected else Color(0.15, 0.15, 0.2) if is_unlocked else Color(0.1, 0.1, 0.1)
		draw_rect(Rect2(card_x, cy, card_w, 2), border_color)
		draw_rect(Rect2(card_x, cy + card_h - 2, card_w, 2), border_color)
		draw_rect(Rect2(card_x, cy, 2, card_h), border_color)
		draw_rect(Rect2(card_x + card_w - 2, cy, 2, card_h), border_color)

		# Color side bar
		if is_unlocked:
			draw_rect(Rect2(card_x, cy, 6, card_h), ship_color)

		# Ship preview (dot art)
		if is_unlocked:
			_draw_ship_preview(i, card_x + 70.0, cy + card_h / 2.0, ship_color)
		else:
			_draw_ship_preview(i, card_x + 70.0, cy + card_h / 2.0, Color(0.2, 0.2, 0.2))

		# Ship name
		var name_color: Color = Color.WHITE if is_unlocked else Color(0.3, 0.3, 0.3)
		_draw_text_left(tr(SHIP_NAME_KEYS[i]), card_x + 150.0, cy + 15.0, 3.5, name_color)

		# Stats
		if is_unlocked:
			var hp_str: String = tr("HP") + " " + str(GameData.SHIP_HP[i])
			var spd_pct: int = int(GameData.SHIP_SPEED[i] / 400.0 * 100.0)
			var spd_str: String = tr("SPD") + " " + str(spd_pct) + "%"
			_draw_text_left(hp_str, card_x + 150.0, cy + 55.0, 2.0, Color(0.6, 0.6, 0.6))
			_draw_text_left(spd_str, card_x + 310.0, cy + 55.0, 2.0, Color(0.6, 0.6, 0.6))
			_draw_text_left(tr(SHIP_DESC_KEYS[i]), card_x + 150.0, cy + 85.0, 2.0, ship_color)
		else:
			_draw_text_left(tr("UNKNOWN"), card_x + 150.0, cy + 55.0, 2.5, Color(0.2, 0.2, 0.2))

		# Button
		var btn_x: float = 500.0
		var btn_y: float = cy + card_h - 55.0
		var btn_w: float = 180.0
		var btn_h: float = 40.0
		if is_selected:
			draw_rect(Rect2(btn_x, btn_y, btn_w, btn_h), Color(0.05, 0.15, 0.05))
			draw_rect(Rect2(btn_x, btn_y, btn_w, 2), Color(0.3, 0.8, 0.3))
			draw_rect(Rect2(btn_x, btn_y + btn_h - 2, btn_w, 2), Color(0.3, 0.8, 0.3))
			draw_rect(Rect2(btn_x, btn_y, 2, btn_h), Color(0.3, 0.8, 0.3))
			draw_rect(Rect2(btn_x + btn_w - 2, btn_y, 2, btn_h), Color(0.3, 0.8, 0.3))
			_draw_text(tr("EQUIPPED"), btn_x + btn_w / 2.0, btn_y + 12.0, 2.0, Color(0.3, 1.0, 0.3))
		elif is_unlocked:
			draw_rect(Rect2(btn_x, btn_y, btn_w, btn_h), Color(0.08, 0.08, 0.12))
			draw_rect(Rect2(btn_x, btn_y, btn_w, 2), Color(0.5, 0.5, 1.0))
			draw_rect(Rect2(btn_x, btn_y + btn_h - 2, btn_w, 2), Color(0.5, 0.5, 1.0))
			draw_rect(Rect2(btn_x, btn_y, 2, btn_h), Color(0.5, 0.5, 1.0))
			draw_rect(Rect2(btn_x + btn_w - 2, btn_y, 2, btn_h), Color(0.5, 0.5, 1.0))
			_draw_text(tr("SELECT"), btn_x + btn_w / 2.0, btn_y + 12.0, 2.0, Color(0.7, 0.7, 1.0))
		else:
			var can_buy: bool = GameData.total_coins >= GameData.SHIP_COSTS[i]
			var buy_bg: Color = Color(0.12, 0.08, 0.02) if can_buy else Color(0.06, 0.06, 0.06)
			var buy_border: Color = Color(1, 0.85, 0.2) if can_buy else Color(0.2, 0.2, 0.2)
			var buy_text_color: Color = Color(1, 0.9, 0.3) if can_buy else Color(0.3, 0.3, 0.3)
			draw_rect(Rect2(btn_x, btn_y, btn_w, btn_h), buy_bg)
			draw_rect(Rect2(btn_x, btn_y, btn_w, 2), buy_border)
			draw_rect(Rect2(btn_x, btn_y + btn_h - 2, btn_w, 2), buy_border)
			draw_rect(Rect2(btn_x, btn_y, 2, btn_h), buy_border)
			draw_rect(Rect2(btn_x + btn_w - 2, btn_y, 2, btn_h), buy_border)
			_draw_text(tr("BUY") % GameData.SHIP_COSTS[i], btn_x + btn_w / 2.0, btn_y + 12.0, 2.0, buy_text_color)
		if hangar.focus_index == i + 1:
			_draw_focus_border(Rect2(20, cy, 680, card_h))
	_draw_text(tr("HANGAR_KEY_HINT"), 360.0, 1240.0, 1.5, Color(0.45, 0.45, 0.55))

func _draw_ship_preview(ship_id: int, cx: float, cy: float, accent: Color) -> void:
	var art: Array = SHIP_ART[ship_id]
	var s: float = 2.5
	var ox: float = cx - 8.0 * s
	var oy: float = cy - 8.0 * s
	var c: Color = Color(0.9, 0.9, 0.9) if accent.v > 0.3 else Color(0.4, 0.4, 0.4)

	for row: int in 16:
		var cols: Array = art[row]
		for col: int in 8:
			var val: int = cols[col]
			if val == 0:
				continue
			var pixel_color: Color = c if val == 1 else accent
			draw_rect(Rect2(ox + float(col) * s, oy + float(row) * s, s, s), pixel_color)
			draw_rect(Rect2(ox + float(15 - col) * s, oy + float(row) * s, s, s), pixel_color)

func _draw_focus_border(rect: Rect2) -> void:
	var color: Color = Color(0.4, 0.9, 1.0, 0.9)
	draw_rect(Rect2(rect.position.x, rect.position.y, rect.size.x, 3), color)
	draw_rect(Rect2(rect.position.x, rect.position.y + rect.size.y - 3, rect.size.x, 3), color)
	draw_rect(Rect2(rect.position.x, rect.position.y, 3, rect.size.y), color)
	draw_rect(Rect2(rect.position.x + rect.size.x - 3, rect.position.y, 3, rect.size.y), color)

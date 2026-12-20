extends Area2D

var velocity: Vector2 = Vector2(0, 80)
var item_type: String = "heart"

func _ready() -> void:
	add_to_group("item")
	collision_layer = 0
	collision_mask = 0

func _process(delta: float) -> void:
	position += velocity * delta
	if position.y > 1350:
		queue_free()
	queue_redraw()

func _draw() -> void:
	match item_type:
		"heart":
			_draw_heart()
		"coin":
			_draw_coin()
		"nuke":
			_draw_nuke()
		"exp_up":
			_draw_exp_up()
		"speed_up":
			_draw_speed_up()

func _draw_heart() -> void:
	var s: float = 5.0
	var ox: float = -3.5 * s
	var oy: float = -3.0 * s
	# グロー
	draw_rect(Rect2(ox - 4, oy - 4, 7.0 * s + 8, 6.0 * s + 8), Color(1, 0, 0, 0.08))
	draw_rect(Rect2(ox - 2, oy - 2, 7.0 * s + 4, 6.0 * s + 4), Color(1, 0, 0, 0.15))
	# ハート形状（7x6ドット）
	var rows: Array[int] = [
		0b0100100,
		0b1111110,
		0b1111110,
		0b0111100,
		0b0011000,
		0b0010000,
	]
	for row: int in 6:
		for col: int in 7:
			if rows[row] & (0x40 >> col):
				draw_rect(Rect2(ox + float(col) * s, oy + float(row) * s, s, s), Color.RED)
	draw_rect(Rect2(ox + 1.0 * s, oy + 1.0 * s, s, s), Color(1, 0.4, 0.4))

func _draw_coin() -> void:
	var s: float = 4.0
	var ox: float = -3.5 * s
	var oy: float = -3.5 * s
	# グロー（金）
	draw_rect(Rect2(ox - 4, oy - 4, 7.0 * s + 8, 7.0 * s + 8), Color(1, 0.85, 0, 0.08))
	draw_rect(Rect2(ox - 2, oy - 2, 7.0 * s + 4, 7.0 * s + 4), Color(1, 0.85, 0, 0.15))
	# コイン形状（7x7ドット・丸）
	var rows: Array[int] = [
		0b0011100,
		0b0111110,
		0b1110111,
		0b1100011,
		0b1110111,
		0b0111110,
		0b0011100,
	]
	for row: int in 7:
		for col: int in 7:
			if rows[row] & (0x40 >> col):
				draw_rect(Rect2(ox + float(col) * s, oy + float(row) * s, s, s), Color(1, 0.85, 0.1))
	# ハイライト
	draw_rect(Rect2(ox + 2.0 * s, oy + 1.0 * s, s, s), Color(1, 1, 0.6))
	draw_rect(Rect2(ox + 1.0 * s, oy + 2.0 * s, s, s), Color(1, 1, 0.6))

func _draw_nuke() -> void:
	var s: float = 4.0
	var ox: float = -4.0 * s
	var oy: float = -4.0 * s
	# 強烈なグロー（白+赤の点滅）
	var pulse: float = 0.5 + sin(Time.get_ticks_msec() * 0.01) * 0.3
	draw_rect(Rect2(ox - 8, oy - 8, 8.0 * s + 16, 8.0 * s + 16), Color(1, 0.2, 0, 0.1 * pulse))
	draw_rect(Rect2(ox - 4, oy - 4, 8.0 * s + 8, 8.0 * s + 8), Color(1, 0.4, 0, 0.2 * pulse))
	# 核マーク（8x8ドット・放射線マーク風）
	var rows: Array[int] = [
		0b00111100,
		0b01100110,
		0b11000011,
		0b11000011,
		0b11000011,
		0b11000011,
		0b01100110,
		0b00111100,
	]
	for row: int in 8:
		for col: int in 8:
			if rows[row] & (0x80 >> col):
				draw_rect(Rect2(ox + float(col) * s, oy + float(row) * s, s, s), Color(1, 0.3, 0.1))
	# 中心の点（白く光る）
	draw_rect(Rect2(ox + 3.0 * s, oy + 3.0 * s, s * 2, s * 2), Color(1, 1, 1, pulse + 0.3))

func _draw_exp_up() -> void:
	var s: float = 4.0
	var ox: float = -4.0 * s
	var oy: float = -3.5 * s
	# グロー（緑）
	draw_rect(Rect2(ox - 4, oy - 4, 8.0 * s + 8, 7.0 * s + 8), Color(0, 1, 0.4, 0.08))
	draw_rect(Rect2(ox - 2, oy - 2, 8.0 * s + 4, 7.0 * s + 4), Color(0, 1, 0.4, 0.15))
	# 星形（7x7ドット）
	var rows: Array[int] = [
		0b0001000,
		0b0011100,
		0b1111111,
		0b0111110,
		0b0111110,
		0b0101010,
		0b1000001,
	]
	for row: int in 7:
		for col: int in 7:
			if rows[row] & (0x40 >> col):
				draw_rect(Rect2(ox + float(col) * s + 0.5 * s, oy + float(row) * s, s, s), Color(0, 0.9, 0.4))
	# ハイライト
	draw_rect(Rect2(ox + 3.5 * s, oy + 1.0 * s, s, s), Color(0.5, 1, 0.7))

func _draw_speed_up() -> void:
	var s: float = 4.0
	var ox: float = -3.5 * s
	var oy: float = -3.5 * s
	# グロー（青）
	draw_rect(Rect2(ox - 4, oy - 4, 7.0 * s + 8, 7.0 * s + 8), Color(0, 0.5, 1, 0.08))
	draw_rect(Rect2(ox - 2, oy - 2, 7.0 * s + 4, 7.0 * s + 4), Color(0, 0.5, 1, 0.15))
	# 矢印（7x7ドット・上向き）
	var rows: Array[int] = [
		0b0001000,
		0b0011100,
		0b0111110,
		0b1111111,
		0b0011100,
		0b0011100,
		0b0011100,
	]
	for row: int in 7:
		for col: int in 7:
			if rows[row] & (0x40 >> col):
				draw_rect(Rect2(ox + float(col) * s, oy + float(row) * s, s, s), Color(0.3, 0.7, 1.0))
	# ハイライト
	draw_rect(Rect2(ox + 3.0 * s, oy + 1.0 * s, s, s), Color(0.6, 0.9, 1.0))

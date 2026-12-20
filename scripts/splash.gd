extends Node2D

var time: float = 0.0
var logo: Texture2D = null

# Boot splash already shows the logo, so we start fully visible.
# Hold it, then fade the whole screen to black before title.
const HOLD: float = 1.8
const FADE_OUT: float = 0.6
const TOTAL: float = HOLD + FADE_OUT

func _ready() -> void:
	if GameData.autotest:
		call_deferred("_start_autotest")
		return
	logo = load("res://assets/splash.png")

func _start_autotest() -> void:
	get_tree().change_scene_to_file("res://scenes/game.tscn")

func _process(delta: float) -> void:
	time += delta
	queue_redraw()
	if time >= TOTAL:
		get_tree().change_scene_to_file("res://scenes/title.tscn")

func _draw() -> void:
	# White background
	draw_rect(Rect2(0, 0, DrawUtil.vw, DrawUtil.vh), Color.WHITE)

	if logo == null:
		return

	# Logo scaled down and centered
	var tex_size: Vector2 = Vector2(logo.get_width(), logo.get_height())
	var draw_size: Vector2 = tex_size * 0.55
	var pos: Vector2 = Vector2((DrawUtil.vw - draw_size.x) / 2.0, (DrawUtil.vh - draw_size.y) / 2.0)
	draw_texture_rect(logo, Rect2(pos, draw_size), false, Color.WHITE)

	# Fade to black overlay after hold period
	if time > HOLD:
		var fade: float = clampf((time - HOLD) / FADE_OUT, 0.0, 1.0)
		draw_rect(Rect2(0, 0, DrawUtil.vw, DrawUtil.vh), Color(0, 0, 0, fade))

extends Area2D

var velocity: Vector2 = Vector2.ZERO
var is_player_bullet: bool = false
var hit: bool = false
var is_homing: bool = false
var homing_damage: int = 1
var pierce_count: int = 0
var bullet_color: Color = Color.WHITE
var homing_target: Node2D = null
const HOMING_TURN_SPEED: float = 5.0
const HOMING_SPEED: float = 350.0

func _ready() -> void:
	add_to_group("bullet")
	if is_player_bullet:
		collision_layer = 4
		collision_mask = 8
	else:
		collision_layer = 2
		collision_mask = 1
	area_entered.connect(_on_area_entered)

func _process(delta: float) -> void:
	if is_homing:
		_homing_update(delta)
	position += velocity * delta
	# Remove if off screen
	if position.y < -50 or position.y > 1350 or position.x < -50 or position.x > 770:
		queue_free()
	if is_homing:
		queue_redraw()

func _homing_update(delta: float) -> void:
	# Find nearest enemy if no target or target invalid
	if not is_instance_valid(homing_target) or (homing_target.has_method("take_damage") == false):
		homing_target = null
		var best_dist: float = 99999.0
		var enemies: Array[Node] = get_tree().get_nodes_in_group("enemy")
		for e: Node in enemies:
			if not is_instance_valid(e):
				continue
			if e is Node2D:
				var d: float = position.distance_to((e as Node2D).position)
				if d < best_dist:
					best_dist = d
					homing_target = e as Node2D
	if is_instance_valid(homing_target):
		var desired: Vector2 = (homing_target.position - position).normalized() * HOMING_SPEED
		velocity = velocity.move_toward(desired, HOMING_TURN_SPEED * HOMING_SPEED * delta)

func _on_area_entered(other: Area2D) -> void:
	if hit:
		return
	if is_player_bullet and other.is_in_group("enemy"):
		var dmg: int = homing_damage if is_homing else 1
		other.take_damage(dmg)
		SfxManager.play_hit()
		if pierce_count > 0:
			pierce_count -= 1
		else:
			hit = true
			queue_free()

func _draw() -> void:
	if is_homing:
		# ホーミングミサイル（黄色）
		draw_rect(Rect2(-3, -6, 6, 12), Color(1, 0.9, 0.2))
		draw_rect(Rect2(-2, -5, 4, 10), Color(1, 1, 0.5))
		draw_rect(Rect2(-5, 2, 10, 4), Color(1, 0.7, 0.1))
		# 炎
		var fa: float = 0.5 + sin(Time.get_ticks_msec() * 0.03) * 0.3
		draw_rect(Rect2(-2, 6, 4, 4), Color(1, 0.3, 0, fa))
		return
	if is_player_bullet:
		draw_rect(Rect2(-4, -4, 8, 8), bullet_color)
	else:
		# modulate色をベースに（Stage1=白→赤グロー, Stage2=青グロー）
		var mc: Color = modulate
		var gr: float = mc.r
		var gg: float = mc.g
		var gb: float = mc.b
		# エフェクトなし：ソリッドドット
		draw_rect(Rect2(-4, -4, 8, 8), Color(gr, gg, gb))
		draw_rect(Rect2(-2, -2, 4, 4), Color(1, 1, 1))

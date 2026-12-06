class_name ShadowBolt
extends Area2D
## Projétil de sombra da Escuridão. Voa em linha reta e machuca a Sexta.

var velocity: Vector2 = Vector2.ZERO
var traveled: float = 0.0
var max_distance: float = 1000.0
var time: float = 0.0

func _ready() -> void:
	collision_layer = 0
	collision_mask = 1
	var shape := CollisionShape2D.new()
	var circle := CircleShape2D.new()
	circle.radius = 12.0
	shape.shape = circle
	add_child(shape)
	body_entered.connect(_on_body_entered)

func launch(from_pos: Vector2, dir: Vector2) -> void:
	global_position = from_pos
	velocity = dir.normalized() * 340.0

func _physics_process(delta: float) -> void:
	var step: Vector2 = velocity * delta
	global_position += step
	traveled += step.length()
	time += delta
	if traveled >= max_distance:
		queue_free()

func _process(_delta: float) -> void:
	queue_redraw()

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player") and body.has_method("take_damage"):
		body.take_damage(1, global_position.x)
		queue_free()

func _draw() -> void:
	var pulse: float = 1.0 + 0.25 * sin(time * 10.0)
	draw_circle(Vector2.ZERO, 12.0 * pulse, Color(0.45, 0.15, 0.8, 0.25))
	draw_circle(Vector2.ZERO, 8.0 * pulse, Color(0.6, 0.2, 0.9, 0.8))
	draw_circle(Vector2.ZERO, 4.0, Color(0.85, 0.6, 1.0))

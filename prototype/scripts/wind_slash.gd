class_name WindSlash
extends Area2D
## Corte de Vento: projétil de ar da katana da Sexta. Voa em linha reta
## e some depois de uma distância máxima. Só atinge quem está no grupo "enemy".

var direction: int = 1
var speed: float = 560.0
var max_distance: float = 460.0
var traveled: float = 0.0
var time: float = 0.0

func _ready() -> void:
	collision_layer = 0
	collision_mask = 1
	var shape := CollisionShape2D.new()
	var circle := CircleShape2D.new()
	circle.radius = 16.0
	shape.shape = circle
	add_child(shape)
	body_entered.connect(_on_body_entered)

func launch(from_pos: Vector2, dir: int) -> void:
	global_position = from_pos
	direction = dir

func _physics_process(delta: float) -> void:
	var step: float = speed * delta
	global_position.x += step * direction
	traveled += step
	time += delta
	if traveled >= max_distance:
		queue_free()

func _process(_delta: float) -> void:
	queue_redraw()

func _on_body_entered(body: Node2D) -> void:
	if not body.is_in_group("enemy"):
		return
	if body.has_method("take_hit"):
		body.take_hit(1, direction, "wind", self)
	queue_free()

func _draw() -> void:
	# Lua crescente de vento, branca/ciano.
	var col := Color(0.75, 0.95, 1.0, 0.9)
	var col2 := Color(0.75, 0.95, 1.0, 0.35)
	draw_arc(Vector2.ZERO, 15.0, -1.1, 1.1, 16, col, 5.0, true)
	draw_arc(Vector2.ZERO, 10.0, -0.9, 0.9, 12, col2, 3.0, true)
	draw_line(Vector2(-26, 0), Vector2(-10, 0), col2, 2.0)
	draw_line(Vector2(-32, -6), Vector2(-16, -6), col2, 1.5)
	draw_line(Vector2(-32, 6), Vector2(-16, 6), col2, 1.5)

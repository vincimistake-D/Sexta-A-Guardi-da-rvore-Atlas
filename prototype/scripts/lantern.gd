class_name Lantern
extends Node2D
## Lanterna dourada da Atlas. Apaga quando a Escuridão chega.

var lit: bool = true
var time: float = 0.0

func _process(delta: float) -> void:
	time += delta
	queue_redraw()

func set_lit(value: bool) -> void:
	lit = value
	queue_redraw()

func _draw() -> void:
	# Poste.
	draw_rect(Rect2(-2, -64, 4, 64), Color(0.16, 0.11, 0.08))
	draw_line(Vector2(0, -64), Vector2(12, -64), Color(0.16, 0.11, 0.08), 3.0)
	# Corpo da lanterna.
	var body_col := Color(0.95, 0.75, 0.3) if lit else Color(0.25, 0.25, 0.3)
	var frame_col := Color(0.12, 0.09, 0.06)
	draw_rect(Rect2(4, -58, 16, 20), frame_col)
	draw_rect(Rect2(6, -56, 12, 16), body_col)
	draw_rect(Rect2(4, -62, 16, 4), frame_col)
	if lit:
		var flicker: float = 0.75 + 0.25 * sin(time * 5.0)
		draw_circle(Vector2(12, -48), 30.0, Color(1.0, 0.8, 0.35, 0.10 * flicker))
		draw_circle(Vector2(12, -48), 18.0, Color(1.0, 0.8, 0.35, 0.16 * flicker))

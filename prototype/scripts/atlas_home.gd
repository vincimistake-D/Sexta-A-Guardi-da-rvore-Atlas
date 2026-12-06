class_name AtlasHome
extends Node2D
## A casinha da Sexta e do Chip, dentro do tronco da Árvore Atlas.
## Desenhada com código: tronco, porta redonda e janela quente.

var time: float = 0.0

func _process(delta: float) -> void:
	time += delta
	queue_redraw()

func _draw() -> void:
	# Tronco da Atlas atrás da casa.
	draw_rect(Rect2(-90, -260, 180, 260), Color(0.13, 0.09, 0.07))
	draw_rect(Rect2(-90, -260, 14, 260), Color(0.09, 0.06, 0.05))
	draw_rect(Rect2(76, -260, 14, 260), Color(0.09, 0.06, 0.05))
	# Copa pequena acima.
	draw_circle(Vector2(0, -280), 110, Color(0.05, 0.10, 0.14))
	draw_circle(Vector2(-80, -240), 60, Color(0.05, 0.10, 0.14))
	draw_circle(Vector2(80, -240), 60, Color(0.05, 0.10, 0.14))
	# Porta redonda.
	draw_circle(Vector2(0, -38), 34, Color(0.20, 0.13, 0.07))
	draw_circle(Vector2(0, -38), 28, Color(0.32, 0.20, 0.10))
	draw_circle(Vector2(14, -38), 3, Color(0.95, 0.8, 0.4))
	# Janela quente.
	var glow: float = 0.85 + 0.15 * sin(time * 2.0)
	draw_circle(Vector2(-52, -90), 22, Color(0.12, 0.09, 0.06))
	draw_circle(Vector2(-52, -90), 17, Color(1.0, 0.8, 0.4, glow))
	draw_line(Vector2(-52, -107), Vector2(-52, -73), Color(0.12, 0.09, 0.06), 2.0)
	draw_line(Vector2(-69, -90), Vector2(-35, -90), Color(0.12, 0.09, 0.06), 2.0)
	# Telhadinho de folha.
	var roof := PackedVector2Array([
		Vector2(-70, -150), Vector2(0, -196), Vector2(70, -150)])
	draw_colored_polygon(roof, Color(0.08, 0.16, 0.12))
	# Cogumelos brilhantes na base.
	draw_circle(Vector2(-110, -6), 8, Color(0.5, 0.7, 0.9, 0.8))
	draw_circle(Vector2(104, -4), 6, Color(0.5, 0.7, 0.9, 0.8))

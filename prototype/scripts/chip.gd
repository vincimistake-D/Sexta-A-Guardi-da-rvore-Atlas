class_name Chip
extends Node2D
## Chip, irmão menor da Sexta. Chibi, boné, dentinho, e o cutelo grande
## de cortar osso nas costas (lâmina larga retangular — NÃO é espada).
## NPC parado no prólogo; some junto com a Escuridão no sequestro.

var time: float = 0.0
var scared: bool = false

func _process(delta: float) -> void:
	time += delta
	queue_redraw()

func set_scared(value: bool) -> void:
	scared = value

func vanish() -> void:
	var tw := create_tween()
	tw.tween_property(self, "modulate:a", 0.0, 0.5)
	tw.tween_callback(hide)

func _draw() -> void:
	var bob: float = 2.0 * sin(time * 2.5)
	# Pés.
	draw_rect(Rect2(-12, -8 + bob, 9, 8), Color(0.10, 0.08, 0.12))
	draw_rect(Rect2(3, -8 + bob, 9, 8), Color(0.10, 0.08, 0.12))
	# Pernas / short.
	draw_rect(Rect2(-11, -22 + bob, 22, 15), Color(0.45, 0.42, 0.35))
	# Faixa na cintura.
	draw_rect(Rect2(-12, -24 + bob, 24, 4), Color(0.75, 0.25, 0.2))
	# Camisa clara.
	draw_circle(Vector2(0, -34 + bob), 13, Color(0.92, 0.90, 0.82))
	# Braços.
	draw_line(Vector2(-12, -36 + bob), Vector2(-20, -24 + bob), Color(0.92, 0.90, 0.82), 5.0)
	draw_line(Vector2(12, -36 + bob), Vector2(20, -24 + bob), Color(0.92, 0.90, 0.82), 5.0)
	# Cutelo de cortar osso nas costas (lâmina larga retangular).
	var blade := PackedVector2Array([
		Vector2(-26, -58 + bob), Vector2(6, -58 + bob),
		Vector2(6, -34 + bob), Vector2(-26, -34 + bob)])
	draw_colored_polygon(blade, Color(0.75, 0.78, 0.82))
	draw_line(Vector2(-26, -58 + bob), Vector2(6, -58 + bob), Color(0.4, 0.42, 0.46), 2.0)
	draw_rect(Rect2(6, -52 + bob, 10, 6), Color(0.25, 0.16, 0.10))
	# Cabeça redonda.
	draw_circle(Vector2(0, -56 + bob), 17, Color(0.95, 0.75, 0.55))
	# Orelhas pontudas.
	var ear_l := PackedVector2Array([
		Vector2(-14, -66 + bob), Vector2(-18, -84 + bob), Vector2(-4, -70 + bob)])
	var ear_r := PackedVector2Array([
		Vector2(14, -66 + bob), Vector2(18, -84 + bob), Vector2(4, -70 + bob)])
	draw_colored_polygon(ear_l, Color(0.95, 0.75, 0.55))
	draw_colored_polygon(ear_r, Color(0.95, 0.75, 0.55))
	# Boné.
	draw_arc(Vector2(0, -62 + bob), 16, PI, TAU, 12, Color(0.2, 0.35, 0.65), 9.0, true)
	draw_rect(Rect2(-16, -66 + bob, 32, 5), Color(0.2, 0.35, 0.65))
	# Sobrancelhas bravas.
	draw_line(Vector2(-12, -62 + bob), Vector2(-3, -58 + bob), Color(0.15, 0.1, 0.08), 3.0)
	draw_line(Vector2(12, -62 + bob), Vector2(3, -58 + bob), Color(0.15, 0.1, 0.08), 3.0)
	# Olhos.
	draw_circle(Vector2(-7, -54 + bob), 2.5, Color(0.1, 0.08, 0.08))
	draw_circle(Vector2(7, -54 + bob), 2.5, Color(0.1, 0.08, 0.08))
	# Focinho + dentinho.
	draw_circle(Vector2(0, -47 + bob), 2.0, Color(0.15, 0.1, 0.08))
	var fang := PackedVector2Array([
		Vector2(-3, -44 + bob), Vector2(1, -44 + bob), Vector2(-1, -39 + bob)])
	draw_colored_polygon(fang, Color(1, 1, 1))
	if scared:
		# Gota de suor.
		draw_circle(Vector2(16, -66 + bob), 3, Color(0.6, 0.8, 1.0, 0.9))

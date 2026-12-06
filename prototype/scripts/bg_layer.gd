class_name BgLayer
extends Node2D
## Uma camada do fundo em parallax, desenhada com código.
## kind: "far" (Atlas gigante + lua + estrelas), "mid" (pinheiros + arbustos),
## "near" (grama em primeiro plano). Desenha numa faixa larga para cobrir
## a repetição do parallax.

var kind: String = "far"
var time: float = 0.0

func _process(delta: float) -> void:
	time += delta
	queue_redraw()

func _draw() -> void:
	match kind:
		"far":
			_draw_far()
		"mid":
			_draw_mid()
		"near":
			_draw_near()

func _draw_far() -> void:
	# Lua.
	draw_circle(Vector2(1000, 110), 46, Color(0.92, 0.94, 0.85, 0.9))
	draw_circle(Vector2(985, 100), 10, Color(0.8, 0.82, 0.72, 0.7))
	draw_circle(Vector2(1015, 122), 7, Color(0.8, 0.82, 0.72, 0.7))
	# Estrelas.
	for i in range(40):
		var sx: float = float((i * 173) % 2600) - 200.0
		var sy: float = float((i * 97) % 220) + 10.0
		var tw: float = 0.5 + 0.5 * sin(time * 2.0 + float(i))
		draw_circle(Vector2(sx, sy), 2.0, Color(1, 1, 1, 0.25 + 0.45 * tw))
	# Colinas distantes.
	for i in range(6):
		var hx: float = -200.0 + float(i) * 480.0
		draw_circle(Vector2(hx, 620), 260, Color(0.07, 0.10, 0.22))
	# Árvore Atlas gigante ao fundo (centro do mundo, x ~ 800).
	draw_rect(Rect2(760, 180, 90, 420), Color(0.05, 0.07, 0.16))
	draw_circle(Vector2(805, 170), 190, Color(0.06, 0.10, 0.22))
	draw_circle(Vector2(660, 220), 120, Color(0.06, 0.10, 0.22))
	draw_circle(Vector2(950, 220), 120, Color(0.06, 0.10, 0.22))
	# Brilho dourado do coração da Atlas.
	var glow: float = 0.5 + 0.2 * sin(time * 1.5)
	draw_circle(Vector2(805, 330), 34, Color(1.0, 0.8, 0.35, 0.25 * glow))
	draw_circle(Vector2(805, 330), 16, Color(1.0, 0.85, 0.45, 0.55 * glow))

func _draw_mid() -> void:
	# Pinheiros escuros em fileira.
	for i in range(14):
		var tx: float = -200.0 + float(i) * 210.0 + float((i * 53) % 60)
		var th: float = 150.0 + float((i * 37) % 90)
		var base_y: float = 600.0
		draw_rect(Rect2(tx - 6, base_y - 40, 12, 40), Color(0.05, 0.07, 0.12))
		var tri := PackedVector2Array([
			Vector2(tx, base_y - th),
			Vector2(tx - 42, base_y - 30),
			Vector2(tx + 42, base_y - 30)])
		draw_colored_polygon(tri, Color(0.06, 0.11, 0.16))
		var tri2 := PackedVector2Array([
			Vector2(tx, base_y - th - 40),
			Vector2(tx - 30, base_y - 80),
			Vector2(tx + 30, base_y - 80)])
		draw_colored_polygon(tri2, Color(0.06, 0.11, 0.16))
	# Arbustos.
	for i in range(10):
		var bx: float = -150.0 + float(i) * 280.0 + float((i * 71) % 80)
		draw_circle(Vector2(bx, 585), 26, Color(0.07, 0.13, 0.14))
		draw_circle(Vector2(bx + 22, 592), 18, Color(0.07, 0.13, 0.14))
	# Vagalumes dourados.
	for i in range(18):
		var fx: float = float((i * 211) % 2600) - 200.0
		var fy: float = 300.0 + float((i * 131) % 240) + 18.0 * sin(time * 1.2 + float(i) * 2.0)
		var tw: float = 0.5 + 0.5 * sin(time * 3.0 + float(i) * 1.7)
		draw_circle(Vector2(fx, fy), 3.0, Color(1.0, 0.85, 0.4, 0.4 + 0.5 * tw))

func _draw_near() -> void:
	# Grama escura em primeiro plano, na base da tela.
	draw_rect(Rect2(-200, 640, 3000, 120), Color(0.03, 0.05, 0.10))
	for i in range(60):
		var gx: float = -200.0 + float(i) * 48.0 + float((i * 29) % 20)
		var sway: float = 4.0 * sin(time * 1.8 + float(i))
		draw_line(Vector2(gx, 660), Vector2(gx + sway, 628), Color(0.05, 0.10, 0.12), 3.0)
		draw_line(Vector2(gx + 10, 662), Vector2(gx + 10 + sway, 636), Color(0.05, 0.10, 0.12), 2.0)

class_name Escuridao
extends CharacterBody2D
## Escuridão, o vilão final: silhueta simples preta com capuz,
## dois olhos violetas brilhando, cores preto e violeta.
## No prólogo ele é um chefe impossível de vencer: todos os ataques
## da Sexta são BLOQUEADOS ("0"). Ele ataca com projéteis de sombra
## telegrafados. Ele não é fraco — ela é que ainda não está pronta.

signal blocked_hit(count: int)

var time: float = 0.0
var blocked_count: int = 0
var attacking: bool = false
var attack_timer: float = 2.0
var telegraph: float = 0.0
var block_flash: float = 0.0
var player: SextaPlayer = null
var gone: bool = false
var floating: bool = true
var base_y: float = 0.0

func _ready() -> void:
	add_to_group("enemy")
	visible = false

func appear(p: SextaPlayer, pos: Vector2) -> void:
	player = p
	global_position = pos
	base_y = pos.y
	floating = true
	visible = true
	modulate.a = 0.0
	attacking = true
	attack_timer = 2.2
	var tw := create_tween()
	tw.tween_property(self, "modulate:a", 1.0, 0.8)

func stop_attacks() -> void:
	attacking = false
	floating = false

func vanish() -> void:
	if gone:
		return
	gone = true
	var tw := create_tween()
	tw.tween_property(self, "modulate:a", 0.0, 0.6)
	tw.tween_callback(hide)

func _physics_process(delta: float) -> void:
	time += delta
	if block_flash > 0.0:
		block_flash -= delta
	if not visible or gone:
		return
	# Flutua em torno da altura base (sem acumular desvio).
	if floating:
		global_position.y = base_y + sin(time * 1.6) * 8.0
	if not attacking or player == null or player.fallen:
		queue_redraw()
		return
	# Ciclo de ataque: espera -> telegraph (orbe brilha) -> dispara.
	if telegraph > 0.0:
		telegraph -= delta
		if telegraph <= 0.0:
			_fire_bolt()
			attack_timer = 2.4
	else:
		attack_timer -= delta
		if attack_timer <= 0.0:
			telegraph = 0.65
	queue_redraw()

func _fire_bolt() -> void:
	if player == null:
		return
	var bolt := ShadowBolt.new()
	get_parent().add_child(bolt)
	var dir: Vector2 = (player.global_position + Vector2(0, -26) - global_position).normalized()
	bolt.launch(global_position + Vector2(-30, -20), dir)

func take_hit(_amount: int, dir: int, _source: String, _from: Node = null) -> void:
	if not visible or gone:
		return
	# Ele bloqueia TUDO. O jogador vê "BLOQUEADO" e "0".
	blocked_count += 1
	block_flash = 0.25
	DamagePopup.spawn(get_parent(), global_position + Vector2(-20, -110), "BLOQUEADO", Color(0.8, 0.6, 1.0))
	DamagePopup.spawn(get_parent(), global_position + Vector2(10, -80), "0", Color(0.9, 0.9, 0.9))
	# Empurra levemente o projétil de volta? Não — só mostra que é inútil.
	blocked_hit.emit(blocked_count)

func _draw() -> void:
	if not visible:
		return
	var bob: float = 3.0 * sin(time * 1.6)
	# Manto preto simples, silhueta limpa.
	var cloak := PackedVector2Array([
		Vector2(-16, -92 + bob), Vector2(16, -92 + bob),
		Vector2(26, 0), Vector2(-26, 0)])
	var cloak_col := Color(0.02, 0.02, 0.05)
	if block_flash > 0.0:
		cloak_col = Color(0.25, 0.15, 0.4)
	draw_colored_polygon(cloak, cloak_col)
	# Capuz.
	draw_circle(Vector2(0, -88 + bob), 20, Color(0.02, 0.02, 0.05))
	var hood := PackedVector2Array([
		Vector2(-20, -84 + bob), Vector2(0, -112 + bob), Vector2(20, -84 + bob)])
	draw_colored_polygon(hood, Color(0.02, 0.02, 0.05))
	# Dois olhos violetas brilhando.
	var eye_glow: float = 0.8 + 0.2 * sin(time * 3.0)
	draw_circle(Vector2(-7, -88 + bob), 5.0, Color(0.6, 0.25, 0.95, 0.35 * eye_glow))
	draw_circle(Vector2(7, -88 + bob), 5.0, Color(0.6, 0.25, 0.95, 0.35 * eye_glow))
	draw_circle(Vector2(-7, -88 + bob), 2.8, Color(0.85, 0.5, 1.0))
	draw_circle(Vector2(7, -88 + bob), 2.8, Color(0.85, 0.5, 1.0))
	# Orbe escuro na mão (brilha no telegraph).
	var orb_col := Color(0.35, 0.12, 0.6)
	if telegraph > 0.0:
		orb_col = Color(0.75, 0.3, 1.0)
		draw_circle(Vector2(-30, -30 + bob), 16, Color(0.6, 0.2, 0.9, 0.25))
	draw_circle(Vector2(-30, -30 + bob), 9, orb_col)
	draw_circle(Vector2(-30, -30 + bob), 4, Color(0.1, 0.02, 0.15))
	# Escudo de bloqueio.
	if block_flash > 0.0:
		draw_arc(Vector2(0, -50 + bob), 52.0, -1.4, 1.4, 18, Color(0.7, 0.4, 1.0, 0.9), 4.0, true)
	# Fumaça violeta na base.
	draw_circle(Vector2(-10, -2), 12, Color(0.3, 0.1, 0.5, 0.25))
	draw_circle(Vector2(12, -2), 10, Color(0.3, 0.1, 0.5, 0.25))

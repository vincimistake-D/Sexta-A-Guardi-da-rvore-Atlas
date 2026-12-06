class_name SextaPlayer
extends CharacterBody2D
## Sexta, a protagonista: raposa samurai azul, lacinho, katana nas costas.
## Controles via Input Map (teclado + controle):
##   move_left / move_right — andar | jump — pular (2x = pulo duplo)
##   attack — katana (corpo a corpo curto + Corte de Vento)
## Peso estilo Hollow Knight/Ori: aceleração, coyote time, jump buffer,
## recuo ao ser atingida e invencibilidade temporária.

signal damaged(new_hp: int)
signal died

const SPEED: float = 235.0
const ACCEL: float = 2000.0
const FRICTION: float = 2400.0
const GRAVITY: float = 1500.0
const JUMP_VEL: float = -560.0
const DOUBLE_JUMP_VEL: float = -480.0
const MAX_JUMPS: int = 2
const ATTACK_COOLDOWN: float = 0.38

var max_hp: int = 3
var hp: int = 3
var facing: int = 1
var jumps_used: int = 0
var coyote: float = 0.0
var jump_buffer: float = 0.0
var attack_cd: float = 0.0
var attack_anim: float = 0.0
var invuln: float = 0.0
var time: float = 0.0
var controls_locked: bool = false
var fallen: bool = false
var tail_phase: float = 0.0

func _ready() -> void:
	add_to_group("player")

func _physics_process(delta: float) -> void:
	time += delta
	if attack_cd > 0.0:
		attack_cd -= delta
	if attack_anim > 0.0:
		attack_anim -= delta
	if invuln > 0.0:
		invuln -= delta
		modulate.a = 0.45 if int(time * 14.0) % 2 == 0 else 1.0
	else:
		modulate.a = 1.0

	if fallen:
		velocity = Vector2.ZERO
		move_and_slide()
		return

	# Gravidade.
	if not is_on_floor():
		velocity.y += GRAVITY * delta
		coyote -= delta
	else:
		jumps_used = 0
		coyote = 0.12
	if jump_buffer > 0.0:
		jump_buffer -= delta

	var dir: float = 0.0
	if not controls_locked:
		dir = Input.get_axis("move_left", "move_right")
	if dir != 0.0:
		facing = 1 if dir > 0.0 else -1
		velocity.x = move_toward(velocity.x, dir * SPEED, ACCEL * delta)
	else:
		velocity.x = move_toward(velocity.x, 0.0, FRICTION * delta)

	# Pulo com buffer + coyote time + pulo duplo.
	if not controls_locked and Input.is_action_just_pressed("jump"):
		jump_buffer = 0.12
	if jump_buffer > 0.0:
		if is_on_floor() or coyote > 0.0:
			velocity.y = JUMP_VEL
			jumps_used = 1
			jump_buffer = 0.0
			coyote = 0.0
		elif jumps_used < MAX_JUMPS:
			velocity.y = DOUBLE_JUMP_VEL
			jumps_used = 2
			jump_buffer = 0.0
			tail_phase = 0.0

	# Ataque: katana de curto alcance + Corte de Vento.
	if not controls_locked and Input.is_action_just_pressed("attack") and attack_cd <= 0.0:
		_do_attack()

	move_and_slide()
	queue_redraw()

func _do_attack() -> void:
	attack_cd = ATTACK_COOLDOWN
	attack_anim = 0.20
	# Golpe corpo a corpo: acerta inimigos bem na frente.
	for enemy in get_tree().get_nodes_in_group("enemy"):
		if enemy == null or not is_instance_valid(enemy):
			continue
		var d: Vector2 = enemy.global_position - global_position
		if abs(d.x) < 78.0 and abs(d.y) < 55.0 and sign(d.x) == facing:
			if enemy.has_method("take_hit"):
				enemy.take_hit(1, facing, "melee", self)
	# Corte de Vento: projétil de ar.
	var slash := WindSlash.new()
	get_parent().add_child(slash)
	slash.launch(global_position + Vector2(facing * 26.0, -26.0), facing)

func take_damage(amount: int, from_x: float) -> void:
	if invuln > 0.0 or fallen or controls_locked:
		return
	hp -= amount
	invuln = 1.0
	var away: int = 1 if global_position.x > from_x else -1
	velocity.x = away * 300.0
	velocity.y = -230.0
	damaged.emit(hp)
	if hp <= 0:
		died.emit()

func heal_full() -> void:
	hp = max_hp
	damaged.emit(hp)

func fall_down() -> void:
	fallen = true
	controls_locked = true
	velocity = Vector2.ZERO
	queue_redraw()

func reset_to(pos: Vector2) -> void:
	global_position = pos
	velocity = Vector2.ZERO
	fallen = false
	controls_locked = false
	heal_full()

func _draw() -> void:
	if fallen:
		_draw_fallen()
		return
	var run_bob: float = 0.0
	if is_on_floor() and abs(velocity.x) > 30.0:
		run_bob = 1.5 * sin(time * 14.0)
	var air: bool = not is_on_floor()
	var tail_wag: float = 5.0 * sin(time * 4.0 + tail_phase)
	# Rabo fofo (atrás).
	draw_circle(Vector2(-16, -16 + tail_wag * 0.3), 8, Color(0.25, 0.45, 0.85))
	draw_circle(Vector2(-22, -12 + tail_wag * 0.5), 7, Color(0.35, 0.55, 0.95))
	draw_circle(Vector2(-26, -8 + tail_wag * 0.5), 5, Color(0.85, 0.9, 1.0))
	# Pés.
	var leg_y: float = -10.0 + run_bob
	if air:
		leg_y = -14.0
	draw_rect(Rect2(-8, leg_y, 6, 10), Color(0.15, 0.2, 0.45))
	draw_rect(Rect2(3, leg_y - run_bob, 6, 10), Color(0.15, 0.2, 0.45))
	# Corpo azul.
	draw_circle(Vector2(0, -24), 12, Color(0.3, 0.5, 0.9))
	draw_circle(Vector2(2, -22), 8, Color(0.75, 0.85, 1.0))
	# Katana nas costas (diagonal).
	draw_line(Vector2(-12, -48), Vector2(10, -28), Color(0.85, 0.88, 0.92), 3.0)
	draw_line(Vector2(-14, -50), Vector2(-9, -45), Color(0.2, 0.14, 0.1), 4.0)
	# Braços.
	var arm_swing: float = run_bob * 0.8
	draw_line(Vector2(6, -30), Vector2(14, -20 + arm_swing), Color(0.3, 0.5, 0.9), 5.0)
	# Cabeça.
	draw_circle(Vector2(2, -46), 13, Color(0.3, 0.5, 0.9))
	# Orelhas de raposa.
	var ear_l := PackedVector2Array([Vector2(-6, -54), Vector2(-10, -68), Vector2(2, -57)])
	var ear_r := PackedVector2Array([Vector2(8, -55), Vector2(12, -68), Vector2(16, -54)])
	draw_colored_polygon(ear_l, Color(0.3, 0.5, 0.9))
	draw_colored_polygon(ear_r, Color(0.3, 0.5, 0.9))
	var ear_li := PackedVector2Array([Vector2(-5, -56), Vector2(-7, -64), Vector2(0, -57)])
	draw_colored_polygon(ear_li, Color(0.95, 0.6, 0.7))
	# Lacinho grande.
	var bow_l := PackedVector2Array([Vector2(-4, -56), Vector2(-18, -62), Vector2(-18, -48)])
	var bow_r := PackedVector2Array([Vector2(-4, -56), Vector2(6, -64), Vector2(8, -50)])
	draw_colored_polygon(bow_l, Color(0.9, 0.3, 0.45))
	draw_colored_polygon(bow_r, Color(0.9, 0.3, 0.45))
	draw_circle(Vector2(-4, -56), 3.5, Color(0.75, 0.2, 0.35))
	# Focinho claro + olhos.
	draw_circle(Vector2(8, -42), 5, Color(0.85, 0.9, 1.0))
	draw_circle(Vector2(6, -48), 2.2, Color(0.08, 0.08, 0.12))
	draw_circle(Vector2(12, -42), 1.8, Color(0.08, 0.08, 0.12))
	# Um tufinho de pelo de cada lado do rosto.
	draw_line(Vector2(-10, -44), Vector2(-14, -40), Color(0.3, 0.5, 0.9), 2.0)
	draw_line(Vector2(13, -44), Vector2(17, -40), Color(0.3, 0.5, 0.9), 2.0)
	# Arco do golpe da katana.
	if attack_anim > 0.0:
		var a: float = attack_anim / 0.20
		draw_arc(Vector2(20 * facing, -28), 26.0 * a + 8.0, -1.2, 1.2, 14, Color(1, 1, 1, 0.9), 4.0, true)

func _draw_fallen() -> void:
	# Sexta caída, desacordada: corpo deitado, olhos em X.
	draw_circle(Vector2(-14, -6), 8, Color(0.25, 0.45, 0.85))
	draw_circle(Vector2(-20, -5), 6, Color(0.85, 0.9, 1.0))
	draw_circle(Vector2(0, -8), 12, Color(0.3, 0.5, 0.9))
	draw_circle(Vector2(16, -10), 12, Color(0.3, 0.5, 0.9))
	# Orelhas caídas.
	draw_line(Vector2(10, -20), Vector2(4, -28), Color(0.3, 0.5, 0.9), 4.0)
	draw_line(Vector2(20, -20), Vector2(26, -28), Color(0.3, 0.5, 0.9), 4.0)
	# Olhos em X.
	draw_line(Vector2(13, -13), Vector2(19, -7), Color(0.08, 0.08, 0.12), 2.0)
	draw_line(Vector2(19, -13), Vector2(13, -7), Color(0.08, 0.08, 0.12), 2.0)
	# Katana caída ao lado.
	draw_line(Vector2(-34, -2), Vector2(-14, 2), Color(0.85, 0.88, 0.92), 3.0)

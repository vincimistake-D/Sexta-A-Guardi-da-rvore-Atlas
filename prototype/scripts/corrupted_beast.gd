class_name CorruptedBeast
extends CharacterBody2D
## Lobo Corrompido: um animal da Árvore Atlas transformado pela Escuridão.
## NÃO é um boneco parado — ele luta de verdade, estilo Hollow Knight/Ori:
## persegue a Sexta, telegrafa a investida ("!" e olhos brilhando), investe,
## morde de perto, às vezes desvia para trás ou bloqueia o golpe.
## Tem vida (6), recuo ao ser atingido e flash de dano.

signal defeated

const GRAVITY: float = 1500.0
const CHASE_SPEED: float = 150.0
const CHARGE_SPEED: float = 430.0
const BITE_SPEED: float = 380.0

enum BState { SLEEP, CHASE, TELEGRAPH, CHARGE, BITE_TELEGRAPH, BITE, RECOVER, DODGE, DEAD }

var max_hp: int = 6
var hp: int = 6
var state: int = BState.SLEEP
var state_timer: float = 0.0
var facing: int = -1
var time: float = 0.0
var flash: float = 0.0
var freeze: float = 0.0
var telegraph_flash: float = 0.0
var player: SextaPlayer = null
var dead_anim: float = 0.0
var contact_cooldown: float = 0.0

func _ready() -> void:
	add_to_group("enemy")

func activate(p: SextaPlayer) -> void:
	player = p
	if state == BState.SLEEP:
		state = BState.CHASE
		state_timer = 0.0

func reset_to_spawn(pos: Vector2) -> void:
	global_position = pos
	velocity = Vector2.ZERO
	hp = max_hp
	state = BState.CHASE
	state_timer = 0.0
	flash = 0.0
	freeze = 0.0
	dead_anim = 0.0
	visible = true
	modulate.a = 1.0

func _physics_process(delta: float) -> void:
	time += delta
	if flash > 0.0:
		flash -= delta
	if contact_cooldown > 0.0:
		contact_cooldown -= delta
	if freeze > 0.0:
		freeze -= delta
		queue_redraw()
		return
	if state == BState.DEAD:
		dead_anim += delta
		if dead_anim > 1.1:
			queue_free()
		queue_redraw()
		return
	if player == null:
		queue_redraw()
		return

	if not is_on_floor():
		velocity.y += GRAVITY * delta

	var dx: float = player.global_position.x - global_position.x
	var dist: float = abs(dx)
	facing = 1 if dx > 0.0 else -1
	state_timer += delta

	match state:
		BState.SLEEP:
			velocity.x = 0.0
		BState.CHASE:
			velocity.x = move_toward(velocity.x, sign(dx) * CHASE_SPEED, 900.0 * delta)
			if dist < 86.0 and state_timer > 0.5:
				_enter(BState.BITE_TELEGRAPH)
			elif dist > 130.0 and dist < 320.0 and state_timer > 1.2 and randf() < delta * 0.9:
				_enter(BState.TELEGRAPH)
		BState.TELEGRAPH:
			# Abaixado, olhos brilhando: a investida vem aí.
			velocity.x = 0.0
			telegraph_flash = 0.5 + 0.5 * sin(time * 18.0)
			if state_timer > 0.55:
				_enter(BState.CHARGE)
		BState.CHARGE:
			velocity.x = facing * CHARGE_SPEED
			_try_contact_damage()
			if state_timer > 0.42:
				_enter(BState.RECOVER)
		BState.BITE_TELEGRAPH:
			velocity.x = 0.0
			telegraph_flash = 0.5 + 0.5 * sin(time * 18.0)
			if state_timer > 0.38:
				_enter(BState.BITE)
		BState.BITE:
			velocity.x = facing * BITE_SPEED
			velocity.y = -60.0
			_try_contact_damage()
			if state_timer > 0.26:
				_enter(BState.RECOVER)
		BState.RECOVER:
			velocity.x = move_toward(velocity.x, 0.0, 1200.0 * delta)
			if state_timer > 0.7:
				_enter(BState.CHASE)
		BState.DODGE:
			velocity.x = -facing * 280.0
			if is_on_floor() and state_timer > 0.3:
				_enter(BState.CHASE)

	move_and_slide()
	# Encostou na parede durante a investida: para e fica tonto.
	if state == BState.CHARGE and is_on_wall():
		_enter(BState.RECOVER)
	queue_redraw()

func _enter(new_state: int) -> void:
	state = new_state
	state_timer = 0.0
	telegraph_flash = 0.0
	if new_state == BState.CHARGE or new_state == BState.BITE:
		velocity.y = 0.0 if new_state == BState.CHARGE else velocity.y

func _try_contact_damage() -> void:
	if player == null or player.fallen or contact_cooldown > 0.0:
		return
	var d: Vector2 = player.global_position - global_position
	if abs(d.x) < 48.0 and abs(d.y) < 46.0:
		contact_cooldown = 0.8
		player.take_damage(1, global_position.x)

func take_hit(amount: int, dir: int, source: String, _from: Node = null) -> void:
	if state == BState.DEAD or state == BState.DODGE:
		return
	# Às vezes ele desvia para trás no momento do golpe...
	var roll: float = randf()
	if roll < 0.30:
		_enter(BState.DODGE)
		velocity.y = -280.0
		DamagePopup.spawn(get_parent(), global_position + Vector2(0, -70), "DESVIOU!", Color(0.7, 0.85, 1.0))
		return
	# ...ou bloqueia de frente.
	if roll < 0.50 and source == "melee":
		DamagePopup.spawn(get_parent(), global_position + Vector2(0, -70), "BLOQUEADO", Color(0.85, 0.85, 0.9))
		velocity.x = dir * 60.0
		return
	hp -= amount
	flash = 0.15
	freeze = 0.06
	velocity.x = dir * 280.0
	velocity.y = -160.0
	DamagePopup.spawn(get_parent(), global_position + Vector2(0, -70), str(amount), Color(1.0, 0.9, 0.4))
	if hp <= 0:
		_die()

func _die() -> void:
	state = BState.DEAD
	dead_anim = 0.0
	velocity = Vector2.ZERO
	defeated.emit()

# Gancho só para o teste automatizado (tools_test_prologue.gd).
func debug_force_defeat() -> void:
	hp = 0
	_die()

func _draw() -> void:
	if state == BState.DEAD:
		# Explode em luz dourada voltando para a Atlas.
		var a: float = clampf(1.0 - dead_anim, 0.0, 1.0)
		draw_circle(Vector2(0, -20), 10.0 + dead_anim * 60.0, Color(1.0, 0.85, 0.4, 0.5 * a))
		draw_circle(Vector2(0, -20), 6.0 + dead_anim * 30.0, Color(1.0, 0.95, 0.7, 0.8 * a))
		return
	var crouch: float = 0.0
	if state == BState.TELEGRAPH or state == BState.BITE_TELEGRAPH:
		crouch = 8.0
	var bob: float = 0.0
	if state == BState.SLEEP:
		bob = 1.5 * sin(time * 2.0)
	var body_col := Color(0.16, 0.10, 0.22)
	if flash > 0.0:
		body_col = Color(0.9, 0.9, 1.0)
	var flip: int = facing
	# Rabo espetado.
	draw_line(Vector2(-20 * flip, -22 + bob), Vector2(-34 * flip, -34 + bob), Color(0.12, 0.08, 0.18), 5.0)
	# Corpo.
	draw_circle(Vector2(0, -22 + crouch + bob), 16, body_col)
	draw_circle(Vector2(10 * flip, -20 + crouch + bob), 12, body_col)
	# Espinhos corrompidos nas costas.
	for i in range(3):
		var sx: float = (-8.0 + float(i) * 9.0) * flip
		var spike := PackedVector2Array([
			Vector2(sx - 4, -32 + crouch + bob),
			Vector2(sx, -44 + crouch + bob),
			Vector2(sx + 4, -32 + crouch + bob)])
		draw_colored_polygon(spike, Color(0.35, 0.15, 0.6))
	# Pernas.
	draw_rect(Rect2(-12, -12 + crouch, 7, 12), Color(0.12, 0.08, 0.18))
	draw_rect(Rect2(4, -12 + crouch, 7, 12), Color(0.12, 0.08, 0.18))
	# Cabeça.
	draw_circle(Vector2(16 * flip, -30 + crouch + bob), 11, body_col)
	# Orelhas.
	var ear := PackedVector2Array([
		Vector2(10 * flip, -38 + crouch + bob),
		Vector2(8 * flip, -50 + crouch + bob),
		Vector2(18 * flip, -40 + crouch + bob)])
	draw_colored_polygon(ear, body_col)
	# Focinho + dentes.
	draw_circle(Vector2(26 * flip, -27 + crouch + bob), 5, Color(0.10, 0.07, 0.15))
	draw_line(Vector2(24 * flip, -23 + crouch + bob), Vector2(28 * flip, -23 + crouch + bob), Color(1, 1, 1), 1.5)
	# Olhos violetas brilhando (maiores no telegraph).
	var eye_r: float = 3.0 + telegraph_flash * 2.5
	draw_circle(Vector2(14 * flip, -33 + crouch + bob), eye_r, Color(0.75, 0.3, 1.0))
	draw_circle(Vector2(14 * flip, -33 + crouch + bob), eye_r * 0.5, Color(0.95, 0.7, 1.0))
	# "!" de telegraph acima dele.
	if state == BState.TELEGRAPH or state == BState.BITE_TELEGRAPH:
		draw_line(Vector2(0, -72), Vector2(0, -60), Color(1.0, 0.3, 0.3), 4.0)
		draw_circle(Vector2(0, -54), 2.5, Color(1.0, 0.3, 0.3))

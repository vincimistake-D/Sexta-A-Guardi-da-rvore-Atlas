extends Node2D
## Prólogo do jogo da Sexta — Árvore Atlas.
## Máquina de estados: INTRO/EXPLORE -> BEAST (Lobo Corrompido) ->
## DARKNESS (a Escuridão chega) -> BOSS (luta impossível) ->
## KIDNAP (ele leva o Chip e derruba a Sexta) -> END ("Capítulo 1").
## Tudo é construído em código aqui: parallax 2.5D, chão, UI, diálogos.
## Controles (Input Map, teclado + controle): ver README.md.

enum State { INTRO, EXPLORE, BEAST, DARKNESS, BOSS, KIDNAP, END }

const GROUND_TOP: float = 560.0
const ARENA_LEFT: float = 600.0
const ARENA_RIGHT: float = 1020.0

var state: int = State.INTRO
var player: SextaPlayer
var chip: Chip
var beast: CorruptedBeast
var boss: Escuridao
var camera: Camera2D
var lanterns: Array = []
var training_lantern: Lantern
var wall_left: CollisionShape2D
var wall_right: CollisionShape2D
var walls_active: bool = false
var darkness_timer: float = 0.0
var darkness_done: bool = false
var boss_time: float = 0.0
var shake_strength: float = 0.0

var hearts_label: Label
var tutorial_label: Label
var boss_container: VBoxContainer
var boss_bar: ProgressBar
var dialogue_panel: PanelContainer
var dialogue_label: Label
var dialogue_queue: Array = []
var dialogue_active: bool = false
var dialogue_locked: bool = false
var darkness_overlay: ColorRect
var fade_rect: ColorRect
var chapter_label: Label
var end_label: Label
var pause_overlay: PanelContainer

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build_parallax()
	_build_ground()
	_build_world()
	_build_ui()
	player.damaged.connect(_on_player_damaged)
	player.died.connect(_on_player_died)
	beast.defeated.connect(_on_beast_defeated)
	boss.blocked_hit.connect(_on_boss_blocked)
	state = State.EXPLORE
	_update_hearts()
	say("Chip: — De novo! Dessa vez eu ganho!", 2.0)
	say("Sexta: — Você sempre fala isso, Chip.", 2.0)
	say("Chip: — E um dia vai ser verdade!", 2.0)

# ---------------------------------------------------------------- construção

func _build_parallax() -> void:
	var pb := ParallaxBackground.new()
	pb.layer = -100
	add_child(pb)
	var defs: Array = [
		["far", 0.15],
		["mid", 0.45],
		["near", 0.8],
	]
	for d in defs:
		var layer := ParallaxLayer.new()
		layer.motion_scale = Vector2(d[1], d[1])
		layer.motion_mirroring = Vector2(1280, 0)
		var bg := BgLayer.new()
		bg.kind = String(d[0])
		layer.add_child(bg)
		pb.add_child(layer)

func _build_ground() -> void:
	# Chão principal.
	var ground := StaticBody2D.new()
	ground.name = "Ground"
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(2100, 160)
	shape.shape = rect
	shape.position = Vector2(650, 640)
	ground.add_child(shape)
	add_child(ground)
	# Plataformas flutuantes (para treinar o pulo duplo).
	for p in [Vector2(480, 440), Vector2(730, 350), Vector2(1150, 430)]:
		var plat := StaticBody2D.new()
		var ps := CollisionShape2D.new()
		var pr := RectangleShape2D.new()
		pr.size = Vector2(150, 18)
		ps.shape = pr
		ps.position = p
		plat.add_child(ps)
		add_child(plat)
	# Paredes de cipó da arena (desligadas até a luta com o lobo).
	for wx in [ARENA_LEFT, ARENA_RIGHT]:
		var wall := StaticBody2D.new()
		var ws := CollisionShape2D.new()
		var wr := RectangleShape2D.new()
		wr.size = Vector2(16, 200)
		ws.shape = wr
		ws.position = Vector2(wx, 470)
		ws.disabled = true
		wall.add_child(ws)
		add_child(wall)
		if wx == ARENA_LEFT:
			wall_left = ws
		else:
			wall_right = ws

func _build_world() -> void:
	# Câmera.
	camera = Camera2D.new()
	camera.position = Vector2(400, 400)
	camera.limit_left = -300
	camera.limit_right = 1700
	camera.limit_top = -200
	camera.limit_bottom = 720
	camera.position_smoothing_enabled = true
	camera.position_smoothing_speed = 8.0
	add_child(camera)
	camera.make_current()
	# Casa da Atlas.
	var home := AtlasHome.new()
	home.position = Vector2(150, GROUND_TOP)
	add_child(home)
	# Lanternas douradas (apagam com a chegada da Escuridão).
	for lx in [260.0, 520.0, 880.0, 1180.0]:
		var lan := Lantern.new()
		lan.position = Vector2(lx, GROUND_TOP)
		add_child(lan)
		lanterns.append(lan)
		if lx == 520.0:
			training_lantern = lan
			lan.set_lit(false)
			var target := Area2D.new()
			target.collision_layer = 0
			target.collision_mask = 2
			var hitbox := CollisionShape2D.new()
			var circle := CircleShape2D.new()
			circle.radius = 17
			hitbox.shape = circle
			hitbox.position = Vector2(12, -48)
			target.add_child(hitbox)
			lan.add_child(target)
			target.area_entered.connect(_on_training_hit)
	# Chip, parado perto de casa.
	chip = Chip.new()
	chip.position = Vector2(330, GROUND_TOP)
	add_child(chip)
	# Lobo Corrompido, dormindo até o jogador chegar perto.
	beast = CorruptedBeast.new()
	var bshape := CollisionShape2D.new()
	var brect := RectangleShape2D.new()
	brect.size = Vector2(46, 34)
	bshape.shape = brect
	bshape.position = Vector2(0, -20)
	beast.add_child(bshape)
	beast.position = Vector2(830, GROUND_TOP)
	add_child(beast)
	# Escuridão (invisível até a hora dele).
	boss = Escuridao.new()
	var eshape := CollisionShape2D.new()
	var erect := RectangleShape2D.new()
	erect.size = Vector2(44, 100)
	eshape.shape = erect
	eshape.position = Vector2(0, -52)
	boss.add_child(eshape)
	boss.position = Vector2(1150, GROUND_TOP)
	add_child(boss)
	# Sexta.
	player = SextaPlayer.new()
	var pshape := CollisionShape2D.new()
	var prect := RectangleShape2D.new()
	prect.size = Vector2(26, 46)
	pshape.shape = prect
	pshape.position = Vector2(0, -23)
	player.add_child(pshape)
	player.position = Vector2(120, 500)
	add_child(player)

# ---------------------------------------------------------------- UI

func _make_label(text: String, size: int, color: Color) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	l.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.95))
	l.add_theme_constant_override("outline_size", 6)
	return l

func _build_ui() -> void:
	# Camada de escurecimento do mundo (por baixo da UI).
	var overlay_layer := CanvasLayer.new()
	overlay_layer.layer = 5
	add_child(overlay_layer)
	darkness_overlay = ColorRect.new()
	darkness_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	darkness_overlay.color = Color(0.02, 0.02, 0.12, 0.0)
	darkness_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	overlay_layer.add_child(darkness_overlay)

	var ui := CanvasLayer.new()
	ui.layer = 10
	add_child(ui)

	hearts_label = _make_label("", 24, Color(1.0, 0.45, 0.55))
	hearts_label.set_anchors_preset(Control.PRESET_TOP_LEFT)
	hearts_label.position = Vector2(16, 12)
	ui.add_child(hearts_label)

	tutorial_label = _make_label("", 20, Color(1, 1, 1))
	tutorial_label.set_anchors_preset(Control.PRESET_CENTER_TOP)
	tutorial_label.position = Vector2(0, 12)
	tutorial_label.size = Vector2(1280, 30)
	tutorial_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ui.add_child(tutorial_label)

	var hint := _make_label("Start / Esc — Pausar   •   R — Recomeçar", 14, Color(1, 1, 1, 0.7))
	hint.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	hint.position = Vector2(-330, -28)
	hint.size = Vector2(320, 20)
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	ui.add_child(hint)

	# Barra do chefe (só aparece na luta contra a Escuridão).
	boss_container = VBoxContainer.new()
	boss_container.set_anchors_preset(Control.PRESET_CENTER_TOP)
	boss_container.position = Vector2(480, 56)
	boss_container.size = Vector2(320, 50)
	boss_container.visible = false
	var boss_name := _make_label("ESCURIDÃO", 20, Color(0.8, 0.6, 1.0))
	boss_name.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	boss_container.add_child(boss_name)
	boss_bar = ProgressBar.new()
	boss_bar.min_value = 0
	boss_bar.max_value = 100
	boss_bar.value = 100
	boss_bar.show_percentage = false
	boss_bar.custom_minimum_size = Vector2(320, 16)
	var bg := StyleBoxFlat.new()
	bg.bg_color = Color(0.05, 0.05, 0.1)
	boss_bar.add_theme_stylebox_override("background", bg)
	var fill := StyleBoxFlat.new()
	fill.bg_color = Color(0.55, 0.2, 0.9)
	boss_bar.add_theme_stylebox_override("fill", fill)
	boss_container.add_child(boss_bar)
	ui.add_child(boss_container)

	# Caixa de diálogo (embaixo).
	dialogue_panel = PanelContainer.new()
	dialogue_panel.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	dialogue_panel.position = Vector2(180, -130)
	dialogue_panel.size = Vector2(920, 96)
	var panel_style := StyleBoxFlat.new()
	panel_style.bg_color = Color(0, 0, 0, 0.65)
	panel_style.corner_radius_top_left = 10
	panel_style.corner_radius_top_right = 10
	panel_style.corner_radius_bottom_left = 10
	panel_style.corner_radius_bottom_right = 10
	dialogue_panel.add_theme_stylebox_override("panel", panel_style)
	dialogue_panel.visible = false
	dialogue_label = _make_label("", 19, Color(1, 1, 1))
	dialogue_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	dialogue_panel.add_child(dialogue_label)
	ui.add_child(dialogue_panel)

	# Título "Capítulo 1" (tela preta do final).
	chapter_label = _make_label("", 52, Color(1.0, 0.85, 0.45))
	chapter_label.set_anchors_preset(Control.PRESET_CENTER)
	chapter_label.position = Vector2(-400, -140)
	chapter_label.size = Vector2(800, 160)
	chapter_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	chapter_label.visible = false
	ui.add_child(chapter_label)

	end_label = _make_label("Fim do prólogo — Obrigado por jogar!\nPressione R para jogar de novo", 20, Color(1, 1, 1, 0.9))
	end_label.set_anchors_preset(Control.PRESET_CENTER)
	end_label.position = Vector2(-400, 40)
	end_label.size = Vector2(800, 80)
	end_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	end_label.visible = false
	ui.add_child(end_label)

	# Fade para preto.
	fade_rect = ColorRect.new()
	fade_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	fade_rect.color = Color(0, 0, 0, 0)
	fade_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui.add_child(fade_rect)
	# O fade tem que ficar atrás dos textos de capítulo: reordena.
	ui.move_child(fade_rect, 0)

	# Pausa.
	pause_overlay = PanelContainer.new()
	pause_overlay.set_anchors_preset(Control.PRESET_CENTER)
	pause_overlay.position = Vector2(-280, -120)
	pause_overlay.size = Vector2(560, 240)
	pause_overlay.process_mode = Node.PROCESS_MODE_ALWAYS
	var pause_style := StyleBoxFlat.new()
	pause_style.bg_color = Color(0, 0, 0, 0.8)
	pause_style.corner_radius_top_left = 12
	pause_style.corner_radius_top_right = 12
	pause_style.corner_radius_bottom_left = 12
	pause_style.corner_radius_bottom_right = 12
	pause_overlay.add_theme_stylebox_override("panel", pause_style)
	var pause_vbox := VBoxContainer.new()
	pause_vbox.add_child(_make_label("PAUSADO", 32, Color(1, 1, 1)))
	pause_vbox.add_child(_make_label("Andar: A / D ou ← →  •  Analógico / D-Pad", 16, Color(1, 1, 1)))
	pause_vbox.add_child(_make_label("Pular (2x): Espaço  •  Botão A", 16, Color(1, 1, 1)))
	pause_vbox.add_child(_make_label("Atacar: J / X / Clique  •  Botão X / RT", 16, Color(1, 1, 1)))
	pause_vbox.add_child(_make_label("Continuar: Start / Esc   •   Recomeçar: R", 16, Color(1, 1, 1)))
	pause_overlay.add_child(pause_vbox)
	pause_overlay.visible = false
	ui.add_child(pause_overlay)

# ---------------------------------------------------------------- loop

func _process(delta: float) -> void:
	if get_tree().paused:
		return
	if shake_strength > 0.1:
		camera.offset = Vector2(randf_range(-shake_strength, shake_strength), randf_range(-shake_strength, shake_strength))
		shake_strength = move_toward(shake_strength, 0.0, delta * 24.0)
	elif camera.offset != Vector2.ZERO:
		camera.offset = Vector2.ZERO
	if player != null and not player.fallen:
		camera.global_position = Vector2(player.global_position.x, 400)
	_update_tutorial()
	match state:
		State.EXPLORE:
			if training_lantern.lit and player.global_position.x > 620.0:
				_start_beast()
		State.DARKNESS:
			darkness_timer -= delta
			if darkness_timer <= 1.6 and not darkness_done:
				darkness_done = true
				_darken_world()
			if darkness_timer <= 0.0:
				_spawn_boss()
		State.BOSS:
			boss_time += delta
			if player.hp <= 1 or boss_time > 20.0:
				_start_kidnap()
	queue_redraw()

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		if state == State.EXPLORE or state == State.BEAST or state == State.BOSS:
			_toggle_pause()
		return
	if event.is_action_pressed("restart"):
		get_tree().paused = false
		get_tree().reload_current_scene()

func _toggle_pause() -> void:
	var p: bool = not get_tree().paused
	get_tree().paused = p
	pause_overlay.visible = p

func add_shake(amount: float) -> void:
	shake_strength = maxf(shake_strength, amount)

# ---------------------------------------------------------------- estados

func _on_training_hit(area: Area2D) -> void:
	if state == State.EXPLORE and not training_lantern.lit and area is WindSlash:
		training_lantern.set_lit(true)
		say("Sexta: — Viu? A luz obedece a quem protege ela.", 2.5)

func _start_beast() -> void:
	if state != State.EXPLORE:
		return
	state = State.BEAST
	walls_active = true
	wall_left.set_deferred("disabled", false)
	wall_right.set_deferred("disabled", false)
	beast.activate(player)
	say("Um animal da Atlas... corrompido pela Escuridão!", 2.8)
	say("Ele luta de verdade! Desvie da investida quando ele avisar com !", 3.2)

func _on_beast_defeated() -> void:
	if state != State.BEAST:
		return
	state = State.DARKNESS
	darkness_timer = 3.2
	darkness_done = false
	walls_active = false
	wall_left.set_deferred("disabled", true)
	wall_right.set_deferred("disabled", true)
	add_shake(4.0)
	var ember := Polygon2D.new()
	ember.polygon = PackedVector2Array([Vector2(0,-7),Vector2(4,0),Vector2(0,5),Vector2(-4,0)])
	ember.color = Color("#ffd486")
	add_child(ember)
	ember.position = beast.position + Vector2.UP * 32
	var flight := create_tween()
	flight.tween_property(ember, "position", ember.position + Vector2(180,-680), 1.6).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	flight.tween_callback(ember.queue_free)
	say("Sexta: — Uma brasa… Para onde ela foi?", 2.4)
	say("...mas o céu está escurecendo.", 2.2)

func _darken_world() -> void:
	for l in lanterns:
		l.set_lit(false)
	var tw := create_tween()
	tw.tween_property(darkness_overlay, "color:a", 0.45, 1.2)

func _spawn_boss() -> void:
	state = State.BOSS
	boss_time = 0.0
	boss.appear(player, Vector2(1150, GROUND_TOP))
	boss_container.visible = true
	chip.set_scared(true)
	say("Escuridão: — Que luz bonita vocês têm aqui... Eu vou levar tudo.", 3.2)
	say("Escuridão: — Ataque o quanto quiser. Você não pode me ferir.", 3.0)

func _on_boss_blocked(count: int) -> void:
	add_shake(3.0)
	if count >= 3 and state == State.BOSS:
		_start_kidnap()

func _on_player_damaged(_new_hp: int) -> void:
	_update_hearts()

func _on_player_died() -> void:
	if state == State.BOSS:
		_start_kidnap()
		return
	var ft := create_tween()
	ft.tween_property(fade_rect, "color:a", 0.9, 0.5)
	ft.tween_callback(_respawn_after_death)
	ft.tween_property(fade_rect, "color:a", 0.0, 0.6)

func _respawn_after_death() -> void:
	player.reset_to(Vector2(650, 500))
	beast.reset_to_spawn(Vector2(830, GROUND_TOP))
	if state == State.BEAST:
		beast.activate(player)
	say("A Atlas te ergue de novo... levanta, Sexta!", 2.4)

func _start_kidnap() -> void:
	if state == State.KIDNAP or state == State.END:
		return
	state = State.KIDNAP
	player.controls_locked = true
	boss.stop_attacks()
	boss_container.visible = false
	tutorial_label.text = ""
	# Trava o diálogo em fila; a cutscene usa falas bloqueantes.
	dialogue_queue.clear()
	dialogue_locked = true
	dialogue_active = false
	dialogue_panel.visible = false
	await _say_blocking("Chip: — Sexta! Não deixa ele me levar!", 2.2)
	var tw := create_tween().set_parallel(true)
	tw.tween_property(boss, "global_position", chip.global_position + Vector2(0, -10), 0.5)
	tw.tween_property(chip, "global_position", boss.global_position + Vector2(-40, -30), 0.5)
	await tw.finished
	chip.vanish()
	await _say_blocking("Escuridão: — O menino vem comigo. E a luz da Atlas... será minha.", 2.8)
	var tw2 := create_tween()
	tw2.tween_property(boss, "global_position", player.global_position + Vector2(70, -70), 0.45)
	await tw2.finished
	add_shake(10.0)
	player.fall_down()
	await _say_blocking("Sexta: — Chip... não...", 2.0)
	boss.vanish()
	var ft := create_tween()
	ft.tween_property(fade_rect, "color:a", 1.0, 1.4)
	await ft.finished
	chapter_label.text = "Capítulo 1\nAcordar Sozinha"
	chapter_label.visible = true
	end_label.visible = true
	state = State.END

# ---------------------------------------------------------------- diálogo

func say(text: String, secs: float = 2.5) -> void:
	dialogue_queue.append([text, secs])
	if not dialogue_active:
		_process_dialogue()

func _process_dialogue() -> void:
	dialogue_active = true
	while not dialogue_queue.is_empty() and not dialogue_locked:
		var item: Array = dialogue_queue.pop_front()
		dialogue_label.text = String(item[0])
		dialogue_panel.visible = true
		await get_tree().create_timer(float(item[1])).timeout
		dialogue_panel.visible = false
		await get_tree().create_timer(0.15).timeout
	dialogue_active = false

# Fala bloqueante, só para cutscenes (o diálogo em fila fica travado).
func _say_blocking(text: String, secs: float) -> void:
	dialogue_label.text = text
	dialogue_panel.visible = true
	await get_tree().create_timer(secs).timeout
	dialogue_panel.visible = false

# ---------------------------------------------------------------- UI / desenho

func _update_hearts() -> void:
	var full: String = "♥".repeat(player.hp)
	var empty: String = "♡".repeat(maxi(0, player.max_hp - player.hp))
	hearts_label.text = "Vida: " + full + empty

func _update_tutorial() -> void:
	match state:
		State.EXPLORE:
			if player.global_position.x < 300.0:
				tutorial_label.text = "A / D ou ← →  •  Analógico / D-Pad — Andar"
			elif not training_lantern.lit:
				tutorial_label.text = "Acerte a lanterna apagada perto de Chip • J / clique ou X / RT"
			elif player.global_position.x < 620.0:
				tutorial_label.text = "Espaço / A — Pular (aperte 2x para o pulo duplo)"
			else:
				tutorial_label.text = "J / X / Clique  •  X / RT — Atacar com a katana (Corte de Vento)"
		State.BEAST:
			tutorial_label.text = "Ele luta de verdade! Desvie da investida (ele avisa com !) — use o pulo duplo e o Corte de Vento!"
		State.DARKNESS:
			tutorial_label.text = "Algo está vindo..."
		State.BOSS:
			tutorial_label.text = "Ele bloqueia tudo... Acerte 3 vezes para ver o que acontece."
		State.KIDNAP, State.END:
			tutorial_label.text = ""

func _draw_platform(center: Vector2, w: float) -> void:
	draw_rect(Rect2(center.x - w / 2.0, center.y - 9, w, 18), Color(0.16, 0.12, 0.09))
	draw_rect(Rect2(center.x - w / 2.0, center.y - 9, w, 6), Color(0.14, 0.28, 0.18))

func _draw_vines(x: float) -> void:
	draw_line(Vector2(x, 380), Vector2(x, GROUND_TOP), Color(0.10, 0.25, 0.12), 8.0)
	for i in range(6):
		var vy: float = 400.0 + float(i) * 28.0
		var thorn := PackedVector2Array([
			Vector2(x - 10, vy), Vector2(x + 10, vy + 8), Vector2(x - 10, vy + 16)])
		draw_colored_polygon(thorn, Color(0.14, 0.35, 0.16))

func _draw() -> void:
	# Chão principal.
	draw_rect(Rect2(-400, GROUND_TOP, 2100, 160), Color(0.08, 0.13, 0.12))
	draw_rect(Rect2(-400, GROUND_TOP, 2100, 10), Color(0.14, 0.28, 0.18))
	for i in range(60):
		var gx: float = -380.0 + float(i) * 36.0
		draw_line(Vector2(gx, GROUND_TOP), Vector2(gx + 3, GROUND_TOP - 10), Color(0.16, 0.32, 0.2), 2.0)
	# Plataformas flutuantes.
	_draw_platform(Vector2(480, 440), 150)
	_draw_platform(Vector2(730, 350), 150)
	_draw_platform(Vector2(1150, 430), 150)
	# Paredes de cipó da arena.
	if walls_active:
		_draw_vines(ARENA_LEFT)
		_draw_vines(ARENA_RIGHT)

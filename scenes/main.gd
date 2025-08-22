extends Node

var obs3_scene = preload("res://scenes/obs3.tscn")
var obs2_scene = preload("res://scenes/obs2.tscn")
var obs1_scene = preload("res://scenes/obs1.tscn")
var obsvuela_scene = preload("res://scenes/obsvuela.tscn")
var obstacle_types := [obs3_scene, obs2_scene, obs1_scene]
var obstacles : Array
var obsvuela_heights := [200, 390]

const Character_START_POS := Vector2i(150, 485)
const CAM_START_POS := Vector2i(576, 324)
var difficulty : int
const MAX_DIFFICULTY : int = 2
var score : int
const SCORE_MODIFIER : int = 10
var high_score : int
var speed : float
const START_SPEED : float = 10.0
const MAX_SPEED : int = 25
const SPEED_MODIFIER : int = 5000
var screen_size : Vector2i
var ground_height : int = 64
var game_running : bool
var last_obs

# Quiz variables
var quiz_timer := 0.0
const QUIZ_INTERVAL := 5.0
var quiz_active := false

func _ready():
	screen_size = get_window().size
	print("✅ Sistema iniciado")

	call_deferred("_configure_quiz_timer")
	$GameOver.get_node("Button").pressed.connect(new_game)
	new_game()

func _configure_quiz_timer():
	var timerff = get_node_or_null("QuizLayer/QuizPanel/Timerff")
	if timerff:
		timerff.process_callback = Timer.TIMER_PROCESS_PHYSICS
		timerff.one_shot = true
		timerff.timeout.connect(_on_quiz_timeout)
		print("✅ Timerff configurado (ignora pausas)")
	else:
		printerr("❌ Error: Timerff no encontrado")

func new_game():
	print("🔄 Nuevo juego iniciado")
	score = 0
	show_score()
	game_running = false
	difficulty = 0
	quiz_timer = 0
	quiz_active = false

	# Clear obstacles
	for obs in obstacles:
		obs.queue_free()
	obstacles.clear()

	# Reset nodes
	$Character.position = Character_START_POS
	$Character.velocity = Vector2i(0, 0)
	$Camera2D.position = CAM_START_POS
	$Ground.position = Vector2i(0, 0)
	$Character.process_mode = Node.PROCESS_MODE_INHERIT
	$Camera2D.process_mode = Node.PROCESS_MODE_INHERIT

	# UI setup
	$HUD.get_node("StartLabel").show()
	$GameOver.hide()
	$QuizLayer/QuizPanel.hide()
	QuestionBank.preguntas_usadas.clear()

func _process(delta):
	if not game_running or quiz_active:
		return

	quiz_timer += delta
	if quiz_timer >= QUIZ_INTERVAL:
		quiz_timer = 0
		show_quiz()
		return

	# Game logic
	speed = START_SPEED + score / SPEED_MODIFIER
	if speed > MAX_SPEED:
		speed = MAX_SPEED

	adjust_difficulty()
	generate_obs()

	$Character.position.x += speed
	$Camera2D.position.x += speed
	score += speed
	show_score()

	if $Camera2D.position.x - $Ground.position.x > screen_size.x * 1.5:
		$Ground.position.x += screen_size.x

	for obs in obstacles:
		if obs.position.x < ($Camera2D.position.x - screen_size.x):
			remove_obs(obs)

func _input(event):
	if event.is_action_pressed("ui_accept") and not game_running:
		game_running = true
		$HUD.get_node("StartLabel").hide()
		print("🎮 Juego iniciado")

func generate_obs():
	if obstacles.is_empty() or last_obs.position.x < score + randi_range(300, 500):
		var obs_type = obstacle_types[randi() % obstacle_types.size()]
		var obs
		var max_obs = difficulty + 1

		for i in range(randi() % max_obs + 1):
			obs = obs_type.instantiate()
			var obs_height = 64
			var obs_scale = Vector2.ONE

			if obs.has_node("Sprite2D"):
				var sprite = obs.get_node("Sprite2D")
				if sprite.texture:
					obs_height = sprite.texture.get_height()
				obs_scale = sprite.scale

			var obs_x : int = screen_size.x + score + 100 + (i * 100)
			var obs_y : int = screen_size.y - ground_height - (obs_height * obs_scale.y / 2) + 5
			last_obs = obs
			add_obs(obs, obs_x, obs_y)

		if difficulty == MAX_DIFFICULTY and (randi() % 2) == 0:
			obs = obsvuela_scene.instantiate()
			var obs_x : int = screen_size.x + score + 100
			var obs_y : int = obsvuela_heights[randi() % obsvuela_heights.size()]
			add_obs(obs, obs_x, obs_y)

func add_obs(obs, x, y):
	obs.position = Vector2i(x, y)
	obs.body_entered.connect(hit_obs)
	add_child(obs)
	obstacles.append(obs)

func remove_obs(obs):
	obs.queue_free()
	obstacles.erase(obs)

func hit_obs(body):
	if body.name == "Character":
		game_over()

func show_score():
	if has_node("HUD/ScoreLabel"):
		$HUD/ScoreLabel.text = "SCORE: " + str(score / SCORE_MODIFIER)
	else:
		printerr("❌ Error: ScoreLabel no encontrado")

func check_high_score():
	if score > high_score:
		high_score = score
		if has_node("HUD/HighScoreLabel"):
			$HUD/HighScoreLabel.text = "HIGH SCORE: " + str(high_score / SCORE_MODIFIER)

func adjust_difficulty():
	difficulty = score / SPEED_MODIFIER
	if difficulty > MAX_DIFFICULTY:
		difficulty = MAX_DIFFICULTY

func game_over():
	check_high_score()
	get_tree().paused = true
	game_running = false
	$GameOver.show()
	print("💀 Game Over")

func show_quiz():
	print("📝 Mostrando quiz")
	quiz_active = true

	# Pausar nodos manualmente
	$Character.process_mode = Node.PROCESS_MODE_PAUSABLE
	$Camera2D.process_mode = Node.PROCESS_MODE_PAUSABLE

	# Timer sigue funcionando
	var timerff = get_node_or_null("QuizLayer/QuizPanel/Timerff")
	if timerff:
		timerff.paused = false
		timerff.wait_time = 30.0
		timerff.start()
		print("⏳ Timer activo (15s)")
	else:
		printerr("❌ Error: Timerff no disponible")

	var pregunta_data = QuestionBank.obtener_pregunta_aleatoria()
	if not pregunta_data:
		printerr("❌ Error al cargar pregunta")
		continue_game()
		return

	$QuizLayer/QuizPanel.mostrar_pregunta(
		pregunta_data["pregunta"],
		pregunta_data["opciones"],
		pregunta_data["correcta"]
	)

func _on_quiz_timeout():
	print("⌛ Tiempo del quiz agotado")
	continue_game()
	game_over()

func continue_game():
	if not quiz_active:
		return
	print("▶️ Reanudando juego")
	quiz_active = false
	$Character.process_mode = Node.PROCESS_MODE_INHERIT
	$Camera2D.process_mode = Node.PROCESS_MODE_INHERIT
	$QuizLayer/QuizPanel.hide()

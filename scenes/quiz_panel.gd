extends Panel

@onready var question_label = $Label
@onready var button_a = $ButtonA
@onready var button_b = $ButtonB
@onready var button_c = $ButtonC
@onready var timerff = $Timerff
@onready var time_label = $TimeLabel  # Opcional para mostrar tiempo

var correct_answer : String

func _ready():
	# Configuración a prueba de pausas
	if timerff:
		timerff.process_callback = Timer.TIMER_PROCESS_PHYSICS
		timerff.one_shot = true
		print("✅ Timerff configurado en QuizPanel")
	else:
		printerr("❌ Error: No se encontró Timerff en QuizPanel")
	
	hide()
	
	# Conexión de botones
	button_a.pressed.connect(_on_button_pressed.bind(button_a))
	button_b.pressed.connect(_on_button_pressed.bind(button_b))
	button_c.pressed.connect(_on_button_pressed.bind(button_c))

func mostrar_pregunta(pregunta: String, opciones: Array, correcta: String):
	show()
	question_label.text = pregunta
	button_a.text = "A) " + opciones[0]
	button_b.text = "B) " + opciones[1]
	button_c.text = "C) " + opciones[2]
	correct_answer = correcta.strip_edges()
	
	# Mostrar tiempo inicial
	if time_label:
		time_label.text = "15.0"
	
	print("🔼 Quiz visible (juego pausado)")

func _on_button_pressed(button: Button):
	if timerff:
		timerff.stop()
	
	var selected_answer = button.text.substr(3).strip_edges()
	print("🔘 Respuesta seleccionada:", selected_answer)
	
	if selected_answer == correct_answer:
		print("✅ Respuesta correcta!")
		get_node("/root/Main").continue_game()
	else:
		print("❌ Respuesta incorrecta!")
		get_node("/root/Main").game_over()

func _process(delta):
	# Actualizar contador visual (opcional)
	if timerff and time_label:
		time_label.text = "%.1f" % timerff.time_left

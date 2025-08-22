extends Button
func _ready():
	var p = QuestionBank.obtener_pregunta_aleatoria(1)
	print(p)

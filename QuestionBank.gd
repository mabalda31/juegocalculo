extends Node

var preguntas_usadas: Array = []

# Retorna una ruta aleatoria de preguntas
func obtener_ruta_aleatoria() -> String:
	var rutas = [
		"res://preguntas/preguntas_facil.json",
		"res://preguntas/preguntas_media.json",
		"res://preguntas/preguntas_dificil.json",
		"res://preguntas/preguntas_extrema.json"
	]
	return rutas.pick_random()

# Carga una pregunta aleatoria de cualquier archivo
func obtener_pregunta_aleatoria() -> Dictionary:
	var ruta = obtener_ruta_aleatoria()
	print("📂 Intentando cargar preguntas desde:", ruta)
	
	if not FileAccess.file_exists(ruta):
		printerr("❌ El archivo no existe en la ruta:", ruta)
		return {}
	
	var file = FileAccess.open(ruta, FileAccess.READ)
	if not file:
		printerr("❌ No se pudo abrir el archivo de preguntas:", ruta)
		return {}

	var json_text = file.get_as_text()
	file.close()
	
	var json = JSON.new()
	var error = json.parse(json_text)
	if error != OK:
		printerr("❌ Error al parsear JSON:", json.get_error_message())
		return {}
	
	var data = json.get_data()
	if not data or not data.has("preguntas"):
		printerr("❌ Formato incorrecto en archivo:", ruta)
		return {}

	var preguntas_locales = data["preguntas"]
	
	# Verificar si hay preguntas
	if preguntas_locales.is_empty():
		printerr("❌ No hay preguntas en el archivo:", ruta)
		return {}
	
	# Filtra preguntas no usadas
	var preguntas_filtradas = []
	for p in preguntas_locales:
		if not preguntas_usadas.has(p):
			preguntas_filtradas.append(p)
	
	# Si ya se usaron todas, reinicia el set
	if preguntas_filtradas.is_empty():
		print("🔁 Todas las preguntas del set ya fueron usadas. Reiniciando set.")
		preguntas_usadas.clear()
		preguntas_filtradas = preguntas_locales.duplicate()

	# Selecciona aleatoriamente
	var pregunta = preguntas_filtradas.pick_random()
	preguntas_usadas.append(pregunta)
	
	# Verificar estructura de la pregunta
	if not pregunta.has("pregunta") or not pregunta.has("opciones") or not pregunta.has("correcta"):
		printerr("❌ Estructura de pregunta inválida:", pregunta)
		return {}
	
	print("✅ Pregunta seleccionada:", pregunta["pregunta"])
	return pregunta

class_name PersonajeArte
extends AnimatedSprite2D
## Carga una hoja de sprites y su .json y crea todas las animaciones.
## Nombres: quieto_*, andar_*, atacar_*, bloquear_* (der, izq, arriba, abajo)
## y, solo en el jugador, parry_*, rodar_*, sentado, herido_* y morir_*.

const UNA_VEZ := ["atacar", "parry", "rodar", "herido", "morir"]

@export_file("*.png") var hoja: String = "":
	set(valor):
		hoja = valor
		if is_inside_tree():
			_cargar()

func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_cargar()

func _cargar() -> void:
	if hoja == "":
		return
	var datos: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(hoja.get_basename() + ".json"))
	var textura: Texture2D = load(hoja)
	var celda: int = int(datos["celda"])
	var anterior := animation
	var cuadros := SpriteFrames.new()
	cuadros.remove_animation("default")
	for nombre: String in datos["animaciones"]:
		var a: Dictionary = datos["animaciones"][nombre]
		cuadros.add_animation(nombre)
		cuadros.set_animation_speed(nombre, float(a["fps"]))
		cuadros.set_animation_loop(nombre, not UNA_VEZ.has(nombre.get_slice("_", 0)))
		for i in int(a["fotogramas"]):
			var trozo := AtlasTexture.new()
			trozo.atlas = textura
			trozo.region = Rect2(i * celda, int(a["fila"]) * celda, celda, celda)
			cuadros.add_frame(nombre, trozo)
	sprite_frames = cuadros
	centered = false
	# El origen del nodo queda en los pies: sirve para ordenar por Y (y_sort_enabled).
	offset = -Vector2(float(datos["apoyo"][0]), float(datos["apoyo"][1]))
	play(anterior if cuadros.has_animation(anterior) else &"quieto_abajo")
	var ruta_mascara := hoja.get_basename() + "_mascara.png"
	if ResourceLoader.exists(ruta_mascara):
		if material == null:
			material = ShaderMaterial.new()
			(material as ShaderMaterial).shader = load("res://arte/personalizar.gdshader")
		(material as ShaderMaterial).set_shader_parameter("mascara", load(ruta_mascara))

## zona: "piel", "pelo", "abrigo" o "bufanda". Con alfa 0 se ve el color original.
func pintar(zona: String, color: Color) -> void:
	if material is ShaderMaterial:
		(material as ShaderMaterial).set_shader_parameter(zona, color)

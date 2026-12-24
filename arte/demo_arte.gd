extends Node2D
## Demo: flechas o WASD mover, J atacar, K bloquear, L parry, Espacio rodar, C sentarse,
## 1 cambiar personaje, 2 piel, 3 pelo, 4 abrigo, 5 bufanda, 6 despertar la luna.

const PIELES: Array[Color] = [Color(0, 0, 0, 0), Color("f0c8a8"), Color("b07848"), Color("7a4a30"), Color("9fb8b0")]
const PELOS: Array[Color] = [Color(0, 0, 0, 0), Color("22222a"), Color("8a3a1c"), Color("b08a48"), Color("a8acb0")]
const ABRIGOS: Array[Color] = [Color(0, 0, 0, 0), Color("4a1f24"), Color("24402f"), Color("3a3a40"), Color("5a4526")]
const BUFANDAS: Array[Color] = [Color(0, 0, 0, 0), Color("b07a20"), Color("2f7a74"), Color("c8c4b4"), Color("503070")]
var _hojas: Array[String] = []
var _indice := {"piel": 0, "pelo": 0, "abrigo": 0, "bufanda": 0}
var _n := 0
var _dir := "abajo"
var _lado := "der"
var _ocupado := false
var _sentado := false
@onready var _j: PersonajeArte = $Mundo/Jugador
@onready var _fondo: FondoArte = $Fondo

func _ready() -> void:
	_hojas = _lista("res://arte/jugador/")
	_j.hoja = _hojas[0]
	_j.animation_finished.connect(func() -> void: _ocupado = false)
	var x := 60.0
	for carpeta: String in ["res://arte/velados/", "res://arte/enemigos/"]:
		for ruta in _lista(carpeta):
			var p := PersonajeArte.new()
			p.hoja = ruta
			p.position = Vector2(x, 322.0 if carpeta.contains("velados") else 350.0)
			$Mundo.add_child(p)
			p.play("quieto_der" if carpeta.contains("velados") else "andar_izq")
			x += 62.0

func _lista(carpeta: String) -> Array[String]:
	var r: Array[String] = []
	for f in DirAccess.get_files_at(carpeta):
		f = f.trim_suffix(".import").trim_suffix(".remap")
		if f.ends_with(".png") and not f.ends_with("_mascara.png") and not r.has(carpeta + f):
			r.append(carpeta + f)
	return r

func _accion(nombre: String) -> void:
	_ocupado = true
	_j.play(nombre + "_" + _lado)

func _unhandled_key_input(e: InputEvent) -> void:
	var k := e as InputEventKey
	if not k.pressed or k.echo:
		return
	match k.physical_keycode:
		KEY_1:
			_n = (_n + 1) % _hojas.size()
			_j.hoja = _hojas[_n]
		KEY_2: _color("piel", PIELES)
		KEY_3: _color("pelo", PELOS)
		KEY_4: _color("abrigo", ABRIGOS)
		KEY_5: _color("bufanda", BUFANDAS)
		KEY_6: _fondo.despertar = fmod(_fondo.despertar + 0.25, 1.25)
		KEY_C:
			_sentado = not _sentado
	if _ocupado:
		return
	match k.physical_keycode:
		KEY_J: _accion("atacar")
		KEY_L: _accion("parry")
		KEY_SPACE: _accion("rodar")

func _color(zona: String, opciones: Array[Color]) -> void:
	_indice[zona] = (_indice[zona] + 1) % opciones.size()
	_j.pintar(zona, opciones[_indice[zona]])

func _process(delta: float) -> void:
	var v := Vector2(
		float(Input.is_physical_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT)) - float(Input.is_physical_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT)),
		float(Input.is_physical_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN)) - float(Input.is_physical_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP)))
	if _ocupado:
		if _j.animation.begins_with("rodar"):
			_j.position.x += (130.0 if _lado == "der" else -130.0) * delta
		return
	if v != Vector2.ZERO:
		_sentado = false
		if v.x != 0.0:
			_lado = "der" if v.x > 0.0 else "izq"
			_dir = _lado
		else:
			_dir = "abajo" if v.y > 0.0 else "arriba"
		_j.position = (_j.position + v.normalized() * 70.0 * delta).clamp(Vector2(20, 275), Vector2(620, 356))
		_j.play("andar_" + _dir)
	elif Input.is_physical_key_pressed(KEY_K):
		_j.play("bloquear_" + _lado)
	elif _sentado:
		_j.play("sentado")
	else:
		_j.play("quieto_" + _dir)

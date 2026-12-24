class_name FondoArte
extends Node2D
## Fondo animado de 640x360: cielo, estrellas, luna-ojo, nubes, faro, mar, marea y niebla.

@export var velocidad_nubes := 5.0
@export var segundos_entre_estrellas := Vector2(2.0, 6.0)
## 0 = la luna duerme, 1 = el dios mira (por ejemplo, según la lucidez del jugador).
@export_range(0.0, 1.0) var despertar := 0.0

const E := "res://arte/entorno/"
var _t := 0.0
var _anim: Array[Dictionary] = []
var _deslizar: Array[Dictionary] = []
var _luna: Sprite2D
var _fugaz: Sprite2D
var _t_fugaz := -1.0
var _espera := 1.5

func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_poner("cielo", Vector2.ZERO)
	_poner("estrellas_4f", Vector2.ZERO, 4, 3.0)
	_luna = _poner("luna_ojo_8f", Vector2(434, 22), 8)
	_banda("nubes_lejanas", 60, 1.0)
	_fugaz = _poner("estrella_fugaz_8f", Vector2(120, 12), 8)
	_fugaz.visible = false
	_banda("nubes_cercanas", 95, 2.2)
	_poner("ciudad", Vector2(384, 29))
	_poner("mar_12f", Vector2(0, 190), 12, 6.0)
	_poner("faro", POS_FARO)
	var haz := _poner("haz_faro_16f", POS_FARO + LUZ_FARO - Vector2(240, 60), 16, 5.0)
	var suma := CanvasItemMaterial.new()
	suma.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	haz.material = suma
	_poner("marea_16f", Vector2(0, 248), 16, 5.0)
	_banda("niebla", 160, 3.5)

const POS_FARO := Vector2(0, -20)
const LUZ_FARO := Vector2(138, 62)

func _poner(nombre: String, pos: Vector2, cuadros := 1, fps := 0.0) -> Sprite2D:
	var s := Sprite2D.new()
	s.texture = load(E + nombre + ".png")
	s.centered = false
	s.position = pos
	s.hframes = cuadros
	add_child(s)
	if fps > 0.0:
		_anim.append({"s": s, "n": cuadros, "fps": fps})
	return s

func _banda(nombre: String, y: float, factor: float) -> void:
	var s := _poner(nombre, Vector2(0, y))
	s.region_enabled = true
	s.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	s.region_rect = Rect2(0, 0, 640, s.texture.get_height())
	_deslizar.append({"s": s, "f": factor})

func _process(delta: float) -> void:
	_t += delta
	for a in _anim:
		a["s"].frame = int(_t * a["fps"]) % int(a["n"])
	for d in _deslizar:
		d["s"].region_rect.position.x = floorf(fposmod(-_t * velocidad_nubes * d["f"], 640.0))
	_luna.frame = int(round(despertar * 4.0))
	_espera -= delta
	if _t_fugaz < 0.0 and _espera <= 0.0:
		_t_fugaz = 0.0
		_fugaz.position = Vector2(randi_range(10, 400), randi_range(0, 50))
		_fugaz.flip_h = randf() < 0.3
	if _t_fugaz >= 0.0:
		_t_fugaz += delta * 14.0
		_fugaz.visible = _t_fugaz < 8.0
		if _t_fugaz < 8.0:
			_fugaz.frame = int(_t_fugaz)
		else:
			_t_fugaz = -1.0
			_espera = randf_range(segundos_entre_estrellas.x, segundos_entre_estrellas.y)

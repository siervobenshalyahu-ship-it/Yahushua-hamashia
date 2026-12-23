class_name Mundo
extends RefCounted
## Progreso del mundo de Yahushua: qué lugares ya descubrieron Yosef y el Mesías y qué misiones se cumplieron.
## Se guarda en el teléfono (user://mundo.cfg).

const ARCHIVO := "user://mundo.cfg"

## Cada zona se descubre al terminar la anterior (la historia va abriendo el mapa).
const ZONAS := [
	{"id": "natzrat", "nombre": "Natzrat · Prólogo", "desde": ""},
	{"id": "beit_lejem", "nombre": "Beit Lejem · El nacimiento", "desde": "natzrat"},
	{"id": "aldea", "nombre": "Aldea de Beit Lejem · Misiones", "desde": "beit_lejem"},
	{"id": "templo", "nombre": "Yerushalayim · El Templo", "desde": "beit_lejem"},
	{"id": "egipto", "nombre": "Mitsráyim · La huida", "desde": "templo"},
	{"id": "regreso", "nombre": "Galilea · El regreso a Natzrat", "desde": "egipto"},
	{"id": "doce", "nombre": "Yerushalayim · El niño en el Templo", "desde": "regreso"},
	{"id": "bautismo", "nombre": "El Jordán · El bautismo", "desde": "doce"},
	{"id": "desierto", "nombre": "Desierto de Yehudá · Las tentaciones", "desde": "bautismo"},
	{"id": "galilea", "nombre": "Galilea y Caná · Los discípulos", "desde": "desierto"},
	{"id": "sermon", "nombre": "Natzrat y el Monte · El Sermón", "desde": "galilea"},
	{"id": "capernaum", "nombre": "Kefar Najum · Sanidades y parábolas", "desde": "sermon"},
	{"id": "tormenta", "nombre": "El Kineret y Gerasa · La tormenta", "desde": "capernaum"},
	{"id": "cincomil", "nombre": "Bet Tsaidá · Los panes y el agua", "desde": "tormenta"},
	{"id": "transfiguracion", "nombre": "Cesarea y el monte · La Transfiguración", "desde": "cincomil"},
	{"id": "lazaro", "nombre": "Shiloaj, Yerijó y Betania · Los milagros", "desde": "transfiguracion"},
	{"id": "entrada", "nombre": "Yerijó y el Templo · La entrada a Yerushalayim", "desde": "lazaro"},
	{"id": "cena", "nombre": "Betania, el Templo y el aposento alto · La Última Cena", "desde": "entrada"},
	{"id": "pasion", "nombre": "Getsemaní, el pretorio y el Gólgota · La cruz", "desde": "cena"},
	{"id": "resurreccion", "nombre": "La tumba vacía, Emaús y el monte · La resurrección", "desde": "pasion"},
	{"id": "shavuot", "nombre": "El aposento alto y el Templo · Shavuot", "desde": "resurreccion"},
]

const MISIONES := [
	{"id": "oveja", "nombre": "Conseguir una oveja"},
	{"id": "viuda", "nombre": "Ayudar a la viuda"},
	{"id": "hambre", "nombre": "Dar de comer al hambriento"},
	{"id": "tora", "nombre": "Seguir la Torá para agradar a Yahweh"},
]

static var _cfg: ConfigFile = null


static func _abrir() -> ConfigFile:
	if _cfg == null:
		_cfg = ConfigFile.new()
		_cfg.load(ARCHIVO)
	return _cfg


static func descubierta(id: String) -> bool:
	if id == "natzrat":
		return true
	return bool(_abrir().get_value("zonas", id, false))


## Devuelve true si la zona era nueva.
static func descubrir(id: String) -> bool:
	if descubierta(id):
		return false
	_abrir().set_value("zonas", id, true)
	_abrir().save(ARCHIVO)
	return true


## Abre las zonas que dependen de la que se acaba de terminar. Devuelve los nombres de los lugares nuevos.
static func completar(id: String) -> Array:
	var nuevos: Array = []
	for z in ZONAS:
		var d: Dictionary = z
		if str(d["desde"]) == id and descubrir(str(d["id"])):
			nuevos.append(str(d["nombre"]))
	return nuevos


static func mision_hecha(id: String) -> bool:
	return bool(_abrir().get_value("misiones", id, false))


static func marcar_mision(id: String) -> void:
	_abrir().set_value("misiones", id, true)
	_abrir().save(ARCHIVO)


static func misiones_hechas() -> int:
	var n := 0
	for m in MISIONES:
		if mision_hecha(str((m as Dictionary)["id"])):
			n += 1
	return n


static func mitzvot() -> int:
	return int(_abrir().get_value("juego", "mitzvot", 0))


static func sumar_mitzva() -> void:
	_abrir().set_value("juego", "mitzvot", mitzvot() + 1)
	_abrir().save(ARCHIVO)

class_name Dificultad
extends RefCounted
## Nivel de dificultad del juego. Es independiente del capítulo: cualquier capítulo se puede jugar en cualquier nivel.
## 0 = Fácil, 1 = Normal, 2 = Difícil. Se guarda en el teléfono.

const NOMBRES := ["Fácil", "Normal", "Difícil"]
static var nivel := 1
static var _cargado := false


static func cargar() -> void:
	if _cargado:
		return
	_cargado = true
	var cfg := ConfigFile.new()
	if cfg.load("user://dificultad.cfg") == OK:
		nivel = clampi(int(cfg.get_value("juego", "nivel", 1)), 0, 2)


static func cambiar() -> void:
	cargar()
	nivel = (nivel + 1) % 3
	var cfg := ConfigFile.new()
	cfg.set_value("juego", "nivel", nivel)
	cfg.save("user://dificultad.cfg")


static func nombre() -> String:
	cargar()
	return NOMBRES[nivel]


## Vida máxima de quien defiende el rebaño
static func vida() -> int:
	cargar()
	return [7, 5, 3][nivel]


## Ovejas que se pueden perder antes de fallar
static func ovejas_perdibles() -> int:
	cargar()
	return [4, 3, 2][nivel]


## Lobos de más (o de menos) en cada ola
static func lobos_extra() -> int:
	cargar()
	return [-1, 0, 1][nivel]


## Multiplicador de la rapidez de los lobos
static func rapidez_lobos() -> float:
	cargar()
	return [0.85, 1.0, 1.15][nivel]


## Distancia a la que los guardias del Adversario te interrogan en las calles de Natzrat
static func radio_retenes() -> float:
	cargar()
	return [3.0, 4.2, 5.6][nivel]


static func descripcion() -> String:
	cargar()
	match nivel:
		0:
			return "Fácil: más vida, los lobos son más lentos y menos, y los guardias te notan menos."
		2:
			return "Difícil: menos vida, más lobos y más rápidos, y los guardias te notan de más lejos."
	return "Normal: el juego como se pensó."

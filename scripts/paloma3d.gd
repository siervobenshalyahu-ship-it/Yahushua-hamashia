class_name Paloma3D
extends Node3D
## Paloma de papel facetado (assets/animales3d/palomaN.glb): picotea, y levanta el vuelo si se le acerca el jugador.
## 1 pecho rojo, 2 canela, 3 alas azules. Mira hacia -Z.

signal espantada

var enjaulada := false
var casa := Vector3.ZERO
var volando := false
var t := randf() * 10.0
var tv := 0.0
var partes := {}
var alcance := 2.6


static func crear(n: int) -> Paloma3D:
	var ps: PackedScene = load("res://assets/animales3d/paloma%d.glb" % n) as PackedScene
	if ps == null:
		return null
	var p := Paloma3D.new()
	var raiz: Node = ps.instantiate()
	p.add_child(raiz)
	for nombre in ["cabeza", "ala_i", "ala_d", "cerrada_i", "cerrada_d", "pata_i", "pata_d"]:
		var x: Node3D = raiz.find_child(nombre, true, false) as Node3D
		if x == null:
			p.free()
			return null
		p.partes[nombre] = x
	p._alas(false)
	return p


static func poner(padre: Node3D, pos: Vector3, n: int, en_jaula: bool, escala: float = 1.0) -> Paloma3D:
	var p := crear(n)
	if p == null:
		return null
	padre.add_child(p)
	p.position = pos
	p.casa = pos
	p.rotation.y = randf() * TAU
	p.scale = Vector3.ONE * escala
	p.enjaulada = en_jaula
	return p


func _alas(abiertas: bool) -> void:
	for l in ["i", "d"]:
		(partes["ala_" + l] as Node3D).visible = abiertas
		(partes["cerrada_" + l] as Node3D).visible = not abiertas


func volar() -> void:
	if volando or enjaulada:
		return
	volando = true
	tv = 0.0
	_alas(true)
	espantada.emit()


func _process(d: float) -> void:
	t += d
	var cab: Node3D = partes["cabeza"]
	if volando:
		tv += d
		var dura := 6.0
		var u: float = clampf(tv / dura, 0.0, 1.0)
		var sube: float = sin(u * PI)
		var a: float = u * TAU
		var antes: Vector3 = position
		position = casa + Vector3(sin(a) * 3.5, sube * 5.0, (1.0 - cos(a)) * 3.5)
		var v: Vector3 = position - antes
		if Vector2(v.x, v.z).length() > 0.0001:
			rotation.y = atan2(-v.x, -v.z)
		var b: float = sin(t * 26.0) * 0.85
		(partes["ala_i"] as Node3D).rotation.z = -b
		(partes["ala_d"] as Node3D).rotation.z = b
		cab.rotation.x = 0.0
		if u >= 1.0:
			volando = false
			position = casa
			_alas(false)
		return
	var ciclo: float = fmod(t, 4.0)
	cab.rotation.x = -absf(sin(ciclo * 4.0)) * 0.9 if ciclo < 1.6 and not enjaulada else sin(t * 2.0) * 0.12
	if enjaulada:
		return
	for j in get_tree().get_nodes_in_group("jugador"):
		if (j as Node3D).is_visible_in_tree() and (j as Node3D).global_position.distance_to(global_position) < alcance:
			volar()
			break

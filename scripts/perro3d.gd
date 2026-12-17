class_name Perro3D
extends Node3D
## Perro de papel facetado (assets/animales3d/perroN.glb), armado por piezas y animado por código. Mira hacia -Z.
## Perros: 1 canela, 2 negro, 3 blanco, 4 manchado. Chacales (tipo "chacal"): 1 gris, 2 naranja, 3 dorado, 4 canela.

var caminando := false
var sentado := false
var merodea := false
var casa := Vector3.ZERO
var radio := 6.0
var partes := {}
var t := randf() * 10.0
var sit := 0.0
var meta := Vector3.ZERO
var pausa := randf_range(0.5, 3.0)


static func crear(n: int, tipo: String = "perro") -> Perro3D:
	var ps: PackedScene = load("res://assets/animales3d/%s%d.glb" % [tipo, n]) as PackedScene
	if ps == null:
		return null
	var p := Perro3D.new()
	var raiz: Node = ps.instantiate()
	p.add_child(raiz)
	for nombre in ["cuerpo", "cabeza", "cola", "pata_di", "pata_dd", "pata_ti", "pata_td", "pata_di_2", "pata_dd_2", "pata_ti_2", "pata_td_2"]:
		var x: Node3D = raiz.find_child(nombre, true, false) as Node3D
		if x == null:
			p.free()
			return null
		p.partes[nombre] = x
	return p


## Un perro callejero que da vueltas alrededor de «pos», se para y se sienta.
static func suelto(padre: Node3D, pos: Vector3, n: int, r: float, tipo: String = "perro") -> Perro3D:
	var p := crear(n, tipo)
	if p == null:
		return null
	padre.add_child(p)
	p.position = pos
	p.rotation.y = randf() * TAU
	p.casa = pos
	p.meta = pos
	p.radio = r
	p.merodea = true
	return p


func _physics_process(d: float) -> void:
	if not merodea:
		return
	if pausa > 0.0:
		pausa -= d
		caminando = false
		if pausa <= 0.0:
			sentado = false
			var a: float = randf() * TAU
			meta = casa + Vector3(cos(a), 0.0, sin(a)) * randf_range(1.0, radio)
		return
	var v: Vector3 = meta - position
	v.y = 0.0
	if v.length() < 0.15:
		pausa = randf_range(2.0, 6.0)
		sentado = randf() < 0.4
		return
	var dir: Vector3 = v.normalized()
	var desde: Vector3 = global_position + Vector3.UP * 0.35
	var q := PhysicsRayQueryParameters3D.create(desde, desde + dir * 0.75)
	if not get_world_3d().direct_space_state.intersect_ray(q).is_empty():
		pausa = 0.4
		return
	caminando = true
	position += dir * 0.9 * d
	rotation.y = lerp_angle(rotation.y, atan2(-dir.x, -dir.z), minf(6.0 * d, 1.0))


func _rx(nombre: String, ang: float) -> void:
	(partes[nombre] as Node3D).rotation.x = ang


func _process(d: float) -> void:
	t += d
	sit = move_toward(sit, 1.0 if sentado and not caminando else 0.0, d * 2.5)
	var k: float = smoothstep(0.0, 1.0, sit)
	var cuerpo: Node3D = partes["cuerpo"]
	cuerpo.rotation.x = 0.6 * k
	cuerpo.position.y = 0.45 - 0.14 * k
	var f: float = t * 8.0
	var fases := {"pata_di": 0.0, "pata_td": 0.0, "pata_dd": PI, "pata_ti": PI}
	for p in fases:
		var atras: bool = str(p).contains("_t")
		var arriba := 0.0
		var abajo := 0.0
		if caminando:
			arriba = sin(f + float(fases[p])) * 0.5
			abajo = -maxf(0.0, cos(f + float(fases[p]))) * 0.6
		if atras:
			arriba = lerpf(arriba, 0.75, k)
			abajo = lerpf(abajo, -1.0, k)
		else:
			arriba = lerpf(arriba, -0.6, k)
			abajo = lerpf(abajo, 0.0, k)
		_rx(p, arriba)
		_rx(str(p) + "_2", abajo)
	_rx("cabeza", sin(t * 1.3) * 0.07 - 0.45 * k)
	(partes["cola"] as Node3D).rotation.y = sin(t * (9.0 if caminando else 3.0)) * 0.45

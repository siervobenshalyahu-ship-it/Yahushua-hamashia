class_name Burro3D
extends Node3D
## Burro hecho a partir de una imagen (assets/burros/burroN.glb) con esqueleto de cuadrúpedo.
## Mira hacia -Z. Se anima por código: respira, mueve cola y orejas, baja la cabeza a comer
## y, si «caminando» es verdadero, mueve las patas en diagonal.

var caminando := false
var vel_paso := 7.0
var skel: Skeleton3D
var idx := {}
var ejes := {}        # eje local de cada hueso para girar «de lado a lado» y «adelante-atrás»
var t := randf() * 10.0
var comer := 0.0
var proximo_comer := randf_range(2.0, 6.0)
var cargado := false
var postrado := 0.0   ## 0 a 1: baja la cabeza hasta el suelo (se postra)
var raiz_modelo: Node3D


static func crear(n: int) -> Burro3D:
	return crear_ruta("res://assets/burros/burro%d.glb" % n)


## Cualquier cuadrúpedo riggeado con riguear_burro.py (burro, buey, oveja, carnero).
static func crear_ruta(ruta: String) -> Burro3D:
	var b := Burro3D.new()
	var ps: PackedScene = load(ruta) as PackedScene
	if ps == null:
		return null
	var raiz: Node = ps.instantiate()
	b.add_child(raiz)
	b.skel = raiz.find_child("Skeleton3D", true, false) as Skeleton3D
	if b.skel == null:
		return null
	b.raiz_modelo = raiz as Node3D
	return b


func _ready() -> void:
	# Los ejes se calculan ya dentro del árbol (fuera de él las transformaciones globales salen mal y el burro se contorsiona)
	if skel != null and raiz_modelo != null:
		_preparar(raiz_modelo)


func _preparar(raiz: Node3D) -> void:
	for i in skel.get_bone_count():
		idx[skel.get_bone_name(i)] = i
	# ejes del modelo (en el espacio de la raíz): lateral X para cabecear y balancear patas, vertical Y para la cola
	var a_skel: Basis = skel.global_transform.basis.inverse() * raiz.global_transform.basis
	for nombre in idx:
		var rest_b: Basis = skel.get_bone_global_rest(int(idx[nombre])).basis
		ejes[nombre] = {
			"lat": (rest_b.inverse() * (a_skel * Vector3.RIGHT)).normalized(),
			"vert": (rest_b.inverse() * (a_skel * Vector3.UP)).normalized(),
			"largo": (rest_b.inverse() * (a_skel * Vector3.FORWARD)).normalized()}


func _giro(nombre: String, eje: String, ang: float) -> void:
	if not idx.has(nombre):
		return
	var e: Vector3 = ejes[nombre][eje]
	# El giro va sobre la rotación de reposo del hueso (set_bone_pose_rotation es absoluto); sin esto los huesos se voltean y el animal sale torcido
	var reposo: Quaternion = skel.get_bone_rest(int(idx[nombre])).basis.get_rotation_quaternion()
	skel.set_bone_pose_rotation(int(idx[nombre]), reposo * Quaternion(e, ang))


func _process(d: float) -> void:
	if skel == null or ejes.is_empty():
		return
	t += d
	var resp: float = sin(t * 1.6) * 0.012
	# Patas
	if caminando:
		var f: float = t * vel_paso
		var pares := {"pata_ti": 0.0, "pata_dd": 0.0, "pata_td": PI, "pata_di": PI}
		for p in pares:
			var s: float = sin(f + float(pares[p]))
			_giro(p + "_1", "lat", s * 0.55)
			_giro(p + "_2", "lat", maxf(0.0, -sin(f + float(pares[p]) + 0.8)) * 0.7)
			_giro(p + "_3", "lat", 0.0)
		_giro("cadera", "lat", sin(f * 2.0) * 0.015)
		_giro("cuello", "lat", -0.12 + sin(f) * 0.04)
	else:
		for p in ["pata_ti", "pata_dd", "pata_td", "pata_di"]:
			for k in ["_1", "_2", "_3"]:
				_giro(p + k, "lat", 0.0)
		_giro("cadera", "lat", resp)
		# de vez en cuando baja la cabeza a comer
		proximo_comer -= d
		if proximo_comer <= 0.0:
			comer = 3.2
			proximo_comer = randf_range(6.0, 12.0)
		var baja: float = 0.0
		if postrado > 0.0:
			comer = 0.0
		if comer > 0.0:
			comer -= d
			baja = sin(clampf(1.0 - comer / 3.2, 0.0, 1.0) * PI)
		_giro("cuello", "lat", resp + baja * 0.55 + postrado * 0.7)
		_giro("cabeza", "lat", baja * 0.25 + postrado * 0.3)
	# Cola y orejas
	_giro("cola", "vert", sin(t * 2.2) * 0.4)
	_giro("oreja_i", "lat", maxf(0.0, sin(t * 0.9 + 1.0) - 0.8) * 1.6)
	_giro("oreja_d", "lat", maxf(0.0, sin(t * 0.7 + 2.0) - 0.85) * 1.8)

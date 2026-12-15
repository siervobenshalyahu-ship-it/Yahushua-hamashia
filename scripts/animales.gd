class_name Animales
extends RefCounted
## Animales de la escena del pesebre: burro, buey y ovejas armados con formas simples,
## con vida propia (la cabeza baja a comer, la cola y las orejas se mueven).
## Todos miran hacia -Z. Llamar a vida(nodo) DESPUÉS de meterlos en la escena.


static func _mat(c: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.roughness = 0.95
	return m


static func _parte(padre: Node3D, mesh: Mesh, col: Color, pos: Vector3, rot_grados: Vector3 = Vector3.ZERO, esc: Vector3 = Vector3.ONE) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = _mat(col)
	mi.position = pos
	mi.rotation_degrees = rot_grados
	mi.scale = esc
	padre.add_child(mi)
	return mi


static func _esfera(r: float) -> SphereMesh:
	var s := SphereMesh.new()
	s.radius = r
	s.height = r * 2.0
	s.radial_segments = 16
	s.rings = 8
	return s


static func _capsula(r: float, largo_total: float) -> CapsuleMesh:
	var c := CapsuleMesh.new()
	c.radius = r
	c.height = maxf(largo_total, r * 2.0 + 0.01)
	c.radial_segments = 16
	c.rings = 6
	return c


## Cilindro cónico de «a» (radio r1) a «b» (radio r2).
static func _entre(padre: Node3D, a: Vector3, b: Vector3, r1: float, r2: float, col: Color) -> MeshInstance3D:
	var cm := CylinderMesh.new()
	cm.bottom_radius = r1
	cm.top_radius = r2
	cm.height = a.distance_to(b)
	cm.radial_segments = 10
	var mi := MeshInstance3D.new()
	mi.mesh = cm
	mi.material_override = _mat(col)
	mi.position = (a + b) * 0.5
	var d: Vector3 = (b - a).normalized()
	if absf(d.dot(Vector3.UP)) < 0.999:
		mi.basis = Basis(Quaternion(Vector3.UP, d))
	elif d.y < 0.0:
		mi.rotation_degrees.x = 180.0
	padre.add_child(mi)
	return mi


## Cuadrúpedo genérico (burro, buey). c: col, claro, oscuro, r, l, ap, pr, cuello, hw, hh, hl.
static func _cuad(c: Dictionary) -> Node3D:
	var raiz := Node3D.new()
	var col: Color = c["col"]
	var claro: Color = c["claro"]
	var osc: Color = c["oscuro"]
	var r: float = c["r"]
	var l: float = c["l"]
	var ap: float = c["ap"]
	var pr: float = c["pr"]
	var yc: float = ap + r * 0.85
	_parte(raiz, _capsula(r, l + r * 2.0), col, Vector3(0, yc, 0), Vector3(90, 0, 0))
	_parte(raiz, _capsula(r * 0.8, l + r * 1.2), claro, Vector3(0, yc - r * 0.3, 0.02), Vector3(90, 0, 0))
	# Patas con pezuñas
	for sx in [-1.0, 1.0]:
		for sz in [-1.0, 1.0]:
			var px: float = float(sx) * r * 0.55
			var pz: float = float(sz) * l * 0.4
			_entre(raiz, Vector3(px, 0.06, pz), Vector3(px, yc - r * 0.2, pz), pr * 0.65, pr, col)
			_parte(raiz, _esfera(pr * 0.8), osc, Vector3(px, 0.04, pz), Vector3.ZERO, Vector3(1.0, 0.6, 1.2))
	# Cuello hacia delante y arriba
	var cu: float = c["cuello"]
	var base := Vector3(0, yc + r * 0.35, -l * 0.42)
	var punta := Vector3(0, yc + r * 0.35 + cu * 0.85, -l * 0.42 - cu * 0.55)
	_entre(raiz, base, punta, r * 0.55, r * 0.34, col)
	# Crin a lo largo del cuello
	for k in 5:
		var t: float = float(k) / 4.0
		var pm: Vector3 = base.lerp(punta, t) + Vector3(0, r * 0.28, r * 0.12)
		_parte(raiz, BoxMesh.new(), osc, pm, Vector3(-30, 0, 0), Vector3(0.03, 0.09, 0.07))
	# Cabeza (pivote para animarla)
	var cabeza := Node3D.new()
	cabeza.name = "Cabeza"
	cabeza.position = punta
	raiz.add_child(cabeza)
	var inc := Node3D.new()
	inc.rotation_degrees.x = -28.0
	cabeza.add_child(inc)
	var hw: float = c["hw"]
	var hh: float = c["hh"]
	var hl: float = c["hl"]
	_parte(inc, _esfera(1.0), col, Vector3(0, 0, -hl * 0.35), Vector3.ZERO, Vector3(hw, hh, hl))
	_parte(inc, _esfera(1.0), claro, Vector3(0, -hh * 0.2, -hl * 0.95), Vector3.ZERO, Vector3(hw * 0.78, hh * 0.7, hl * 0.4))
	_parte(inc, _esfera(0.025), osc, Vector3(-hw * 0.75, hh * 0.35, -hl * 0.3))
	_parte(inc, _esfera(0.025), osc, Vector3(hw * 0.75, hh * 0.35, -hl * 0.3))
	_parte(inc, _esfera(0.02), osc, Vector3(-hw * 0.3, -hh * 0.2, -hl * 1.3))
	_parte(inc, _esfera(0.02), osc, Vector3(hw * 0.3, -hh * 0.2, -hl * 1.3))
	# Orejas y cuernos
	if c.has("cuernos"):
		for sx2 in [-1.0, 1.0]:
			var o: Node3D = Node3D.new()
			o.name = "OrejaI" if sx2 < 0.0 else "OrejaD"
			o.position = Vector3(float(sx2) * hw * 0.9, hh * 0.3, hl * 0.05)
			inc.add_child(o)
			_entre(o, Vector3.ZERO, Vector3(float(sx2) * 0.14, 0.02, 0.0), 0.04, 0.02, col)
			var h0 := Vector3(float(sx2) * hw * 0.7, hh * 0.85, -hl * 0.05)
			_entre(inc, h0, h0 + Vector3(float(sx2) * 0.14, 0.04, 0.0), 0.035, 0.022, Color(0.9, 0.86, 0.75))
			_entre(inc, h0 + Vector3(float(sx2) * 0.14, 0.04, 0.0), h0 + Vector3(float(sx2) * 0.2, 0.2, -0.03), 0.022, 0.008, Color(0.9, 0.86, 0.75))
		# Papada y giba
		_parte(raiz, _esfera(1.0), col, Vector3(0, yc + r * 0.75, -l * 0.3), Vector3.ZERO, Vector3(r * 0.7, r * 0.45, r * 0.8))
	else:
		for sx3 in [-1.0, 1.0]:
			var oj: Node3D = Node3D.new()
			oj.name = "OrejaI" if sx3 < 0.0 else "OrejaD"
			oj.position = Vector3(float(sx3) * hw * 0.55, hh * 0.8, hl * 0.1)
			oj.rotation_degrees.z = float(sx3) * 18.0
			inc.add_child(oj)
			var ko: float = float(c.get("oreja", 1.0))
			_entre(oj, Vector3.ZERO, Vector3(0, 0.3 * ko, 0), 0.04, 0.012, col)
			_entre(oj, Vector3(0, 0.03, 0), Vector3(0, 0.26 * ko, 0.0), 0.02, 0.006, osc)
	# Cola
	var cola := Node3D.new()
	cola.name = "Cola"
	cola.position = Vector3(0, yc + r * 0.25, l * 0.5 + r * 0.7)
	raiz.add_child(cola)
	_entre(cola, Vector3.ZERO, Vector3(0, -r * 1.7, 0.05), 0.025, 0.015, col)
	_parte(cola, _esfera(0.05), osc, Vector3(0, -r * 1.8, 0.05), Vector3.ZERO, Vector3(1, 1.8, 1))
	return raiz


## Burro de carga (con manta y alforjas si «carga»).
static func burro(carga: bool = false) -> Node3D:
	var n: Node3D = _cuad({"col": Color(0.5, 0.45, 0.4), "claro": Color(0.8, 0.74, 0.66), "oscuro": Color(0.18, 0.15, 0.13),
		"r": 0.24, "l": 0.8, "ap": 0.52, "pr": 0.045, "cuello": 0.42, "hw": 0.1, "hh": 0.12, "hl": 0.3})
	# Cruz oscura sobre los hombros
	_parte(n, BoxMesh.new(), Color(0.2, 0.17, 0.15), Vector3(0, 0.52 + 0.24 * 0.85 + 0.2, -0.22), Vector3.ZERO, Vector3(0.03, 0.02, 0.2))
	if carga:
		var yc: float = 0.52 + 0.24 * 0.85
		_parte(n, BoxMesh.new(), Color(0.65, 0.2, 0.15), Vector3(0, yc + 0.24, 0.0), Vector3.ZERO, Vector3(0.6, 0.05, 0.62))
		_parte(n, BoxMesh.new(), Color(0.85, 0.7, 0.3), Vector3(0, yc + 0.245, 0.0), Vector3.ZERO, Vector3(0.62, 0.052, 0.12))
		for sx in [-1.0, 1.0]:
			_parte(n, _capsula(0.1, 0.4), Color(0.55, 0.42, 0.27), Vector3(float(sx) * 0.34, yc + 0.02, 0.08), Vector3(90, 0, 0))
	return n


## Lobo gris de la noche: modelo 3D con esqueleto (patas que caminan); si falta el archivo, el de formas simples.
static func lobo() -> Node3D:
	var b3 := Burro3D.crear_ruta("res://assets/animales/lobo.glb")
	if b3 != null:
		b3.vel_paso = 13.0
		return b3
	return _lobo_simple()


## Lobo de formas simples: cuerpo delgado, orejas cortas y ojos que brillan en la oscuridad.
static func _lobo_simple() -> Node3D:
	var n: Node3D = _cuad({"col": Color(0.34, 0.33, 0.32), "claro": Color(0.55, 0.53, 0.5), "oscuro": Color(0.08, 0.07, 0.07),
		"r": 0.2, "l": 0.8, "ap": 0.5, "pr": 0.04, "cuello": 0.3, "hw": 0.085, "hh": 0.1, "hl": 0.34, "oreja": 0.4})
	var cab: Node = n.find_child("Cabeza", true, false)
	if cab != null and cab.get_child_count() > 0:
		var inc: Node3D = cab.get_child(0) as Node3D
		var brillo := StandardMaterial3D.new()
		brillo.albedo_color = Color(1.0, 0.8, 0.2)
		brillo.emission_enabled = true
		brillo.emission = Color(1.0, 0.7, 0.1)
		brillo.emission_energy_multiplier = 4.0
		for sx in [-1.0, 1.0]:
			var ojo := MeshInstance3D.new()
			ojo.mesh = _esfera(0.032)
			ojo.material_override = brillo
			ojo.position = Vector3(float(sx) * 0.07, 0.04, -0.12)
			inc.add_child(ojo)
	return n

## Chacal dorado del desierto: delgado, de orejas grandes y ojos que brillan.
static func chacal() -> Node3D:
	return _canino({"col": Color(0.68, 0.5, 0.27), "claro": Color(0.88, 0.76, 0.55), "oscuro": Color(0.14, 0.1, 0.07),
		"r": 0.15, "l": 0.62, "ap": 0.44, "pr": 0.03, "cuello": 0.26, "hw": 0.07, "hh": 0.08, "hl": 0.3, "oreja": 0.75})


## Perro callejero de pelo corto.
static func perro() -> Node3D:
	return _canino({"col": Color(0.46, 0.32, 0.2), "claro": Color(0.82, 0.74, 0.62), "oscuro": Color(0.1, 0.08, 0.06),
		"r": 0.18, "l": 0.66, "ap": 0.4, "pr": 0.04, "cuello": 0.24, "hw": 0.08, "hh": 0.09, "hl": 0.28, "oreja": 0.4})


static func _canino(c: Dictionary) -> Node3D:
	var n: Node3D = _cuad(c)
	var cab: Node = n.find_child("Cabeza", true, false)
	if cab != null and cab.get_child_count() > 0:
		var inc: Node3D = cab.get_child(0) as Node3D
		var brillo := StandardMaterial3D.new()
		brillo.albedo_color = Color(1.0, 0.8, 0.2)
		brillo.emission_enabled = true
		brillo.emission = Color(1.0, 0.7, 0.1)
		brillo.emission_energy_multiplier = 2.5
		for sx in [-1.0, 1.0]:
			var ojo := MeshInstance3D.new()
			ojo.mesh = _esfera(0.03)
			ojo.material_override = brillo
			ojo.position = Vector3(float(sx) * float(c["hw"]) * 0.8, float(c["hh"]) * 0.4, -float(c["hl"]) * 0.35)
			inc.add_child(ojo)
	return n


static func buey() -> Node3D:
	var b3 := Burro3D.crear_ruta("res://assets/animales/buey.glb")
	if b3 != null:
		return b3
	return _buey_simple()


static func _buey_simple() -> Node3D:
	return _cuad({"col": Color(0.42, 0.28, 0.18), "claro": Color(0.62, 0.5, 0.38), "oscuro": Color(0.12, 0.09, 0.07),
		"r": 0.42, "l": 0.9, "ap": 0.55, "pr": 0.085, "cuello": 0.4, "hw": 0.17, "hh": 0.18, "hl": 0.4, "cuernos": true})


static func oveja(cordero: bool = false) -> Node3D:
	var b3 := Burro3D.crear_ruta("res://assets/animales/oveja.glb")
	if b3 != null:
		b3.scale = Vector3.ONE * (0.55 if cordero else 0.9)
		b3.vel_paso = 9.0
		return b3
	return _oveja_simple(cordero)


static func carnero() -> Node3D:
	var b3 := Burro3D.crear_ruta("res://assets/animales/carnero.glb")
	if b3 != null:
		b3.scale = Vector3.ONE * 0.95
		return b3
	return _oveja_simple(false)


static func _oveja_simple(cordero: bool = false) -> Node3D:
	var raiz := Node3D.new()
	var lana := Color(0.92, 0.9, 0.82) if not cordero else Color(0.96, 0.95, 0.9)
	var osc := Color(0.2, 0.15, 0.12)
	_parte(raiz, _esfera(1.0), lana, Vector3(0, 0.55, 0), Vector3.ZERO, Vector3(0.28, 0.26, 0.4))
	for k in 6:
		var a: float = float(k) / 6.0 * TAU
		_parte(raiz, _esfera(0.14), lana, Vector3(cos(a) * 0.2, 0.62 + float(k % 2) * 0.05, sin(a) * 0.27))
	for sx in [-1.0, 1.0]:
		for sz in [-1.0, 1.0]:
			_entre(raiz, Vector3(float(sx) * 0.13, 0.03, float(sz) * 0.22), Vector3(float(sx) * 0.13, 0.4, float(sz) * 0.22), 0.025, 0.035, osc)
	var cabeza := Node3D.new()
	cabeza.name = "Cabeza"
	cabeza.position = Vector3(0, 0.66, -0.4)
	raiz.add_child(cabeza)
	_parte(cabeza, _esfera(1.0), osc, Vector3(0, -0.02, -0.08), Vector3.ZERO, Vector3(0.08, 0.1, 0.14))
	for sx2 in [-1.0, 1.0]:
		var o := Node3D.new()
		o.name = "OrejaI" if sx2 < 0.0 else "OrejaD"
		o.position = Vector3(float(sx2) * 0.07, 0.04, -0.02)
		cabeza.add_child(o)
		_parte(o, _esfera(1.0), osc, Vector3(float(sx2) * 0.06, 0, 0), Vector3.ZERO, Vector3(0.07, 0.02, 0.035))
	var cola := Node3D.new()
	cola.name = "Cola"
	cola.position = Vector3(0, 0.55, 0.38)
	raiz.add_child(cola)
	_parte(cola, _esfera(0.07), lana, Vector3(0, -0.04, 0.03))
	if cordero:
		raiz.scale = Vector3.ONE * 0.62
	return raiz


## Movimientos continuos: la cabeza baja a comer, la cola y las orejas se mueven.
static func vida(n: Node3D) -> void:
	if n == null or not n.is_inside_tree():
		return
	var cab: Node = n.find_child("Cabeza", true, false)
	if cab != null:
		var tw := n.create_tween().set_loops()
		tw.tween_interval(randf_range(0.5, 3.0))
		tw.tween_property(cab, "rotation:x", -0.5, 1.6).set_trans(Tween.TRANS_SINE)
		tw.tween_interval(randf_range(1.0, 2.5))
		tw.tween_property(cab, "rotation:x", 0.0, 1.4).set_trans(Tween.TRANS_SINE)
	var cola: Node = n.find_child("Cola", true, false)
	if cola != null:
		var tw2 := n.create_tween().set_loops()
		tw2.tween_property(cola, "rotation:z", 0.35, 0.9).set_trans(Tween.TRANS_SINE)
		tw2.tween_property(cola, "rotation:z", -0.35, 0.9).set_trans(Tween.TRANS_SINE)
	for nombre in ["OrejaI", "OrejaD"]:
		var o: Node = n.find_child(nombre, true, false)
		if o != null:
			var tw3 := n.create_tween().set_loops()
			tw3.tween_interval(randf_range(1.5, 4.0))
			tw3.tween_property(o, "rotation:x", 0.35, 0.12)
			tw3.tween_property(o, "rotation:x", 0.0, 0.18)

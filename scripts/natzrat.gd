class_name Natzrat
extends Node3D
## Natzrat, en HaGalil: casas de piedra caliza con techos planos, callejones, huertos de olivos y la plaza
## con el pozo. Las casas tienen anexos y cajas que sirven de escalones para subir a los techos.

const PASO := 15.0

var rng := RandomNumberGenerator.new()
var piedras: Array = []
var puerta_miriam := Vector3.ZERO
var spawn := Vector3(0.0, 0.3, 6.0)
var noche := false
var luces: Array = []
var huellas: Array = []


func construir(es_noche: bool) -> void:
	rng.seed = 33
	noche = es_noche
	for c in [Color(0.78, 0.7, 0.55), Color(0.72, 0.62, 0.46), Color(0.8, 0.76, 0.66), Color(0.66, 0.6, 0.5)]:
		piedras.append(Sombreadores.piedra(c))
	_ambiente()
	_suelo()
	_aldea()
	_plaza()
	_colinas()


# ------------------------------------------------------------------ helpers
func _mat(c: Color, em: float = 0.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.roughness = 0.9
	if em > 0.0:
		m.emission_enabled = true
		m.emission = c
		m.emission_energy_multiplier = em
	return m


func _caja(tam: Vector3, pos: Vector3, mat: Material, solido: bool = true) -> Node3D:
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = tam
	mi.mesh = bm
	mi.material_override = mat
	if not solido:
		mi.position = pos
		add_child(mi)
		return mi
	var sb := StaticBody3D.new()
	var cs := CollisionShape3D.new()
	var sh := BoxShape3D.new()
	sh.size = tam
	cs.shape = sh
	sb.add_child(cs)
	sb.add_child(mi)
	sb.position = pos
	add_child(sb)
	return sb


func _cilindro(radio: float, alto: float, pos: Vector3, mat: Material, solido: bool = true) -> Node3D:
	var mi := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = radio
	cm.bottom_radius = radio
	cm.height = alto
	cm.radial_segments = 12
	mi.mesh = cm
	mi.material_override = mat
	if not solido:
		mi.position = pos
		add_child(mi)
		return mi
	var sb := StaticBody3D.new()
	var cs := CollisionShape3D.new()
	var sh := CylinderShape3D.new()
	sh.radius = radio
	sh.height = alto
	cs.shape = sh
	sb.add_child(cs)
	sb.add_child(mi)
	sb.position = pos
	add_child(sb)
	return sb


# ------------------------------------------------------------------ cielo y luz
func _ambiente() -> void:
	var sky_mat := ProceduralSkyMaterial.new()
	if noche:
		sky_mat.sky_top_color = Color(0.02, 0.03, 0.1)
		sky_mat.sky_horizon_color = Color(0.1, 0.12, 0.22)
		sky_mat.ground_horizon_color = Color(0.1, 0.1, 0.16)
		sky_mat.ground_bottom_color = Color(0.03, 0.03, 0.05)
	else:
		sky_mat.sky_top_color = Color(0.3, 0.5, 0.88)
		sky_mat.sky_horizon_color = Color(0.86, 0.82, 0.7)
		sky_mat.ground_horizon_color = Color(0.82, 0.76, 0.62)
		sky_mat.ground_bottom_color = Color(0.5, 0.42, 0.3)
	var sky := Sky.new()
	sky.sky_material = sky_mat
	var e := Environment.new()
	e.background_mode = Environment.BG_SKY
	e.sky = sky
	e.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	e.ambient_light_energy = 0.55 if noche else 1.0
	e.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	e.fog_enabled = true
	e.fog_light_color = Color(0.1, 0.12, 0.22) if noche else Color(0.86, 0.8, 0.68)
	e.fog_density = 0.004
	var we := WorldEnvironment.new()
	we.environment = e
	add_child(we)
	var sol := DirectionalLight3D.new()
	sol.rotation_degrees = Vector3(-48.0, 38.0, 0.0)
	sol.light_energy = 0.35 if noche else 1.25
	sol.light_color = Color(0.6, 0.7, 1.0) if noche else Color(1.0, 0.93, 0.8)
	sol.shadow_enabled = true
	sol.directional_shadow_max_distance = 70.0
	add_child(sol)


func _suelo() -> void:
	var sb := StaticBody3D.new()
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(420.0, 1.0, 420.0)
	mi.mesh = bm
	mi.material_override = Sombreadores.tierra()
	var cs := CollisionShape3D.new()
	var sh := BoxShape3D.new()
	sh.size = bm.size
	cs.shape = sh
	sb.add_child(cs)
	sb.add_child(mi)
	sb.position = Vector3(0, -0.5, 0)
	add_child(sb)


# ------------------------------------------------------------------ aldea
func _aldea() -> void:
	var madera := _mat(Color(0.32, 0.2, 0.1))
	for i in range(-3, 4):
		for j in range(-3, 4):
			if i == 0 and j == 0:
				continue
			var c := Vector3(float(i) * PASO, 0.0, float(j) * PASO)
			var especial: bool = i == 2 and j == -1
			if not especial and rng.randf() < 0.2:
				_huerto(c)
				continue
			_casa(c, especial, madera)


func _casa(c: Vector3, miriam: bool, madera: Material) -> void:
	var w: float = rng.randf_range(7.0, 8.5)
	var d: float = rng.randf_range(7.0, 8.5)
	var h: float = rng.randf_range(3.8, 6.0)
	var pied: Material = piedras[rng.randi() % piedras.size()]
	_caja(Vector3(w, h, d), c + Vector3(0, h * 0.5, 0), pied)
	huellas.append(Rect2(c.x - w * 0.5, c.z - d * 0.5, w, d))
	# Reborde de la azotea
	_caja(Vector3(w + 0.3, 0.25, d + 0.3), c + Vector3(0, h + 0.12, 0), pied, false)
	# Puerta mirando a la plaza
	var hacia: Vector3 = (-c).normalized() if c.length() > 0.1 else Vector3(0, 0, 1)
	var cara_x: bool = absf(hacia.x) > absf(hacia.z)
	var normal := Vector3(signf(hacia.x), 0, 0) if cara_x else Vector3(0, 0, signf(hacia.z))
	var medio: float = (w if cara_x else d) * 0.5
	var pos_p: Vector3 = c + normal * (medio + 0.03) + Vector3(0, 1.15, 0)
	var tam_p := Vector3(0.12, 2.3, 1.4) if cara_x else Vector3(1.4, 2.3, 0.12)
	_caja(tam_p, pos_p, _mat(Color(0.22, 0.13, 0.07)), false)
	var tam_d := Vector3(0.2, 0.22, 1.8) if cara_x else Vector3(1.8, 0.22, 0.2)
	_caja(tam_d, pos_p + Vector3(0, 1.25, 0), madera, false)
	# Ventanas pequeñas y vigas que sobresalen
	for k in 2:
		var off: float = (-1.0 if k == 0 else 1.0) * 2.2
		var vp: Vector3 = c + normal * (medio + 0.03) + Vector3(0, h * 0.62, 0)
		var vt := Vector3(0.1, 0.7, 0.5)
		if cara_x:
			vp.z += off
		else:
			vp.x += off
			vt = Vector3(0.5, 0.7, 0.1)
		_caja(vt, vp, _mat(Color(0.08, 0.06, 0.05)), false)
	for k in 3:
		var bp: Vector3 = c + normal * (medio + 0.2) + Vector3(0, h - 0.4, 0)
		var off2: float = (float(k) - 1.0) * 2.0
		if cara_x:
			bp.z += off2
			_caja(Vector3(0.6, 0.18, 0.18), bp, madera, false)
		else:
			bp.x += off2
			_caja(Vector3(0.18, 0.18, 0.6), bp, madera, false)
	# Anexo bajo en un costado: sirve de escalón hacia el techo
	if true:
		var lado: float = 1.0 if rng.randf() < 0.5 else -1.0
		var ah: float = clampf(h * 0.5, 2.0, 2.8)
		_caja(Vector3(2.2, ah, d * 0.6), c + Vector3(lado * (w * 0.5 + 1.1), ah * 0.5, 0), pied)
	# Cajas y jarras junto a la pared
	if rng.randf() < 0.5:
		var cp: Vector3 = c + normal * (medio + 1.0) + Vector3(0, 0.0, 0)
		_caja(Vector3(1.0, 1.0, 1.0), cp + Vector3(0, 0.5, 2.6 if cara_x else 0.0), madera)
		_cilindro(0.35, 0.9, cp + Vector3(0.0 if cara_x else 2.6, 0.45, -2.0 if cara_x else 0.0), _mat(Color(0.55, 0.3, 0.18)), false)
	if miriam:
		puerta_miriam = c + normal * (medio + 2.2)
		var antorcha := OmniLight3D.new()
		antorcha.light_color = Color(1.0, 0.7, 0.4)
		antorcha.light_energy = 2.0
		antorcha.omni_range = 14.0
		antorcha.position = c + normal * (medio + 0.8) + Vector3(0, 2.8, 0)
		add_child(antorcha)
	elif noche and rng.randf() < 0.12 and luces.size() < 8:
		var l := OmniLight3D.new()
		l.light_color = Color(1.0, 0.7, 0.4)
		l.light_energy = 1.4
		l.omni_range = 10.0
		l.position = c + normal * (medio + 0.8) + Vector3(0, 2.6, 0)
		add_child(l)
		luces.append(l)
	# Cosas sobre el techo
	if rng.randf() < 0.6:
		_cilindro(0.4, 0.8, c + Vector3(rng.randf_range(-2.0, 2.0), h + 0.4, rng.randf_range(-2.0, 2.0)), _mat(Color(0.55, 0.3, 0.18)), false)


func _huerto(c: Vector3) -> void:
	huellas.append(Rect2(c.x - 5.5, c.z - 6.0, 11.0, 12.0))
	_caja(Vector3(11.0, 0.9, 0.5), c + Vector3(0, 0.45, -6.0), piedras[0])
	_caja(Vector3(11.0, 0.9, 0.5), c + Vector3(0, 0.45, 6.0), piedras[0])
	for k in 3:
		_olivo(c + Vector3(rng.randf_range(-4.0, 4.0), 0.0, rng.randf_range(-4.0, 4.0)))


func _olivo(p: Vector3) -> void:
	_cilindro(0.28, 2.4, p + Vector3(0, 1.2, 0), _mat(Color(0.3, 0.22, 0.14)))
	for k in 3:
		var mi := MeshInstance3D.new()
		var sm := SphereMesh.new()
		sm.radius = rng.randf_range(1.2, 1.7)
		sm.height = sm.radius * 1.6
		mi.mesh = sm
		mi.material_override = _mat(Color(0.34, 0.4, 0.26))
		add_child(mi)
		mi.position = p + Vector3(rng.randf_range(-0.8, 0.8), 2.9 + rng.randf_range(-0.2, 0.5), rng.randf_range(-0.8, 0.8))


# ------------------------------------------------------------------ plaza
func _plaza() -> void:
	# Empedrado
	var emp := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = 9.0
	cm.bottom_radius = 9.0
	cm.height = 0.06
	cm.radial_segments = 32
	emp.mesh = cm
	emp.material_override = piedras[3]
	add_child(emp)
	emp.position = Vector3(0, 0.03, 0)
	# Pozo
	var brocal := _cilindro(1.3, 0.9, Vector3(0, 0.45, 0), piedras[0])
	brocal.name = "Pozo"
	_cilindro(0.95, 0.05, Vector3(0, 0.88, 0), _mat(Color(0.05, 0.1, 0.15)), false)
	for sx in [-1.0, 1.0]:
		_caja(Vector3(0.2, 2.4, 0.2), Vector3(sx * 1.1, 1.2, 0), _mat(Color(0.32, 0.2, 0.1)))
	_caja(Vector3(2.8, 0.18, 0.4), Vector3(0, 2.4, 0), _mat(Color(0.32, 0.2, 0.1)), false)
	# Puestos del mercado con toldos de colores
	var toldos: Array = [Color(0.6, 0.2, 0.15), Color(0.2, 0.3, 0.5), Color(0.75, 0.6, 0.25), Color(0.4, 0.45, 0.3)]
	for k in 4:
		var ang: float = TAU * float(k) / 4.0 + 0.7
		var p := Vector3(cos(ang) * 6.5, 0.0, sin(ang) * 6.5)
		for dx in [-1.2, 1.2]:
			for dz in [-0.9, 0.9]:
				_cilindro(0.07, 2.2, p + Vector3(dx, 1.1, dz), _mat(Color(0.32, 0.2, 0.1)), false)
		_caja(Vector3(3.0, 0.1, 2.4), p + Vector3(0, 2.25, 0), _mat(toldos[k]), false)
		_caja(Vector3(2.2, 0.9, 0.8), p + Vector3(0, 0.45, 0.0), _mat(Color(0.4, 0.28, 0.16)))
		for q in 3:
			_cilindro(0.25, 0.35, p + Vector3(-0.7 + float(q) * 0.7, 1.08, 0.0), _mat(Color(0.8, 0.5, 0.2)), false)


func _colinas() -> void:
	var tonos: Array = [Color(0.45, 0.45, 0.3), Color(0.38, 0.42, 0.28), Color(0.5, 0.44, 0.32)]
	for k in 14:
		var ang: float = TAU * float(k) / 14.0
		var r: float = rng.randf_range(170.0, 200.0)
		var mi := MeshInstance3D.new()
		var cm := CylinderMesh.new()
		cm.top_radius = rng.randf_range(10.0, 30.0)
		cm.bottom_radius = rng.randf_range(50.0, 80.0)
		cm.height = rng.randf_range(30.0, 60.0)
		cm.radial_segments = 14
		mi.mesh = cm
		mi.material_override = _mat(tonos[k % 3])
		add_child(mi)
		mi.position = Vector3(cos(ang) * r, cm.height * 0.5 - 2.0, sin(ang) * r)


## Pone un aldeano de relleno (sin colisión) con una animación.
func persona(rol: String, pos: Vector3, semilla: int, anim: Array, mirar_a: Vector3 = Vector3.ZERO) -> Node3D:
	var p: Node3D = Modelos.persona(rol, semilla)
	if p == null:
		return null
	add_child(p)
	p.position = pos
	if mirar_a != Vector3.ZERO:
		p.look_at(Vector3(mirar_a.x, pos.y, mirar_a.z), Vector3.UP)
	Modelos.anim(p, anim, 0.0)
	return p

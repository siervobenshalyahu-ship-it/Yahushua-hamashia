class_name Natzrat
extends Node3D
## Natzrat, en HaGalil: casas de piedra caliza con techos planos, callejones, huertos de olivos y la plaza
## con el pozo. Las casas tienen anexos y cajas que sirven de escalones para subir a los techos.

const PASO := 15.0
## Casas cuyo techo forma la ruta elevada hasta la casa de Miriam (altura fija de la azotea)
const RUTA_TECHOS := {Vector2i(1, 0): 5.0, Vector2i(2, 0): 5.0, Vector2i(2, -1): 5.0}

var rng := RandomNumberGenerator.new()
var piedras: Array = []
var puerta_miriam := Vector3.ZERO
var dim_casas := {}             # Vector2i(i,j) -> Vector3(ancho, alto, fondo)
var spawn := Vector3(7.5, 0.3, 150.0)   # el taller queda lejos: unos 180 m de camino hasta Bet Miriam
var jugador_ref: Node3D
var perros_malos: Array = []   # {perro, activo}
signal perro_mordio(n: int)
var noche := false
var luces: Array = []
var huellas: Array = []
var caminantes: Array = []      # {nodo, ruta, i, vel}
var marcas_gente: Array = []    # marcas para el minimapa (siguen al nodo)


func construir(es_noche: bool) -> void:
	rng.seed = 33
	noche = es_noche
	for c in [Color(0.78, 0.7, 0.55), Color(0.72, 0.62, 0.46), Color(0.8, 0.76, 0.66), Color(0.66, 0.6, 0.5)]:
		piedras.append(Sombreadores.piedra(c))
	_ambiente()
	_suelo()
	_aldea()
	_plaza()
	# Solo tres olivos (los modelados en Blender) dentro de la aldea
	for po in [Vector3(-7.5, 0.0, 7.5), Vector3(-7.5, 0.0, -7.5), Vector3(-22.0, 0.0, 7.5)]:
		_olivo(po)
	_mercado()
	_gente()
	_mas_gente()
	_colinas()
	_perros_y_palomas()
	_camino_largo()


## Camino largo desde el taller de Yosef hasta la aldea: olivos, piedras, un cobertizo y perros que atacan.
func _camino_largo() -> void:
	var tierra := _mat(Color(0.74, 0.62, 0.42))
	_caja(Vector3(5.0, 0.04, 112.0), Vector3(7.5, 0.02, 106.0), tierra, false)
	var madera := _mat(Color(0.32, 0.2, 0.1))
	for k in 4:
		var z: float = 70.0 + float(k) * 26.0
		var lado: float = -1.0 if k % 2 == 0 else 1.0
		_olivo(Vector3(7.5 + lado * (6.0 + rng.randf_range(0.0, 3.5)), 0.0, z))
		if k % 3 == 0:
			_caja(Vector3(0.9, 0.6, 0.8), Vector3(7.5 - lado * (3.4 + rng.randf() * 1.5), 0.3, z + 2.0), piedras[k % piedras.size()], false)
	# Pastores con sus rebaños junto al camino
	for k4 in 3:
		Pastoreo.poner(self, Vector3(7.5 + (14.0 if k4 % 2 == 0 else -14.0), 0.0, 75.0 + float(k4) * 32.0), k4 + 40)
	# Cobertizo del taller, con techo, al comienzo del camino
	var base := Vector3(7.5, 0.0, 158.0)
	_caja(Vector3(7.0, 3.0, 0.3), base + Vector3(0, 1.5, 3.0), piedras[0])
	_caja(Vector3(0.3, 3.0, 6.0), base + Vector3(-3.5, 1.5, 0), piedras[1])
	_caja(Vector3(0.3, 3.0, 6.0), base + Vector3(3.5, 1.5, 0), piedras[1])
	_caja(Vector3(7.8, 0.25, 6.8), base + Vector3(0, 3.1, 0), madera, false)
	_caja(Vector3(2.0, 0.9, 0.8), base + Vector3(0, 0.45, 1.5), madera, false)
	for k2 in 3:
		var d: Vector3 = Vector3(7.5 + (float(k2) - 1.0) * 2.5, 0.0, 120.0 - float(k2) * 38.0 - 4.0)
		var perro: Node3D = Perro3D.crear(k2 % 4 + 1)
		if perro == null:
			perro = Animales.perro()
		var l := Lobo.new()
		add_child(l)
		l.iniciar(perro, 1.0)
		l.hp = 3
		l.vel = 5.2
		l.ovejas = []
		l.fuego = d
		l.salida = d + Vector3(0, 0, -60.0)
		l.espera = 1.0e9
		l.position = d
		l.visible = true
		var idx: int = k2
		l.mordio_jugador.connect(func() -> void:
			perro_mordio.emit(idx))
		perros_malos.append({"perro": l, "activo": false, "mordidas": 0})


## Perros callejeros por toda la aldea y palomas picoteando en la plaza.
func _perros_y_palomas() -> void:
	for k in 8:
		var a: float = TAU * float(k) / 8.0 + 0.4
		Perro3D.suelto(self, Vector3(cos(a), 0.0, sin(a)) * 11.5, k % 4 + 1, 4.0)
	var calles: Array = [Vector3(7.5, 0, 22), Vector3(-7.5, 0, 25), Vector3(22, 0, 7.5), Vector3(-23, 0, -7.5), Vector3(7.5, 0, -24), Vector3(-7.5, 0, -38), Vector3(37, 0, 7.5), Vector3(-37, 0, 7.5)]
	for k in calles.size():
		Perro3D.suelto(self, calles[k], (k + 2) % 4 + 1, 5.0)
	for k in 14:
		var a2: float = float(k) * 2.4
		Paloma3D.poner(self, Vector3(cos(a2), 0.0, sin(a2)) * (2.2 + float(k % 4) * 0.8) + Vector3(0, 0.06, 0), k % 3 + 1, false, 1.15)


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
			var clave := Vector2i(i, j)
			var azar: float = 1.0 if especial else rng.randf()
			if not especial and not RUTA_TECHOS.has(clave) and azar < 0.2:
				_huerto(c)
				continue
			_casa(c, especial, madera, float(RUTA_TECHOS.get(clave, 0.0)))
	_ruta_techos(madera)


## Escalera de piedra junto a la plaza y tablones entre las azoteas hasta la casa de Miriam.
func _ruta_techos(madera: Material) -> void:
	var a: Vector3 = dim_casas[Vector2i(1, 0)]
	var b: Vector3 = dim_casas[Vector2i(2, 0)]
	var m: Vector3 = dim_casas[Vector2i(2, -1)]
	var h: float = a.y
	# Escalera por el lado de la plaza de la casa (1,0), en el sitio que no choque con un puesto del mercado
	var x_cara: float = PASO - a.x * 0.5
	var mejor_z := 2.9
	var mejor_d := -1.0
	for zc in [2.9, -2.9]:
		var dmin := 99.0
		for k in PUESTOS.size():
			var ang: float = TAU * float(k) / float(PUESTOS.size()) + 0.2
			var pp := Vector3(cos(ang), 0.0, sin(ang)) * 7.2
			dmin = minf(dmin, Vector2(pp.x - (x_cara - 2.5), pp.z - zc).length())
		if dmin > mejor_d:
			mejor_d = dmin
			mejor_z = zc
	var corrida: float = h * 1.0          # 45°: se puede subir caminando
	var largo: float = sqrt(corrida * corrida + h * h)
	var ang_r: float = atan2(h, corrida)
	var piedra: Material = piedras[1]
	var arriba := Vector3(x_cara, h, mejor_z)
	var medio_t := Vector3(x_cara - corrida * 0.5, h * 0.5, mejor_z)
	var normal := Vector3(-sin(ang_r), cos(ang_r), 0.0)
	var rampa: Node3D = _caja(Vector3(largo, 0.4, 1.9), medio_t - normal * 0.2, piedra)
	rampa.rotation.z = ang_r
	var n := 10
	for k in n:
		var alto_k: float = (float(k) + 0.5) * h / float(n)
		_caja(Vector3(corrida / float(n) + 0.02, alto_k, 2.0), Vector3(x_cara - corrida + (float(k) + 0.5) * corrida / float(n), alto_k * 0.5, mejor_z), piedra, false)
	# Barandal de madera a un costado
	_caja(Vector3(0.12, 0.12, 0.12), arriba + Vector3(0, 1.0, 1.0), madera, false)
	var rail: Node3D = _caja(Vector3(largo, 0.1, 0.1), medio_t + Vector3(0, 1.0, 1.0) + Vector3(0, 0, 0), madera, false)
	rail.rotation.z = ang_r
	# Tablón 1: de la casa (1,0) a la casa (2,0), sobre la calle norte-sur
	var x0: float = PASO + a.x * 0.5
	var x1: float = 2.0 * PASO - b.x * 0.5
	_caja(Vector3(x1 - x0 + 1.4, 0.2, 1.5), Vector3((x0 + x1) * 0.5, h - 0.1, 0.0), madera)
	# Tablón 2: de la casa (2,0) a la casa de Miriam (2,-1), sobre la calle principal
	var z0: float = -b.z * 0.5
	var z1: float = -PASO + m.z * 0.5
	_caja(Vector3(1.5, 0.2, z0 - z1 + 1.4), Vector3(2.0 * PASO, h - 0.1, (z0 + z1) * 0.5), madera)
	# Cuerdas con ropa tendida, de adorno, junto a los tablones
	for t in 3:
		_caja(Vector3(0.9, 0.7, 0.04), Vector3(x0 + (x1 - x0) * (0.25 + 0.25 * float(t)), h + 1.6, 1.0), _mat(Color(0.8 - 0.15 * float(t), 0.75, 0.6)), false)
	_caja(Vector3(x1 - x0, 0.03, 0.03), Vector3((x0 + x1) * 0.5, h + 2.0, 1.0), madera, false)


func _casa(c: Vector3, miriam: bool, madera: Material, h_fijo: float = 0.0) -> void:
	var w: float = rng.randf_range(7.0, 8.5)
	var d: float = rng.randf_range(7.0, 8.5)
	var h: float = rng.randf_range(3.8, 6.0)
	if h_fijo > 0.0:
		h = h_fijo
	dim_casas[Vector2i(roundi(c.x / PASO), roundi(c.z / PASO))] = Vector3(w, h, d)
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
	# Surcos de cultivo (sin olivos dentro de la aldea)
	for k in 5:
		_caja(Vector3(8.0, 0.35, 0.8), c + Vector3(0, 0.18, -3.6 + float(k) * 1.8), _mat(Color(0.36, 0.45, 0.22)), false)


func _olivo_barato(p: Vector3) -> void:
	_cilindro(0.28, 2.4, p + Vector3(0, 1.2, 0), _mat(Color(0.3, 0.22, 0.14)))
	for k in 3:
		var mi := MeshInstance3D.new()
		var sm := SphereMesh.new()
		sm.radius = rng.randf_range(1.2, 1.7)
		sm.height = sm.radius * 1.6
		sm.radial_segments = 8
		sm.rings = 4
		mi.mesh = sm
		mi.material_override = _mat(Color(0.34, 0.4, 0.26))
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(mi)
		mi.position = p + Vector3(rng.randf_range(-0.8, 0.8), 2.9 + rng.randf_range(-0.2, 0.5), rng.randf_range(-0.8, 0.8))


func _olivo(p: Vector3) -> void:
	var m: Node3D = Modelos.cargar("res://assets/animales3d/olivo_ligero.glb")
	if m == null:
		m = Modelos.cargar("res://assets/animales3d/olivo.glb")
	if m == null:
		_cilindro(0.28, 2.4, p + Vector3(0, 1.2, 0), _mat(Color(0.3, 0.22, 0.14)))
		return
	add_child(m)
	for mi in m.find_children("*", "MeshInstance3D", true, false):
		(mi as MeshInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	m.position = p
	m.rotation.y = rng.randf() * TAU
	m.scale = Vector3.ONE * rng.randf_range(0.95, 1.3)
	# Tronco sólido (se puede trepar por él)
	var sb := StaticBody3D.new()
	var cs := CollisionShape3D.new()
	var sh := CylinderShape3D.new()
	sh.radius = 0.5
	sh.height = 3.4
	cs.shape = sh
	sb.add_child(cs)
	add_child(sb)
	sb.position = p + Vector3(0, 1.7, 0)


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
	# Pozo de piedra caliza (modelo de Blender)
	var pz: Node3D = Modelos.cargar("res://assets/animales3d/pozo_agua.glb")
	if pz != null:
		add_child(pz)
		pz.scale = Vector3.ONE * 1.0
		pz.name = "Pozo"
		var sbp := StaticBody3D.new()
		var csp := CollisionShape3D.new()
		var shp := CylinderShape3D.new()
		shp.radius = 1.65
		shp.height = 1.0
		csp.shape = shp
		sbp.add_child(csp)
		add_child(sbp)
		sbp.position = Vector3(0, 0.5, 0)
	else:
		var brocal := _cilindro(1.3, 0.9, Vector3(0, 0.45, 0), piedras[0])
		brocal.name = "Pozo"


func _colinas() -> void:
	# Montañas grandes y faceteadas rodeando el paisaje
	var rocas: Array = [Color(0.62, 0.5, 0.36), Color(0.55, 0.45, 0.34), Color(0.7, 0.58, 0.42), Color(0.5, 0.42, 0.34)]
	for k in 18:
		var angm: float = TAU * float(k) / 18.0 + rng.randf_range(-0.1, 0.1)
		var rm: float = rng.randf_range(215.0, 290.0)
		var cmm := CylinderMesh.new()
		cmm.top_radius = rng.randf_range(0.0, 6.0)
		cmm.bottom_radius = rng.randf_range(70.0, 120.0)
		cmm.height = rng.randf_range(60.0, 140.0)
		cmm.radial_segments = rng.randi_range(5, 7)
		cmm.rings = 1
		var mim := MeshInstance3D.new()
		mim.mesh = cmm
		mim.material_override = _mat(rocas[k % 4])
		mim.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(mim)
		mim.position = Vector3(cos(angm) * rm, cmm.height * 0.5 - 3.0, sin(angm) * rm)
		mim.rotation.y = rng.randf() * TAU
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



# ------------------------------------------------------------------ mercado
const PUESTOS := [
	["Tzon", "Ovejas y cabras", "animal_oveja"],
	["Chamorim", "Burros", "animal_burro"],
	["Yonim", "Palomas", "animal_ave"],
	["Bdim", "Telas de lino y lana", "telas"],
	["Lechem", "Pan de cebada e higos", "pan"],
	["Dagim", "Pescado del Kineret", "pescado"],
	["Shemen v'Yayin", "Aceite y vino", "jarras"],
	["Kelei Jeres", "Vasijas de barro", "barro"],
	["Torim", "Tórtolas y pichones para ofrenda", "animal_ave"]]


func _mercado() -> void:
	var madera := _mat(Color(0.32, 0.2, 0.1))
	var toldos: Array = [Color(0.6, 0.2, 0.15), Color(0.2, 0.3, 0.5), Color(0.75, 0.6, 0.25), Color(0.4, 0.45, 0.3)]
	for k in PUESTOS.size():
		var ang: float = TAU * float(k) / float(PUESTOS.size()) + 0.2
		var dir := Vector3(cos(ang), 0.0, sin(ang))
		var p: Vector3 = dir * 7.2
		var yaw: float = atan2(dir.x, dir.z)   # el frente del puesto mira al centro
		var pu := Node3D.new()
		add_child(pu)
		pu.position = p
		pu.rotation.y = yaw + PI
		var tipo: String = PUESTOS[k][2]
		for dx in [-1.3, 1.3]:
			for dz in [-0.9, 0.9]:
				_en(pu, _cilindro(0.07, 2.3, Vector3(dx, 1.15, dz), madera, false))
		_en(pu, _caja(Vector3(3.2, 0.1, 2.5), Vector3(0, 2.3, 0), _mat(toldos[k % 4]), false))
		var animal: bool = tipo.begins_with("animal")
		if not animal:
			_en(pu, _caja(Vector3(2.4, 0.9, 0.8), Vector3(0, 0.45, 0.0), _mat(Color(0.4, 0.28, 0.16))))
			_mercancia(pu, tipo)
		else:
			_corral(pu, tipo)
		var et := Label3D.new()
		et.text = "%s\n%s" % [PUESTOS[k][0], PUESTOS[k][1]]
		et.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		et.font_size = 40
		et.pixel_size = 0.01
		et.outline_size = 10
		et.modulate = Color(1.0, 0.92, 0.65)
		et.position = Vector3(0, 2.9, 0)
		pu.add_child(et)
		# Vendedor detrás del puesto (lado exterior), mirando al centro
		var pv: Vector3 = dir * 8.6
		var rol: String = "Aldeana" if k % 3 == 1 else "Aldeano"
		persona(rol, pv, 40 + k, ["Idle_Talking", "Idle_Talking_Loop", "Idle"], Vector3(0.0, 0.0, 0.01))


## Mueve un nodo recién creado dentro del puesto (conserva su posición local).
func _en(pu: Node3D, n: Node3D) -> void:
	if n == null:
		return
	var loc: Vector3 = n.position
	n.get_parent().remove_child(n)
	pu.add_child(n)
	n.position = loc


func _mercancia(pu: Node3D, tipo: String) -> void:
	match tipo:
		"telas":
			var cols: Array = [Color(0.85, 0.82, 0.74), Color(0.2, 0.28, 0.55), Color(0.6, 0.15, 0.2), Color(0.75, 0.6, 0.2), Color(0.3, 0.4, 0.25)]
			for q in 5:
				var rollo := _cilindro(0.16, 0.9, Vector3(-1.0 + float(q) * 0.5, 1.1, 0.0), _mat(cols[q]), false)
				rollo.rotation.z = PI * 0.5
				_en(pu, rollo)
				rollo.position = Vector3(-1.0 + float(q) * 0.5, 1.12, 0.0)
				rollo.rotation = Vector3(PI * 0.5, 0.0, 0.0)
		"pan":
			for q in 6:
				_en(pu, _cilindro(0.2, 0.07, Vector3(-1.0 + float(q % 3) * 0.7, 0.95 + 0.07 * float(q / 3), 0.0), _mat(Color(0.7, 0.5, 0.25)), false))
			for q in 4:
				var h := _cilindro(0.09, 0.1, Vector3(0.9 + float(q) * 0.13 - 0.2, 0.96, 0.15), _mat(Color(0.4, 0.2, 0.3)), false)
				_en(pu, h)
		"pescado":
			for q in 5:
				var pz := _caja(Vector3(0.45, 0.06, 0.14), Vector3(-0.9 + float(q) * 0.45, 0.96, float(q % 2) * 0.2 - 0.1), _mat(Color(0.6, 0.62, 0.65)), false)
				pz.rotation.y = 0.3 * float(q)
				_en(pu, pz)
		"jarras":
			for q in 5:
				var c0: Color = Color(0.55, 0.3, 0.15) if q % 2 == 0 else Color(0.45, 0.2, 0.2)
				_en(pu, _cilindro(0.22, 0.5, Vector3(-1.0 + float(q) * 0.5, 1.15, 0.0), _mat(c0), false))
				_en(pu, _cilindro(0.1, 0.15, Vector3(-1.0 + float(q) * 0.5, 1.45, 0.0), _mat(c0), false))
		_:
			for q in 7:
				var c1: Color = Color(0.7, 0.45, 0.25) if q % 2 == 0 else Color(0.6, 0.38, 0.22)
				_en(pu, _cilindro(0.2 - 0.02 * float(q % 3), 0.28 + 0.06 * float(q % 3), Vector3(-1.05 + float(q) * 0.35, 1.07, 0.0), _mat(c1), false))


## Corral pequeño con animales de bulto (formas simples).
func _corral(pu: Node3D, tipo: String) -> void:
	for sx in [-1.5, 1.5]:
		_en(pu, _caja(Vector3(0.08, 0.8, 2.2), Vector3(sx, 0.4, 0.0), _mat(Color(0.35, 0.22, 0.12)), false))
	_en(pu, _caja(Vector3(3.0, 0.08, 0.08), Vector3(0, 0.8, 0.95), _mat(Color(0.35, 0.22, 0.12)), false))
	_en(pu, _caja(Vector3(3.0, 0.08, 0.08), Vector3(0, 0.8, -0.95), _mat(Color(0.35, 0.22, 0.12)), false))
	_en(pu, _caja(Vector3(3.0, 0.02, 2.0), Vector3(0, 0.02, 0.0), _mat(Color(0.55, 0.45, 0.2)), false))
	match tipo:
		"animal_oveja":
			for q in 4:
				var lana: Color = Color(0.9, 0.88, 0.8) if q % 3 != 2 else Color(0.35, 0.25, 0.18)
				_bicho(pu, Vector3(-0.9 + float(q % 2) * 1.6, 0.0, -0.5 + float(q / 2) * 1.0), 0.6 * float(q), Vector3(0.45, 0.4, 0.7), lana, 0.3)
		"animal_burro":
			var b1: Burro3D = Burro3D.crear(3)
			var b2: Burro3D = Burro3D.crear(4)
			if b1 != null and b2 != null:
				pu.add_child(b1)
				b1.position = Vector3(-0.7, 0.0, 0.0)
				b1.rotation_degrees.y = 30.0
				pu.add_child(b2)
				b2.position = Vector3(0.8, 0.0, 0.2)
				b2.rotation_degrees.y = 150.0
				b2.scale = Vector3.ONE * 0.85
			else:
				_bicho(pu, Vector3(-0.6, 0.0, 0.0), 0.5, Vector3(0.55, 0.6, 1.2), Color(0.5, 0.45, 0.4), 0.6)
				_bicho(pu, Vector3(0.8, 0.0, 0.2), 2.4, Vector3(0.5, 0.55, 1.05), Color(0.35, 0.3, 0.26), 0.55)
		_:
			# Mesa con jaulas de mimbre llenas de palomas
			var mimbre := _mat(Color(0.62, 0.46, 0.22))
			_en(pu, _caja(Vector3(2.8, 0.08, 1.0), Vector3(0, 0.76, 0.3), _mat(Color(0.4, 0.28, 0.16)), false))
			for sx in [-1.3, 1.3]:
				_en(pu, _caja(Vector3(0.1, 0.76, 0.9), Vector3(sx, 0.38, 0.3), _mat(Color(0.4, 0.28, 0.16)), false))
			for j in 3:
				var cx: float = -0.9 + float(j) * 0.9
				_en(pu, _caja(Vector3(0.78, 0.03, 0.62), Vector3(cx, 0.815, 0.3), mimbre, false))
				_en(pu, _caja(Vector3(0.8, 0.03, 0.64), Vector3(cx, 1.33, 0.3), mimbre, false))
				for b in 7:
					for zz in [0.0, 0.6]:
						_en(pu, _cilindro(0.009, 0.51, Vector3(cx - 0.38 + float(b) * 0.127, 1.07, zz), mimbre, false))
				for b in 3:
					for xx in [-0.38, 0.38]:
						_en(pu, _cilindro(0.009, 0.51, Vector3(cx + xx, 1.07, 0.15 + float(b) * 0.15), mimbre, false))
				for q in 2:
					Paloma3D.poner(pu, Vector3(cx - 0.17 + float(q) * 0.34, 0.83, 0.3), (j + q) % 3 + 1, true)
				Paloma3D.poner(pu, Vector3(cx, 1.345, 0.3), (j + 2) % 3 + 1, true)


func _bicho(pu: Node3D, pos: Vector3, yaw: float, cuerpo: Vector3, col: Color, patas: float) -> void:
	var b := Node3D.new()
	pu.add_child(b)
	b.position = pos
	b.rotation.y = yaw
	var m := _mat(col)
	var tr := _caja(cuerpo, Vector3(0, patas + cuerpo.y * 0.5, 0), m, false)
	_en(b, tr)
	for sx in [-0.3, 0.3]:
		for sz in [-0.35, 0.35]:
			var l := _cilindro(0.04 + cuerpo.x * 0.03, patas, Vector3(sx * cuerpo.x * 1.4, patas * 0.5, sz * cuerpo.z), _mat(col.darkened(0.35)), false)
			_en(b, l)
	var cab := _caja(Vector3(cuerpo.x * 0.55, cuerpo.y * 0.6, cuerpo.z * 0.35), Vector3(0, patas + cuerpo.y * 0.9, cuerpo.z * 0.55), _mat(col.darkened(0.15)), false)
	_en(b, cab)


# ------------------------------------------------------------------ gente que camina y vigila
func _gente() -> void:
	# Dos fariseos (perushim) dan vueltas a la plaza, en sentidos contrarios
	_caminante("Perush", 61, 4.6, 0.0, 1.0, Color(0.7, 0.45, 0.9), "Perush (fariseo)")
	_caminante("Perush", 62, 5.2, PI, -1.0, Color(0.7, 0.45, 0.9), "Perush (fariseo)")
	# Un romano patrulla el borde de la plaza; otro vigila quieto en la entrada
	_caminante("Soldado", 63, 9.6, 1.0, 1.0, Color(0.9, 0.2, 0.2), "Soldado romano")
	var ro: Vector3 = Vector3(-3.0, 0.0, 10.5)
	_fijo("Soldado", ro, 64, Color(0.9, 0.2, 0.2), "Soldado romano")
	# Dos edomitas de Herodes: uno quieto vigilando, otro patrullando
	_fijo("Edomita", Vector3(3.5, 0.0, -3.4), 65, Color(0.95, 0.6, 0.15), "Soldado edomita (de Herodes)")
	_caminante("Edomita", 66, 10.2, 3.6, -1.0, Color(0.95, 0.6, 0.15), "Soldado edomita (de Herodes)")


func _mas_gente() -> void:
	var gente: Array = [
		["Aldeano", Vector3(-3.0, 0, 4.5), 21, "Idle_Talking", Vector3(-1.5, 0, 4.5)],
		["Aldeana", Vector3(-1.5, 0, 4.5), 22, "Idle_Talking", Vector3(-3.0, 0, 4.5)],
		["Aldeana", Vector3(2.5, 0, 3.0), 23, "Idle", Vector3(4.0, 0, 5.0)],
		["Aldeano", Vector3(-5.5, 0, 0.5), 24, "Idle_Talking", Vector3(-4.5, 0, -0.8)],
		["Aldeana", Vector3(-4.5, 0, -0.8), 25, "Idle_Talking", Vector3(-5.5, 0, 0.5)],
		["Aldeano", Vector3(0.0, 0, -3.5), 28, "Idle_Talking", Vector3(1.5, 0, -3.5)],
		["Aldeano", Vector3(1.6, 0, -3.6), 29, "Idle_Talking", Vector3(0.0, 0, -3.5)],
		["Aldeana", Vector3(7.5, 0, 12.0), 30, "Idle", Vector3(7.5, 0, 0.0)],
		["Aldeano", Vector3(-7.5, 0, -12.0), 31, "Idle", Vector3(-7.5, 0, 0.0)],
		["Aldeana", Vector3(18.0, 0, 7.5), 32, "Idle", Vector3(22.0, 0, 7.5)],
		["Aldeano", Vector3(-18.0, 0, -7.5), 33, "Idle_Talking", Vector3(-19.5, 0, -7.5)],
		["Aldeana", Vector3(-19.5, 0, -7.5), 34, "Idle_Talking", Vector3(-18.0, 0, -7.5)],
		["Aldeano", Vector3(7.5, 0, 22.5), 35, "Idle", Vector3(7.5, 0, 0.0)],
		["Aldeana", Vector3(-7.5, 0, 22.5), 36, "Idle", Vector3(-7.5, 0, 0.0)],
	]
	for g in gente:
		var nm: String = str(g[3])
		persona(str(g[0]), g[1], int(g[2]), [nm, nm + "_Loop", "Idle"], g[4])
	# Caravana de camellos en la calle del este y otros dos al oeste
	camello(Vector3(23.0, 0.0, 7.5), PI / 2.0)
	camello(Vector3(26.5, 0.0, 6.8), PI / 2.0 + 0.2)
	camello(Vector3(30.0, 0.0, 7.6), PI / 2.0 - 0.15)
	camello(Vector3(-23.0, 0.0, -7.5), -PI / 2.0)
	camello(Vector3(-27.0, 0.0, -7.0), -PI / 2.0 + 0.3)


func _fijo(rol: String, pos: Vector3, semilla: int, col: Color, nombre: String) -> void:
	var n: Node3D = persona(rol, pos, semilla, ["Idle", "Idle_Loop"], Vector3(0.0, 0.0, 0.01))
	if n != null:
		marcas_gente.append({"pos": pos, "nodo": n, "color": col, "estrella": false, "nombre": nombre})


func _caminante(rol: String, semilla: int, radio: float, ang0: float, sentido: float, col: Color, nombre: String) -> void:
	var ruta: Array = []
	var n_pts := 16
	for q in n_pts:
		var a: float = ang0 + sentido * TAU * float(q) / float(n_pts)
		ruta.append(Vector3(cos(a) * radio, 0.0, sin(a) * radio))
	var n: Node3D = persona(rol, ruta[0], semilla, ["Walk", "Walk_Loop"], ruta[1])
	if n == null:
		return
	caminantes.append({"nodo": n, "ruta": ruta, "i": 1, "vel": 1.1})
	marcas_gente.append({"pos": ruta[0], "nodo": n, "color": col, "estrella": false, "nombre": nombre})


func _process(delta: float) -> void:
	# Los perros del camino se lanzan contra Yosef cuando se acerca
	if jugador_ref != null and is_instance_valid(jugador_ref):
		for pm in perros_malos:
			var dd: Dictionary = pm
			if not is_instance_valid(dd["perro"]):
				continue
			var pe: Lobo = dd["perro"] as Lobo
			if is_instance_valid(pe) and not bool(dd["activo"]) and pe.global_position.distance_to(jugador_ref.global_position) < 26.0:
				dd["activo"] = true
				pe.jugador = jugador_ref
				pe.espera = 0.0
	for c in caminantes:
		var d: Dictionary = c
		var n: Node3D = d["nodo"]
		if not is_instance_valid(n):
			continue
		var ruta: Array = d["ruta"]
		var meta: Vector3 = ruta[int(d["i"])]
		var falta: Vector3 = meta - n.position
		falta.y = 0.0
		var paso: float = float(d["vel"]) * delta
		if falta.length() <= paso:
			n.position = meta
			d["i"] = (int(d["i"]) + 1) % ruta.size()
		else:
			n.position += falta.normalized() * paso
			var mira: Vector3 = n.position + falta.normalized()
			n.look_at(Vector3(mira.x, n.position.y, mira.z), Vector3.UP)


## Camello hecho con piezas sencillas; cabecea despacio. Mira hacia -Z antes de girarlo.
func camello(pos: Vector3, giro: float) -> Node3D:
	var c := Node3D.new()
	add_child(c)
	c.position = pos
	c.rotation.y = giro
	# Modelo 3D hecho a partir de la imagen (TripoSR); si no carga, se usa el camello de piezas.
	var ps = load("res://assets/camello.glb")
	if ps is PackedScene:
		var m: Node3D = (ps as PackedScene).instantiate()
		c.add_child(m)
		m.rotation.y = PI / 2.0
		var mat := StandardMaterial3D.new()
		mat.vertex_color_use_as_albedo = true
		mat.roughness = 0.95
		for mi in m.find_children("*", "MeshInstance3D", true, false):
			(mi as MeshInstance3D).material_override = mat
		var sb0 := StaticBody3D.new()
		var cs0 := CollisionShape3D.new()
		var bs0 := BoxShape3D.new()
		bs0.size = Vector3(1.0, 2.2, 2.4)
		cs0.shape = bs0
		sb0.add_child(cs0)
		sb0.position = Vector3(0, 1.1, 0)
		c.add_child(sb0)
		var tw0 := c.create_tween().set_loops()
		tw0.tween_property(m, "rotation:z", 0.025, 2.4).set_trans(Tween.TRANS_SINE)
		tw0.tween_property(m, "rotation:z", -0.025, 2.4).set_trans(Tween.TRANS_SINE)
		return c
	var pelo := _mat(Color(0.7, 0.55, 0.34))
	var oscuro := _mat(Color(0.5, 0.38, 0.22))
	var cuerpo := MeshInstance3D.new()
	var cm := CapsuleMesh.new()
	cm.radius = 0.5
	cm.height = 2.2
	cuerpo.mesh = cm
	cuerpo.material_override = pelo
	cuerpo.rotation.x = PI / 2.0
	cuerpo.position = Vector3(0, 1.45, 0)
	c.add_child(cuerpo)
	for jz in [-0.4, 0.5]:
		var jorobas := MeshInstance3D.new()
		var sm := SphereMesh.new()
		sm.radius = 0.36
		sm.height = 0.8
		jorobas.mesh = sm
		jorobas.material_override = pelo
		jorobas.position = Vector3(0, 2.0, jz)
		c.add_child(jorobas)
		break
	for px in [-0.3, 0.3]:
		for pz in [-0.8, 0.8]:
			var pata := MeshInstance3D.new()
			var pm := CylinderMesh.new()
			pm.top_radius = 0.11
			pm.bottom_radius = 0.08
			pm.height = 1.25
			pata.mesh = pm
			pata.material_override = oscuro
			pata.position = Vector3(px, 0.62, pz)
			c.add_child(pata)
	var cuello := Node3D.new()
	cuello.position = Vector3(0, 1.8, -1.0)
	c.add_child(cuello)
	var cu := MeshInstance3D.new()
	var cum := CylinderMesh.new()
	cum.top_radius = 0.13
	cum.bottom_radius = 0.2
	cum.height = 1.2
	cu.mesh = cum
	cu.material_override = pelo
	cu.rotation.x = -0.5
	cu.position = Vector3(0, 0.45, -0.3)
	cuello.add_child(cu)
	var cab := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(0.24, 0.26, 0.5)
	cab.mesh = bm
	cab.material_override = pelo
	cab.position = Vector3(0, 1.0, -0.62)
	cuello.add_child(cab)
	var cola := MeshInstance3D.new()
	var tm := CylinderMesh.new()
	tm.top_radius = 0.04
	tm.bottom_radius = 0.02
	tm.height = 0.7
	cola.mesh = tm
	cola.material_override = oscuro
	cola.position = Vector3(0, 1.3, 1.2)
	cola.rotation.x = 0.3
	c.add_child(cola)
	# manta de colores sobre el lomo
	var manta := MeshInstance3D.new()
	var mm := BoxMesh.new()
	mm.size = Vector3(1.05, 0.06, 1.0)
	manta.mesh = mm
	manta.material_override = _mat(Color(0.6, 0.2, 0.15))
	manta.position = Vector3(0, 1.93, 0.55)
	c.add_child(manta)
	# cuerpo sólido para que no se pueda atravesar
	var sb := StaticBody3D.new()
	var cs := CollisionShape3D.new()
	var bs := BoxShape3D.new()
	bs.size = Vector3(1.0, 2.2, 2.4)
	cs.shape = bs
	sb.add_child(cs)
	sb.position = Vector3(0, 1.1, 0)
	c.add_child(sb)
	var tw := c.create_tween().set_loops()
	tw.tween_property(cuello, "rotation:x", 0.12, 2.2).set_trans(Tween.TRANS_SINE)
	tw.tween_property(cuello, "rotation:x", -0.08, 2.2).set_trans(Tween.TRANS_SINE)
	return c

class_name Templo
extends Node3D
## El Segundo Templo en Yerushalayim, como lo describe el tratado Middot de la Mishná
## (completado con Josefo). Es el Templo de Zerubavel, reformado y ampliado por Herodes.
## Todas las medidas del código están en amot (codos) y se pasan a metros con A.
## Orientación: el este es +X (la Puerta de Shushán), el norte es -Z. El santuario mira al este.

const A := 0.555          # 1 amá ≈ 55,5 cm (codo de 6 tefajim de ~9,25 cm)
const Z0 := -40.0         # eje este-oeste del santuario
const X1 := -190.0        # borde oeste de la Soreg
const X2 := 152.0         # borde este de la Soreg
const Y_CHEL := 3.0       # Jel y Atrio de las Mujeres sobre la explanada (simplificado)
const Y_AZARA := 10.5     # Azará: 15 gradas de media amá sobre el Atrio de las Mujeres
const Y_ULAM := 16.5      # Ulam: 12 gradas de media amá sobre la Azará
const VALLE := -25.0

const MEDIDAS := "EL SEGUNDO TEMPLO · medidas usadas\n\n" \
	+ "Fuente principal: Mishná, tratado Middot (completado con Josefo, Antigüedades 15 y Guerra 5). 1 amá = 55,5 cm. Las Escrituras no dan medidas del Segundo Templo (sí del Mishkán, del templo de Shlomo y del de Yejezkel); por eso se usa Middot.\n\n" \
	+ "· Har HaBayit (Monte del Templo): 500 × 500 amot.\n" \
	+ "· Soreg (barandal): 10 tefajim de alto (≈ 1,67 amá). Jel (terraza): 10 amot de ancho.\n" \
	+ "· Ezrat Nashim (Atrio de las Mujeres): 135 × 135, con 4 cámaras de 40 × 40 en las esquinas.\n" \
	+ "· Puerta de Nikanor: 15 gradas de media amá hacia la Azará.\n" \
	+ "· Azará: 187 × 135. Atrio de Israel: 11 amot; atrio de los sacerdotes: 11 amot.\n" \
	+ "· Mizbéaj (altar): base 32 × 32; sube a 30, 28 y 24 (hogar); rampa al sur de 32 × 16.\n" \
	+ "· Puertas de la Azará: 40 de alto × 20 de ancho.\n" \
	+ "· Ulam (pórtico): 100 de ancho (15 amot a cada lado del Hejal), 11 de fondo, 100 de alto; puerta de 40 × 20; 12 gradas.\n" \
	+ "· Hejal (Santuario): 40 de largo × 20 de ancho × 40 de alto por dentro; puerta de 20 × 10.\n" \
	+ "· Kódesh HaKodashim: 20 × 20 × 40, separado por dos cortinas. Sin Arca: solo la Even Shetiyá.\n" \
	+ "· Largo total del edificio: 11 + 6 + 40 + 1 + 20 + 6 + 6 + 5, más el muro del Ulam = 100; ancho del cuerpo: 70; altura: 100.\n" \
	+ "· Pórticos (Josefo): 30 amot de ancho con columnas de mármol; el Pórtico Real, al sur, con 4 filas y 3 naves.\n\n" \
	+ "\nLEYES DEL LUGAR SANTO\n· Solo los kohanim, vestidos con las vestiduras de Shemot 28, sirven en el Hejal. Quien no es kohén y se acerca, muere (Bamidbar 18:7, 18:22).\n· Al Kódesh HaKodashim, detrás de la cortina, entra solo el Kohén Gadol, una vez al año, en Yom Kipur, con sangre e incienso (Vayikra 16). Aarón mismo no podía entrar en cualquier momento, para no morir (Vayikra 16:2).\n· El Arca del Pacto ya no estaba en el Segundo Templo; en su lugar solo estaba la Even Shetiyá, la piedra fundamental. Qué fue del Arca no lo dice la Escritura. Tradiciones: la escondió Yirmeyahu en el monte Nevó (2 Macabeos 2); la ocultó Yoshiyahu bajo el Templo (Talmud, Yomá 53b); y la tradición etíope (Kebra Nagast) cuenta que Menelik, hijo de Shlomo y de la reina de Sheva, la llevó a Etiopía, donde se dice que está en Aksum. Son tradiciones, no hechos comprobados.\n· Yosef es de Yehudá, no kohén: cruzar la puerta del Hejal le cuesta la vida.\n\nSimplificaciones: gradas y alturas intermedias, las 38 cámaras del Hejal y las puertas menores están resumidas; las fuentes no coinciden del todo entre sí (por ejemplo, los espacios de las puertas suman 543 en vez de 500)."

var jugador_barrera: Node3D
var mpiedra: Material
var mpiedra2: Material
var moro: StandardMaterial3D
var mbronce: StandardMaterial3D
var mcolumna: Material
var col_tf: Array = []
var luz_altar: OmniLight3D
var cortinas: Array = []
var narradores: Array = []


func construir() -> void:
	mpiedra = Sombreadores.piedra(Color(0.9, 0.87, 0.8))
	mpiedra2 = Sombreadores.piedra(Color(0.78, 0.72, 0.6))
	mcolumna = _mat(Color(0.93, 0.92, 0.88))
	moro = _mat(Color(0.95, 0.75, 0.2))
	moro.metallic = 0.7
	moro.roughness = 0.35
	mbronce = _mat(Color(0.6, 0.38, 0.15))
	mbronce.metallic = 0.6
	mbronce.roughness = 0.4
	_ambiente()
	_explanada()
	_pabellones()
	_cambistas()
	_recinto_interior()
	_altar()
	_edificio()
	_torres()
	_gente()
	_columnas_finales()


# ------------------------------------------------------------------ helpers (todo en amot)
func _mat(c: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.roughness = 0.9
	return m


func _b(x0: float, x1: float, y0: float, y1: float, z0: float, z1: float, mat: Material, solido: bool = true) -> Node3D:
	var tam := Vector3(absf(x1 - x0), absf(y1 - y0), absf(z1 - z0)) * A
	var c := Vector3((x0 + x1) * 0.5, (y0 + y1) * 0.5, (z0 + z1) * 0.5) * A
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = tam
	mi.mesh = bm
	mi.material_override = mat
	if not solido:
		mi.position = c
		add_child(mi)
		return mi
	var sb := StaticBody3D.new()
	var cs := CollisionShape3D.new()
	var sh := BoxShape3D.new()
	sh.size = tam
	cs.shape = sh
	sb.add_child(cs)
	sb.add_child(mi)
	sb.position = c
	add_child(sb)
	return sb


func _cil(cx: float, cz: float, y0: float, y1: float, r: float, mat: Material, solido: bool = false) -> Node3D:
	var mi := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = r * A
	cm.bottom_radius = r * A
	cm.height = (y1 - y0) * A
	cm.radial_segments = 12
	mi.mesh = cm
	mi.material_override = mat
	var pos := Vector3(cx * A, (y0 + y1) * 0.5 * A, cz * A)
	if not solido:
		mi.position = pos
		add_child(mi)
		return mi
	var sb := StaticBody3D.new()
	var cs := CollisionShape3D.new()
	var sh := CylinderShape3D.new()
	sh.radius = r * A
	sh.height = cm.height
	cs.shape = sh
	sb.add_child(cs)
	sb.add_child(mi)
	sb.position = pos
	add_child(sb)
	return sb


func _seg(eje: String, fijo: float, l: float, h: float, y0: float, y1: float, esp: float, mat: Material, solido: bool = true) -> void:
	if h - l < 0.01:
		return
	if eje == "x":
		_b(l, h, y0, y1, fijo - esp * 0.5, fijo + esp * 0.5, mat, solido)
	else:
		_b(fijo - esp * 0.5, fijo + esp * 0.5, y0, y1, l, h, mat, solido)


## Muro a lo largo de un eje con huecos (puertas). «eje» = "x": muro en z=fijo; "z": muro en x=fijo.
func _muro(eje: String, fijo: float, a: float, b: float, gaps: Array, y0: float, y1: float, esp: float, mat: Material) -> void:
	var gs: Array = gaps.duplicate()
	gs.sort_custom(func(p, q): return float(p[0]) < float(q[0]))
	var cur: float = a
	for g in gs:
		var g0: float = g[0]
		var g1: float = g[1]
		_seg(eje, fijo, cur, g0, y0, y1, esp, mat)
		cur = g1
	_seg(eje, fijo, cur, b, y0, y1, esp, mat)


func _gradas_x(desde: float, hasta: float, z0: float, z1: float, y0: float, y1: float, n: int, mat: Material) -> void:
	for k in n:
		var a: float = lerpf(desde, hasta, float(k) / float(n))
		var b: float = lerpf(desde, hasta, float(k + 1) / float(n))
		var top: float = lerpf(y0, y1, float(k + 1) / float(n))
		_b(a, b, y0, top, z0, z1, mat, false)
	# colisión en rampa para que se pueda subir sin trabarse
	var run: float = (hasta - desde) * A
	var rise: float = (y1 - y0) * A
	var sb := StaticBody3D.new()
	var cs := CollisionShape3D.new()
	var sh := BoxShape3D.new()
	sh.size = Vector3(sqrt(run * run + rise * rise), 0.3, (z1 - z0) * A)
	cs.shape = sh
	sb.add_child(cs)
	add_child(sb)
	sb.position = Vector3((desde + hasta) * 0.5 * A, (y0 + y1) * 0.5 * A - 0.12, (z0 + z1) * 0.5 * A)
	sb.rotation.z = atan(rise / run)


func _col(eje: String, fijo: float, v: float, y0: float, y1: float, r: float) -> void:
	var p := Vector3(fijo, (y0 + y1) * 0.5, v) if eje == "z" else Vector3(v, (y0 + y1) * 0.5, fijo)
	var b := Basis.IDENTITY.scaled(Vector3(r * A, (y1 - y0) * A, r * A))
	col_tf.append(Transform3D(b, p * A))


func _fila(eje: String, fijo: float, a: float, b: float, sep: float, y0: float, y1: float, r: float) -> void:
	var v: float = a
	while v <= b + 0.01:
		_col(eje, fijo, v, y0, y1, r)
		v += sep


func _columnas_finales() -> void:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	var cm := CylinderMesh.new()
	cm.top_radius = 1.0
	cm.bottom_radius = 1.0
	cm.height = 1.0
	cm.radial_segments = 10
	mm.mesh = cm
	mm.instance_count = col_tf.size()
	for i in col_tf.size():
		mm.set_instance_transform(i, col_tf[i])
	var mi := MultiMeshInstance3D.new()
	mi.multimesh = mm
	mi.material_override = mcolumna
	add_child(mi)


func _persona(rol: String, p: Vector3, semilla: int, anim: Array, mira: Vector3) -> Node3D:
	var n: Node3D = Modelos.persona(rol, semilla)
	if n == null:
		return null
	add_child(n)
	n.position = p * A
	n.look_at(Vector3(mira.x * A, n.position.y, mira.z * A), Vector3.UP)
	Modelos.anim(n, anim, 0.0)
	return n


func _rotulo(texto: String, p: Vector3, tam: int = 44) -> void:
	var et := Label3D.new()
	et.text = texto
	et.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	et.font_size = tam
	et.pixel_size = 0.01
	et.outline_size = 10
	et.modulate = Color(1.0, 0.92, 0.65)
	et.no_depth_test = true
	et.position = p * A
	add_child(et)


# ------------------------------------------------------------------ cielo, luz y explanada
func _ambiente() -> void:
	var sky_mat := ProceduralSkyMaterial.new()
	sky_mat.sky_top_color = Color(0.28, 0.5, 0.9)
	sky_mat.sky_horizon_color = Color(0.88, 0.84, 0.72)
	sky_mat.ground_horizon_color = Color(0.82, 0.76, 0.62)
	sky_mat.ground_bottom_color = Color(0.5, 0.42, 0.3)
	var sky := Sky.new()
	sky.sky_material = sky_mat
	var e := Environment.new()
	e.background_mode = Environment.BG_SKY
	e.sky = sky
	e.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	e.ambient_light_energy = 1.0
	e.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	e.fog_enabled = true
	e.fog_light_color = Color(0.86, 0.8, 0.68)
	e.fog_density = 0.0015
	var we := WorldEnvironment.new()
	we.environment = e
	add_child(we)
	var sol := DirectionalLight3D.new()
	sol.rotation_degrees = Vector3(-42.0, -65.0, 0.0)
	sol.light_energy = 1.3
	sol.light_color = Color(1.0, 0.94, 0.82)
	sol.shadow_enabled = true
	sol.directional_shadow_max_distance = 140.0
	add_child(sol)


func _explanada() -> void:
	# Valle (Cedrón y Tiropeón) y cimientos de la explanada ampliada por Herodes
	_b(-1800.0, 1800.0, VALLE - 5.0, VALLE, -1800.0, 1800.0, Sombreadores.tierra())
	_b(-250.0, 250.0, VALLE, 0.0, -250.0, 250.0, mpiedra2)
	# Piso de la explanada
	_b(-250.0, 250.0, -0.2, 0.0, -250.0, 250.0, mpiedra, false)
	# Monte de los Olivos al este
	var colina := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = 90.0
	cm.bottom_radius = 420.0
	cm.height = 260.0
	cm.radial_segments = 24
	colina.mesh = cm
	colina.material_override = Sombreadores.tierra()
	add_child(colina)
	colina.position = Vector3(1250.0, VALLE * A + 120.0, -40.0)
	# Muro exterior (parapeto y fondo de los pórticos): 25 amot
	var al := 25.0
	# Este: Puerta de Shushán (eje del santuario)
	_muro("z", 250.0, -250.0, 250.0, [[Z0 - 10.0, Z0 + 10.0]], 0.0, al, 4.0, mpiedra)
	_seg("z", 250.0, Z0 - 10.0, Z0 + 10.0, 18.0, 25.0, 4.0, mpiedra)
	# Sur: dos Puertas de Julda
	_muro("x", 250.0, -250.0, 250.0, [[-70.0, -50.0], [-30.0, -10.0]], 0.0, al, 4.0, mpiedra)
	# Norte: Puerta de Tadi
	_muro("x", -250.0, -250.0, 250.0, [[-15.0, -5.0]], 0.0, al, 4.0, mpiedra)
	# Oeste: cuatro puertas (Kipanos y otras)
	_muro("z", -250.0, -250.0, 250.0, [[-160.0, -150.0], [-70.0, -60.0], [60.0, 70.0], [150.0, 160.0]], 0.0, al, 4.0, mpiedra)
	_rotulo("Shaar Shushán\nPuerta de Shushán", Vector3(250.0, 32.0, Z0), 48)
	_rotulo("Shaarei Julda\nPuertas de Julda", Vector3(-40.0, 40.0, 250.0), 48)
	_rotulo("Shaar Tadi\nPuerta de Tadi", Vector3(-10.0, 32.0, -250.0), 48)
	_rotulo("Shaar Kiponos\nPuertas del occidente", Vector3(-250.0, 32.0, 65.0), 48)


func _pabellones() -> void:
	# Pórtico de Shlomo (este), norte y oeste: 30 amot de ancho, doble fila de columnas (Josefo)
	var techo: Material = mpiedra2
	# Este
	_fila("z", 220.0, -250.0, 250.0, 6.0, 0.0, 25.0, 0.8)
	_fila("z", 235.0, -250.0, 250.0, 6.0, 0.0, 25.0, 0.8)
	_b(220.0, 250.0, 25.0, 26.0, -250.0, 250.0, techo, false)
	_rotulo("Stav Shlomó\nPórtico de Shlomó (Yojanán 10:23)", Vector3(228.0, 31.0, 100.0), 40)
	# Norte
	_fila("x", -220.0, -250.0, 250.0, 6.0, 0.0, 25.0, 0.8)
	_fila("x", -235.0, -250.0, 250.0, 6.0, 0.0, 25.0, 0.8)
	_b(-250.0, 250.0, 25.0, 26.0, -250.0, -220.0, techo, false)
	# Oeste
	_fila("z", -220.0, -250.0, 250.0, 6.0, 0.0, 25.0, 0.8)
	_fila("z", -235.0, -250.0, 250.0, 6.0, 0.0, 25.0, 0.8)
	_b(-250.0, -220.0, 25.0, 26.0, -250.0, 250.0, techo, false)
	# Sur: Pórtico Real (Stav HaMelej): 4 filas y 3 naves; central más alta
	_fila("x", 150.0, -250.0, 250.0, 8.0, 0.0, 30.0, 0.9)
	_fila("x", 180.0, -250.0, 250.0, 8.0, 0.0, 60.0, 1.1)
	_fila("x", 220.0, -250.0, 250.0, 8.0, 0.0, 60.0, 1.1)
	_b(-250.0, 250.0, 30.0, 31.0, 150.0, 180.0, techo, false)
	_b(-250.0, 250.0, 60.0, 61.0, 180.0, 220.0, techo, false)
	_b(-250.0, 250.0, 30.0, 31.0, 220.0, 250.0, techo, false)
	_b(-250.0, 250.0, 0.0, 60.0, 249.0, 250.0, mpiedra, false)
	_rotulo("Stav HaMelej\nPórtico Real", Vector3(0.0, 66.0, 200.0), 52)


func _cambistas() -> void:
	# En el Atrio de los Gentiles: cambistas de moneda (shulchanim) y vendedores de palomas
	_rotulo("Shulchanim · Cambistas del medio shéquel\nY vendedores de palomas", Vector3(196.0, 9.0, Z0 + 55.0), 38)
	var madera := _mat(Color(0.35, 0.22, 0.12))
	for k in 6:
		var z: float = Z0 + 38.0 + float(k) * 9.0
		_b(186.0, 192.0, 0.0, 2.2, z - 2.0, z + 2.0, madera, false)
		_b(187.0, 189.0, 2.2, 3.2, z - 1.0, z + 1.0, mbronce, false)
		_persona("Aldeano" if k % 2 == 0 else "Aldeana", Vector3(195.0, 0.0, z), 80 + k, ["Idle_Talking", "Idle_Talking_Loop", "Idle"], Vector3(150.0, 0.0, z))
	for k in 3:
		var zz: float = Z0 - 36.0 - float(k) * 10.0
		_b(188.0, 194.0, 0.0, 2.0, zz - 2.0, zz + 2.0, madera, false)
		for q in 3:
			_b(189.0 + float(q) * 1.6, 190.4 + float(q) * 1.6, 2.0, 3.4, zz - 1.0, zz + 1.0, _mat(Color(0.8, 0.72, 0.55)), false)
			for w in 2:
				Paloma3D.poner(self, Vector3(189.7 + float(q) * 1.6, 3.4, zz - 0.5 + float(w)) * A, (q + w + k) % 3 + 1, true, 1.1)
		_persona("Aldeano", Vector3(197.0, 0.0, zz), 90 + k, ["Idle_Talking", "Idle_Talking_Loop", "Idle"], Vector3(150.0, 0.0, zz))


# ------------------------------------------------------------------ recinto interior
func _recinto_interior() -> void:
	var zn: float = Z0 - 77.5
	var zs: float = Z0 + 77.5
	# Soreg: barandal de celosía de 10 tefajim (~1,67 amá) con un hueco al este
	var soreg := _mat(Color(0.55, 0.4, 0.22))
	_muro("z", X2 + 2.0, zn - 2.0, zs + 2.0, [[Z0 - 12.0, Z0 + 12.0]], 0.0, 1.67, 0.5, soreg)
	_muro("z", X1 - 2.0, zn - 2.0, zs + 2.0, [], 0.0, 1.67, 0.5, soreg)
	_muro("x", zn - 2.0, X1 - 2.0, X2 + 2.0, [], 0.0, 1.67, 0.5, soreg)
	_muro("x", zs + 2.0, X1 - 2.0, X2 + 2.0, [], 0.0, 1.67, 0.5, soreg)
	_rotulo("Ningún extranjero pase de esta barrera.\nQuien sea sorprendido será responsable de su propia muerte.", Vector3(X2 + 2.0, 6.0, Z0 + 20.0), 34)
	# Jel + Ezrat Nashim (a Y_CHEL)
	_b(X1, X2, 0.0, Y_CHEL, zn, zs, mpiedra)
	_b(X1 + 10.0, X2 - 10.0, Y_CHEL, Y_CHEL + 0.05, zn + 10.0, zs - 10.0, mpiedra2, false)
	# 12 gradas desde el atrio de los gentiles hasta el Jel (hueco de la Soreg)
	_gradas_x(X2 + 12.0, X2, Z0 - 12.0, Z0 + 12.0, 0.0, Y_CHEL, 12, mpiedra)
	# Ezrat Nashim: 135 x 135, con 4 cámaras de 40 x 40 en las esquinas
	var xm0: float = 7.0
	var xm1: float = 142.0
	var nombres: Array = ["Lishkat HaNezirim\nCámara de los nazireos", "Lishkat HaEtzim\nCámara de la leña", "Lishkat HaShemen\nCámara del aceite", "Lishkat HaMetzoraim\nCámara de los leprosos"]
	var esq: Array = [[xm1 - 40.0, xm1, Z0 + 27.5, Z0 + 67.5], [xm0, xm0 + 40.0, Z0 + 27.5, Z0 + 67.5], [xm0, xm0 + 40.0, Z0 - 67.5, Z0 - 27.5], [xm1 - 40.0, xm1, Z0 - 67.5, Z0 - 27.5]]
	for k in 4:
		var r: Array = esq[k]
		var rx0: float = r[0]
		var rx1: float = r[1]
		var rz0: float = r[2]
		var rz1: float = r[3]
		_b(rx0, rx1, Y_CHEL, Y_CHEL + 3.0, rz0, rz0 + 1.0, mpiedra, false)
		_b(rx0, rx1, Y_CHEL, Y_CHEL + 3.0, rz1 - 1.0, rz1, mpiedra, false)
		_b(rx0, rx0 + 1.0, Y_CHEL, Y_CHEL + 3.0, rz0, rz1, mpiedra, false)
		_b(rx1 - 1.0, rx1, Y_CHEL, Y_CHEL + 3.0, rz0, rz1, mpiedra, false)
		_rotulo(nombres[k], Vector3((rx0 + rx1) * 0.5, Y_CHEL + 8.0, (rz0 + rz1) * 0.5), 30)
	# Azará: 187 x 135, a Y_AZARA; muros de 40 amot con puertas de 40 x 20
	_b(-180.0, 7.0, Y_CHEL, Y_AZARA, Z0 - 67.5, Z0 + 67.5, mpiedra)
	var alto: float = Y_AZARA + 40.0
	_muro("z", 7.0, Z0 - 67.5, Z0 + 67.5, [[Z0 - 10.0, Z0 + 10.0]], Y_CHEL, alto, 5.0, mpiedra)
	_seg("z", 7.0, Z0 - 10.0, Z0 + 10.0, Y_AZARA + 40.0 - 1.0, alto + 6.0, 5.0, mpiedra)
	_muro("x", Z0 - 67.5, -180.0, 7.0, [], Y_CHEL, alto, 5.0, mpiedra)
	_muro("x", Z0 + 67.5, -180.0, 7.0, [], Y_CHEL, alto, 5.0, mpiedra)
	_muro("z", -180.0, Z0 - 67.5, Z0 + 67.5, [], Y_CHEL, alto, 5.0, mpiedra)
	# Puerta de Nikanor: batientes de bronce y 15 gradas
	_b(5.5, 6.5, Y_AZARA, Y_AZARA + 40.0, Z0 - 10.0, Z0 - 0.5, mbronce, false)
	_b(5.5, 6.5, Y_AZARA, Y_AZARA + 40.0, Z0 + 0.5, Z0 + 10.0, mbronce, false)
	_gradas_x(22.0, 7.0, Z0 - 10.0, Z0 + 10.0, Y_CHEL, Y_AZARA, 15, mpiedra)
	_rotulo("Shaar Nikanor\nPuerta de Nikanor", Vector3(15.0, Y_AZARA + 48.0, Z0), 50)
	# Valla (dujan): el hombre de Israel llega hasta aquí; más allá solo los kohanim
	_b(-4.0, -3.5, Y_AZARA, Y_AZARA + 1.5, Z0 - 67.5, Z0 + 67.5, _mat(Color(0.5, 0.4, 0.3)))
	_rotulo("Ezrat Yisrael · Atrio de Israel\n(11 amot)", Vector3(1.0, Y_AZARA + 6.0, Z0 + 20.0), 30)
	_rotulo("Ezrat Kohanim · Atrio de los sacerdotes\nSolo los kohanim pasan", Vector3(-12.0, Y_AZARA + 7.0, Z0 - 28.0), 30)


func _altar() -> void:
	var cal := _mat(Color(0.88, 0.86, 0.8))
	var xa: float = -40.0
	var y: float = Y_AZARA
	# Mizbéaj: base 32, luego 30, 28 y hogar de 24; piedras enteras sin labrar
	_b(xa - 16.0, xa + 16.0, y, y + 1.0, Z0 - 16.0, Z0 + 16.0, cal)
	_b(xa - 15.0, xa + 15.0, y + 1.0, y + 6.0, Z0 - 15.0, Z0 + 15.0, cal)
	_b(xa - 14.0, xa + 14.0, y + 6.0, y + 9.0, Z0 - 14.0, Z0 + 14.0, cal)
	_b(xa - 12.0, xa + 12.0, y + 9.0, y + 10.0, Z0 - 12.0, Z0 + 12.0, _mat(Color(0.3, 0.2, 0.12)), false)
	for sx in [-1.0, 1.0]:
		for sz in [-1.0, 1.0]:
			_b(xa + sx * 13.0 - 0.5, xa + sx * 13.0 + 0.5, y + 9.0, y + 10.5, Z0 + sz * 13.0 - 0.5, Z0 + sz * 13.0 + 0.5, cal, false)
	# Rampa al sur: 32 de largo x 16 de ancho
	var sb := StaticBody3D.new()
	var cs := CollisionShape3D.new()
	var sh := BoxShape3D.new()
	var largo: float = 32.0 * A
	var alto: float = 9.0 * A
	sh.size = Vector3(sqrt(largo * largo + alto * alto), 0.3, 16.0 * A)
	cs.shape = sh
	sb.add_child(cs)
	add_child(sb)
	sb.position = Vector3(xa * A, (y + 4.5) * A, (Z0 + 16.0 + 8.0) * A)
	var rampa := _mat(Color(0.8, 0.77, 0.7))
	var mr := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = sh.size
	mr.mesh = bm
	mr.material_override = rampa
	sb.add_child(mr)
	sb.rotation = Vector3(0, PI * 0.5, atan(alto / largo))
	# fuego del altar
	var fuego := _b(xa - 4.0, xa + 4.0, y + 10.0, y + 12.0, Z0 - 4.0, Z0 + 4.0, _fuego_mat(), false)
	fuego.name = "Fuego"
	luz_altar = OmniLight3D.new()
	luz_altar.light_color = Color(1.0, 0.6, 0.2)
	luz_altar.light_energy = 2.5
	luz_altar.omni_range = 18.0
	luz_altar.position = Vector3(xa, y + 13.0, Z0) * A
	add_child(luz_altar)
	_rotulo("HaMizbéaj · El altar", Vector3(xa, y + 18.0, Z0), 46)
	# Kiyor (pila de bronce) entre el altar y el Ulam
	_cil(-70.0, Z0 + 6.0, y, y + 4.0, 3.0, mbronce, false)
	_cil(-70.0, Z0 + 6.0, y + 4.0, y + 5.0, 3.4, mbronce, false)


func _fuego_mat() -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(1.0, 0.5, 0.12)
	m.emission_enabled = true
	m.emission = Color(1.0, 0.45, 0.1)
	m.emission_energy_multiplier = 3.0
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	return m


# ------------------------------------------------------------------ Ulam, Hejal y Kódesh HaKodashim
func _edificio() -> void:
	var y0: float = Y_ULAM
	var yt: float = Y_ULAM + 100.0
	# Doce gradas hacia el Ulam
	_gradas_x(-68.0, -80.0, Z0 - 20.0, Z0 + 20.0, Y_AZARA, Y_ULAM, 12, mpiedra)
	_b(-84.0, -80.0, Y_AZARA, Y_ULAM, Z0 - 50.0, Z0 + 50.0, mpiedra)
	# Piso del edificio
	_b(-180.0, -80.0, Y_AZARA, Y_ULAM, Z0 - 50.0, Z0 + 50.0, mpiedra)
	# Fachada del Ulam (muro de 5): 100 amot de ancho x 100 de alto, puerta de 40 x 20
	_seg("z", -82.5, Z0 - 50.0, Z0 - 10.0, y0, yt, 5.0, mpiedra)
	_seg("z", -82.5, Z0 + 10.0, Z0 + 50.0, y0, yt, 5.0, mpiedra)
	_seg("z", -82.5, Z0 - 10.0, Z0 + 10.0, y0 + 40.0, yt, 5.0, mpiedra)
	_b(-85.2, -85.0, y0 + 40.0, y0 + 44.0, Z0 - 10.0, Z0 + 10.0, moro, false)   # viña de oro sobre la puerta
	_b(-85.2, -85.0, y0 + 85.0, y0 + 88.0, Z0 - 50.0, Z0 + 50.0, moro, false)
	# Ulam por dentro: 11 de fondo, paredes laterales y techo
	_muro("x", Z0 - 47.5, -96.0, -85.0, [], y0, yt, 5.0, mpiedra)
	_muro("x", Z0 + 47.5, -96.0, -85.0, [], y0, yt, 5.0, mpiedra)
	_b(-96.0, -80.0, yt, yt + 1.0, Z0 - 50.0, Z0 + 50.0, mpiedra2, false)
	# Hejal: muro este de 6 con puerta de 20 x 10
	_seg("z", -99.0, Z0 - 16.0, Z0 - 5.0, y0, yt, 6.0, mpiedra)
	_seg("z", -99.0, Z0 + 5.0, Z0 + 16.0, y0, yt, 6.0, mpiedra)
	_seg("z", -99.0, Z0 - 5.0, Z0 + 5.0, y0 + 20.0, yt, 6.0, mpiedra)
	# Cuerpo central (100 de alto): muros laterales del Hejal y del Kódesh, techo
	_b(-169.0, -96.0, y0, yt, Z0 + 10.0, Z0 + 16.0, mpiedra)
	_b(-169.0, -96.0, y0, yt, Z0 - 16.0, Z0 - 10.0, mpiedra)
	_b(-169.0, -102.0, y0 + 40.0, yt, Z0 - 10.0, Z0 + 10.0, mpiedra)       # aliyá (cámara alta) sobre el techo interior
	_b(-169.0, -163.0, y0, yt, Z0 - 10.0, Z0 + 10.0, mpiedra)              # muro oeste del Kódesh
	_b(-169.0, -96.0, yt, yt + 1.0, Z0 - 16.0, Z0 + 16.0, mpiedra2, false)
	# Cámaras (tzelaot): bloques bajos al norte, sur y oeste (60 de alto, 70 de ancho total)
	_b(-180.0, -96.0, y0, y0 + 60.0, Z0 + 16.0, Z0 + 35.0, mpiedra2)
	_b(-180.0, -96.0, y0, y0 + 60.0, Z0 - 35.0, Z0 - 16.0, mpiedra2)
	_b(-180.0, -169.0, y0, y0 + 60.0, Z0 - 16.0, Z0 + 16.0, mpiedra2)
	# Interior (dorado): piso, cortinas y mobiliario
	_b(-163.0, -102.0, y0, y0 + 0.2, Z0 - 10.0, Z0 + 10.0, moro, false)
	cortinas.append(_b(-142.5, -142.0, y0, y0 + 40.0, Z0 - 10.0, Z0 + 10.0, _mat(Color(0.2, 0.25, 0.6)), false))   # parojet
	cortinas.append(_b(-143.5, -143.0, y0, y0 + 40.0, Z0 - 10.0, Z0 + 10.0, _mat(Color(0.6, 0.12, 0.2)), false))
	# Even Shetiyá (en el Kódesh solo había esta piedra)
	_b(-156.0, -152.0, y0, y0 + 0.5, Z0 - 2.0, Z0 + 2.0, mpiedra2, false)
	# Menorá al sur, Mesa de los panes al norte, altar del incienso al centro
	_cil(-122.0, Z0 + 6.0, y0, y0 + 3.0, 0.3, moro)
	for k in 7:
		_cil(-122.0 + (float(k) - 3.0) * 0.0, Z0 + 6.0 + (float(k) - 3.0) * 0.7, y0 + 3.0, y0 + 4.3 + (0.35 if k == 3 else 0.0), 0.15, moro)
	_b(-126.0, -124.0, y0, y0 + 1.5, Z0 - 7.0, Z0 - 6.0, moro, false)
	_b(-126.0, -124.0, y0 + 1.5, y0 + 1.7, Z0 - 8.0, Z0 - 5.0, moro, false)
	_b(-121.5, -120.5, y0, y0 + 2.0, Z0 - 0.5, Z0 + 0.5, moro, false)
	var luz := OmniLight3D.new()
	luz.light_color = Color(1.0, 0.85, 0.5)
	luz.light_energy = 2.0
	luz.omni_range = 30.0
	luz.position = Vector3(-120.0, y0 + 25.0, Z0) * A
	add_child(luz)
	# Picos de oro en el techo (contra las aves) y el nombre
	var x: float = -166.0
	while x < -96.0:
		var z: float = Z0 - 14.0
		while z <= Z0 + 14.1:
			_cil(x, z, yt + 1.0, yt + 3.0, 0.08, moro)
			z += 4.0
		x += 4.0
	_rotulo("HaHejal · El Santuario\n(40 × 20 × 40 amot, por dentro)", Vector3(-95.0, yt + 12.0, Z0), 56)
	_rotulo("Kódesh HaKodashim\n(20 × 20 × 40)", Vector3(-153.0, yt + 5.0, Z0), 38)
	_rotulo("SOLO LOS KOHANIM ENTRAN AL HEJAL\nEl extraño que se acerque, morirá (Bamidbar 18:7)", Vector3(-84.0, y0 + 50.0, Z0), 40)


func _torres() -> void:
	# Torre Antonia al noroeste (50 amot) y torres de la explanada
	_b(-250.0, -200.0, 0.0, 50.0, -250.0, -200.0, mpiedra)
	_b(-252.0, -245.0, 50.0, 70.0, -252.0, -245.0, mpiedra)
	_rotulo("Torre Antonia\n(Roma vigila el Templo)", Vector3(-225.0, 62.0, -225.0), 44)


func _gente() -> void:
	# Kohanim junto al altar y fieles en los atrios
	for k in 4:
		_persona("Kohen", Vector3(-62.0 + float(k) * 8.0, Y_AZARA, Z0 + 20.0 - float(k) * 3.0), 100 + k, ["Idle", "Idle_Loop"], Vector3(-40.0, Y_AZARA, Z0))
	_persona("Kohen", Vector3(-12.0, Y_AZARA, Z0 - 10.0), 110, ["Idle_Talking", "Idle_Talking_Loop"], Vector3(-12.0, Y_AZARA, Z0 + 10.0))
	# Levitas con kinor en los escalones de la Azará, y el Kohén Gadol cerca del Ulam
	for k in 3:
		_persona("Levi", Vector3(-8.0 + float(k) * 6.0, Y_AZARA, Z0 - 24.0), 150 + k, ["Idle", "Idle_Loop"], Vector3(0.0, Y_AZARA, Z0))
	_persona("Levi", Vector3(-16.0, Y_AZARA, Z0 + 22.0), 154, ["Idle_Talking", "Idle_Talking_Loop"], Vector3(-16.0, Y_AZARA, Z0 + 28.0))
	_persona("KohenGadol", Vector3(-72.0, Y_AZARA, Z0 + 10.0), 155, ["Idle", "Idle_Loop"], Vector3(-40.0, Y_AZARA, Z0))
	# Tres personas que cuentan, cada una, una versión distinta sobre el destino del Arca
	narradores.append({"nodo": _persona("Levi", Vector3(-20.0, Y_AZARA, Z0 - 14.0), 160, ["Idle", "Idle_Loop"], Vector3(-20.0, Y_AZARA, Z0 + 10.0)), "id": "levita", "lejos": true})
	narradores.append({"nodo": _persona("Aldeano", Vector3(66.0, Y_CHEL, Z0 + 28.0), 161, ["Idle", "Idle_Loop"], Vector3(66.0, Y_CHEL, Z0)), "id": "aldeano", "lejos": true})
	narradores.append({"nodo": _persona("Perush", Vector3(-6.0, Y_AZARA, Z0 + 14.0), 162, ["Idle", "Idle_Loop"], Vector3(-6.0, Y_AZARA, Z0 - 10.0)), "id": "fariseo", "lejos": true})
	for k in 6:
		_persona("Aldeano" if k % 2 == 0 else "Aldeana", Vector3(60.0 + float(k) * 10.0, Y_CHEL, Z0 + (float(k % 3) - 1.0) * 14.0), 120 + k, ["Idle"], Vector3(7.0, Y_AZARA, Z0))
	for k in 5:
		_persona("Aldeano", Vector3(90.0 + float(k) * 18.0, 0.0, Z0 + float(k % 2) * 40.0 - 20.0 + 120.0), 130 + k, ["Idle", "Idle_Loop"], Vector3(0.0, 0.0, Z0))
	_persona("Soldado", Vector3(-225.0, 0.0, -190.0), 140, ["Idle"], Vector3(-150.0, 0.0, -100.0))
	_persona("Soldado", Vector3(-205.0, 0.0, -205.0), 141, ["Idle"], Vector3(-150.0, 0.0, -100.0))
	_persona("Perush", Vector3(120.0, 0.0, Z0 + 60.0), 142, ["Idle_Talking", "Idle_Talking_Loop"], Vector3(130.0, 0.0, Z0 + 70.0))
	_persona("Perush", Vector3(130.0, 0.0, Z0 + 70.0), 143, ["Idle_Talking", "Idle_Talking_Loop"], Vector3(120.0, 0.0, Z0 + 60.0))


# ------------------------------------------------------------------ el Arca: relatos y recuerdo
const RELATOS := {
	"levita": {"titulo": "Un levita", "texto": "—¿El Arca? Los maestros cuentan que el rey Yoshiyahu, viendo venir la ruina, mandó esconderla en una cámara que Shlomo había hecho bajo el Templo, con sus galerías y sus cadenas. Allí seguiría, bajo estas mismas piedras, hasta que Elohim la mande sacar.\n\n(Tradición: Talmud, Yomá 53b; ver 2 Crónicas 35:3.)"},
	"aldeano": {"titulo": "Un aldeano", "texto": "—Un mercader de Kush que pasó por mi aldea me contó otra historia: que la reina de Sheva tuvo un hijo con el rey Shlomo, Menelik, y que ya hombre volvió a Yerushalayim y regresó al sur llevándose el Arca. Dicen que hoy descansa en Aksum, guardada por un solo monje.\n\n(Tradición etíope. El libro que la recoge, el Kebra Nagast, es de siglos después de esta época; aquí se cuenta como leyenda.)"},
	"fariseo": {"titulo": "Un fariseo", "texto": "—Yo conozco lo que cuentan los sabios: que el profeta Yirmeyahu, avisado por Elohim antes de la caída de la ciudad, tomó la Tienda, el Arca y el altar del incienso y los escondió en una cueva del monte Nevó. Cuando alguien quiso marcar el sitio, él lo reprendió: quedará oculto hasta que Elohim reúna a su pueblo y le muestre su misericordia.\n\n(Tradición: 2 Macabeos 2:4-8.)"},
}


func _arca() -> Node3D:
	var raiz := Node3D.new()
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.98, 0.8, 0.25, 0.0)
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.metallic = 0.6
	mat.roughness = 0.3
	mat.emission_enabled = true
	mat.emission = Color(1.0, 0.8, 0.3)
	mat.emission_energy_multiplier = 0.8
	raiz.set_meta("mat", mat)
	var cofre := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(2.5, 1.5, 1.5) * A
	cofre.mesh = bm
	cofre.material_override = mat
	raiz.add_child(cofre)
	var tapa := MeshInstance3D.new()
	var tm := BoxMesh.new()
	tm.size = Vector3(2.6, 0.08, 1.6) * A
	tapa.mesh = tm
	tapa.material_override = mat
	tapa.position = Vector3(0, 0.78 * A, 0)
	raiz.add_child(tapa)
	for sz in [-1.0, 1.0]:
		var vara := MeshInstance3D.new()
		var cm := CylinderMesh.new()
		cm.top_radius = 0.03
		cm.bottom_radius = 0.03
		cm.height = 3.4 * A
		vara.mesh = cm
		vara.material_override = mat
		vara.rotation.z = PI / 2.0
		vara.position = Vector3(0, -0.3 * A, float(sz) * 0.85 * A)
		raiz.add_child(vara)
	for sx in [-1.0, 1.0]:
		# Keruv: cuerpo con dos alas extendidas hacia arriba y hacia el centro, mirando al otro
		var cuerpo := MeshInstance3D.new()
		var cb := BoxMesh.new()
		cb.size = Vector3(0.35, 0.8, 0.45) * A
		cuerpo.mesh = cb
		cuerpo.material_override = mat
		cuerpo.position = Vector3(float(sx) * 0.8 * A, 1.25 * A, 0)
		raiz.add_child(cuerpo)
		var cabeza := MeshInstance3D.new()
		var sm := SphereMesh.new()
		sm.radius = 0.17 * A
		sm.height = 0.34 * A
		cabeza.mesh = sm
		cabeza.material_override = mat
		cabeza.position = Vector3(float(sx) * 0.8 * A, 1.85 * A, 0)
		raiz.add_child(cabeza)
		for sz2 in [-1.0, 1.0]:
			var ala := MeshInstance3D.new()
			var am := BoxMesh.new()
			am.size = Vector3(0.05, 1.3, 0.6) * A
			ala.mesh = am
			ala.material_override = mat
			ala.position = Vector3(float(sx) * 0.8 * A, 1.55 * A, float(sz2) * 0.45 * A)
			ala.rotation.x = float(sz2) * -0.45
			raiz.add_child(ala)
	return raiz


## Recuerdo del Primer Templo: el Arca aparece en el Kódesh HaKodashim, la cámara se acerca y todo se desvanece.
func recuerdo_arca(cam_jugador: Camera3D, subs: Subtitulos) -> void:
	var y0: float = Y_ULAM
	for c in cortinas:
		if is_instance_valid(c):
			(c as Node3D).visible = false
	var cam := Camera3D.new()
	cam.fov = 60.0
	cam.far = 400.0
	add_child(cam)
	cam.position = Vector3(-99.0, y0 + 5.5, Z0) * A
	cam.look_at(Vector3(-153.0, y0 + 2.8, Z0) * A, Vector3.UP)
	cam.current = true
	var arca: Node3D = _arca()
	add_child(arca)
	arca.position = Vector3(-153.0, y0 + 1.5, Z0) * A
	var luz := OmniLight3D.new()
	luz.light_color = Color(1.0, 0.85, 0.5)
	luz.light_energy = 0.0
	luz.omni_range = 40.0
	add_child(luz)
	luz.position = Vector3(-148.0, y0 + 8.0, Z0) * A
	var mat: StandardMaterial3D = arca.get_meta("mat")
	var tw := create_tween().set_parallel(true)
	tw.tween_property(mat, "albedo_color:a", 0.85, 2.5)
	tw.tween_property(luz, "light_energy", 6.0, 2.5)
	tw.tween_property(cam, "position", Vector3(-124.0, y0 + 4.5, Z0) * A, 16.0)
	await subs.linea("Recuerdo", "Templo de Shlomo (el Primer Templo)", "Aron HaBrit",
		"En el Kódesh HaKodashim estaba el Arca del Pacto: 2,5 amot de largo, 1,5 de ancho y 1,5 de alto, de madera de acacia cubierta de oro (Shemot 25:10-11).", 6.0)
	await subs.linea("Recuerdo", "Templo de Shlomo (el Primer Templo)", "Kapóret · Keruvim",
		"Sobre la tapa, el kapóret, dos keruvim de oro con las alas extendidas, mirándose. Allí se manifestaba la nube de la gloria (Shemot 25:18-20; 1 Reyes 8:10-11).", 6.0)
	var tw2 := create_tween().set_parallel(true)
	tw2.tween_property(mat, "albedo_color:a", 0.0, 3.0)
	tw2.tween_property(luz, "light_energy", 0.0, 3.0)
	await subs.linea("Recuerdo", "Templo de Shlomo (el Primer Templo)", "…",
		"Ya no está aquí. El Primer Templo cayó, y el Arca no se menciona más.", 4.0)
	await get_tree().create_timer(0.5).timeout
	arca.queue_free()
	luz.queue_free()
	for c in cortinas:
		if is_instance_valid(c):
			(c as Node3D).visible = true
	if is_instance_valid(cam_jugador):
		cam_jugador.current = true
	cam.queue_free()

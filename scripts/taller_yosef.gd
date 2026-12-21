class_name TallerYosef
extends CasaYosef
## Escena del taller de carpintería: Yosef trabaja la madera y un niño llega corriendo
## a decirle que Miriam quiere hablar con él.

var nino: Node3D
var martillo: Node3D
var ik: SkeletonIK3D


func construir() -> void:
	var madera: Material = _mat(Color(0.4, 0.27, 0.14))
	var madera_clara: Material = _mat(Color(0.72, 0.56, 0.34))
	var piedra: Material = Sombreadores.piedra(Color(0.76, 0.68, 0.52))
	_caja(Vector3(8.4, 0.2, 7.4), Vector3(0, -0.1, 0), Sombreadores.tierra())
	_caja(Vector3(8.0, 3.2, 0.3), Vector3(0, 1.6, -3.0), piedra)
	_caja(Vector3(0.3, 3.2, 6.0), Vector3(-4.0, 1.6, 0), piedra)
	_caja(Vector3(0.3, 3.2, 6.0), Vector3(4.0, 1.6, 0), piedra)
	# Techo: vigas de lado a lado y tablas encima, con un dintel al frente
	for k in 9:
		var v: MeshInstance3D = _cilindro(0.1, 8.4, Vector3(0, 3.1, -2.7 + float(k) * 0.75), madera)
		v.rotation_degrees.z = 90.0
	_caja(Vector3(8.6, 0.16, 7.6), Vector3(0, 3.28, 0.1), madera_clara)
	_caja(Vector3(8.8, 0.12, 8.0), Vector3(0, 3.42, 0.1), _mat(Color(0.62, 0.5, 0.34)))
	_caja(Vector3(8.4, 0.3, 0.25), Vector3(0, 2.95, 3.0), madera)
	for px in [-3.9, 3.9]:
		_cilindro(0.14, 3.2, Vector3(px, 1.6, 3.0), madera)
	# Más herramientas: sierra, azuela, cepillos, cinceles y martillo sobre el banco
	_caja(Vector3(0.9, 0.16, 0.02), Vector3(-1.9, 1.5, -2.82), _mat(Color(0.6, 0.6, 0.64)))
	_caja(Vector3(0.12, 0.2, 0.05), Vector3(-1.4, 1.5, -2.82), madera)
	_caja(Vector3(0.06, 0.6, 0.04), Vector3(0.1, 1.7, -2.82), madera)
	_caja(Vector3(0.3, 0.1, 0.04), Vector3(0.2, 1.98, -2.82), _mat(Color(0.45, 0.45, 0.48)))
	for k5 in 4:
		_caja(Vector3(0.04, 0.28, 0.04), Vector3(1.0 + float(k5) * 0.12, 1.6, -2.82), _mat(Color(0.5, 0.5, 0.55)))
		_caja(Vector3(0.06, 0.08, 0.05), Vector3(1.0 + float(k5) * 0.12, 1.42, -2.82), madera)
	_caja(Vector3(0.35, 0.1, 0.12), Vector3(0.9, 1.0, -1.1), madera_clara)
	_caja(Vector3(0.3, 0.05, 0.1), Vector3(1.0, 1.06, -1.1), _mat(Color(0.5, 0.5, 0.55)))
	_caja(Vector3(0.28, 0.06, 0.07), Vector3(-0.9, 1.01, -1.1), _mat(Color(0.45, 0.45, 0.48)))
	_caja(Vector3(0.04, 0.2, 0.04), Vector3(-0.9, 0.95, -1.1), madera)
	# Caballete con un tablón, barril de agua, troncos y leña
	for cx in [-3.3, -2.3]:
		for sgn in [-1.0, 1.0]:
			var pata: MeshInstance3D = _caja(Vector3(0.08, 0.8, 0.08), Vector3(cx, 0.4, 0.6 + sgn * 0.2), madera)
			pata.rotation_degrees.x = sgn * 12.0
	_caja(Vector3(1.6, 0.08, 0.3), Vector3(-2.8, 0.82, 0.6), madera_clara)
	_cilindro(0.3, 0.8, Vector3(3.2, 0.4, 1.6), _mat(Color(0.35, 0.22, 0.12)))
	_cilindro(0.31, 0.06, Vector3(3.2, 0.55, 1.6), _mat(Color(0.3, 0.3, 0.32)))
	for k6 in 3:
		var tr: MeshInstance3D = _cilindro(0.16, 1.6, Vector3(3.2, 0.16 + float(k6 % 2) * 0.3, -0.4 + float(k6) * 0.34), madera)
		tr.rotation_degrees.x = 90.0
	for k7 in 5:
		_caja(Vector3(0.5, 0.1, 0.1), Vector3(-3.3, 0.06 + float(k7) * 0.1, -0.9), madera_clara)
	# Candil de aceite sobre el banco
	_cilindro(0.06, 0.08, Vector3(0.95, 1.08, -0.7), _mat(Color(0.55, 0.35, 0.2)))
	# Banco de trabajo con una tabla, y caballetes
	_caja(Vector3(2.4, 0.12, 0.9), Vector3(0.0, 0.92, -1.05), madera)
	for sx in [-1.0, 1.0]:
		_caja(Vector3(0.12, 0.9, 0.7), Vector3(sx, 0.45, -1.05), madera)
	_caja(Vector3(1.6, 0.07, 0.35), Vector3(0.0, 1.0, -0.95), madera_clara)
	# Clavos clavados en la tabla
	for k4 in 6:
		_caja(Vector3(0.02, 0.05, 0.02), Vector3(-0.6 + float(k4) * 0.24, 1.06, -0.95), _mat(Color(0.5, 0.5, 0.55)))
	# Banco de madera donde se sienta Yosef
	_caja(Vector3(1.3, 0.1, 0.42), Vector3(0.0, 0.41, -0.2), madera)
	for sx3 in [-0.5, 0.5]:
		_caja(Vector3(0.1, 0.36, 0.36), Vector3(sx3, 0.18, -0.2), madera)
	for sx2 in [-2.7, 2.6]:
		_caja(Vector3(0.1, 0.8, 0.9), Vector3(sx2, 0.4, -1.8), madera)
	_caja(Vector3(2.2, 0.08, 0.3), Vector3(-2.7, 0.84, -1.8), madera_clara)
	# Tablas apoyadas en la pared, yugo, y herramientas colgadas
	for k2 in 4:
		var t: MeshInstance3D = _caja(Vector3(0.25, 2.2, 0.05), Vector3(2.9 + float(k2) * 0.28, 1.1, -2.7), madera_clara)
		t.rotation_degrees.z = 8.0
	_caja(Vector3(1.0, 0.1, 0.1), Vector3(-2.5, 0.55, -2.3), madera)
	_caja(Vector3(0.05, 0.5, 0.05), Vector3(-2.9, 0.4, -2.3), madera)
	_caja(Vector3(0.9, 0.12, 0.05), Vector3(-1.6, 2.0, -2.82), _mat(Color(0.45, 0.45, 0.48)))
	_caja(Vector3(0.12, 0.45, 0.05), Vector3(-0.9, 1.9, -2.82), madera)
	_caja(Vector3(0.3, 0.1, 0.05), Vector3(-0.9, 2.15, -2.82), _mat(Color(0.45, 0.45, 0.48)))
	# Virutas en el suelo
	for k3 in 14:
		_caja(Vector3(0.18, 0.02, 0.1), Vector3(-1.2 + float(k3 % 7) * 0.3, 0.02, -0.4 + float(k3 / 7) * 0.5), _mat(Color(0.85, 0.7, 0.45)))
	# Luz de sol de la mañana
	luna = DirectionalLight3D.new()
	luna.rotation_degrees = Vector3(-42.0, 28.0, 0.0)
	luna.light_color = Color(1.0, 0.92, 0.78)
	luna.light_energy = 1.3
	luna.shadow_enabled = true
	add_child(luna)
	entorno = Environment.new()
	entorno.background_mode = Environment.BG_COLOR
	entorno.background_color = Color(0.55, 0.7, 0.9)
	entorno.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	entorno.ambient_light_color = Color(0.7, 0.66, 0.6)
	entorno.ambient_light_energy = 0.8
	entorno.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	var we := WorldEnvironment.new()
	we.environment = entorno
	add_child(we)
	camara = Camera3D.new()
	camara.fov = 60.0
	add_child(camara)
	camara.current = true
	camara.position = Vector3(0.9, 1.7, 5.6)
	foco = Vector3(0.5, 1.1, 0.2)
	pivote_yosef = Node3D.new()
	add_child(pivote_yosef)
	pivote_yosef.position = Vector3(0.0, 0.0, -0.445)
	yosef = Modelos.persona("Yosef", 1)
	if yosef != null:
		pivote_yosef.add_child(yosef)
	martillo = Modelos.hacer_martillo()
	add_child(martillo)
	martillo.position = Vector3(0.6, 1.07, -1.0)
	martillo.rotation = Vector3(deg_to_rad(-90.0), 0.0, deg_to_rad(90.0))
	Modelos.anim(yosef, ["Sitting_Idle", "Sitting_Idle_Loop"], 0.0)
	_cruzar_brazos()


## Yosef sentado frente a la mesa, brazos cruzados y cabeza agachada (meditando).
func _cruzar_brazos() -> void:
	await get_tree().process_frame
	await get_tree().process_frame
	if is_instance_valid(yosef):
		Modelos.pose_brazos_cruzados(yosef)


## Posiciones del martillo: arriba (listo para golpear) o abajo (con la cabeza sobre el clavo).
func _pose_martillo(arriba: bool) -> void:
	if arriba:
		martillo.position = Vector3(0.36, 1.5, -0.62)
		martillo.rotation = Vector3(deg_to_rad(-72.0), 0.0, 0.0)
	else:
		martillo.position = Vector3(0.36, 1.25, -0.734)
		martillo.rotation = Vector3(deg_to_rad(-127.0), 0.0, 0.0)


## Yosef clava clavos: el brazo sigue al martillo que sube y baja sobre la tabla.
func _martillar(secs: float) -> void:
	if ik == null and yosef != null:
		ik = Modelos.brazo_sigue(yosef, martillo)
	var t := 0.0
	while t < secs:
		var arriba := create_tween().set_parallel(true)
		arriba.tween_property(martillo, "position", Vector3(0.36, 1.5, -0.62), 0.42).set_trans(Tween.TRANS_SINE)
		arriba.tween_property(martillo, "rotation:x", deg_to_rad(-72.0), 0.42).set_trans(Tween.TRANS_SINE)
		await arriba.finished
		var golpe := create_tween().set_parallel(true)
		golpe.tween_property(martillo, "position", Vector3(0.36, 1.25, -0.734), 0.13).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		golpe.tween_property(martillo, "rotation:x", deg_to_rad(-127.0), 0.13).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		await golpe.finished
		await _esperar(0.18)
		t += 0.73


func reproducir() -> void:
	construir()
	await ui.fundir(0.0, 0.8)
	ui.aviso("Taller de Yosef · Najjara")
	await _esperar(1.0)
	await _esperar(3.4)
	_camara_a(Vector3(2.4, 1.6, 3.4), Vector3(0.4, 1.1, 0.0), 2.5)
	await _esperar(1.7)
	# Entra corriendo un niño
	nino = Modelos.persona("Nino", 7)
	if nino != null:
		add_child(nino)
		nino.position = Vector3(3.6, 0.0, 4.4)
		nino.rotation.y = 0.0
		Modelos.anim(nino, ["Sprint", "Sprint_Loop", "Jog_Fwd"], 0.0)
		var tw := create_tween()
		nino.look_at(Vector3(1.2, 0.0, 1.6), Vector3.UP)
		tw.tween_property(nino, "position", Vector3(1.2, 0.0, 1.6), 1.8)
		await tw.finished
		Modelos.anim(nino, ["Idle_Talking", "Idle_Talking_Loop", "Idle"], 0.1)
	_camara_a(Vector3(2.8, 1.5, 3.6), Vector3(0.6, 1.0, 0.8), 1.0)
	await Dialogos.decir(host, subs, "nino_1")
	# Yosef deja el martillo sobre la tabla, se levanta del banco y se vuelve hacia el niño
	var deja := create_tween().set_parallel(true)
	deja.tween_property(martillo, "position", Vector3(0.6, 1.07, -1.0), 0.6)
	deja.tween_property(martillo, "rotation", Vector3(deg_to_rad(-90.0), 0.0, deg_to_rad(90.0)), 0.6)
	await deja.finished
	Modelos.anim(yosef, ["Sitting_Exit", "Idle"], 0.1)
	await _esperar(1.2)
	Modelos.anim(yosef, ["Idle_Talking", "Idle_Talking_Loop", "Idle"], 0.2)
	var giro := create_tween()
	# El personaje mira hacia -Z con rotación 0; se gira para quedar de frente al niño
	var hacia: Vector3 = (nino.position if nino != null else Vector3(1.2, 0.0, 1.6)) - pivote_yosef.position
	giro.tween_property(pivote_yosef, "rotation:y", atan2(-hacia.x, -hacia.z), 0.6)
	await Dialogos.decir(host, subs, "nino_2")
	await Dialogos.decir(host, subs, "yosef_nino")
	if nino != null:
		Modelos.anim(nino, ["Sprint", "Sprint_Loop", "Jog_Fwd"], 0.1)
		nino.rotation.y = PI
		var tw2 := create_tween()
		tw2.tween_property(nino, "position", Vector3(1.4, 0.0, 6.0), 1.4)
	await _mover(Vector3(0.0, 0.0, 4.2), 2.6, ["Walk", "Walk_Loop"])
	await ui.fundir(1.0, 0.7)

class_name TallerYosef
extends CasaYosef
## Escena del taller de carpintería: Yosef trabaja la madera y un niño llega corriendo
## a decirle que Miriam quiere hablar con él.

var nino: Node3D


func construir() -> void:
	var madera: Material = _mat(Color(0.4, 0.27, 0.14))
	var madera_clara: Material = _mat(Color(0.72, 0.56, 0.34))
	var piedra: Material = Sombreadores.piedra(Color(0.76, 0.68, 0.52))
	_caja(Vector3(8.4, 0.2, 7.4), Vector3(0, -0.1, 0), Sombreadores.tierra())
	_caja(Vector3(8.0, 3.2, 0.3), Vector3(0, 1.6, -3.0), piedra)
	_caja(Vector3(0.3, 3.2, 6.0), Vector3(-4.0, 1.6, 0), piedra)
	_caja(Vector3(0.3, 3.2, 6.0), Vector3(4.0, 1.6, 0), piedra)
	# Techo de vigas en la parte de atrás
	for k in 5:
		var v: MeshInstance3D = _cilindro(0.1, 8.0, Vector3(0, 3.1, -2.6 + float(k) * 0.7), madera)
		v.rotation_degrees.z = 90.0
	# Banco de trabajo con una tabla, y caballetes
	_caja(Vector3(2.4, 0.12, 0.9), Vector3(0.0, 0.92, -1.0), madera)
	for sx in [-1.0, 1.0]:
		_caja(Vector3(0.12, 0.9, 0.7), Vector3(sx, 0.45, -1.0), madera)
	_caja(Vector3(1.6, 0.07, 0.35), Vector3(0.0, 1.0, -0.95), madera_clara)
	# Clavos clavados en la tabla
	for k4 in 6:
		_caja(Vector3(0.02, 0.05, 0.02), Vector3(-0.6 + float(k4) * 0.24, 1.06, -0.95), _mat(Color(0.5, 0.5, 0.55)))
	# Banco de madera donde se sienta Yosef
	_caja(Vector3(1.3, 0.1, 0.42), Vector3(0.0, 0.45, -0.1), madera)
	for sx3 in [-0.5, 0.5]:
		_caja(Vector3(0.1, 0.42, 0.36), Vector3(sx3, 0.21, -0.1), madera)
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
	pivote_yosef.position = Vector3(0.0, 0.0, 0.3)
	yosef = Modelos.persona("Yosef", 1)
	if yosef != null:
		pivote_yosef.add_child(yosef)
	Modelos.martillo(yosef)
	Modelos.anim(yosef, ["Sitting_Idle", "Sitting_Idle_Loop"], 0.0)


## Yosef martilla los clavos sobre la mesa durante unos segundos.
func _martillar(secs: float) -> void:
	var t := 0.0
	while t < secs:
		Modelos.anim(yosef, ["PickUp_Table"], 0.1)
		await _esperar(1.3)
		Modelos.anim(yosef, ["Sitting_Idle", "Sitting_Idle_Loop"], 0.1)
		await _esperar(0.35)
		t += 1.65


func reproducir() -> void:
	construir()
	await ui.fundir(0.0, 0.8)
	ui.aviso("Taller de Yosef · Najjara")
	await _esperar(1.0)
	await _martillar(3.4)
	_camara_a(Vector3(2.4, 1.6, 3.4), Vector3(0.4, 1.1, 0.0), 2.5)
	await _martillar(1.7)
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
	# Yosef deja el martillo, se levanta del banco y se vuelve hacia el niño
	Modelos.anim(yosef, ["Sitting_Exit", "Idle"], 0.1)
	await _esperar(1.2)
	Modelos.anim(yosef, ["Idle_Talking", "Idle_Talking_Loop", "Idle"], 0.2)
	var giro := create_tween()
	giro.tween_property(pivote_yosef, "rotation:y", atan2(-0.9, 1.4), 0.6)
	await Dialogos.decir(host, subs, "nino_2")
	await Dialogos.decir(host, subs, "yosef_nino")
	if nino != null:
		Modelos.anim(nino, ["Sprint", "Sprint_Loop", "Jog_Fwd"], 0.1)
		nino.rotation.y = PI
		var tw2 := create_tween()
		tw2.tween_property(nino, "position", Vector3(1.4, 0.0, 6.0), 1.4)
	await _mover(Vector3(0.0, 0.0, 4.2), 2.6, ["Walk", "Walk_Loop"])
	await ui.fundir(1.0, 0.7)

class_name CasaYosef
extends Node3D
## Escena animada dentro de la casa de Yosef: ora, come, duerme en su cama de piedra
## y de madrugada Gavriel le trae el mensaje sobre el Mashíaj.

var camara: Camera3D
var foco := Vector3(0.0, 1.2, 0.0)
var yosef: Node3D
var pivote_yosef: Node3D
var gavriel: Node3D
var luna: DirectionalLight3D
var lampara: OmniLight3D
var ventana: MeshInstance3D
var entorno: Environment
var ui: Interfaz
var subs: Subtitulos
var host: Node


func _process(_d: float) -> void:
	if camara != null:
		camara.look_at(foco, Vector3.UP)


func _mat(c: Color, em: float = 0.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.roughness = 0.9
	if em > 0.0:
		m.emission_enabled = true
		m.emission = c
		m.emission_energy_multiplier = em
	return m


func _caja(tam: Vector3, pos: Vector3, mat: Material) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = tam
	mi.mesh = bm
	mi.material_override = mat
	mi.position = pos
	add_child(mi)
	return mi


func _cilindro(r: float, h: float, pos: Vector3, mat: Material) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = r
	cm.bottom_radius = r
	cm.height = h
	cm.radial_segments = 12
	mi.mesh = cm
	mi.material_override = mat
	mi.position = pos
	add_child(mi)
	return mi


func construir() -> void:
	var piedra: Material = Sombreadores.piedra(Color(0.74, 0.66, 0.5))
	var madera: Material = _mat(Color(0.32, 0.2, 0.1))
	# Cuarto de 6 x 5 metros: suelo, cuatro muros (la puerta da al sur) y vigas
	_caja(Vector3(6.4, 0.2, 5.4), Vector3(0, -0.1, 0), Sombreadores.tierra())
	_caja(Vector3(6.4, 3.0, 0.3), Vector3(0, 1.5, -2.65), piedra)
	_caja(Vector3(0.3, 3.0, 5.4), Vector3(-3.15, 1.5, 0), piedra)
	_caja(Vector3(0.3, 3.0, 5.4), Vector3(3.15, 1.5, 0), piedra)
	_caja(Vector3(2.6, 3.0, 0.3), Vector3(-2.2, 1.5, 2.65), piedra)
	_caja(Vector3(2.6, 3.0, 0.3), Vector3(2.2, 1.5, 2.65), piedra)
	_caja(Vector3(1.8, 0.8, 0.3), Vector3(0, 2.6, 2.65), piedra)
	for k in 4:
		var v: MeshInstance3D = _cilindro(0.11, 6.2, Vector3(0, 2.9, -2.0 + float(k) * 1.4), madera)
		v.rotation_degrees.z = 90.0
	# Cama de piedra con una sábana de lino
	_caja(Vector3(1.1, 0.5, 2.3), Vector3(-2.3, 0.25, -0.7), piedra)
	_caja(Vector3(0.95, 0.09, 2.1), Vector3(-2.3, 0.545, -0.7), _mat(Color(0.88, 0.84, 0.74)))
	_caja(Vector3(0.7, 0.12, 0.4), Vector3(-2.3, 0.64, 0.25), _mat(Color(0.8, 0.74, 0.62)))
	# Mesa con pan, jarra y copa; banco
	_caja(Vector3(1.7, 0.08, 0.85), Vector3(1.6, 0.78, -1.5), madera)
	for sx in [-0.75, 0.75]:
		for sz in [-0.3, 0.3]:
			_caja(Vector3(0.08, 0.76, 0.08), Vector3(1.6 + sx, 0.38, -1.5 + sz), madera)
	_caja(Vector3(1.0, 0.45, 0.4), Vector3(1.6, 0.225, -0.5), madera)
	_cilindro(0.2, 0.06, Vector3(1.35, 0.85, -1.5), _mat(Color(0.7, 0.5, 0.25)))
	_cilindro(0.2, 0.06, Vector3(1.55, 0.89, -1.45), _mat(Color(0.72, 0.52, 0.27)))
	_cilindro(0.13, 0.32, Vector3(1.95, 1.0, -1.65), _mat(Color(0.55, 0.3, 0.18)))
	_cilindro(0.07, 0.12, Vector3(1.8, 0.88, -1.35), _mat(Color(0.5, 0.28, 0.16)))
	# Lámpara de aceite
	_cilindro(0.06, 0.08, Vector3(1.2, 0.86, -1.7), _mat(Color(0.6, 0.35, 0.15)))
	var llama: MeshInstance3D = _caja(Vector3(0.05, 0.08, 0.05), Vector3(1.2, 0.93, -1.7), _mat(Color(1.0, 0.8, 0.4), 4.0))
	llama.name = "Llama"
	lampara = OmniLight3D.new()
	lampara.light_color = Color(1.0, 0.72, 0.4)
	lampara.light_energy = 1.8
	lampara.omni_range = 7.0
	lampara.shadow_enabled = true
	lampara.position = Vector3(1.2, 1.1, -1.5)
	add_child(lampara)
	# Ventana en el muro del fondo
	ventana = _caja(Vector3(0.9, 0.8, 0.05), Vector3(-0.2, 1.9, -2.48), _mat(Color(0.2, 0.3, 0.55), 1.2))
	# Luz de luna que entra por la ventana
	luna = DirectionalLight3D.new()
	luna.rotation_degrees = Vector3(-35.0, 20.0, 0.0)
	luna.light_color = Color(0.55, 0.65, 1.0)
	luna.light_energy = 0.15
	add_child(luna)
	entorno = Environment.new()
	entorno.background_mode = Environment.BG_COLOR
	entorno.background_color = Color(0.02, 0.02, 0.05)
	entorno.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	entorno.ambient_light_color = Color(0.3, 0.3, 0.45)
	entorno.ambient_light_energy = 0.45
	entorno.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	var we := WorldEnvironment.new()
	we.environment = entorno
	add_child(we)
	camara = Camera3D.new()
	camara.fov = 62.0
	add_child(camara)
	camara.current = true
	camara.position = Vector3(2.4, 1.7, 2.2)
	foco = Vector3(0.0, 1.1, 1.6)
	# Yosef
	pivote_yosef = Node3D.new()
	add_child(pivote_yosef)
	pivote_yosef.position = Vector3(0.0, 0.0, 2.9)
	yosef = Modelos.persona("Yosef", 1)
	if yosef != null:
		pivote_yosef.add_child(yosef)


func _mover(destino: Vector3, secs: float, anim: Array) -> void:
	var d: Vector3 = destino - pivote_yosef.position
	if d.length() > 0.05:
		pivote_yosef.rotation.y = atan2(-d.x, -d.z)
	Modelos.anim(yosef, anim, 0.15)
	var tw := create_tween()
	tw.tween_property(pivote_yosef, "position", destino, secs)
	await tw.finished


func _camara_a(pos: Vector3, mira: Vector3, secs: float) -> void:
	var tw := create_tween().set_parallel(true)
	tw.tween_property(camara, "position", pos, secs).set_trans(Tween.TRANS_SINE)
	tw.tween_property(self, "foco", mira, secs).set_trans(Tween.TRANS_SINE)


func _esperar(secs: float) -> void:
	await get_tree().create_timer(secs).timeout


func reproducir() -> void:
	construir()
	await ui.fundir(0.0, 0.8)
	ui.aviso("Beta d'Yosef · La casa de Yosef")
	# 1. Entra a su casa y ora
	_camara_a(Vector3(2.6, 1.7, 2.0), Vector3(0.0, 1.1, 0.8), 0.1)
	await _mover(Vector3(0.0, 0.0, 0.6), 2.6, ["Walk", "Walk_Loop"])
	Modelos.anim(yosef, ["Idle", "Idle_Loop"], 0.2)
	await _esperar(0.6)
	Modelos.anim(yosef, ["Spell_Simple_Enter"], 0.2)
	_camara_a(Vector3(1.9, 1.5, 2.2), Vector3(0.0, 1.35, 0.6), 1.8)
	await _esperar(1.0)
	Modelos.anim(yosef, ["Spell_Simple_Idle", "Spell_Simple_Idle_Loop"], 0.2)
	await Dialogos.decir(host, subs, "yosef_shema")
	await Dialogos.decir(host, subs, "yosef_oracion")
	Modelos.anim(yosef, ["Spell_Simple_Exit", "Idle"], 0.2)
	await _esperar(1.0)
	# 2. Se sienta a la mesa, bendice el pan, come y bebe
	_camara_a(Vector3(0.6, 1.6, 1.8), Vector3(1.5, 0.9, -0.8), 2.0)
	await _mover(Vector3(1.6, 0.0, -0.745), 2.0, ["Walk", "Walk_Loop"])
	pivote_yosef.rotation.y = 0.0
	Modelos.anim(yosef, ["Sitting_Enter"], 0.1)
	await _esperar(1.4)
	Modelos.anim(yosef, ["Sitting_Idle", "Sitting_Idle_Loop"], 0.2)
	await Dialogos.decir(host, subs, "yosef_pan")
	ui.aviso("Yosef ajal lajma · Yosef come pan y bebe vino")
	Modelos.anim(yosef, ["PickUp_Table"], 0.2)
	await _esperar(2.6)
	Modelos.anim(yosef, ["Sitting_Idle", "Sitting_Idle_Loop"], 0.2)
	await _esperar(1.5)
	Modelos.anim(yosef, ["Sitting_Exit", "Idle"], 0.1)
	await _esperar(1.3)
	# 3. Se acuesta en la cama de piedra
	_camara_a(Vector3(-0.6, 1.6, 2.0), Vector3(-2.3, 0.8, -0.7), 2.0)
	await _mover(Vector3(-1.4, 0.0, 0.3), 2.0, ["Walk", "Walk_Loop"])
	await ui.fundir(1.0, 0.7)
	pivote_yosef.position = Vector3(-2.3, 0.78, -1.6)
	pivote_yosef.rotation = Vector3(deg_to_rad(90.0), 0.0, 0.0)
	Modelos.anim(yosef, ["Idle", "Idle_Loop"], 0.0)
	lampara.light_energy = 0.0
	var llama: Node = find_child("Llama", true, false)
	if llama != null:
		(llama as Node3D).visible = false
	_camara_a(Vector3(-0.7, 2.3, 1.4), Vector3(-2.3, 0.6, -0.7), 0.1)
	await ui.fundir(0.0, 0.9)
	ui.aviso("Yosef damej · Yosef duerme...")
	await _esperar(3.0)
	# 4. Madrugada: la luz de la ventana cambia y llega Gavriel
	ui.aviso("Tsafra · Madrugada")
	var tw := create_tween().set_parallel(true)
	tw.tween_property(luna, "light_energy", 0.5, 3.0)
	tw.tween_property(entorno, "ambient_light_energy", 0.8, 3.0)
	await _esperar(3.2)
	gavriel = Modelos.persona("Gavriel", 3)
	if gavriel != null:
		add_child(gavriel)
		gavriel.position = Vector3(-0.9, 0.0, 0.1)
		gavriel.look_at(Vector3(-2.3, 0.0, -0.7), Vector3.UP)
		Modelos.anim(gavriel, ["Idle_Talking", "Idle_Talking_Loop", "Idle"], 0.0)
	entorno.ambient_light_energy = 3.0
	var tw2 := create_tween()
	tw2.tween_property(entorno, "ambient_light_energy", 0.9, 1.6)
	_camara_a(Vector3(0.7, 1.7, 1.6), Vector3(-1.6, 1.0, -0.3), 2.0)
	await _esperar(1.6)
	Modelos.alas_cara(gavriel, true, 0.0)
	await _esperar(1.4)
	Modelos.alas_cara(gavriel, false, 1.4)
	await _esperar(1.2)
	await Dialogos.decir(host, subs, "gavriel_1")
	await Dialogos.decir(host, subs, "gavriel_2")
	await Dialogos.decir(host, subs, "gavriel_3")
	Modelos.alas_cara(gavriel, true, 1.2)
	await _esperar(1.4)
	await ui.fundir(1.0, 1.2)

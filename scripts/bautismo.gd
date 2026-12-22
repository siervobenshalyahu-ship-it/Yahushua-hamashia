class_name Bautismo
extends Presentacion
## Capítulo 7: Yojanán en el Jordán y el bautismo de Yahushua.
## Fuentes: Mateo 3:1-17, Marcos 1:1-11, Lucas 3:1-22, Juan 1:19-34; Marcos 6:3 y Lucas 3:23 (el carpintero de unos treinta años);
## Isaías 40:3; Josefo, Antigüedades 18.116-119 (Yojanán el Bautista) y la Regla de la Comunidad de Qumrán 8:13-14 (contexto histórico).

const RUTAS_JORDAN := [
	{"nombre": "Por el valle del Jordán", "desc": "bajando desde Galilea junto al río: palmeras, caravanas y algunos ladrones.",
		"largo": 240.0, "suelo": Color(0.78, 0.68, 0.46), "arboles": "palmas", "rocas": 6, "muertos": 1, "buitres": 1,
		"mapa": [Vector2(0.5, 0.1), Vector2(0.52, 0.3), Vector2(0.54, 0.5), Vector2(0.56, 0.7), Vector2(0.58, 0.88)],
		"eventos": [{"x": 70.0, "tipo": "perros", "n": 2}, {"x": 140.0, "tipo": "ladrones", "n": 2}, {"x": 200.0, "tipo": "soldados", "n": 2}]},
	{"nombre": "Por los montes de Gilead", "desc": "el camino del otro lado del río: solitario, con lobos y chacales, pero sin patrullas.",
		"largo": 280.0, "suelo": Color(0.7, 0.62, 0.42), "arboles": "rocas", "rocas": 12, "muertos": 3, "buitres": 3,
		"mapa": [Vector2(0.5, 0.1), Vector2(0.62, 0.3), Vector2(0.66, 0.5), Vector2(0.62, 0.7), Vector2(0.58, 0.88)],
		"eventos": [{"x": 60.0, "tipo": "chacales", "n": 3}, {"x": 130.0, "tipo": "lobos", "n": 2}, {"x": 210.0, "tipo": "cobras", "n": 3}]},
]

var RIO := Vector3(300.0, 0.0, 0.0)
var yojanan: Node3D
var mesias: Node3D
var agua: MeshInstance3D
var haz: MeshInstance3D


func armar() -> void:
	super.armar()
	escala_ruta = 0.5
	# El río Jordán: orilla de arena, agua baja, cañas y palmeras
	var arena: Material = _mat(Color(0.82, 0.72, 0.5))
	var verde: Material = _mat(Color(0.3, 0.42, 0.2))
	_caja(Vector3(60.0, 0.4, 40.0), RIO + Vector3(0, -0.25, 0), arena)
	var ma := StandardMaterial3D.new()
	ma.albedo_color = Color(0.25, 0.45, 0.5, 0.78)
	ma.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	ma.roughness = 0.1
	agua = _caja(Vector3(30.0, 1.2, 12.0), RIO + Vector3(0, -0.35, -3.0), ma)
	for k in 14:
		var c: MeshInstance3D = _cilindro(0.03, 2.2, RIO + Vector3(-14.0 + float(k) * 2.1, 1.0, -10.5), verde)
		c.rotation_degrees.z = (float(k % 3) - 1.0) * 6.0
	for k2 in 4:
		var pal: Node3D = Palmas.crear(5.5, k2 + 3, 0.4)
		if pal != null:
			add_child(pal)
			pal.position = RIO + Vector3(-12.0 + float(k2) * 8.0, 0, -13.0)
	haz = MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = 0.6
	cm.bottom_radius = 2.0
	cm.height = 14.0
	haz.mesh = cm
	var mh := StandardMaterial3D.new()
	mh.albedo_color = Color(1.0, 0.95, 0.7, 0.35)
	mh.emission_enabled = true
	mh.emission = Color(1.0, 0.92, 0.6)
	mh.emission_energy_multiplier = 1.4
	mh.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mh.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	haz.material_override = mh
	haz.visible = false
	add_child(haz)
	haz.position = RIO + Vector3(0, 7.0, -3.0)


func reproducir() -> void:
	armar()
	bebe.visible = false
	await ui.fundir(1.0, 0.01)
	await Dialogos.cuento(host, ui, "bt_narr_1", "Natzrat · Los años de trabajo")
	yos = _p("Yosef", CASA + Vector3(0.0, 0, 1.0), 1, ["Idle", "Idle_Loop"], CASA + Vector3(0, 0, 4.0))
	mir = _p("Miriam", CASA + Vector3(-1.6, 0, 1.0), 5, ["Idle", "Idle_Loop"], CASA + Vector3(0, 0, 4.0))
	yos.visible = false
	mir.visible = false
	await Dialogos.cuento(host, ui, "bt_narr_2", "El desierto de Yehudá · Yojanán", "Ir al Jordán")
	# 1. El viaje de Natzrat al Jordán
	var camino: String = await _viaje("Hacia el Jordán", RUTAS_JORDAN, "Yosef")
	camara.current = true
	await ui.fundir(1.0, 0.6)
	# 2. Yojanán predica a la orilla del río
	mesias = _p("Yahushua", RIO + Vector3(-6.0, 0, 6.0), 9, ["Idle", "Idle_Loop"], RIO + Vector3(0, 0, 0))
	yojanan = _p("Aldeano", RIO + Vector3(1.0, -0.2, -0.5), 41, ["Idle_Talking", "Idle_Talking_Loop", "Idle"], RIO + Vector3(-3.0, 0, 6.0))
	if yojanan != null:
		# Manto de pelo de camello y cinto de cuero (Mateo 3:4)
		var manto := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = Vector3(0.7, 0.9, 0.4)
		manto.mesh = bm
		manto.material_override = _mat(Color(0.42, 0.3, 0.18))
		yojanan.add_child(manto)
		manto.position = Vector3(0, 1.2, 0)
	for k in 7:
		var g: Node3D = _p("Aldeano", RIO + Vector3(-9.0 + float(k) * 1.5, 0, 7.0 + float(k % 2) * 1.5), 50 + k, ["Idle", "Idle_Loop"], RIO + Vector3(1.0, 0, -0.5))
		if g != null and k % 3 == 0:
			Modelos.anim(g, ["Sitting_Idle", "Sitting_Idle_Loop", "Idle"], 0.0)
	_camara_a(RIO + Vector3(-5.0, 1.8, 11.0), RIO + Vector3(1.0, 1.0, -0.5), 0.1)
	await ui.fundir(0.0, 0.8)
	ui.aviso("Capítulo 7 · El bautismo · " + camino)
	await Dialogos.decir(host, subs, "bt_yojanan_1")
	await Dialogos.decir(host, subs, "bt_yojanan_2")
	await Dialogos.cuento(host, ui, "bt_narr_3", "El Jordán · Contexto", "Continuar")
	# 3. Yahushua se acerca
	_ir(mesias, RIO + Vector3(-1.5, 0, 1.5), 3.0, ["Walk", "Walk_Loop"])
	_camara_a(RIO + Vector3(-1.0, 1.7, 7.0), RIO + Vector3(0.0, 1.0, 0.0), 2.0)
	await _esperar(3.2)
	Modelos.anim(mesias, ["Idle", "Idle_Loop"], 0.2)
	await Dialogos.decir(host, subs, "bt_yojanan_3")
	await Dialogos.decir(host, subs, "bt_yojanan_4")
	await Dialogos.decir(host, subs, "bt_yahushua_1")
	# 4. Entran al agua y es sumergido
	_ir(mesias, RIO + Vector3(0.0, -0.2, -0.2), 1.8, ["Walk", "Walk_Loop"])
	await _esperar(2.0)
	mesias.look_at(RIO + Vector3(0, -0.2, 8.0), Vector3.UP)
	_camara_a(RIO + Vector3(3.0, 1.4, 5.0), RIO + Vector3(0.0, 0.5, -0.2), 1.0)
	var tw := create_tween()
	tw.tween_property(mesias, "position:y", -1.0, 0.9).set_trans(Tween.TRANS_SINE)
	tw.tween_interval(0.8)
	tw.tween_property(mesias, "position:y", -0.2, 0.9).set_trans(Tween.TRANS_SINE)
	await tw.finished
	# 5. Los cielos se abren, el Espíritu como paloma y la voz (Mateo 3:16-17)
	haz.visible = true
	entorno.ambient_light_energy = 1.1
	var pal: Paloma3D = Paloma3D.poner(self, RIO + Vector3(0, 9.0, -1.0), 1, false, 1.4)
	if pal != null:
		var tp := create_tween()
		tp.tween_property(pal, "position", RIO + Vector3(0, 2.4, -0.4), 3.0).set_trans(Tween.TRANS_SINE)
	_camara_a(RIO + Vector3(2.0, 1.6, 6.0), RIO + Vector3(0.0, 3.0, -0.4), 2.5)
	await _esperar(3.0)
	await Dialogos.decir(host, subs, "bt_voz")
	ui.aviso("Bautizado en el Jordán · Poder de fe +25%")
	_sumar_fe(25.0)
	await _esperar(1.5)
	await ui.fundir(1.0, 1.2)

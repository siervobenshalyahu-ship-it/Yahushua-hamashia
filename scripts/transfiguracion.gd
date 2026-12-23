class_name Transfiguracion
extends Presentacion
## Capítulo 14: el Pan de Vida (Kefar Najum), la confesión de Kefa en Cesarea de Filipo y la Transfiguración.
## Fuentes: Juan 6:22-71; Mateo 16:13-20; Mateo 17:1-9 (Marcos 9:2-10; Lucas 9:28-36; 2 Pedro 1:16-18);
## Éxodo 16 y Salmo 78:24 (el maná); Éxodo 34:29-35 (el rostro de Moshé); Deuteronomio 18:15; Malaquías 3:23.
## Contexto: Midrash Kohelet Rabá 1:9 («como el primer redentor hizo descender el maná, así lo hará el último redentor»);
## Josefo, Guerra 2.168 y Antigüedades 18.28 (Felipe fundó Cesarea de Filipo junto a la gruta de Pan, las «puertas del Sheol»).

var SIN := Vector3(900.0, 0.0, 0.0)
var CES := Vector3(900.0, 0.0, -300.0)
var MTE := Vector3(900.0, 0.0, -600.0)
var mesias: Node3D
var gente: Array = []
var luz: OmniLight3D
var aura: MeshInstance3D


func armar() -> void:
	super.armar()
	var piedra: Material = _mat(Color(0.82, 0.76, 0.62))
	var basalto: Material = _mat(Color(0.25, 0.24, 0.23))
	# Sinagoga de basalto negro y piedra caliza de Kefar Najum
	_caja(Vector3(22.0, 0.3, 18.0), SIN + Vector3(0, -0.15, 0), _mat(Color(0.55, 0.52, 0.47)))
	for sx in [-8.0, 8.0]:
		for sz in [-6.0, 0.0, 6.0]:
			_cilindro(0.35, 5.0, SIN + Vector3(sx, 2.5, sz), piedra)
	_caja(Vector3(22.0, 0.4, 18.0), SIN + Vector3(0, 5.2, 0), basalto)
	for sx2 in [-1.0, 1.0]:
		_caja(Vector3(0.6, 0.5, 14.0), SIN + Vector3(sx2 * 9.0, 0.25, 0), piedra)
	# Cesarea de Filipo: muro de roca con la gruta oscura y un templo blanco
	_caja(Vector3(70.0, 0.3, 50.0), CES + Vector3(0, -0.15, 0), _mat(Color(0.5, 0.48, 0.4)))
	_caja(Vector3(50.0, 22.0, 4.0), CES + Vector3(0, 11.0, -14.0), _mat(Color(0.56, 0.5, 0.42)))
	_caja(Vector3(7.0, 8.0, 0.6), CES + Vector3(0, 4.0, -11.8), _mat(Color(0.02, 0.02, 0.02)), false)
	_caja(Vector3(14.0, 0.5, 8.0), CES + Vector3(-18.0, 0.25, -6.0), piedra)
	for k in 4:
		_cilindro(0.45, 5.0, CES + Vector3(-23.0 + float(k) * 3.0, 3.0, -9.0), _mat(Color(0.95, 0.93, 0.88)))
	_caja(Vector3(14.0, 0.7, 4.0), CES + Vector3(-18.0, 5.8, -9.0), _mat(Color(0.95, 0.93, 0.88)))
	# El monte alto (el Hermón)
	var cm := CylinderMesh.new()
	cm.top_radius = 9.0
	cm.bottom_radius = 38.0
	cm.height = 14.0
	cm.radial_segments = 10
	var monte := MeshInstance3D.new()
	monte.mesh = cm
	monte.material_override = _mat(Color(0.62, 0.6, 0.55))
	add_child(monte)
	monte.position = MTE + Vector3(0, 7.0, 0)


func _brillo(nodo: Node3D, energia: float) -> void:
	luz = OmniLight3D.new()
	luz.light_color = Color(1.0, 0.98, 0.9)
	luz.omni_range = 18.0
	luz.light_energy = 0.0
	nodo.add_child(luz)
	luz.position = Vector3(0, 1.2, 0.6)
	aura = MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = 1.3
	sm.height = 2.8
	aura.mesh = sm
	var mt := StandardMaterial3D.new()
	mt.albedo_color = Color(1, 1, 0.92, 0.0)
	mt.emission_enabled = true
	mt.emission = Color(1, 0.98, 0.85)
	mt.emission_energy_multiplier = 1.4
	mt.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mt.cull_mode = BaseMaterial3D.CULL_DISABLED
	aura.material_override = mt
	aura.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	nodo.add_child(aura)
	aura.position = Vector3(0, 0.95, 0)
	var tw := create_tween().set_parallel(true)
	tw.tween_property(luz, "light_energy", energia, 2.5)
	tw.tween_property(mt, "albedo_color:a", 0.38, 2.5)


func reproducir() -> void:
	armar()
	bebe.visible = false
	await ui.fundir(1.0, 0.01)
	await Dialogos.cuento(host, ui, "tf_narr_ctx", "Contexto · El maná y el último redentor", "Continuar")
	# 1. La sinagoga de Kefar Najum: el Pan de Vida
	mesias = _p("Yahushua", SIN + Vector3(0, 0.5, -4.2), 9, ["Idle_Talking", "Idle"], SIN + Vector3(0, 0.5, 6.0))
	for k in 8:
		var lado: float = -1.0 if k % 2 == 0 else 1.0
		var g: Node3D = _p("Aldeano" if k % 3 != 0 else "Aldeana", SIN + Vector3(lado * (6.0 + float(k / 2) * 0.9), 0.5, -3.0 + float(k / 2) * 2.2), 270 + k, ["Sitting_Idle", "Idle"], SIN + Vector3(0, 0.5, -4.2))
		gente.append(g)
	var shimon_: Node3D = _p("Aldeano", SIN + Vector3(2.0, 0.5, -1.0), 280, ["Idle"], mesias.position)
	gente.append(shimon_)
	_camara_a(SIN + Vector3(0.0, 1.9, 7.5), SIN + Vector3(0.0, 1.1, -5.0), 0.1)
	await ui.fundir(0.0, 0.8)
	ui.aviso("Capítulo 14 · Kefar Najum")
	await Dialogos.cuento(host, ui, "tf_narr_1", "Juan 6 · En la sinagoga", "Escuchar")
	await Dialogos.decir(host, subs, "tf_pan_1")
	await Dialogos.decir(host, subs, "tf_pueblo")
	await Dialogos.decir(host, subs, "tf_pan_2")
	ui.aviso("Muchos de sus discípulos se volvieron atrás")
	for k2 in 6:
		var n: Node3D = gente[k2] as Node3D
		Modelos.anim(n, ["Walk", "Idle"], 0.2)
		n.look_at(SIN + Vector3(0, 0.5, 14.0), Vector3.UP)
		create_tween().tween_property(n, "position", SIN + Vector3(float(k2 - 3) * 2.0, 0.5, 14.0), 3.0)
	await _esperar(3.2)
	await Dialogos.decir(host, subs, "tf_pan_3")
	await Dialogos.decir(host, subs, "tf_shimon_1")
	ui.aviso("Palabras de vida eterna · Poder de fe +15%")
	_sumar_fe(15.0)
	# 2. Cesarea de Filipo
	await ui.fundir(1.0, 0.8)
	for q in gente:
		if is_instance_valid(q):
			(q as Node3D).queue_free()
	gente.clear()
	mesias.position = CES + Vector3(0, 0.5, 6.0)
	mesias.look_at(CES + Vector3(0, 0.5, 14.0), Vector3.UP)
	Modelos.anim(mesias, ["Idle"], 0.2)
	var kefa: Node3D = _p("Aldeano", CES + Vector3(2.4, 0.5, 9.0), 281, ["Idle"], mesias.position)
	var yaakov: Node3D = _p("Aldeano", CES + Vector3(-2.4, 0.5, 9.0), 282, ["Idle"], mesias.position)
	var yojanan: Node3D = _p("Aldeano", CES + Vector3(0.0, 0.5, 11.0), 283, ["Idle"], mesias.position)
	gente = [kefa, yaakov, yojanan]
	_camara_a(CES + Vector3(8.0, 2.4, 20.0), CES + Vector3(0.0, 4.0, -8.0), 0.1)
	await ui.fundir(0.0, 0.8)
	await Dialogos.cuento(host, ui, "tf_narr_2", "Mateo 16 · Cesarea de Filipo", "Continuar")
	_camara_a(CES + Vector3(1.0, 1.8, 14.5), CES + Vector3(0.0, 1.2, 6.0), 0.1)
	await Dialogos.decir(host, subs, "tf_yahushua_1")
	await Dialogos.decir(host, subs, "tf_yaakov")
	await Dialogos.decir(host, subs, "tf_yahushua_2")
	await Dialogos.decir(host, subs, "tf_kefa")
	await Dialogos.decir(host, subs, "tf_yahushua_3")
	ui.aviso("«Tú eres el Mashíaj» · Poder de fe +20%")
	_sumar_fe(20.0)
	# 3. La Transfiguración
	await ui.fundir(1.0, 0.8)
	for q2 in gente:
		if is_instance_valid(q2):
			(q2 as Node3D).queue_free()
	gente.clear()
	var cima: Vector3 = MTE + Vector3(0, 14.0, 0)
	mesias.position = cima + Vector3(0, 0, 0)
	mesias.look_at(cima + Vector3(0, 0, 10.0), Vector3.UP)
	var k3: Node3D = _p("Aldeano", cima + Vector3(2.8, 0, 6.0), 281, ["Idle"], mesias.position)
	var y3: Node3D = _p("Aldeano", cima + Vector3(0.0, 0, 7.0), 282, ["Idle"], mesias.position)
	var j3: Node3D = _p("Aldeano", cima + Vector3(-2.8, 0, 6.0), 283, ["Idle"], mesias.position)
	gente = [k3, y3, j3]
	_camara_a(cima + Vector3(0.0, 2.0, 12.0), cima + Vector3(0.0, 1.3, 0.0), 0.1)
	await ui.fundir(0.0, 0.8)
	await Dialogos.cuento(host, ui, "tf_narr_3", "Mateo 17 · El monte alto", "Mirar")
	_brillo(mesias, 3.2)
	ui.aviso("Su rostro resplandeció como el sol")
	await _esperar(3.0)
	var moshe: Node3D = _p("Yosef", cima + Vector3(-2.6, 0, -0.4), 290, ["Idle"], cima + Vector3(0, 0, 10.0))
	var eliyahu: Node3D = _p("Aldeano", cima + Vector3(2.6, 0, -0.4), 291, ["Idle"], cima + Vector3(0, 0, 10.0))
	for fig in [moshe, eliyahu]:
		var l2 := OmniLight3D.new()
		l2.light_color = Color(0.9, 0.95, 1.0)
		l2.omni_range = 9.0
		l2.light_energy = 1.6
		(fig as Node3D).add_child(l2)
		l2.position = Vector3(0, 1.3, 0.5)
	gente.append(moshe)
	gente.append(eliyahu)
	ui.aviso("Moshé y Eliyahu hablaban con él")
	await Dialogos.decir(host, subs, "tf_kefa_2")
	await Dialogos.decir(host, subs, "tf_voz")
	for d in [k3, y3, j3]:
		var caida := create_tween()
		caida.tween_property(d, "rotation_degrees:x", -80.0, 0.8)
	ui.aviso("Los discípulos cayeron sobre sus rostros")
	await _esperar(2.0)
	await Dialogos.decir(host, subs, "tf_yahushua_4")
	if is_instance_valid(moshe):
		moshe.queue_free()
	if is_instance_valid(eliyahu):
		eliyahu.queue_free()
	if luz != null:
		create_tween().tween_property(luz, "light_energy", 0.0, 1.5)
	if aura != null and is_instance_valid(aura):
		aura.visible = false
	for d2 in [k3, y3, j3]:
		create_tween().tween_property(d2, "rotation_degrees:x", 0.0, 0.8)
	ui.aviso("Solo vieron a Yahushua · Poder de fe +25%")
	_sumar_fe(25.0)
	await Dialogos.decir(host, subs, "tf_yahushua_5")
	await ui.fundir(1.0, 1.0)

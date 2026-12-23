class_name Cena
extends Presentacion
## Capítulo 17: la unción en Betania, el tributo al César y el gran mandamiento en el Templo, y la Última Cena (Séder de Pésaj).
## Fuentes: Juan 12:1-8; Mateo 26:6-13; Mateo 22:15-22 y 34-40; Lucas 22:7-20; Juan 13:1-30; Mateo 26:26-29; Jeremías 31:31;
## Éxodo 12 (Pésaj); Salmos 113-118 (el Halel). Contexto: Mishná, Pesajim 10 (el orden del Séder, las cuatro copas, «en cada
## generación cada uno debe verse como si él mismo hubiera salido de Egipto»); Qumrán, Regla de la Comunidad 6:4-6 (bendición
## del pan y del vino); Mekilta de Rabí Yishmael, Nezikín 1 (un esclavo hebreo no lava los pies de su amo); Sifrá, Kedoshim 4:12
## (Rabí Akiva: «amarás a tu prójimo» es el gran principio de la Torá); Josefo, Guerra 2.118 (el denario y el tributo a Roma).

var BTA := Vector3(1800.0, 0.0, 0.0)
var TMP := Vector3(1800.0, 0.0, -300.0)
var SAL := Vector3(1800.0, 0.0, -600.0)
var mesias: Node3D
var gente: Array = []


func armar() -> void:
	super.armar()
	var tierra: Material = _mat(Color(0.7, 0.6, 0.45))
	var piedra: Material = _mat(Color(0.86, 0.8, 0.66))
	var madera: Material = _mat(Color(0.4, 0.27, 0.14))
	# Casa de Betania: patio con mesa baja
	_caja(Vector3(30.0, 0.3, 30.0), BTA + Vector3(0, -0.15, 0), tierra)
	_caja(Vector3(3.6, 0.5, 1.4), BTA + Vector3(0, 0.25, -1.0), madera)
	_cilindro(0.16, 0.3, BTA + Vector3(0.6, 0.65, -1.0), _mat(Color(0.95, 0.92, 0.85)))
	# Atrio del Templo
	_caja(Vector3(50.0, 0.4, 40.0), TMP + Vector3(0, -0.2, 0), piedra)
	for k in 6:
		_cilindro(0.55, 8.0, TMP + Vector3(-17.5 + float(k) * 7.0, 4.0, -16.0), _mat(Color(0.95, 0.93, 0.88)))
	_caja(Vector3(40.0, 1.0, 3.0), TMP + Vector3(0, 8.5, -16.0), _mat(Color(0.95, 0.93, 0.88)))
	_caja(Vector3(1.4, 0.8, 1.0), TMP + Vector3(0, 0.4, 6.0), madera)
	var moneda := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = 0.1
	cm.bottom_radius = 0.1
	cm.height = 0.02
	moneda.mesh = cm
	moneda.material_override = _mat(Color(0.85, 0.82, 0.78))
	add_child(moneda)
	moneda.position = TMP + Vector3(0, 0.83, 6.0)
	# Aposento alto: salón de piedra con mesa baja en U y lámparas
	_caja(Vector3(26.0, 0.3, 22.0), SAL + Vector3(0, -0.15, 0), _mat(Color(0.72, 0.66, 0.52)))
	for sx in [-13.0, 13.0]:
		_caja(Vector3(0.6, 5.0, 22.0), SAL + Vector3(sx, 2.5, 0), piedra)
	_caja(Vector3(26.6, 5.0, 0.6), SAL + Vector3(0, 2.5, -11.0), piedra)
	_caja(Vector3(26.6, 0.4, 22.6), SAL + Vector3(0, 5.2, 0), _mat(Color(0.5, 0.38, 0.25)))
	_caja(Vector3(9.0, 0.5, 1.4), SAL + Vector3(0, 0.55, -2.0), madera)
	_caja(Vector3(1.4, 0.5, 6.0), SAL + Vector3(-4.2, 0.55, 0.0), madera)
	_caja(Vector3(1.4, 0.5, 6.0), SAL + Vector3(4.2, 0.55, 0.0), madera)
	# Sobre la mesa: matsá, copas, hierbas amargas y la lámpara
	for k2 in 3:
		_caja(Vector3(0.6, 0.03, 0.6), SAL + Vector3(-1.2 + float(k2) * 0.18, 0.82 + float(k2) * 0.03, -2.0), _mat(Color(0.86, 0.74, 0.5)))
	for k3 in 3:
		_cilindro(0.09, 0.2, SAL + Vector3(0.6 + float(k3) * 0.7, 0.9, -2.0), _mat(Color(0.7, 0.7, 0.72)))
	_cilindro(0.3, 0.12, SAL + Vector3(2.8, 0.86, -2.0), _mat(Color(0.35, 0.5, 0.25)))
	var lamp := OmniLight3D.new()
	lamp.light_color = Color(1.0, 0.82, 0.5)
	lamp.omni_range = 16.0
	lamp.light_energy = 2.2
	add_child(lamp)
	lamp.position = SAL + Vector3(0, 3.8, -1.0)


func _ir_a(n: Node3D, destino: Vector3, seg: float, mirar: bool = true) -> void:
	if mirar:
		n.look_at(Vector3(destino.x, n.position.y, destino.z), Vector3.UP)
	Modelos.anim(n, ["Walk", "Walk_Loop"], 0.2)
	var tw := create_tween()
	tw.tween_property(n, "position", destino, seg)
	await tw.finished
	Modelos.anim(n, ["Idle"], 0.2)


func _limpiar_gente() -> void:
	for q in gente:
		if is_instance_valid(q):
			(q as Node3D).queue_free()
	gente.clear()


func reproducir() -> void:
	armar()
	bebe.visible = false
	await ui.fundir(1.0, 0.01)
	await Dialogos.cuento(host, ui, "ul_narr_ctx", "Contexto · La última semana", "Continuar")
	# 1. Betania: la unción
	mesias = _p("Yahushua", BTA + Vector3(0, 0.0, 1.2), 9, ["Idle"], BTA + Vector3(0, 0.0, -1.0))
	var miryam: Node3D = _p("Aldeana", BTA + Vector3(-1.6, 0.0, 2.4), 400, ["Idle"], mesias.position)
	var yehudah: Node3D = _p("Aldeano", BTA + Vector3(3.0, 0.0, 2.0), 401, ["Idle"], mesias.position)
	var marta: Node3D = _p("Aldeana", BTA + Vector3(-4.0, 0.0, 0.5), 402, ["Idle"], mesias.position)
	gente = [miryam, yehudah, marta]
	_camara_a(BTA + Vector3(4.0, 2.0, 8.0), BTA + Vector3(-0.2, 1.2, 1.2), 0.1)
	await ui.fundir(0.0, 0.8)
	ui.aviso("Capítulo 17 · Betania, seis días antes de Pésaj")
	await Dialogos.cuento(host, ui, "un_narr_1", "Juan 12 · Betania", "Continuar")
	await _ir_a(miryam, BTA + Vector3(-0.5, 0.0, 2.0), 2.0)
	ui.aviso("Miryam ungió los pies de Yahushua con nardo puro")
	await _esperar(2.4)
	await Dialogos.decir(host, subs, "un_yehudah")
	await Dialogos.decir(host, subs, "un_yahushua")
	ui.aviso("Poder de fe +10%")
	_sumar_fe(10.0)
	# 2. El Templo: el tributo y el gran mandamiento
	await ui.fundir(1.0, 0.8)
	_limpiar_gente()
	mesias.position = TMP + Vector3(0, 0.0, 10.0)
	mesias.look_at(TMP + Vector3(0, 0.0, 0.0), Vector3.UP)
	var perush: Node3D = _p("Perush", TMP + Vector3(-2.0, 0.0, 3.0), 403, ["Idle"], mesias.position)
	var kohen: Node3D = _p("Kohen", TMP + Vector3(2.4, 0.0, 3.5), 404, ["Idle"], mesias.position)
	gente = [perush, kohen]
	for k in 6:
		var g: Node3D = _p("Aldeano" if k % 2 == 0 else "Aldeana", TMP + Vector3(-9.0 + float(k) * 3.4, 0.0, 14.0 + float(k % 2) * 1.3), 410 + k, ["Idle"], TMP + Vector3(0, 0, 4.0))
		gente.append(g)
	_camara_a(TMP + Vector3(6.0, 2.2, 20.0), TMP + Vector3(0.0, 1.3, 5.0), 0.1)
	await ui.fundir(0.0, 0.8)
	await Dialogos.cuento(host, ui, "tb_narr_1", "Mateo 22 · En el Templo", "Continuar")
	await Dialogos.decir(host, subs, "tb_perush_1")
	await Dialogos.decir(host, subs, "tb_yahushua_1")
	await Dialogos.decir(host, subs, "tb_perush_2")
	await Dialogos.decir(host, subs, "tb_yahushua_2")
	await Dialogos.decir(host, subs, "tb_perush_3")
	await Dialogos.decir(host, subs, "tb_yahushua_3")
	ui.aviso("Poder de fe +15%")
	_sumar_fe(15.0)
	# 3. La Última Cena: Séder de Pésaj
	await ui.fundir(1.0, 0.8)
	_limpiar_gente()
	var nombres: Array = ["Kefa", "Yojanan", "Yaakov", "Andrai", "Felipe", "Toma", "Natanael", "Mattityahu", "Yaakov", "Tadeo", "Shimon", "Yehudah"]
	var sitios: Array = []
	for k2 in 3:
		sitios.append(SAL + Vector3(-4.2, 0.0, -2.4 + float(k2) * 1.6 + 0.6))
	for k3 in 3:
		sitios.append(SAL + Vector3(4.2, 0.0, -2.4 + float(k3) * 1.6 + 0.6))
	for k4 in 3:
		sitios.append(SAL + Vector3(-3.0 + float(k4) * 3.0, 0.0, -3.6))
	sitios.append(SAL + Vector3(-3.4, 0.0, 3.6))
	sitios.append(SAL + Vector3(3.4, 0.0, 3.6))
	sitios.append(SAL + Vector3(0.0, 0.0, 4.4))
	var apostoles: Array = []
	for k5 in 11:
		var ap: Node3D = _p("Aldeano", sitios[k5] as Vector3, 420 + k5, ["Sitting_Idle", "Idle"], SAL + Vector3(0, 0.0, -2.0))
		gente.append(ap)
		apostoles.append(ap)
	mesias.position = SAL + Vector3(0, 0.0, -3.4)
	mesias.look_at(SAL + Vector3(0, 0.0, 6.0), Vector3.UP)
	Modelos.anim(mesias, ["Sitting_Idle", "Idle"], 0.2)
	_camara_a(SAL + Vector3(0.0, 5.0, 9.0), SAL + Vector3(0.0, 0.8, -2.0), 0.1)
	await ui.fundir(0.0, 0.8)
	await Dialogos.cuento(host, ui, "cn_narr_1", "Lucas 22 · El aposento alto", "Continuar")
	await Dialogos.decir(host, subs, "cn_yahushua_1")
	await Dialogos.decir(host, subs, "cn_kidush")
	ui.aviso("Se levantó de la cena y lavó los pies de sus discípulos")
	mesias.position = SAL + Vector3(-3.0, 0.0, -0.8)
	Modelos.anim(mesias, ["Idle"], 0.2)
	var bacin := MeshInstance3D.new()
	var cm2 := CylinderMesh.new()
	cm2.top_radius = 0.34
	cm2.bottom_radius = 0.26
	cm2.height = 0.22
	bacin.mesh = cm2
	bacin.material_override = _mat(Color(0.55, 0.4, 0.22))
	add_child(bacin)
	bacin.position = SAL + Vector3(-3.4, 0.11, -0.4)
	gente.append(bacin)
	await _esperar(2.0)
	await Dialogos.decir(host, subs, "cn_kefa")
	await Dialogos.decir(host, subs, "cn_yahushua_2")
	ui.aviso("Poder de fe +15%")
	_sumar_fe(15.0)
	mesias.position = SAL + Vector3(0, 0.0, -3.4)
	mesias.look_at(SAL + Vector3(0, 0.0, 6.0), Vector3.UP)
	Modelos.anim(mesias, ["Idle_Talking", "Idle"], 0.2)
	await Dialogos.decir(host, subs, "cn_yahushua_3")
	await Dialogos.decir(host, subs, "cn_yojanan")
	await Dialogos.decir(host, subs, "cn_yahushua_4")
	await Dialogos.decir(host, subs, "cn_yehudah")
	ui.aviso("Yehudah salió. Era de noche.")
	await Dialogos.decir(host, subs, "cn_pan")
	await Dialogos.decir(host, subs, "cn_copa")
	ui.aviso("Poder de fe +25%")
	_sumar_fe(25.0)
	await Dialogos.cuento(host, ui, "cn_narr_2", "Cantado el Halel, salieron al monte de los Olivos", "Continuar")
	await ui.fundir(1.0, 1.0)

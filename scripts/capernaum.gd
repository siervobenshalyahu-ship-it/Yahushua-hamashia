class_name Capernaum
extends Presentacion
## Capítulo 11: Kefar Najum (Capernaúm), el centro del ministerio en el Kineret.
## Fuentes: Marcos 1:29-31 (la suegra de Shimon), Marcos 2:1-12 (el paralítico bajado por el techo),
## Mateo 9:9-13 (el llamado de Mattityahu), Mateo 13:1-9 (el sembrador).
## Contexto: Josefo, Vida 403 (Kefarnomé); Mishná, Bava Kamá 10:2 y Tohorot 7:6 (cobradores de impuestos).

var KEF := Vector3(300.0, 0.0, -300.0)
var mesias: Node3D
var camilla: Node3D
var paralitico: Node3D
var gente: Array = []


func armar() -> void:
	super.armar()
	var basalto: Material = _mat(Color(0.25, 0.24, 0.23))
	var madera: Material = _mat(Color(0.4, 0.27, 0.14))
	var paja: Material = _mat(Color(0.6, 0.5, 0.3))
	# Suelo de basalto negro, la piedra de Kefar Najum
	_caja(Vector3(60.0, 0.3, 50.0), KEF + Vector3(0, -0.15, 0), basalto)
	# Casa de Shimon: muros de basalto y techo de vigas y ramas con una abertura en el medio
	for sx in [-5.0, 5.0]:
		_caja(Vector3(0.6, 4.0, 10.0), KEF + Vector3(sx, 2.0, 0), basalto)
	_caja(Vector3(10.6, 4.0, 0.6), KEF + Vector3(0, 2.0, -5.0), basalto)
	for k in 5:
		var z: float = -4.0 + float(k) * 2.0
		if k == 2:
			continue
		_caja(Vector3(10.6, 0.3, 1.6), KEF + Vector3(0, 4.15, z), paja)
	_caja(Vector3(0.3, 0.3, 10.0), KEF + Vector3(-1.4, 4.0, 0), madera)
	_caja(Vector3(0.3, 0.3, 10.0), KEF + Vector3(1.4, 4.0, 0), madera)
	# Escalera exterior de piedra al techo
	for k2 in 6:
		_caja(Vector3(1.2, 0.5, 0.8), KEF + Vector3(7.0, 0.25 + float(k2) * 0.65, -3.0 + float(k2) * 0.8), basalto)
	# Puesto del cobrador de impuestos junto al camino del lago
	_caja(Vector3(3.0, 0.9, 1.2), KEF + Vector3(-18.0, 0.45, 6.0), madera)
	_caja(Vector3(3.4, 0.15, 2.6), KEF + Vector3(-18.0, 2.6, 6.0), _mat(Color(0.5, 0.2, 0.15)))
	for sx2 in [-1.5, 1.5]:
		_cilindro(0.1, 2.6, KEF + Vector3(-18.0 + sx2, 1.3, 5.0), madera)
	# El lago (Kineret)
	_caja(Vector3(120.0, 0.1, 60.0), KEF + Vector3(0, -0.05, 55.0), _mat(Color(0.2, 0.45, 0.6)))
	# Barca de pesca
	_caja(Vector3(5.0, 0.6, 1.8), KEF + Vector3(12.0, 0.3, 24.0), madera)
	_cilindro(0.1, 4.0, KEF + Vector3(12.0, 2.5, 24.0), madera)


func reproducir() -> void:
	armar()
	bebe.visible = false
	await ui.fundir(1.0, 0.01)
	await Dialogos.cuento(host, ui, "cp_narr_ctx", "Kefar Najum · Contexto", "Continuar")
	await Dialogos.cuento(host, ui, "cp_narr_1", "Kefar Najum · La casa de Shimon", "Entrar")
	mesias = _p("Yahushua", KEF + Vector3(0, 0.5, 3.0), 9, ["Idle", "Idle_Loop"], KEF + Vector3(0, 0.5, -3.0))
	var suegra: Node3D = _p("Aldeana", KEF + Vector3(-3.0, 0.5, -3.5), 141, ["Sitting_Idle", "Idle"], KEF + Vector3(0, 0.5, 3.0))
	var shimon_: Node3D = _p("Aldeano", KEF + Vector3(3.0, 0.5, -1.0), 142, ["Idle"], KEF + Vector3(0, 0.5, 3.0))
	gente = [suegra, shimon_]
	_camara_a(KEF + Vector3(0.0, 2.4, 11.0), KEF + Vector3(0.0, 1.2, -1.0), 0.1)
	await ui.fundir(0.0, 0.8)
	ui.aviso("Capítulo 11 · Kefar Najum")
	await Dialogos.decir(host, subs, "cp_shimon")
	await Dialogos.decir(host, subs, "cp_yahushua_1")
	Modelos.anim(suegra, ["Idle"], 0.4)
	ui.aviso("La fiebre la dejó · Poder de fe +10%")
	_sumar_fe(10.0)
	await Dialogos.cuento(host, ui, "cp_narr_2", "Kefar Najum · Al ponerse el sol", "Continuar")
	# El paralítico, bajado por el techo
	for k in 7:
		var g: Node3D = _p("Aldeano" if k % 2 == 0 else "Aldeana", KEF + Vector3(-4.0 + float(k) * 1.3, 0.5, -3.8 + float(k % 3) * 0.6), 150 + k, ["Idle"], KEF + Vector3(0, 0.5, 3.0))
		gente.append(g)
	camilla = Node3D.new()
	add_child(camilla)
	camilla.position = KEF + Vector3(0.0, 6.5, 0.0)
	var mt := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(1.0, 0.12, 2.0)
	mt.mesh = bm
	mt.material_override = _mat(Color(0.55, 0.45, 0.3))
	camilla.add_child(mt)
	for ex in [-0.5, 0.5]:
		for ez in [-1.0, 1.0]:
			var cuerda := MeshInstance3D.new()
			var cb := BoxMesh.new()
			cb.size = Vector3(0.04, 2.5, 0.04)
			cuerda.mesh = cb
			cuerda.material_override = _mat(Color(0.7, 0.6, 0.4))
			cuerda.position = Vector3(ex * 0.9, 1.25, ez * 0.9)
			camilla.add_child(cuerda)
	paralitico = _p("Aldeano", KEF + Vector3(0, 6.6, 0), 160, ["Sitting_Idle", "Idle"], KEF + Vector3(0, 0.5, 3.0))
	_camara_a(KEF + Vector3(0.0, 4.5, 9.0), KEF + Vector3(0.0, 2.8, 0.0), 0.1)
	await Dialogos.cuento(host, ui, "cp_narr_3", "Marcos 2 · El techo abierto", "Mirar")
	var tw := create_tween().set_parallel(true)
	tw.tween_property(camilla, "position:y", 0.6, 3.5)
	tw.tween_property(paralitico, "position:y", 0.7, 3.5)
	await tw.finished
	await Dialogos.decir(host, subs, "cp_yahushua_2")
	await Dialogos.decir(host, subs, "cp_perush")
	await Dialogos.decir(host, subs, "cp_yahushua_3")
	Modelos.anim(paralitico, ["Idle"], 0.3)
	var tw2 := create_tween()
	tw2.tween_property(paralitico, "position", KEF + Vector3(2.5, 0.5, 6.0), 3.0)
	camilla.queue_free()
	ui.aviso("Se levantó y se fue a su casa · Poder de fe +15%")
	_sumar_fe(15.0)
	await Dialogos.decir(host, subs, "cp_gente")
	# El llamado de Mattityahu
	await ui.fundir(1.0, 0.8)
	for n in gente:
		if is_instance_valid(n):
			(n as Node3D).queue_free()
	gente.clear()
	if is_instance_valid(paralitico):
		paralitico.queue_free()
	mesias.position = KEF + Vector3(-13.0, 0.5, 9.5)
	mesias.look_at(KEF + Vector3(-18.0, 0.5, 6.0), Vector3.UP)
	var levi: Node3D = _p("Aldeano", KEF + Vector3(-18.0, 1.0, 5.0), 170, ["Sitting_Idle", "Idle"], KEF + Vector3(-13.0, 0.5, 9.5))
	var perush: Node3D = _p("Perush", KEF + Vector3(-9.0, 0.5, 12.0), 171, ["Idle"], KEF + Vector3(-18.0, 0.5, 6.0))
	gente = [levi, perush]
	_camara_a(KEF + Vector3(-10.0, 2.0, 16.0), KEF + Vector3(-16.0, 1.3, 6.5), 0.1)
	await ui.fundir(0.0, 0.8)
	await Dialogos.cuento(host, ui, "cp_narr_4", "Mateo 9 · El cobrador", "Continuar")
	await Dialogos.decir(host, subs, "cp_yahushua_4")
	var tw3 := create_tween()
	tw3.tween_property(levi, "position", KEF + Vector3(-14.5, 0.5, 8.5), 2.0)
	Modelos.anim(levi, ["Walk", "Idle"], 0.2)
	await tw3.finished
	Modelos.anim(levi, ["Idle"], 0.2)
	ui.aviso("Mattityahu lo siguió · Poder de fe +10%")
	_sumar_fe(10.0)
	await Dialogos.decir(host, subs, "cp_perush_2")
	await Dialogos.decir(host, subs, "cp_yahushua_5")
	# El sembrador a la orilla del lago
	await ui.fundir(1.0, 0.8)
	for n2 in gente:
		if is_instance_valid(n2):
			(n2 as Node3D).queue_free()
	gente.clear()
	mesias.position = KEF + Vector3(12.0, 0.7, 21.0)
	mesias.look_at(KEF + Vector3(12.0, 0.7, 10.0), Vector3.UP)
	for k3 in 10:
		var a: float = float(k3) * 0.5 - 2.2
		var g3: Node3D = _p("Aldeano" if k3 % 3 != 0 else "Aldeana", KEF + Vector3(12.0 + sin(a) * 6.0, 0.5, 8.0 - absf(cos(a)) * 2.0), 180 + k3, ["Sitting_Idle", "Idle"], KEF + Vector3(12.0, 0.7, 21.0))
		gente.append(g3)
	_camara_a(KEF + Vector3(6.0, 2.5, 3.0), KEF + Vector3(12.0, 1.2, 20.0), 0.1)
	await ui.fundir(0.0, 0.8)
	await Dialogos.cuento(host, ui, "cp_narr_5", "Mateo 13 · Desde la barca", "Escuchar")
	Modelos.anim(mesias, ["Idle_Talking", "Idle"], 0.2)
	await Dialogos.decir(host, subs, "cp_sembrador")
	ui.aviso("La parábola del sembrador · Poder de fe +15%")
	_sumar_fe(15.0)
	await Dialogos.decir(host, subs, "cp_sembrador_2")
	await ui.fundir(1.0, 1.0)

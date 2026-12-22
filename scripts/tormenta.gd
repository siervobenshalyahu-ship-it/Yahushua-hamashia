class_name Tormenta
extends Presentacion
## Capítulo 12: la tormenta en el Kineret, el endemoniado de Gerasa y la hija de Yair.
## Fuentes: Marcos 4:35-41; Marcos 5:1-43 (Mateo 8:23-34, 9:18-26; Lucas 8:22-56); Levítico 15:25-27 y Números 19:11
## (impureza de la mujer con flujo y del contacto con un muerto); Josefo, Guerra 3.10.1-9 (el lago de Genesaret, sus barcas
## y sus vientos repentinos): contexto histórico. En 1986 se halló en la orilla del Kineret una barca de pesca del siglo I.

var LAGO := Vector3(-300.0, 0.0, -600.0)
var GER := Vector3(-300.0, 0.0, -760.0)
var YAIR := Vector3(-300.0, 0.0, -900.0)
var mesias: Node3D
var barca: Node3D
var gente: Array = []


func armar() -> void:
	super.armar()
	var madera: Material = _mat(Color(0.4, 0.27, 0.14))
	var piedra: Material = _mat(Color(0.7, 0.65, 0.55))
	# Lago grande y oscuro
	_caja(Vector3(80.0, 0.1, 80.0), LAGO + Vector3(0, -0.05, 0), _mat(Color(0.12, 0.3, 0.42)))
	barca = Node3D.new()
	add_child(barca)
	barca.position = LAGO + Vector3(0, 0.2, 0)
	for par in [[Vector3(6.0, 0.7, 2.2), Vector3(0, 0.35, 0)], [Vector3(0.3, 1.0, 2.0), Vector3(-3.0, 0.8, 0)], [Vector3(0.3, 1.0, 2.0), Vector3(3.0, 0.8, 0)]]:
		var m := MeshInstance3D.new()
		var b := BoxMesh.new()
		b.size = par[0]
		m.mesh = b
		m.material_override = madera
		m.position = par[1]
		barca.add_child(m)
	var mastil := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = 0.07
	cm.bottom_radius = 0.09
	cm.height = 4.5
	mastil.mesh = cm
	mastil.material_override = madera
	mastil.position = Vector3(0, 2.6, 0)
	barca.add_child(mastil)
	# Tumbas de piedra en la ladera de Gerasa
	_caja(Vector3(60.0, 0.3, 40.0), GER + Vector3(0, -0.15, 0), _mat(Color(0.5, 0.45, 0.35)))
	for k in 4:
		_caja(Vector3(3.0, 2.2, 2.4), GER + Vector3(-10.0 + float(k) * 6.0, 1.1, -8.0), piedra)
		_caja(Vector3(1.0, 1.4, 0.3), GER + Vector3(-10.0 + float(k) * 6.0, 0.7, -6.7), _mat(Color(0.05, 0.05, 0.05)))
	# Casa de Yair, jefe de la sinagoga
	_caja(Vector3(40.0, 0.3, 30.0), YAIR + Vector3(0, -0.15, 0), _mat(Color(0.7, 0.62, 0.45)))
	for sx in [-6.0, 6.0]:
		_caja(Vector3(0.6, 3.6, 10.0), YAIR + Vector3(sx, 1.8, -2.0), piedra)
	_caja(Vector3(12.6, 3.6, 0.6), YAIR + Vector3(0, 1.8, -7.0), piedra)
	_caja(Vector3(12.6, 0.4, 10.6), YAIR + Vector3(0, 3.8, -2.0), _mat(Color(0.55, 0.42, 0.28)))
	_caja(Vector3(1.0, 0.45, 2.0), YAIR + Vector3(0, 0.22, -4.5), madera)


func _en_barca(n: Node3D, x: float) -> void:
	n.reparent(barca)
	n.position = Vector3(x, 0.55, 0.0)


func reproducir() -> void:
	armar()
	bebe.visible = false
	await ui.fundir(1.0, 0.01)
	await Dialogos.cuento(host, ui, "tm_narr_ctx", "El Kineret · Contexto", "Continuar")
	# 1. La tormenta
	mesias = _p("Yahushua", LAGO + Vector3(0, 1.0, 0), 9, ["Sitting_Idle", "Idle"], LAGO + Vector3(0, 1.0, 10.0))
	_en_barca(mesias, 2.0)
	for k in 4:
		var d: Node3D = _p("Aldeano", LAGO + Vector3(0, 1.0, 0), 190 + k, ["Idle"], LAGO + Vector3(0, 1.0, 0))
		_en_barca(d, -2.5 + float(k) * 1.1 if k < 2 else -2.5 + float(k) * 1.1 + 0.6)
		gente.append(d)
	var balanceo := create_tween().set_loops()
	balanceo.tween_property(barca, "rotation:z", 0.16, 0.9).set_trans(Tween.TRANS_SINE)
	balanceo.tween_property(barca, "rotation:z", -0.16, 0.9).set_trans(Tween.TRANS_SINE)
	_camara_a(LAGO + Vector3(0.0, 3.2, 13.0), LAGO + Vector3(0.0, 1.5, 0.0), 0.1)
	await ui.fundir(0.0, 0.8)
	ui.aviso("Capítulo 12 · Al otro lado del lago")
	await Dialogos.cuento(host, ui, "tm_narr_1", "Marcos 4 · «Pasemos al otro lado»", "Continuar")
	await Dialogos.decir(host, subs, "tm_discipulo")
	await Dialogos.decir(host, subs, "tm_yahushua_1")
	balanceo.kill()
	var calma := create_tween()
	calma.tween_property(barca, "rotation:z", 0.0, 1.2)
	ui.aviso("Se hizo grande bonanza · Poder de fe +15%")
	_sumar_fe(15.0)
	await Dialogos.decir(host, subs, "tm_yahushua_2")
	await Dialogos.decir(host, subs, "tm_discipulo_2")
	# 2. Gerasa
	await ui.fundir(1.0, 0.8)
	for n in gente:
		if is_instance_valid(n):
			(n as Node3D).queue_free()
	gente.clear()
	mesias.reparent(self)
	mesias.position = GER + Vector3(0, 0.5, 16.0)
	mesias.look_at(GER + Vector3(0, 0.5, 0.0), Vector3.UP)
	Modelos.anim(mesias, ["Idle"], 0.2)
	var endemoniado: Node3D = _p("Aldeano", GER + Vector3(-6.0, 0.5, -4.0), 200, ["Idle_Talking", "Idle"], GER + Vector3(0, 0.5, 16.0))
	gente.append(endemoniado)
	_camara_a(GER + Vector3(7.0, 2.2, 22.0), GER + Vector3(-2.0, 1.2, 4.0), 0.1)
	await ui.fundir(0.0, 0.8)
	await Dialogos.cuento(host, ui, "tm_narr_2", "Marcos 5 · La región de Gerasa", "Continuar")
	var acerca := create_tween()
	acerca.tween_property(endemoniado, "position", GER + Vector3(-1.0, 0.5, 6.0), 3.0)
	Modelos.anim(endemoniado, ["Walk", "Idle"], 0.2)
	await acerca.finished
	Modelos.anim(endemoniado, ["Idle"], 0.2)
	await Dialogos.decir(host, subs, "tm_demonio")
	await Dialogos.decir(host, subs, "tm_yahushua_3")
	ui.aviso("El hombre quedó vestido y en su juicio cabal · Poder de fe +20%")
	_sumar_fe(20.0)
	await Dialogos.decir(host, subs, "tm_curado")
	# 3. Yair y la mujer del flujo
	await ui.fundir(1.0, 0.8)
	for n2 in gente:
		if is_instance_valid(n2):
			(n2 as Node3D).queue_free()
	gente.clear()
	mesias.position = YAIR + Vector3(0, 0.5, 14.0)
	mesias.look_at(YAIR + Vector3(0, 0.5, 0.0), Vector3.UP)
	var yair: Node3D = _p("Perush", YAIR + Vector3(-2.0, 0.5, 11.0), 210, ["Idle_Talking", "Idle"], YAIR + Vector3(0, 0.5, 14.0))
	var mujer: Node3D = _p("Aldeana", YAIR + Vector3(4.0, 0.5, 20.0), 211, ["Idle"], YAIR + Vector3(0, 0.5, 14.0))
	gente = [yair, mujer]
	for k2 in 5:
		var g: Node3D = _p("Aldeano" if k2 % 2 == 0 else "Aldeana", YAIR + Vector3(-5.0 + float(k2) * 2.4, 0.5, 17.0 + float(k2 % 2)), 220 + k2, ["Idle"], YAIR + Vector3(0, 0.5, 14.0))
		gente.append(g)
	_camara_a(YAIR + Vector3(6.0, 2.2, 22.0), YAIR + Vector3(0.0, 1.2, 13.0), 0.1)
	await ui.fundir(0.0, 0.8)
	await Dialogos.cuento(host, ui, "tm_narr_3", "Marcos 5 · Yair", "Continuar")
	await Dialogos.decir(host, subs, "tm_yair")
	var toca := create_tween()
	toca.tween_property(mujer, "position", YAIR + Vector3(0.9, 0.5, 15.2), 2.5)
	Modelos.anim(mujer, ["Walk", "Idle"], 0.2)
	await toca.finished
	Modelos.anim(mujer, ["Idle"], 0.2)
	ui.aviso("«Si tocare tan solamente su manto, seré salva»")
	await _esperar(1.2)
	await Dialogos.decir(host, subs, "tm_yahushua_4")
	await Dialogos.decir(host, subs, "tm_mujer")
	await Dialogos.decir(host, subs, "tm_yahushua_5")
	ui.aviso("Poder de fe +15%")
	_sumar_fe(15.0)
	# La niña: adentro de la casa
	await ui.fundir(1.0, 0.8)
	for n3 in gente:
		if is_instance_valid(n3):
			(n3 as Node3D).queue_free()
	gente.clear()
	mesias.position = YAIR + Vector3(1.4, 0.5, -1.0)
	mesias.look_at(YAIR + Vector3(0, 0.5, -4.5), Vector3.UP)
	var nina: Node3D = _p("Nino", YAIR + Vector3(0, 0.9, -4.5), 230, ["Idle"], YAIR + Vector3(0, 0.5, 0.0))
	nina.rotation_degrees.x = -90.0
	nina.position = YAIR + Vector3(0, 0.75, -4.5)
	var madre: Node3D = _p("Aldeana", YAIR + Vector3(-1.6, 0.5, -3.0), 231, ["Idle"], YAIR + Vector3(0, 0.5, -4.5))
	gente = [nina, madre]
	_camara_a(YAIR + Vector3(4.0, 1.9, 1.5), YAIR + Vector3(0.0, 0.8, -4.0), 0.1)
	await ui.fundir(0.0, 0.8)
	await Dialogos.cuento(host, ui, "tm_narr_4", "Marcos 5 · La niña de doce años", "Continuar")
	await Dialogos.decir(host, subs, "tm_yahushua_6")
	var levanta := create_tween().set_parallel(true)
	levanta.tween_property(nina, "rotation_degrees:x", 0.0, 1.6)
	levanta.tween_property(nina, "position:y", 0.5, 1.6)
	await levanta.finished
	Modelos.anim(nina, ["Walk", "Idle"], 0.2)
	ui.aviso("Y luego la niña se levantó y andaba · Poder de fe +20%")
	_sumar_fe(20.0)
	await Dialogos.decir(host, subs, "tm_yahushua_7")
	await ui.fundir(1.0, 1.0)

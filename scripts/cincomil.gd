class_name CincoMil
extends Presentacion
## Capítulo 13: la multiplicación de los panes en Bet Tsaidá y Yahushua caminando sobre el agua.
## Fuentes: Juan 6:1-15; Marcos 6:30-52; Mateo 14:13-33; 2 Reyes 4:42-44 (Elisha alimenta a cien con veinte panes de cebada);
## Éxodo 16 (el maná). Contexto: Josefo, Antigüedades 18.28 (Bet Tsaidá, reconstruida por Felipe el tetrarca como Julias);
## Qumrán, Regla de la Congregación (1QSa 2:11-22): el banquete del Mashíaj, donde se bendice el pan y el vino;
## Mishná, Berajot 6:1 (la bendición «HaMotzí» sobre el pan).

var BET := Vector3(600.0, 0.0, -300.0)
var MAR := Vector3(600.0, 0.0, -520.0)
var mesias: Node3D
var barca: Node3D
var gente: Array = []
var canastas: Array = []


func armar() -> void:
	super.armar()
	var madera: Material = _mat(Color(0.4, 0.27, 0.14))
	# Ladera verde de Bet Tsaidá
	var cm := CylinderMesh.new()
	cm.top_radius = 26.0
	cm.bottom_radius = 46.0
	cm.height = 5.0
	cm.radial_segments = 12
	var colina := MeshInstance3D.new()
	colina.mesh = cm
	colina.material_override = _mat(Color(0.45, 0.58, 0.3))
	add_child(colina)
	colina.position = BET + Vector3(0, 2.5, 0)
	# Mesita de piedra donde el muchacho deja su canasto
	_caja(Vector3(2.4, 0.8, 1.2), BET + Vector3(0, 5.4, 0), _mat(Color(0.7, 0.65, 0.55)))
	# El lago de noche
	_caja(Vector3(100.0, 0.1, 100.0), MAR + Vector3(0, -0.05, 0), _mat(Color(0.08, 0.2, 0.32)))
	barca = Node3D.new()
	add_child(barca)
	barca.position = MAR + Vector3(0, 0.2, 14.0)
	for par in [[Vector3(6.0, 0.7, 2.2), Vector3(0, 0.35, 0)], [Vector3(0.3, 1.0, 2.0), Vector3(-3.0, 0.8, 0)], [Vector3(0.3, 1.0, 2.0), Vector3(3.0, 0.8, 0)]]:
		var m := MeshInstance3D.new()
		var b := BoxMesh.new()
		b.size = par[0]
		m.mesh = b
		m.material_override = madera
		m.position = par[1]
		barca.add_child(m)


func _pan(pos: Vector3, tam: float = 1.0) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	var s := SphereMesh.new()
	s.radius = 0.09 * tam
	s.height = 0.12 * tam
	m.mesh = s
	m.material_override = _mat(Color(0.72, 0.5, 0.25))
	add_child(m)
	m.position = pos
	return m


func _canasta(pos: Vector3) -> Node3D:
	var c := Node3D.new()
	add_child(c)
	c.position = pos
	var cil := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = 0.38
	cm.bottom_radius = 0.28
	cm.height = 0.4
	cm.radial_segments = 10
	cil.mesh = cm
	cil.material_override = _mat(Color(0.62, 0.45, 0.22))
	cil.position = Vector3(0, 0.2, 0)
	c.add_child(cil)
	for k in 5:
		var p := _pan(Vector3.ZERO, 1.2)
		p.reparent(c, false)
		p.position = Vector3(-0.2 + float(k % 3) * 0.2, 0.42, -0.1 + float(k / 3) * 0.2)
	return c


func reproducir() -> void:
	armar()
	bebe.visible = false
	await ui.fundir(1.0, 0.01)
	await Dialogos.cuento(host, ui, "cm_narr_ctx", "Bet Tsaidá · Contexto", "Continuar")
	await Dialogos.cuento(host, ui, "cm_narr_1", "Juan 6 · Cerca la Pascua", "Subir al monte")
	# 1. La multitud en la ladera
	var cima: Vector3 = BET + Vector3(0, 5.0, 0)
	mesias = _p("Yahushua", cima + Vector3(0, 0, -2.5), 9, ["Idle", "Idle_Loop"], cima + Vector3(0, 0, 8.0))
	var felipe: Node3D = _p("Aldeano", cima + Vector3(-2.2, 0, -1.5), 240, ["Idle"], cima + Vector3(0, 0, -2.5))
	var andrai: Node3D = _p("Aldeano", cima + Vector3(2.2, 0, -1.5), 241, ["Idle"], cima + Vector3(0, 0, -2.5))
	var chico: Node3D = _p("Nino", cima + Vector3(0.8, 0, 1.3), 242, ["Idle"], cima + Vector3(0, 0, -2.5))
	gente = [felipe, andrai, chico]
	for k in 14:
		var a: float = float(k) * 0.42 - 2.9
		var g: Node3D = _p("Aldeano" if k % 3 != 0 else "Aldeana", cima + Vector3(sin(a) * 8.0, 0, 6.0 + absf(cos(a)) * 5.0 + float(k % 2) * 1.5), 250 + k, ["Sitting_Idle", "Idle"], cima + Vector3(0, 0, -2.5))
		gente.append(g)
	_camara_a(cima + Vector3(5.0, 2.2, 14.0), cima + Vector3(0, 1.2, -1.0), 0.1)
	await ui.fundir(0.0, 0.8)
	ui.aviso("Capítulo 13 · Bet Tsaidá")
	await Dialogos.decir(host, subs, "cm_yahushua_1")
	await Dialogos.decir(host, subs, "cm_felipe")
	await Dialogos.decir(host, subs, "cm_andrai")
	await Dialogos.decir(host, subs, "cm_yahushua_2")
	# 2. Los cinco panes y los dos peces, la bendición y el reparto
	var panes: Array = []
	for k2 in 5:
		panes.append(_pan(cima + Vector3(-0.6 + float(k2) * 0.3, 1.0, 0.0), 1.4))
	_camara_a(cima + Vector3(2.5, 2.0, 5.0), cima + Vector3(0, 1.0, 0.0), 0.1)
	Modelos.anim(mesias, ["Idle_Talking", "Idle"], 0.2)
	await Dialogos.decir(host, subs, "cm_bendicion")
	ui.aviso("Los panes se multiplican · Poder de fe +20%")
	_sumar_fe(20.0)
	for k3 in 12:
		var cx: float = -7.0 + float(k3 % 6) * 2.8
		var cz: float = 2.5 + float(k3 / 6) * 3.0
		var cn: Node3D = _canasta(cima + Vector3(cx, 0.0, cz))
		cn.scale = Vector3.ZERO
		canastas.append(cn)
		var tw := create_tween()
		tw.tween_interval(float(k3) * 0.25)
		tw.tween_property(cn, "scale", Vector3.ONE, 0.5).set_trans(Tween.TRANS_BACK)
	_camara_a(cima + Vector3(4.0, 5.0, 17.0), cima + Vector3(0, 0.5, 5.0), 0.1)
	await _esperar(4.2)
	await Dialogos.cuento(host, ui, "cm_narr_2", "Juan 6 · Doce canastas", "Continuar")
	await Dialogos.decir(host, subs, "cm_yahushua_3")
	await Dialogos.decir(host, subs, "cm_pueblo")
	# 3. La noche en el lago: Yahushua camina sobre el agua
	await ui.fundir(1.0, 0.8)
	for n in gente:
		if is_instance_valid(n):
			(n as Node3D).queue_free()
	gente.clear()
	for c2 in canastas:
		if is_instance_valid(c2):
			(c2 as Node3D).queue_free()
	for p2 in panes:
		if is_instance_valid(p2):
			(p2 as Node3D).queue_free()
	canastas.clear()
	mesias.position = MAR + Vector3(0, 0.05, -22.0)
	mesias.look_at(MAR + Vector3(0, 0.05, 14.0), Vector3.UP)
	var shimon_: Node3D = _p("Aldeano", MAR + Vector3(0, 1.0, 14.0), 260, ["Idle"], MAR + Vector3(0, 1.0, -22.0))
	shimon_.reparent(barca)
	shimon_.position = Vector3(1.5, 0.55, 0)
	var otros: Array = []
	for k4 in 3:
		var d: Node3D = _p("Aldeano", MAR + Vector3(0, 1.0, 14.0), 261 + k4, ["Idle"], MAR + Vector3(0, 1.0, -22.0))
		d.reparent(barca)
		d.position = Vector3(-2.2 + float(k4) * 1.1, 0.55, 0)
		otros.append(d)
	var balanceo := create_tween().set_loops()
	balanceo.tween_property(barca, "rotation:z", 0.13, 1.0).set_trans(Tween.TRANS_SINE)
	balanceo.tween_property(barca, "rotation:z", -0.13, 1.0).set_trans(Tween.TRANS_SINE)
	_camara_a(MAR + Vector3(9.0, 3.0, 22.0), MAR + Vector3(0.0, 1.5, 4.0), 0.1)
	await ui.fundir(0.0, 0.8)
	await Dialogos.cuento(host, ui, "cm_narr_3", "Mateo 14 · La cuarta vigilia", "Mirar")
	Modelos.anim(mesias, ["Walk", "Walk_Loop"], 0.2)
	var camina := create_tween()
	camina.tween_property(mesias, "position", MAR + Vector3(0, 0.05, 6.0), 9.0)
	await camina.finished
	Modelos.anim(mesias, ["Idle"], 0.2)
	await Dialogos.decir(host, subs, "cm_discipulo")
	await Dialogos.decir(host, subs, "cm_yahushua_4")
	await Dialogos.decir(host, subs, "cm_shimon")
	await Dialogos.decir(host, subs, "cm_yahushua_5")
	# Shimon baja de la barca, camina y se hunde
	shimon_.reparent(self)
	shimon_.rotation = Vector3.ZERO
	shimon_.position = MAR + Vector3(1.5, 0.05, 11.5)
	shimon_.look_at(MAR + Vector3(0, 0.05, 6.0), Vector3.UP)
	Modelos.anim(shimon_, ["Walk", "Idle"], 0.2)
	var va := create_tween()
	va.tween_property(shimon_, "position", MAR + Vector3(0.6, 0.05, 8.0), 2.0)
	await va.finished
	ui.aviso("Al ver el fuerte viento, tuvo miedo")
	var hunde := create_tween()
	hunde.tween_property(shimon_, "position:y", -0.9, 1.6)
	await hunde.finished
	await Dialogos.decir(host, subs, "cm_shimon_2")
	var sale := create_tween()
	sale.tween_property(shimon_, "position:y", 0.05, 0.8)
	await sale.finished
	await Dialogos.decir(host, subs, "cm_yahushua_6")
	balanceo.kill()
	create_tween().tween_property(barca, "rotation:z", 0.0, 1.0)
	ui.aviso("Cesó el viento · Poder de fe +20%")
	_sumar_fe(20.0)
	await Dialogos.decir(host, subs, "cm_discipulos")
	await ui.fundir(1.0, 1.0)

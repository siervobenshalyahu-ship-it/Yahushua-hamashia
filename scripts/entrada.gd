class_name Entrada
extends Presentacion
## Capítulo 16: Zakai en Yerijó, la parábola del hijo pródigo, la entrada a Yerushalayim y la purificación del Templo.
## Fuentes: Lucas 19:1-10; Lucas 15:11-32; Mateo 21:1-17; Lucas 19:28-44; Marcos 11:15-18; Juan 2:13-17;
## Zacarías 9:9; Salmo 118:25-26 (Hallel); Isaías 56:7 y Jeremías 7:11; Levítico 23:40 (la palma en Sukot).
## Contexto: Josefo, Guerra 4.467 (los palmerales y el bálsamo de Yerijó) y Antigüedades 20.169 (el monte de los Olivos);
## Mishná, Shekalim 1:3 (los cambistas del impuesto del medio shékel en el Templo); Talmud, Pesajim 57a (lamento por las
## familias sacerdotales); Josefo, Antigüedades 15.380-425 (el Templo de Herodes y el atrio de los gentiles).

var JER := Vector3(1500.0, 0.0, 0.0)
var OLI := Vector3(1500.0, 0.0, -300.0)
var TEM := Vector3(1500.0, 0.0, -600.0)
var mesias: Node3D
var gente: Array = []
var mesas: Array = []


func armar() -> void:
	super.armar()
	var tierra: Material = _mat(Color(0.7, 0.58, 0.4))
	var piedra: Material = _mat(Color(0.86, 0.8, 0.66))
	var madera: Material = _mat(Color(0.4, 0.27, 0.14))
	# Yerijó: calle y un sicómoro con ramas gruesas
	_caja(Vector3(40.0, 0.3, 40.0), JER + Vector3(0, -0.15, 0), tierra)
	_cilindro(0.45, 4.2, JER + Vector3(8.0, 2.1, 0.0), madera)
	for par in [[Vector3(6.0, 3.8, 0.0), 2.4], [Vector3(10.0, 4.6, 1.0), 2.8], [Vector3(8.0, 5.4, -1.0), 2.6]]:
		var s := MeshInstance3D.new()
		var sm := SphereMesh.new()
		sm.radius = par[1]
		sm.height = par[1] * 1.5
		s.mesh = sm
		s.material_override = _mat(Color(0.28, 0.46, 0.2))
		add_child(s)
		s.position = JER + par[0]
	_caja(Vector3(2.0, 0.25, 0.4), JER + Vector3(7.3, 3.6, 0.0), madera)
	# Camino de los Olivos hacia Yerushalayim, con palmeras
	_caja(Vector3(9.0, 0.3, 80.0), OLI + Vector3(0, -0.15, 0), _mat(Color(0.66, 0.58, 0.44)))
	for k in 5:
		for lado in [-1.0, 1.0]:
			var pal: Node3D = Palmas.crear(6.0, 400 + k * 2 + (0 if lado < 0.0 else 1), 0.8)
			if pal != null:
				add_child(pal)
				pal.position = OLI + Vector3(lado * 6.5, 0.0, -30.0 + float(k) * 14.0)
	# El Templo: atrio de los gentiles con pórtico de columnas
	_caja(Vector3(60.0, 0.4, 50.0), TEM + Vector3(0, -0.2, 0), piedra)
	for k2 in 8:
		_cilindro(0.6, 9.0, TEM + Vector3(-24.5 + float(k2) * 7.0, 4.5, -22.0), _mat(Color(0.95, 0.93, 0.88)))
	_caja(Vector3(60.0, 1.2, 4.0), TEM + Vector3(0, 9.6, -22.0), _mat(Color(0.95, 0.93, 0.88)))
	_caja(Vector3(24.0, 14.0, 3.0), TEM + Vector3(0, 7.0, -26.0), _mat(Color(0.9, 0.86, 0.72)))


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
	await Dialogos.cuento(host, ui, "en_narr_ctx", "Contexto · Yerijó, el monte de los Olivos y el Templo", "Continuar")
	# 1. Zakai en el sicómoro
	mesias = _p("Yahushua", JER + Vector3(-6.0, 0.0, 0.0), 9, ["Idle"], JER + Vector3(8.0, 0.0, 0.0))
	var zakai: Node3D = _p("Aldeano", JER + Vector3(7.3, 3.7, 0.0), 340, ["Sitting_Idle", "Idle"], mesias.position)
	zakai.scale = Vector3.ONE * 0.88
	var perush: Node3D = _p("Perush", JER + Vector3(-9.0, 0.0, 3.0), 341, ["Idle"], mesias.position)
	gente = [zakai, perush]
	for k in 6:
		var g: Node3D = _p("Aldeano" if k % 2 == 0 else "Aldeana", JER + Vector3(-9.0 + float(k) * 1.2, 0.0, -3.0 - float(k % 2) * 1.4), 350 + k, ["Idle"], mesias.position)
		gente.append(g)
	_camara_a(JER + Vector3(-1.0, 2.6, 13.0), JER + Vector3(3.0, 2.2, 0.0), 0.1)
	await ui.fundir(0.0, 0.8)
	ui.aviso("Capítulo 16 · Yerijó")
	await Dialogos.cuento(host, ui, "zq_narr_1", "Lucas 19 · Zakai, jefe de los publicanos", "Continuar")
	await _ir_a(mesias, JER + Vector3(4.6, 0.0, 0.0), 3.5)
	mesias.look_at(JER + Vector3(7.3, 3.7, 0.0), Vector3.UP)
	await Dialogos.decir(host, subs, "zq_yahushua_1")
	await Dialogos.decir(host, subs, "zq_pueblo")
	var baja := create_tween()
	baja.tween_property(zakai, "position:y", 0.0, 1.6)
	baja.parallel().tween_property(zakai, "position:x", JER.x + 6.0, 1.6)
	await baja.finished
	Modelos.anim(zakai, ["Idle"], 0.2)
	await Dialogos.decir(host, subs, "zq_zakai")
	ui.aviso("Hoy ha venido la salvación a esta casa · Poder de fe +15%")
	_sumar_fe(15.0)
	await Dialogos.decir(host, subs, "zq_yahushua_2")
	await Dialogos.cuento(host, ui, "pd_narr_1", "Lucas 15 · El hijo pródigo", "Continuar")
	await Dialogos.decir(host, subs, "pd_padre")
	# 2. Entrada triunfal
	await ui.fundir(1.0, 0.8)
	_limpiar_gente()
	var burro: Node3D = Animales.burro()
	add_child(burro)
	burro.position = OLI + Vector3(0, 0.0, -34.0)
	burro.look_at(OLI + Vector3(0, 0.0, 40.0), Vector3.UP)
	Animales.vida(burro)
	mesias.position = OLI + Vector3(0, 0.9, -34.0)
	mesias.look_at(OLI + Vector3(0, 0.9, 40.0), Vector3.UP)
	Modelos.anim(mesias, ["Sitting_Idle", "Idle"], 0.2)
	gente = [burro]
	for k2 in 12:
		var lado2: float = -1.0 if k2 % 2 == 0 else 1.0
		var g2: Node3D = _p("Aldeano" if k2 % 3 != 0 else "Aldeana", OLI + Vector3(lado2 * 3.4, 0.0, -20.0 + float(k2 / 2) * 8.0), 360 + k2, ["Idle"], OLI + Vector3(0, 0, -10.0))
		gente.append(g2)
		var manto := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = Vector3(1.8, 0.03, 1.2)
		manto.mesh = bm
		manto.material_override = _mat(Color(0.55 - float(k2 % 3) * 0.1, 0.32 + float(k2 % 4) * 0.1, 0.2 + float(k2 % 2) * 0.3))
		add_child(manto)
		manto.position = OLI + Vector3(0.0, 0.02, -18.0 + float(k2) * 3.5)
		gente.append(manto)
	_camara_a(OLI + Vector3(7.0, 2.4, -20.0), OLI + Vector3(0, 1.4, -10.0), 0.1)
	await ui.fundir(0.0, 0.8)
	await Dialogos.cuento(host, ui, "en_narr_1", "Mateo 21 · El monte de los Olivos", "Continuar")
	var avanza := create_tween().set_parallel(true)
	avanza.tween_property(burro, "position", OLI + Vector3(0, 0.0, 30.0), 14.0)
	avanza.tween_property(mesias, "position", OLI + Vector3(0, 0.9, 30.0), 14.0)
	await _esperar(3.0)
	await Dialogos.decir(host, subs, "en_pueblo_1")
	_camara_a(OLI + Vector3(-6.0, 2.4, 2.0), OLI + Vector3(0, 1.5, 8.0), 0.1)
	await Dialogos.decir(host, subs, "en_perush")
	await Dialogos.decir(host, subs, "en_yahushua_1")
	ui.aviso("Rey humilde, montado en un asno · Poder de fe +15%")
	_sumar_fe(15.0)
	await avanza.finished
	await Dialogos.decir(host, subs, "en_yahushua_2")
	# 3. El Templo
	await ui.fundir(1.0, 0.8)
	_limpiar_gente()
	mesias.position = TEM + Vector3(0, 0.0, 18.0)
	mesias.look_at(TEM + Vector3(0, 0.0, -4.0), Vector3.UP)
	Modelos.anim(mesias, ["Idle"], 0.2)
	gente = []
	mesas.clear()
	for k3 in 4:
		var mx: float = -12.0 + float(k3) * 8.0
		var mesa := MeshInstance3D.new()
		var tb := BoxMesh.new()
		tb.size = Vector3(2.6, 0.9, 1.3)
		mesa.mesh = tb
		mesa.material_override = _mat(Color(0.4, 0.27, 0.14))
		add_child(mesa)
		mesa.position = TEM + Vector3(mx, 0.45, 6.0)
		mesas.append(mesa)
		for c in 6:
			var mo := MeshInstance3D.new()
			var cm := CylinderMesh.new()
			cm.top_radius = 0.09
			cm.bottom_radius = 0.09
			cm.height = 0.03
			mo.mesh = cm
			mo.material_override = _mat(Color(0.85, 0.7, 0.2))
			mesa.add_child(mo)
			mo.position = Vector3(-0.8 + float(c) * 0.3, 0.48, 0.0)
		var cambista: Node3D = _p("Aldeano", TEM + Vector3(mx, 0.0, 7.4), 370 + k3, ["Idle"], TEM + Vector3(mx, 0.0, 14.0))
		gente.append(cambista)
		var oveja: Node3D = Animales.oveja()
		add_child(oveja)
		oveja.position = TEM + Vector3(mx + 2.4, 0.0, 10.5)
		gente.append(oveja)
	var kohen: Node3D = _p("Kohen", TEM + Vector3(5.0, 0.0, 14.0), 380, ["Idle"], mesias.position)
	gente.append(kohen)
	_camara_a(TEM + Vector3(0.0, 4.0, 26.0), TEM + Vector3(0.0, 1.2, 6.0), 0.1)
	await ui.fundir(0.0, 0.8)
	await Dialogos.cuento(host, ui, "tp_narr_1", "Marcos 11 · El Templo de Yerushalayim", "Continuar")
	await _ir_a(mesias, TEM + Vector3(0.0, 0.0, 9.5), 4.0)
	ui.aviso("Volcó las mesas de los cambistas")
	for m in mesas:
		var tw2 := create_tween().set_parallel(true)
		tw2.tween_property(m, "rotation_degrees:z", 105.0, 0.7).set_trans(Tween.TRANS_BACK)
		tw2.tween_property(m, "position:y", 0.2, 0.7)
	for q in gente:
		if q is Node3D and is_instance_valid(q):
			Modelos.anim(q as Node3D, ["Walk", "Idle"], 0.2)
			(q as Node3D).look_at(TEM + Vector3((q as Node3D).position.x - TEM.x, 0.0, 40.0), Vector3.UP)
			create_tween().tween_property(q, "position", (q as Node3D).position + Vector3(0, 0, 30.0), 3.0)
	await _esperar(1.2)
	await Dialogos.decir(host, subs, "tp_yahushua_1")
	ui.aviso("Poder de fe +20%")
	_sumar_fe(20.0)
	await Dialogos.decir(host, subs, "tp_kohen")
	await Dialogos.decir(host, subs, "tp_yahushua_2")
	await ui.fundir(1.0, 1.0)

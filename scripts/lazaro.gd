class_name Lazaro
extends Presentacion
## Capítulo 15: el ciego de nacimiento (Shiloaj), el buen samaritano y la resurrección de Elazar (Lázaro) en Betania.
## Fuentes: Juan 9; Lucas 10:25-37; Juan 11:1-44; Isaías 35:5-6 y 26:19 (ojos de ciegos abiertos, muertos que vivirán);
## Deuteronomio 6:5 y Levítico 19:18 (el gran mandamiento). Contexto: Josefo, Guerra 5.140 (la fuente de Shiloaj) y 4.474 (el camino
## desierto de Yerijó); Antigüedades 20.118 (hostilidad entre galileos y samaritanos); Mishná, Shabat 14:4 (remedios para los ojos en Shabat);
## Midrash Vayikrá Rabá 18:1 (el alma ronda el cuerpo tres días); Mishná, Semajot 8 (duelo y sepulcros).

var SIL := Vector3(1200.0, 0.0, 0.0)
var CAM := Vector3(1200.0, 0.0, -300.0)
var BET := Vector3(1200.0, 0.0, -600.0)
var mesias: Node3D
var gente: Array = []


func armar() -> void:
	super.armar()
	var piedra: Material = _mat(Color(0.82, 0.76, 0.62))
	var tierra: Material = _mat(Color(0.7, 0.58, 0.4))
	# Estanque de Shiloaj con escalones de piedra
	_caja(Vector3(40.0, 0.3, 40.0), SIL + Vector3(0, -0.15, 0), tierra)
	_caja(Vector3(10.0, 0.1, 7.0), SIL + Vector3(0, -0.02, -6.0), _mat(Color(0.25, 0.5, 0.65)))
	for k in 4:
		_caja(Vector3(10.0 + float(k) * 1.4, 0.2, 0.7), SIL + Vector3(0, 0.1 + float(k) * 0.2, -2.0 + float(k) * 0.7), piedra)
	# Camino desierto de Yerijó con rocas y una posada
	_caja(Vector3(8.0, 0.3, 70.0), CAM + Vector3(0, -0.15, 0), _mat(Color(0.64, 0.56, 0.42)))
	for k2 in 8:
		_caja(Vector3(1.6 + float(k2 % 3), 1.2 + float(k2 % 2), 1.4), CAM + Vector3((7.0 + float(k2 % 3) * 2.0) * (1.0 if k2 % 2 == 0 else -1.0), 0.6, -28.0 + float(k2) * 8.0), _mat(Color(0.55, 0.5, 0.42)))
	_caja(Vector3(8.0, 3.5, 6.0), CAM + Vector3(11.0, 1.75, 24.0), piedra)
	_caja(Vector3(9.0, 0.4, 7.0), CAM + Vector3(11.0, 3.7, 24.0), _mat(Color(0.5, 0.38, 0.25)))
	# Betania: sepulcro excavado en la roca con la piedra redonda
	_caja(Vector3(50.0, 0.3, 50.0), BET + Vector3(0, -0.15, 0), tierra)
	_caja(Vector3(16.0, 8.0, 6.0), BET + Vector3(0, 4.0, -10.0), _mat(Color(0.58, 0.54, 0.46)))
	_caja(Vector3(3.0, 3.4, 0.5), BET + Vector3(0, 1.7, -6.8), _mat(Color(0.02, 0.02, 0.02)))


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
	await Dialogos.cuento(host, ui, "lz_narr_ctx", "Contexto · Shiloaj, Yerijó y Betania", "Continuar")
	# 1. El ciego de nacimiento
	mesias = _p("Yahushua", SIL + Vector3(0, 0.0, 6.0), 9, ["Idle"], SIL + Vector3(0, 0.0, 12.0))
	var ciego: Node3D = _p("Aldeano", SIL + Vector3(1.8, 0.0, 6.5), 300, ["Idle"], mesias.position)
	var disc: Node3D = _p("Aldeano", SIL + Vector3(-2.2, 0.0, 8.0), 301, ["Idle"], mesias.position)
	var perush: Node3D = _p("Perush", SIL + Vector3(-6.0, 0.0, 12.0), 302, ["Idle"], mesias.position)
	gente = [ciego, disc, perush]
	_camara_a(SIL + Vector3(6.0, 2.0, 14.0), SIL + Vector3(0.0, 1.2, 5.0), 0.1)
	await ui.fundir(0.0, 0.8)
	ui.aviso("Capítulo 15 · Yerushalayim")
	await Dialogos.cuento(host, ui, "ci_narr_1", "Juan 9 · Un hombre ciego de nacimiento", "Continuar")
	await Dialogos.decir(host, subs, "ci_disc")
	await Dialogos.decir(host, subs, "ci_yahushua_1")
	ui.aviso("Hizo lodo con la saliva y le untó los ojos")
	await _esperar(2.0)
	await Dialogos.decir(host, subs, "ci_yahushua_2")
	await _ir_a(ciego, SIL + Vector3(0.0, 0.0, -1.0), 4.0)
	ui.aviso("Se lavó en el estanque de Shiloaj")
	await _esperar(1.6)
	ciego.look_at(SIL + Vector3(0.0, 0.0, 12.0), Vector3.UP)
	_camara_a(SIL + Vector3(4.0, 1.8, 4.0), SIL + Vector3(0.0, 1.5, -1.0), 0.1)
	await Dialogos.decir(host, subs, "ci_ciego_1")
	ui.aviso("Los ojos del ciego se abrieron · Poder de fe +15%")
	_sumar_fe(15.0)
	await Dialogos.decir(host, subs, "ci_perush")
	await Dialogos.decir(host, subs, "ci_ciego_2")
	# 2. El buen samaritano
	await ui.fundir(1.0, 0.8)
	_limpiar_gente()
	mesias.position = CAM + Vector3(14.0, 0.0, 0.0)
	mesias.look_at(CAM + Vector3(0, 0.0, 0.0), Vector3.UP)
	var maestro: Node3D = _p("Perush", CAM + Vector3(12.0, 0.0, 1.8), 303, ["Idle"], mesias.position)
	gente = [maestro]
	_camara_a(CAM + Vector3(20.0, 2.0, 6.0), CAM + Vector3(12.0, 1.3, 0.5), 0.1)
	await ui.fundir(0.0, 0.8)
	await Dialogos.cuento(host, ui, "bs_narr_1", "Lucas 10 · El maestro de la Torá", "Escuchar")
	await Dialogos.decir(host, subs, "bs_maestro_1")
	await Dialogos.decir(host, subs, "bs_yahushua_1")
	await Dialogos.decir(host, subs, "bs_maestro_2")
	await Dialogos.decir(host, subs, "bs_yahushua_2")
	await Dialogos.decir(host, subs, "bs_yahushua_3")
	# La parábola, contada en el camino mismo
	var herido: Node3D = _p("Aldeano", CAM + Vector3(0.0, 0.2, -4.0), 304, ["Idle"], CAM + Vector3(0, 0, 10.0))
	herido.rotation_degrees.x = -85.0
	gente.append(herido)
	var kohen: Node3D = _p("Kohen", CAM + Vector3(3.0, 0.0, 22.0), 305, ["Idle"], CAM + Vector3(3.0, 0.0, -24.0))
	var levi: Node3D = _p("Levi", CAM + Vector3(-3.0, 0.0, 30.0), 306, ["Idle"], CAM + Vector3(-3.0, 0.0, -24.0))
	var samaritano: Node3D = _p("Aldeano", CAM + Vector3(0.0, 0.0, 40.0), 307, ["Idle"], CAM + Vector3(0, 0.0, -24.0))
	gente.append(kohen)
	gente.append(levi)
	gente.append(samaritano)
	_camara_a(CAM + Vector3(-9.0, 3.0, 16.0), CAM + Vector3(0.0, 0.8, -2.0), 0.1)
	await Dialogos.cuento(host, ui, "bs_narr_2", "La parábola · De Yerushalayim a Yerijó", "Mirar")
	await _ir_a(kohen, CAM + Vector3(4.5, 0.0, -14.0), 4.5)
	ui.aviso("Un kohen pasó de largo por el otro lado")
	await _ir_a(levi, CAM + Vector3(-4.5, 0.0, -14.0), 4.0)
	ui.aviso("Un levita también pasó de largo")
	await _ir_a(samaritano, CAM + Vector3(1.4, 0.0, -2.4), 6.0)
	ui.aviso("Un samaritano lo vio y tuvo misericordia · Poder de fe +15%")
	_sumar_fe(15.0)
	create_tween().tween_property(herido, "rotation_degrees:x", 0.0, 1.0)
	create_tween().tween_property(herido, "position:y", 0.0, 1.0)
	await _esperar(1.4)
	await _ir_a(samaritano, CAM + Vector3(11.0, 0.0, 20.0), 6.0)
	await Dialogos.decir(host, subs, "bs_samaritano")
	await Dialogos.decir(host, subs, "bs_yahushua_4")
	await Dialogos.decir(host, subs, "bs_maestro_3")
	await Dialogos.decir(host, subs, "bs_yahushua_5")
	# 3. Betania: la resurrección de Elazar
	await ui.fundir(1.0, 0.8)
	_limpiar_gente()
	mesias.position = BET + Vector3(0, 0.0, 16.0)
	mesias.look_at(BET + Vector3(0, 0.0, -6.0), Vector3.UP)
	var marta: Node3D = _p("Aldeana", BET + Vector3(-2.2, 0.0, 13.0), 310, ["Idle"], mesias.position)
	var miryam: Node3D = _p("Aldeana", BET + Vector3(2.2, 0.0, 13.0), 311, ["Idle"], mesias.position)
	var toma: Node3D = _p("Aldeano", BET + Vector3(5.0, 0.0, 17.0), 312, ["Idle"], mesias.position)
	gente = [marta, miryam, toma]
	for k in 8:
		var plañ: Node3D = _p("Aldeano" if k % 2 == 0 else "Aldeana", BET + Vector3(-9.0 + float(k) * 2.4, 0.0, 6.0 + float(k % 3)), 320 + k, ["Idle"], BET + Vector3(0, 0.0, 12.0))
		gente.append(plañ)
	var piedra_t := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = 1.7
	cm.bottom_radius = 1.7
	cm.height = 0.5
	piedra_t.mesh = cm
	piedra_t.material_override = _mat(Color(0.5, 0.47, 0.4))
	add_child(piedra_t)
	piedra_t.position = BET + Vector3(0, 1.7, -6.3)
	piedra_t.rotation_degrees.x = 90.0
	var elazar: Node3D = _p("Aldeano", BET + Vector3(0, 0.0, -9.0), 330, ["Idle"], BET + Vector3(0, 0.0, 12.0))
	elazar.visible = false
	var vendas := MeshInstance3D.new()
	var cap := CapsuleMesh.new()
	cap.radius = 0.36
	cap.height = 1.9
	vendas.mesh = cap
	vendas.material_override = _mat(Color(0.95, 0.93, 0.88))
	elazar.add_child(vendas)
	vendas.position = Vector3(0, 0.95, 0)
	gente.append(elazar)
	_camara_a(BET + Vector3(7.0, 2.4, 22.0), BET + Vector3(0.0, 1.4, 4.0), 0.1)
	await ui.fundir(0.0, 0.8)
	await Dialogos.cuento(host, ui, "lz_narr_1", "Juan 11 · Betania, cuatro días después", "Continuar")
	await Dialogos.decir(host, subs, "lz_marta_1")
	await Dialogos.decir(host, subs, "lz_yahushua_1")
	await Dialogos.decir(host, subs, "lz_marta_2")
	await Dialogos.decir(host, subs, "lz_miryam")
	ui.aviso("Yahushua lloró")
	await _esperar(1.6)
	await Dialogos.decir(host, subs, "lz_yahushua_2")
	_camara_a(BET + Vector3(5.0, 2.6, 8.0), BET + Vector3(0.0, 1.7, -7.0), 0.1)
	var rueda := create_tween()
	rueda.tween_property(piedra_t, "position:x", 3.6, 2.5)
	await rueda.finished
	await Dialogos.decir(host, subs, "lz_yahushua_3")
	elazar.visible = true
	await Dialogos.decir(host, subs, "lz_yahushua_4")
	await _ir_a(elazar, BET + Vector3(0, 0.0, -2.0), 4.0)
	ui.aviso("¡Elazar vive! · Poder de fe +25%")
	_sumar_fe(25.0)
	await Dialogos.decir(host, subs, "lz_yahushua_5")
	vendas.visible = false
	await _esperar(1.5)
	await ui.fundir(1.0, 1.0)

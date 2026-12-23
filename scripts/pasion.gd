class_name Pasion
extends Presentacion
## Capítulo 18: Getsemaní, el juicio, la cruz y la sepultura.
## Fuentes: Mateo 26:36-27:66; Marcos 14-15; Lucas 22:39-23:56; Juan 18-19; Isaías 53; Salmo 22; Salmo 31:6.
## Contexto: Mishná, Sanedrín 4 y 7 (procedimiento y pena); Josefo, Antigüedades 18.63-64 (el Testimonio Flaviano: Pilato
## condenó a Yeshúa a la cruz por acusación de los principales); Tácito, Anales 15.44; Talmud, Sanedrín 43a (tradición
## sobre la víspera de Pésaj); Qumrán, 4Q285 y Rollo de Isaías (1QIsa-a) 52-53, el Siervo sufriente. Contexto histórico.

var GET := Vector3(2400.0, 0.0, 0.0)
var CAI := Vector3(2400.0, 0.0, -300.0)
var PIL := Vector3(2400.0, 0.0, -600.0)
var GOL := Vector3(2400.0, 0.0, -900.0)
var mesias: Node3D
var gente: Array = []


func armar() -> void:
	super.armar()
	var tierra: Material = _mat(Color(0.45, 0.38, 0.28))
	var piedra: Material = _mat(Color(0.8, 0.74, 0.62))
	var madera: Material = _mat(Color(0.38, 0.25, 0.13))
	# Getsemaní: huerto con olivos y una roca
	_caja(Vector3(40.0, 0.3, 40.0), GET + Vector3(0, -0.15, 0), tierra)
	for k in 6:
		var o: Node3D = Palmas.crear(4.0, 30 + k, 0.1)
		add_child(o)
		o.position = GET + Vector3(-14.0 + float(k) * 5.6, 0.0, -12.0 + float(k % 2) * 6.0)
	_caja(Vector3(2.2, 0.7, 1.6), GET + Vector3(0, 0.35, -2.0), _mat(Color(0.55, 0.52, 0.48)))
	# Casa del sumo sacerdote
	_caja(Vector3(34.0, 0.3, 30.0), CAI + Vector3(0, -0.15, 0), piedra)
	_caja(Vector3(34.0, 6.0, 0.6), CAI + Vector3(0, 3.0, -15.0), piedra)
	_caja(Vector3(2.4, 0.7, 1.2), CAI + Vector3(0, 0.35, -9.0), madera)
	# Pretorio: tribunal de piedra
	_caja(Vector3(34.0, 0.3, 30.0), PIL + Vector3(0, -0.15, 0), piedra)
	_caja(Vector3(6.0, 0.6, 3.0), PIL + Vector3(0, 0.3, -8.0), _mat(Color(0.9, 0.88, 0.82)))
	_caja(Vector3(1.4, 0.9, 1.2), PIL + Vector3(0, 1.05, -8.0), madera)
	for sx in [-12.0, 12.0]:
		_cilindro(0.5, 7.0, PIL + Vector3(sx, 3.5, -13.0), _mat(Color(0.95, 0.93, 0.88)))
	# Gólgota: colina y tres cruces
	_caja(Vector3(40.0, 0.3, 40.0), GOL + Vector3(0, -0.15, 0), _mat(Color(0.5, 0.42, 0.32)))
	for cx in [-5.0, 0.0, 5.0]:
		_caja(Vector3(0.3, 4.2, 0.3), GOL + Vector3(cx, 2.1, -10.0), madera)
		_caja(Vector3(2.0, 0.28, 0.3), GOL + Vector3(cx, 3.3, -10.0), madera)
	# Tumba nueva en el huerto
	_caja(Vector3(8.0, 0.3, 8.0), GOL + Vector3(0, -0.1, 30.0), tierra)
	_caja(Vector3(7.0, 3.6, 3.0), GOL + Vector3(0, 1.8, 33.0), _mat(Color(0.62, 0.58, 0.5)))
	var piedra_t := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = 1.1
	cm.bottom_radius = 1.1
	cm.height = 0.5
	piedra_t.mesh = cm
	piedra_t.material_override = _mat(Color(0.7, 0.67, 0.6))
	piedra_t.rotation_degrees = Vector3(90, 0, 0)
	add_child(piedra_t)
	piedra_t.position = GOL + Vector3(0, 1.1, 31.4)
	var luz := OmniLight3D.new()
	luz.light_color = Color(0.7, 0.75, 1.0)
	luz.omni_range = 30.0
	luz.light_energy = 1.2
	add_child(luz)
	luz.position = GET + Vector3(0, 8.0, 4.0)


func _vaciar_gente() -> void:
	for q in gente:
		if is_instance_valid(q):
			(q as Node3D).queue_free()
	gente.clear()


func _quedar(n: Node3D, p: Vector3, mira: Vector3) -> void:
	n.position = p
	n.look_at(Vector3(mira.x, p.y, mira.z), Vector3.UP)


func reproducir() -> void:
	armar()
	bebe.visible = false
	await ui.fundir(1.0, 0.01)
	await Dialogos.cuento(host, ui, "pa_narr_ctx", "Contexto · Las fuentes", "Continuar")
	# 1. Getsemaní
	mesias = _p("Yahushua", GET + Vector3(0, 0.0, -0.5), 9, ["Idle"], GET + Vector3(0, 0.0, -6.0))
	var d1: Node3D = _p("Aldeano", GET + Vector3(-3.0, 0.0, 5.0), 440, ["Sitting_Idle", "Idle"], mesias.position)
	var d2: Node3D = _p("Aldeano", GET + Vector3(0.0, 0.0, 6.0), 441, ["Sitting_Idle", "Idle"], mesias.position)
	var d3: Node3D = _p("Aldeano", GET + Vector3(3.0, 0.0, 5.0), 442, ["Sitting_Idle", "Idle"], mesias.position)
	gente = [d1, d2, d3]
	_camara_a(GET + Vector3(5.0, 2.2, 7.0), GET + Vector3(0.0, 1.2, -0.5), 0.1)
	await ui.fundir(0.0, 0.8)
	ui.aviso("Capítulo 18 · Getsemaní, de noche")
	await Dialogos.cuento(host, ui, "gt_narr_1", "Lucas 22 · Getsemaní", "Continuar")
	await Dialogos.decir(host, subs, "gt_yahushua_1")
	await Dialogos.decir(host, subs, "gt_yahushua_2")
	await Dialogos.decir(host, subs, "gt_yahushua_3")
	ui.aviso("Poder de fe +15%")
	_sumar_fe(15.0)
	var yeh: Node3D = _p("Aldeano", GET + Vector3(4.0, 0.0, 14.0), 443, ["Walk", "Idle"], mesias.position)
	var s1: Node3D = _p("Soldado", GET + Vector3(2.0, 0.0, 17.0), 444, ["Idle"], mesias.position)
	var s2: Node3D = _p("Soldado", GET + Vector3(6.0, 0.0, 17.0), 445, ["Idle"], mesias.position)
	gente.append_array([yeh, s1, s2])
	var tw := create_tween()
	tw.tween_property(yeh, "position", GET + Vector3(0.8, 0.0, 1.2), 3.0)
	await tw.finished
	Modelos.anim(yeh, ["Idle"], 0.2)
	await Dialogos.decir(host, subs, "gt_yehudah")
	await Dialogos.decir(host, subs, "gt_yahushua_4")
	await Dialogos.decir(host, subs, "gt_kefa")
	await Dialogos.decir(host, subs, "gt_yahushua_5")
	# 2. Ante el sumo sacerdote
	await ui.fundir(1.0, 0.8)
	_vaciar_gente()
	_quedar(mesias, CAI + Vector3(0, 0.0, 2.0), CAI + Vector3(0, 0.0, -9.0))
	var kohen: Node3D = _p("Kohen", CAI + Vector3(0, 0.0, -7.0), 446, ["Idle"], mesias.position)
	gente = [kohen]
	for k in 4:
		var g: Node3D = _p("Perush", CAI + Vector3(-9.0 + float(k) * 6.0, 0.0, -4.0), 450 + k, ["Idle"], mesias.position)
		gente.append(g)
	_camara_a(CAI + Vector3(6.0, 2.2, 10.0), CAI + Vector3(0, 1.3, -3.0), 0.1)
	await ui.fundir(0.0, 0.8)
	await Dialogos.cuento(host, ui, "cf_narr_1", "Mateo 26 · El Sanedrín", "Continuar")
	await Dialogos.decir(host, subs, "cf_kohen_1")
	await Dialogos.decir(host, subs, "cf_yahushua_1")
	await Dialogos.decir(host, subs, "cf_kohen_2")
	# 3. Ante Pilato
	await ui.fundir(1.0, 0.8)
	_vaciar_gente()
	_quedar(mesias, PIL + Vector3(0, 0.0, 3.0), PIL + Vector3(0, 0.0, -8.0))
	var pil: Node3D = _p("Romano", PIL + Vector3(0, 0.6, -8.8), 460, ["Idle"], mesias.position)
	var g1: Node3D = _p("Soldado", PIL + Vector3(-3.0, 0.0, 4.0), 461, ["Idle"], mesias.position)
	var g2: Node3D = _p("Soldado", PIL + Vector3(3.0, 0.0, 4.0), 462, ["Idle"], mesias.position)
	gente = [pil, g1, g2]
	_camara_a(PIL + Vector3(5.0, 2.2, 11.0), PIL + Vector3(0, 1.3, -3.0), 0.1)
	await ui.fundir(0.0, 0.8)
	await Dialogos.cuento(host, ui, "pl_narr_1", "Juan 18 · El pretorio", "Continuar")
	await Dialogos.decir(host, subs, "pl_pilato_1")
	await Dialogos.decir(host, subs, "pl_yahushua_1")
	await Dialogos.decir(host, subs, "pl_pilato_2")
	await Dialogos.decir(host, subs, "pl_yahushua_2")
	await Dialogos.decir(host, subs, "pl_pilato_3")
	await Dialogos.cuento(host, ui, "pl_narr_2", "Isaías 53 · El Siervo", "Continuar")
	# 4. Gólgota
	await ui.fundir(1.0, 0.8)
	_vaciar_gente()
	_quedar(mesias, GOL + Vector3(0, 0.0, -7.8), GOL + Vector3(0, 0.0, 10.0))
	var mir: Node3D = _p("Aldeana", GOL + Vector3(-2.5, 0.0, -3.0), 470, ["Idle"], mesias.position)
	var yoj: Node3D = _p("Aldeano", GOL + Vector3(-1.2, 0.0, -2.6), 471, ["Idle"], mesias.position)
	var mar: Node3D = _p("Aldeana", GOL + Vector3(-4.0, 0.0, -2.8), 472, ["Idle"], mesias.position)
	var cen: Node3D = _p("Soldado", GOL + Vector3(3.5, 0.0, -3.0), 473, ["Idle"], mesias.position)
	gente = [mir, yoj, mar, cen]
	_camara_a(GOL + Vector3(5.0, 2.4, 8.0), GOL + Vector3(0, 2.0, -8.0), 0.1)
	await ui.fundir(0.0, 0.8)
	await Dialogos.cuento(host, ui, "gl_narr_1", "Lucas 23 · El lugar llamado Calavera", "Continuar")
	await Dialogos.decir(host, subs, "gl_yahushua_1")
	await Dialogos.decir(host, subs, "gl_yahushua_2")
	await Dialogos.decir(host, subs, "gl_yahushua_3")
	await Dialogos.decir(host, subs, "gl_centurion")
	ui.aviso("Poder de fe +25%")
	_sumar_fe(25.0)
	# 5. Sepultura
	await ui.fundir(1.0, 1.0)
	_vaciar_gente()
	mesias.visible = false
	var yos: Node3D = _p("Aldeano", GOL + Vector3(-1.5, 0.0, 28.0), 480, ["Idle"], GOL + Vector3(0, 0, 33.0))
	var nic: Node3D = _p("Aldeano", GOL + Vector3(1.5, 0.0, 28.0), 481, ["Idle"], GOL + Vector3(0, 0, 33.0))
	var mi2: Node3D = _p("Aldeana", GOL + Vector3(-3.5, 0.0, 26.0), 482, ["Idle"], GOL + Vector3(0, 0, 33.0))
	gente = [yos, nic, mi2]
	_camara_a(GOL + Vector3(4.0, 2.4, 22.0), GOL + Vector3(0, 1.6, 31.0), 0.1)
	await ui.fundir(0.0, 1.0)
	await Dialogos.cuento(host, ui, "gl_narr_2", "Juan 19 · El huerto y la tumba nueva", "Continuar")
	await ui.fundir(1.0, 1.0)

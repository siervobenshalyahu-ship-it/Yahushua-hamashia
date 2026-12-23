class_name Resurreccion
extends Presentacion
## Capítulo 19: la tumba vacía, el camino a Emaús, el aposento alto, el lago y la ascensión.
## Fuentes: Mateo 28; Marcos 16; Lucas 24; Juan 20-21; Hechos 1:1-11; 1 Corintios 15:3-8; Salmo 118:17; Oseas 6:2; Isaías 53:10-12.
## Contexto: Josefo, Antigüedades 18.63-64 (Testimonio Flaviano: «al tercer día se les apareció vivo»); Targum de Oseas 6:2
## («nos resucitará en el día de la resurrección»); Mishná, Sanedrín 10:1 (la resurrección de los muertos como creencia de
## Israel); Talmud, Berajot 17a. Contexto histórico.

var TUM := Vector3(3000.0, 0.0, 0.0)
var EMA := Vector3(3000.0, 0.0, -300.0)
var SAL := Vector3(3000.0, 0.0, -600.0)
var LAG := Vector3(3000.0, 0.0, -900.0)
var MON := Vector3(3000.0, 0.0, -1200.0)
var mesias: Node3D
var gente: Array = []


func armar() -> void:
	super.armar()
	var tierra: Material = _mat(Color(0.5, 0.42, 0.3))
	var piedra: Material = _mat(Color(0.78, 0.72, 0.6))
	var madera: Material = _mat(Color(0.38, 0.25, 0.13))
	# Tumba abierta: la piedra rodada a un lado
	_caja(Vector3(30.0, 0.3, 30.0), TUM + Vector3(0, -0.15, 0), _mat(Color(0.42, 0.5, 0.3)))
	_caja(Vector3(7.0, 3.6, 3.0), TUM + Vector3(0, 1.8, -8.0), _mat(Color(0.62, 0.58, 0.5)))
	_caja(Vector3(2.0, 2.6, 0.5), TUM + Vector3(0, 1.3, -6.4), _mat(Color(0.05, 0.04, 0.04)))
	var roca := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = 1.1
	cm.bottom_radius = 1.1
	cm.height = 0.5
	roca.mesh = cm
	roca.material_override = _mat(Color(0.7, 0.67, 0.6))
	roca.rotation_degrees = Vector3(0, 0, 90)
	add_child(roca)
	roca.position = TUM + Vector3(3.0, 1.1, -5.5)
	var alba := DirectionalLight3D.new()
	alba.light_color = Color(1.0, 0.85, 0.6)
	alba.light_energy = 1.3
	add_child(alba)
	alba.rotation_degrees = Vector3(-25, 60, 0)
	# Camino de Emaús con un banco de piedra y una mesa de posada
	_caja(Vector3(30.0, 0.3, 30.0), EMA + Vector3(0, -0.15, 0), tierra)
	_caja(Vector3(2.8, 0.7, 1.2), EMA + Vector3(0, 0.35, 8.0), madera)
	_cilindro(0.3, 0.12, EMA + Vector3(0.6, 0.76, 8.0), _mat(Color(0.86, 0.74, 0.5)))
	# Aposento alto (puertas cerradas)
	_caja(Vector3(24.0, 0.3, 20.0), SAL + Vector3(0, -0.15, 0), _mat(Color(0.72, 0.66, 0.52)))
	for sx in [-12.0, 12.0]:
		_caja(Vector3(0.6, 5.0, 20.0), SAL + Vector3(sx, 2.5, 0), piedra)
	_caja(Vector3(24.6, 5.0, 0.6), SAL + Vector3(0, 2.5, -10.0), piedra)
	_caja(Vector3(24.6, 0.4, 20.6), SAL + Vector3(0, 5.2, 0), _mat(Color(0.5, 0.38, 0.25)))
	_caja(Vector3(8.0, 0.5, 1.4), SAL + Vector3(0, 0.55, -6.0), madera)
	# Orilla del lago: arena, agua, barca y brasas
	_caja(Vector3(40.0, 0.3, 24.0), LAG + Vector3(0, -0.15, 8.0), _mat(Color(0.82, 0.74, 0.55)))
	_caja(Vector3(60.0, 0.1, 40.0), LAG + Vector3(0, -0.05, -24.0), _mat(Color(0.2, 0.42, 0.55)))
	_caja(Vector3(5.0, 0.6, 1.6), LAG + Vector3(-6.0, 0.3, -3.0), madera)
	_caja(Vector3(1.0, 0.18, 0.7), LAG + Vector3(2.0, 0.09, 6.0), _mat(Color(0.25, 0.1, 0.05)))
	var brasa := OmniLight3D.new()
	brasa.light_color = Color(1.0, 0.5, 0.2)
	brasa.omni_range = 7.0
	add_child(brasa)
	brasa.position = LAG + Vector3(2.0, 0.6, 6.0)
	# Monte: cumbre abierta
	_caja(Vector3(36.0, 0.3, 36.0), MON + Vector3(0, -0.15, 0), _mat(Color(0.5, 0.52, 0.34)))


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
	await Dialogos.cuento(host, ui, "rs_narr_ctx", "Contexto · Las fuentes", "Continuar")
	# 1. La tumba vacía
	var mag: Node3D = _p("Aldeana", TUM + Vector3(0, 0.0, 6.0), 500, ["Walk", "Idle"], TUM + Vector3(0, 0, -6.0))
	var ang: Node3D = _p("Aldeano", TUM + Vector3(-2.5, 0.0, -3.0), 501, ["Idle"], mag.position)
	gente = [mag, ang]
	_camara_a(TUM + Vector3(6.0, 2.2, 12.0), TUM + Vector3(0, 1.4, -2.0), 0.1)
	await ui.fundir(0.0, 1.0)
	ui.aviso("Capítulo 19 · El primer día de la semana, de madrugada")
	await Dialogos.cuento(host, ui, "rs_narr_1", "Juan 20 · La tumba", "Continuar")
	var tw := create_tween()
	tw.tween_property(mag, "position", TUM + Vector3(0, 0.0, -1.5), 4.0)
	await tw.finished
	Modelos.anim(mag, ["Idle"], 0.2)
	await Dialogos.decir(host, subs, "rs_angel")
	mesias = _p("Yahushua", TUM + Vector3(2.0, 0.0, 3.5), 9, ["Idle"], mag.position)
	await Dialogos.decir(host, subs, "rs_yahushua_1")
	await Dialogos.decir(host, subs, "rs_miryam")
	await Dialogos.decir(host, subs, "rs_yahushua_2")
	ui.aviso("Poder de fe +15%")
	_sumar_fe(15.0)
	# 2. Camino de Emaús
	await ui.fundir(1.0, 0.8)
	_vaciar_gente()
	_quedar(mesias, EMA + Vector3(0, 0.0, 2.0), EMA + Vector3(0, 0.0, 8.0))
	var c1: Node3D = _p("Aldeano", EMA + Vector3(-1.5, 0.0, 4.0), 502, ["Idle"], EMA + Vector3(0, 0, 2.0))
	var c2: Node3D = _p("Aldeano", EMA + Vector3(1.5, 0.0, 4.0), 503, ["Idle"], EMA + Vector3(0, 0, 2.0))
	gente = [c1, c2]
	_camara_a(EMA + Vector3(6.0, 2.0, 12.0), EMA + Vector3(0, 1.3, 4.5), 0.1)
	await ui.fundir(0.0, 0.8)
	await Dialogos.cuento(host, ui, "rs_narr_2", "Lucas 24 · Camino a Emaús", "Continuar")
	await Dialogos.decir(host, subs, "rs_cleofas")
	await Dialogos.decir(host, subs, "rs_yahushua_3")
	await Dialogos.decir(host, subs, "rs_yahushua_4")
	await Dialogos.decir(host, subs, "rs_cleofas_2")
	ui.aviso("Poder de fe +15%")
	_sumar_fe(15.0)
	# 3. Aposento alto
	await ui.fundir(1.0, 0.8)
	_vaciar_gente()
	var posiciones: Array = [Vector3(-6.0, 0, 2.0), Vector3(-3.0, 0, 3.5), Vector3(0.0, 0, 4.2), Vector3(3.0, 0, 3.5), Vector3(6.0, 0, 2.0), Vector3(-5.0, 0, 6.0), Vector3(5.0, 0, 6.0)]
	var toma: Node3D = null
	for k in posiciones.size():
		var d: Node3D = _p("Aldeano", SAL + (posiciones[k] as Vector3), 510 + k, ["Idle"], SAL + Vector3(0, 0, -4.0))
		gente.append(d)
		if k == 3:
			toma = d
	_quedar(mesias, SAL + Vector3(0, 0.0, -3.0), SAL + Vector3(0, 0.0, 6.0))
	_camara_a(SAL + Vector3(0, 3.5, 10.0), SAL + Vector3(0, 1.3, 0.0), 0.1)
	await ui.fundir(0.0, 0.8)
	await Dialogos.cuento(host, ui, "rs_narr_3", "Juan 20 · Las puertas cerradas", "Continuar")
	await Dialogos.decir(host, subs, "rs_yahushua_5")
	await Dialogos.decir(host, subs, "rs_toma")
	await Dialogos.decir(host, subs, "rs_yahushua_6")
	ui.aviso("Poder de fe +20%")
	_sumar_fe(20.0)
	# 4. El lago
	await ui.fundir(1.0, 0.8)
	_vaciar_gente()
	_quedar(mesias, LAG + Vector3(0, 0.0, 5.0), LAG + Vector3(0, 0.0, 12.0))
	var kefa: Node3D = _p("Aldeano", LAG + Vector3(-2.2, 0.0, 9.0), 520, ["Idle"], mesias.position)
	var yoj: Node3D = _p("Aldeano", LAG + Vector3(2.0, 0.0, 10.0), 521, ["Idle"], mesias.position)
	gente = [kefa, yoj]
	_camara_a(LAG + Vector3(7.0, 2.0, 14.0), LAG + Vector3(0, 1.2, 7.0), 0.1)
	await ui.fundir(0.0, 0.8)
	await Dialogos.cuento(host, ui, "rs_narr_4", "Juan 21 · A la orilla del lago", "Continuar")
	await Dialogos.decir(host, subs, "rs_yahushua_7")
	await Dialogos.decir(host, subs, "rs_kefa")
	await Dialogos.decir(host, subs, "rs_yahushua_8")
	ui.aviso("Poder de fe +20%")
	_sumar_fe(20.0)
	# 5. El monte: la gran comisión y la ascensión
	await ui.fundir(1.0, 0.8)
	_vaciar_gente()
	_quedar(mesias, MON + Vector3(0, 0.0, 0.0), MON + Vector3(0, 0.0, 8.0))
	for k2 in 5:
		var dd: Node3D = _p("Aldeano" if k2 % 2 == 0 else "Aldeana", MON + Vector3(-6.0 + float(k2) * 3.0, 0.0, 8.0 + float(k2 % 2) * 1.2), 530 + k2, ["Idle"], MON)
		gente.append(dd)
	_camara_a(MON + Vector3(5.0, 2.0, 14.0), MON + Vector3(0, 1.6, 1.0), 0.1)
	await ui.fundir(0.0, 0.8)
	await Dialogos.cuento(host, ui, "rs_narr_5", "Hechos 1 · El monte", "Continuar")
	await Dialogos.decir(host, subs, "rs_yahushua_9")
	await Dialogos.decir(host, subs, "rs_yahushua_10")
	ui.aviso("Una nube lo cubrió de su vista")
	await ui.fundir(1.0, 2.5)
	mesias.visible = false
	await Dialogos.cuento(host, ui, "rs_narr_6", "Hechos 1 · Varones de Galilea", "Continuar")
	ui.aviso("Poder de fe +25%")
	_sumar_fe(25.0)

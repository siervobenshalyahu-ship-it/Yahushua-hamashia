class_name Shavuot
extends Presentacion
## Capítulo 20 (epílogo): Shavuot, el derramamiento del Ruaj HaKodesh y el sermón de Kefa.
## Fuentes: Hechos 1:12-2:41; Joel 3:1-5 (2:28-32); Éxodo 19-20 (la Torá en el Sinaí); Levítico 23:15-21; Jeremías 31:33; Ezequiel 36:26-27.
## Contexto: Mishná, Bikurim 3 (la procesión de los primeros frutos a Yerushalayim); Jubileos 6:17-21 (Shavuot como fiesta del
## pacto); Qumrán, Regla de la Comunidad 1QS 1:16-2:18 (la renovación anual del pacto en Shavuot); Talmud, Shabat 88b
## (en el Sinaí, cada palabra de Elohim se oyó en setenta lenguas). Contexto histórico.

var SAL := Vector3(3600.0, 0.0, 0.0)
var PLZ := Vector3(3600.0, 0.0, -300.0)
var gente: Array = []


func armar() -> void:
	super.armar()
	var piedra: Material = _mat(Color(0.84, 0.78, 0.64))
	var madera: Material = _mat(Color(0.38, 0.25, 0.13))
	_caja(Vector3(24.0, 0.3, 20.0), SAL + Vector3(0, -0.15, 0), _mat(Color(0.72, 0.66, 0.52)))
	for sx in [-12.0, 12.0]:
		_caja(Vector3(0.6, 5.0, 20.0), SAL + Vector3(sx, 2.5, 0), piedra)
	_caja(Vector3(24.6, 5.0, 0.6), SAL + Vector3(0, 2.5, -10.0), piedra)
	_caja(Vector3(24.6, 0.4, 20.6), SAL + Vector3(0, 5.2, 0), _mat(Color(0.5, 0.38, 0.25)))
	_caja(Vector3(8.0, 0.5, 1.4), SAL + Vector3(0, 0.55, -6.0), madera)
	_caja(Vector3(50.0, 0.4, 44.0), PLZ + Vector3(0, -0.2, 0), piedra)
	for k in 6:
		_cilindro(0.55, 8.0, PLZ + Vector3(-17.5 + float(k) * 7.0, 4.0, -18.0), _mat(Color(0.95, 0.93, 0.88)))
	_caja(Vector3(40.0, 1.0, 3.0), PLZ + Vector3(0, 8.5, -18.0), _mat(Color(0.95, 0.93, 0.88)))
	_caja(Vector3(5.0, 1.0, 3.0), PLZ + Vector3(0, 0.5, -10.0), madera)
	# Canastas de primeros frutos en el suelo
	for k2 in 4:
		_cilindro(0.35, 0.3, PLZ + Vector3(-9.0 + float(k2) * 6.0, 0.15, 12.0), _mat(Color(0.65, 0.5, 0.25)))


func _vaciar_gente() -> void:
	for q in gente:
		if is_instance_valid(q):
			(q as Node3D).queue_free()
	gente.clear()


func reproducir() -> void:
	armar()
	bebe.visible = false
	await ui.fundir(1.0, 0.01)
	await Dialogos.cuento(host, ui, "sh_narr_ctx", "Contexto · Shavuot", "Continuar")
	# 1. El aposento alto: esperan juntos
	var kefa: Node3D = _p("Aldeano", SAL + Vector3(0, 0.0, -3.0), 600, ["Idle"], SAL + Vector3(0, 0, 6.0))
	var yoj: Node3D = _p("Aldeano", SAL + Vector3(-3.0, 0.0, 1.0), 601, ["Idle"], kefa.position)
	gente = [kefa, yoj]
	var miriam: Node3D = _p("Aldeana", SAL + Vector3(3.0, 0.0, 1.0), 602, ["Idle"], kefa.position)
	gente.append(miriam)
	for k in 6:
		var d: Node3D = _p("Aldeano" if k % 2 == 0 else "Aldeana", SAL + Vector3(-7.0 + float(k) * 2.8, 0.0, 4.5 + float(k % 2) * 1.4), 603 + k, ["Idle"], kefa.position)
		gente.append(d)
	_camara_a(SAL + Vector3(0.0, 3.2, 10.0), SAL + Vector3(0, 1.4, 0.0), 0.1)
	await ui.fundir(0.0, 1.0)
	ui.aviso("Capítulo 20 · Shavuot, cincuenta días después")
	await Dialogos.cuento(host, ui, "sh_narr_1", "Hechos 1 · Esperaban unánimes", "Continuar")
	# 2. El Ruaj desciende: luz cálida sobre cada uno, sin objetos flotantes
	var luces: Array = []
	for q in gente:
		var l := OmniLight3D.new()
		l.light_color = Color(1.0, 0.6, 0.2)
		l.omni_range = 2.6
		l.light_energy = 0.0
		add_child(l)
		l.position = (q as Node3D).position + Vector3(0, 2.3, 0)
		luces.append(l)
	var tw := create_tween().set_parallel(true)
	for l2 in luces:
		tw.tween_property(l2, "light_energy", 3.0, 2.0)
	await tw.finished
	ui.aviso("Se les aparecieron lenguas repartidas, como de fuego, y se asentaron sobre cada uno")
	await Dialogos.decir(host, subs, "sh_ruaj")
	await Dialogos.decir(host, subs, "sh_yojanan")
	ui.aviso("Poder de fe +25%")
	_sumar_fe(25.0)
	await ui.fundir(1.0, 0.8)
	for l3 in luces:
		(l3 as Node).queue_free()
	_vaciar_gente()
	# 3. El Templo: los peregrinos oyen cada uno en su lengua; Kefa predica
	kefa = _p("Aldeano", PLZ + Vector3(0, 1.0, -9.5), 620, ["Idle"], PLZ + Vector3(0, 0, 10.0))
	gente = [kefa]
	for k3 in 10:
		var pe: Node3D = _p("Aldeano" if k3 % 3 != 0 else "Aldeana", PLZ + Vector3(-11.0 + float(k3) * 2.4, 0.0, 6.0 + float(k3 % 3) * 2.2), 630 + k3, ["Idle"], kefa.position)
		gente.append(pe)
	_camara_a(PLZ + Vector3(7.0, 2.4, 16.0), PLZ + Vector3(0, 1.6, -4.0), 0.1)
	await ui.fundir(0.0, 0.8)
	await Dialogos.cuento(host, ui, "sh_narr_2", "Hechos 2 · Las lenguas", "Continuar")
	await Dialogos.decir(host, subs, "sh_pueblo")
	await Dialogos.decir(host, subs, "sh_kefa_1")
	await Dialogos.decir(host, subs, "sh_kefa_2")
	await Dialogos.decir(host, subs, "sh_pueblo_2")
	await Dialogos.decir(host, subs, "sh_kefa_3")
	await Dialogos.cuento(host, ui, "sh_narr_3", "Hechos 2 · Tres mil almas", "Continuar")
	ui.aviso("Poder de fe +30%")
	_sumar_fe(30.0)
	await ui.fundir(1.0, 1.5)

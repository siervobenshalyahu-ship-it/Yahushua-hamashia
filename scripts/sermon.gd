class_name Sermon
extends Presentacion
## Capítulo 10: la sinagoga de Natzrat y el Sermón del Monte.
## Fuentes: Lucas 4:16-30; Isaías 61:1-2; Mateo 5-7 (Bienaventuranzas, Padre Nuestro, Regla de Oro);
## Mishná, Megilá 4 (orden de las lecturas en la sinagoga); 11Q13 de Qumrán (Isaías 61:1-2 leído como liberación mesiánica);
## Talmud, Shabat 31a (Hilel: «lo que odias, no lo hagas a tu prójimo»): contexto histórico y judío de la época.

var SIN := Vector3(-300.0, 0.0, 300.0)
var MON := Vector3(0.0, 0.0, -400.0)
var mesias: Node3D
var gente: Array = []


func armar() -> void:
	super.armar()
	var piedra: Material = _mat(Color(0.82, 0.76, 0.62))
	var madera: Material = _mat(Color(0.4, 0.27, 0.14))
	# Sinagoga de Natzrat: sala con columnas, bancos de piedra en U y la bimá con la mesa de lectura
	_caja(Vector3(22.0, 0.3, 18.0), SIN + Vector3(0, -0.15, 0), _mat(Color(0.7, 0.64, 0.5)))
	for sx in [-8.0, 8.0]:
		for sz in [-6.0, 0.0, 6.0]:
			_cilindro(0.35, 5.0, SIN + Vector3(sx, 2.5, sz), piedra)
	_caja(Vector3(22.0, 0.4, 18.0), SIN + Vector3(0, 5.2, 0), piedra)
	for k in 3:
		_caja(Vector3(0.6, 0.5, 14.0 - float(k) * 3.0), SIN + Vector3(-9.0 + float(k) * 1.0, 0.25, 0), piedra)
		_caja(Vector3(0.6, 0.5, 14.0 - float(k) * 3.0), SIN + Vector3(9.0 - float(k) * 1.0, 0.25, 0), piedra)
	_caja(Vector3(5.0, 0.5, 3.0), SIN + Vector3(0, 0.25, -6.0), piedra)
	_caja(Vector3(1.4, 1.0, 0.8), SIN + Vector3(0, 1.0, -6.0), madera)
	_caja(Vector3(1.0, 0.1, 0.7), SIN + Vector3(0, 1.55, -6.0), _mat(Color(0.9, 0.86, 0.7)))
	# Monte de las Bienaventuranzas: una colina verde con una explanada arriba
	var cm := CylinderMesh.new()
	cm.top_radius = 12.0
	cm.bottom_radius = 40.0
	cm.height = 10.0
	cm.radial_segments = 10
	var colina := MeshInstance3D.new()
	colina.mesh = cm
	colina.material_override = _mat(Color(0.42, 0.55, 0.28))
	add_child(colina)
	colina.position = MON + Vector3(0, 5.0, 0)


func reproducir() -> void:
	armar()
	bebe.visible = false
	await ui.fundir(1.0, 0.01)
	await Dialogos.cuento(host, ui, "sm_narr_ctx", "La sinagoga y el Mesías · Contexto", "Continuar")
	await Dialogos.cuento(host, ui, "sm_narr_1", "Natzrat · Shabat", "Entrar a la sinagoga")
	# 1. La sinagoga de Natzrat
	mesias = _p("Yahushua", SIN + Vector3(0, 0.5, -4.2), 9, ["Idle", "Idle_Loop"], SIN + Vector3(0, 0.5, 6.0))
	var roles: Array = ["Aldeano", "Aldeana", "Perush", "Levi", "Aldeano", "Aldeana", "Aldeano", "Perush"]
	for k in roles.size():
		var lado: float = -1.0 if k % 2 == 0 else 1.0
		var g: Node3D = _p(str(roles[k]), SIN + Vector3(lado * (6.2 + float(k / 2) * 0.9), 0.5, -3.0 + float(k / 2) * 2.2), 110 + k, ["Sitting_Idle", "Sitting_Idle_Loop", "Idle"], SIN + Vector3(0, 0.5, -4.2))
		gente.append(g)
	_camara_a(SIN + Vector3(0.0, 1.9, 7.5), SIN + Vector3(0.0, 1.1, -5.0), 0.1)
	await ui.fundir(0.0, 0.8)
	ui.aviso("Capítulo 10 · La sinagoga de Natzrat")
	await Dialogos.decir(host, subs, "sm_isaias")
	await Dialogos.decir(host, subs, "sm_yahushua_1")
	ui.aviso("Todos tenían los ojos fijos en él · Poder de fe +10%")
	_sumar_fe(10.0)
	await Dialogos.decir(host, subs, "sm_pueblo")
	await Dialogos.decir(host, subs, "sm_yahushua_2")
	await Dialogos.cuento(host, ui, "sm_narr_2", "Natzrat · Lo echan de la ciudad", "Continuar")
	# 2. El Sermón del Monte
	await ui.fundir(1.0, 0.8)
	for n in gente:
		if is_instance_valid(n):
			(n as Node3D).queue_free()
	gente.clear()
	mesias.position = MON + Vector3(0, 10.0, -2.0)
	mesias.look_at(MON + Vector3(0, 10.0, 6.0), Vector3.UP)
	for k2 in 12:
		var a: float = float(k2) * 0.55 - 3.0
		var g2: Node3D = _p("Aldeano" if k2 % 3 != 0 else "Aldeana", MON + Vector3(sin(a) * 5.5, 10.0, 4.5 + absf(cos(a)) * 3.5), 130 + k2, ["Sitting_Idle", "Sitting_Idle_Loop", "Idle"], MON + Vector3(0, 10.0, -2.0))
		gente.append(g2)
	_camara_a(MON + Vector3(3.0, 11.8, 14.0), MON + Vector3(0.0, 10.8, 0.5), 0.1)
	await ui.fundir(0.0, 0.8)
	await Dialogos.cuento(host, ui, "sm_narr_monte", "El monte · Sermón", "Escuchar")
	Modelos.anim(mesias, ["Idle_Talking", "Idle_Talking_Loop", "Idle"], 0.2)
	await Dialogos.decir(host, subs, "sm_beat_1")
	await Dialogos.cuento(host, ui, "sm_beat_todas", "Las Bienaventuranzas · Mateo 5:3-10", "Continuar")
	ui.aviso("Bienaventurados · Poder de fe +15%")
	_sumar_fe(15.0)
	await Dialogos.decir(host, subs, "sm_abinu")
	await Dialogos.decir(host, subs, "sm_hillel")
	ui.aviso("La Regla de Oro · Poder de fe +20%")
	_sumar_fe(20.0)
	await ui.fundir(1.0, 1.0)

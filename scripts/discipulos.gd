class_name Discipulos
extends Presentacion
## Capítulo 9: Galilea, los primeros discípulos y las bodas de Caná.
## Fuentes: Mateo 4:12-22; Juan 1:35-51 y 2:1-11; Isaías 9:1-2 (Galilea de los gentiles);
## la esperanza mesiánica de la época: Salmos de Salomón 17, el rollo 4Q521 de Qumrán (el Mesías sana, resucita y anuncia buenas nuevas)
## y el Targum de Isaías 52-53 («mi siervo el Mesías»): contexto histórico y textos de la época.

const RUTAS_GALILEA := [
	{"nombre": "Por el valle del Jordán hacia el lago", "desc": "subiendo por el río hasta el mar de Galilea: palmeras, pastores y caravanas.",
		"largo": 240.0, "suelo": Color(0.7, 0.68, 0.44), "arboles": "palmas", "rocas": 4, "muertos": 0, "buitres": 0,
		"mapa": [Vector2(0.5, 0.88), Vector2(0.52, 0.7), Vector2(0.5, 0.5), Vector2(0.48, 0.3), Vector2(0.5, 0.1)],
		"eventos": [{"x": 80.0, "tipo": "perros", "n": 2}, {"x": 160.0, "tipo": "ladrones", "n": 2}]},
	{"nombre": "Por los montes de Galilea", "desc": "el camino de las colinas verdes: olivos, rebaños y alguna patrulla romana.",
		"largo": 260.0, "suelo": Color(0.58, 0.62, 0.38), "arboles": "olivos", "rocas": 6, "muertos": 0, "buitres": 0,
		"mapa": [Vector2(0.5, 0.88), Vector2(0.4, 0.7), Vector2(0.4, 0.5), Vector2(0.46, 0.3), Vector2(0.5, 0.1)],
		"eventos": [{"x": 70.0, "tipo": "soldados", "n": 2}, {"x": 140.0, "tipo": "lobos", "n": 2}, {"x": 205.0, "tipo": "perros", "n": 2}]},
]

var GAL := Vector3(-300.0, 0.0, -300.0)
var mesias: Node3D
var pescadores: Array = []
var tinajas: Array = []


func armar() -> void:
	super.armar()
	escala_ruta = 0.5
	var arena: Material = _mat(Color(0.8, 0.72, 0.52))
	var madera: Material = _mat(Color(0.45, 0.3, 0.16))
	# Orilla del mar de Galilea con una barca
	_caja(Vector3(60.0, 0.4, 40.0), GAL + Vector3(0, -0.25, 0), arena)
	var ma := StandardMaterial3D.new()
	ma.albedo_color = Color(0.2, 0.42, 0.55, 0.85)
	ma.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_caja(Vector3(60.0, 1.0, 22.0), GAL + Vector3(0, -0.3, -14.0), ma)
	_caja(Vector3(5.0, 0.5, 1.8), GAL + Vector3(-3.0, 0.1, -4.5), madera)
	_caja(Vector3(0.2, 0.8, 1.8), GAL + Vector3(-5.4, 0.5, -4.5), madera)
	_caja(Vector3(0.2, 0.8, 1.8), GAL + Vector3(-0.6, 0.5, -4.5), madera)
	_cilindro(0.06, 3.5, GAL + Vector3(-3.0, 2.0, -4.5), madera)
	# Boda en Caná: mesas largas y seis tinajas de piedra
	var CANA := Vector3(-300.0, 0.0, -230.0)
	var tela: Material = _mat(Color(0.9, 0.85, 0.7))
	_caja(Vector3(40.0, 0.4, 30.0), CANA + Vector3(0, -0.25, 0), _mat(Color(0.74, 0.66, 0.46)))
	for k in 3:
		_caja(Vector3(9.0, 0.12, 1.2), CANA + Vector3(0, 0.95, -4.0 + float(k) * 3.0), madera)
		_caja(Vector3(9.0, 0.7, 0.3), CANA + Vector3(0, 0.35, -4.0 + float(k) * 3.0), tela)
	var piedra: Material = _mat(Color(0.78, 0.72, 0.58))
	for k2 in 6:
		var t: MeshInstance3D = _cilindro(0.45, 1.0, CANA + Vector3(-4.0 + float(k2) * 1.6, 0.5, 6.5), piedra)
		tinajas.append(t)


func _cana() -> Vector3:
	return Vector3(-300.0, 0.0, -230.0)


func reproducir() -> void:
	armar()
	bebe.visible = false
	await ui.fundir(1.0, 0.01)
	await Dialogos.cuento(host, ui, "ds_narr_ctx", "El Mesías esperado · Contexto de la época", "Continuar")
	await Dialogos.cuento(host, ui, "ds_narr_1", "Galilea de los gentiles", "Ir a Galilea")
	var camino: String = await _viaje("Hacia Galilea", RUTAS_GALILEA, "Yosef")
	camara.current = true
	await ui.fundir(1.0, 0.6)
	# 1. Los dos primeros que lo siguen (Juan 1:37-39)
	mesias = _p("Yahushua", GAL + Vector3(0, 0, 6.0), 9, ["Idle", "Idle_Loop"], GAL + Vector3(0, 0, 12.0))
	var andres: Node3D = _p("Aldeano", GAL + Vector3(-2.5, 0, 10.0), 61, ["Idle", "Idle_Loop"], GAL + Vector3(0, 0, 6.0))
	_camara_a(GAL + Vector3(3.0, 1.7, 1.0), GAL + Vector3(-1.0, 1.0, 8.0), 0.1)
	await ui.fundir(0.0, 0.8)
	ui.aviso("Capítulo 9 · Los primeros discípulos · " + camino)
	_ir(andres, GAL + Vector3(-1.0, 0, 7.4), 2.0, ["Walk", "Walk_Loop"])
	await _esperar(2.2)
	await Dialogos.decir(host, subs, "ds_andres")
	await Dialogos.decir(host, subs, "ds_yahushua_1")
	ui.aviso("Andrés lo sigue · Poder de fe +10%")
	_sumar_fe(10.0)
	# 2. Los pescadores del lago: «Venid en pos de mí» (Mateo 4:18-22)
	await ui.fundir(1.0, 0.6)
	for k in 4:
		var f: Node3D = _p("Aldeano", GAL + Vector3(-6.0 + float(k) * 1.4, 0, -2.2 + float(k % 2) * 0.8), 70 + k, ["Idle", "Idle_Loop"], GAL + Vector3(0, 0, 8.0))
		pescadores.append(f)
	mesias.position = GAL + Vector3(1.0, 0, 3.5)
	mesias.look_at(GAL + Vector3(-3.0, 0, -2.0), Vector3.UP)
	_camara_a(GAL + Vector3(5.0, 1.7, 7.0), GAL + Vector3(-3.0, 0.9, -1.0), 0.1)
	await ui.fundir(0.0, 0.8)
	await Dialogos.decir(host, subs, "ds_yahushua_2")
	for pf in pescadores:
		_ir(pf as Node3D, GAL + Vector3(0.0, 0, 2.5 + randf_range(0.0, 2.0)), 2.4, ["Walk", "Walk_Loop"])
	await _esperar(2.6)
	ui.aviso("Shimón, Andrés, Yaakov y Yojanán dejan las redes · Poder de fe +15%")
	_sumar_fe(15.0)
	# 3. Natanael: «¿De Natzrat puede salir algo bueno?» (Juan 1:45-51)
	var nat: Node3D = _p("Aldeano", GAL + Vector3(6.0, 0, 5.0), 88, ["Idle", "Idle_Loop"], GAL + Vector3(1.0, 0, 3.5))
	_camara_a(GAL + Vector3(2.0, 1.6, 9.0), GAL + Vector3(3.5, 1.0, 4.2), 1.0)
	await Dialogos.decir(host, subs, "ds_natanael")
	await Dialogos.decir(host, subs, "ds_felipe")
	Modelos.anim(nat, ["Idle_Talking", "Idle_Talking_Loop", "Idle"], 0.2)
	ui.aviso("Natanael cree · Poder de fe +10%")
	_sumar_fe(10.0)
	# 4. Las bodas de Caná: el agua se hace vino (Juan 2:1-11)
	await ui.fundir(1.0, 0.8)
	var c: Vector3 = _cana()
	mesias.position = c + Vector3(-1.0, 0, 4.5)
	mesias.look_at(c + Vector3(0, 0, 8.0), Vector3.UP)
	for k2 in 8:
		_p("Aldeano" if k2 % 2 == 0 else "Aldeana", c + Vector3(-5.0 + float(k2 % 4) * 3.2, 0, -5.5 + float(k2 / 4) * 3.0), 90 + k2, ["Sitting_Idle", "Sitting_Idle_Loop", "Idle"], c + Vector3(0, 0, -2.0))
	var mir2: Node3D = _p("Miriam", c + Vector3(1.0, 0, 3.8), 5, ["Idle", "Idle_Loop"], c + Vector3(-1.0, 0, 4.5))
	var servidor: Node3D = _p("Aldeano", c + Vector3(3.5, 0, 5.0), 99, ["Idle", "Idle_Loop"], c + Vector3(1.0, 0, 3.8))
	_camara_a(c + Vector3(5.0, 1.7, 9.5), c + Vector3(0.0, 1.0, 5.0), 0.1)
	await ui.fundir(0.0, 0.8)
	ui.aviso("Caná de Galilea · Una boda")
	await Dialogos.decir(host, subs, "ds_miriam_1")
	await Dialogos.decir(host, subs, "ds_yahushua_3")
	Modelos.anim(mir2, ["Idle_Talking", "Idle_Talking_Loop", "Idle"], 0.2)
	await Dialogos.decir(host, subs, "ds_miriam_2")
	await Dialogos.decir(host, subs, "ds_yahushua_4")
	# Los servidores llenan las seis tinajas con agua…
	var agua := StandardMaterial3D.new()
	agua.albedo_color = Color(0.4, 0.65, 0.85)
	for t in tinajas:
		(t as MeshInstance3D).material_override = agua
	ui.aviso("Los servidores llenan las seis tinajas de agua…")
	await _esperar(2.4)
	# …y el agua se hace vino
	var vino := StandardMaterial3D.new()
	vino.albedo_color = Color(0.45, 0.05, 0.12)
	for t2 in tinajas:
		(t2 as MeshInstance3D).material_override = vino
	ui.aviso("El agua se hizo vino")
	Modelos.anim(servidor, ["Idle_Talking", "Idle_Talking_Loop", "Idle"], 0.2)
	await _esperar(1.6)
	await Dialogos.decir(host, subs, "ds_maestresala")
	ui.aviso("La primera señal en Caná · Poder de fe +25%")
	_sumar_fe(25.0)
	await Dialogos.cuento(host, ui, "ds_narr_fin", "Caná de Galilea", "Continuar")
	await ui.fundir(1.0, 1.0)

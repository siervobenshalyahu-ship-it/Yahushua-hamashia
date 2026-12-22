class_name Doce
extends Presentacion
## Capítulo 6: Yahushua a los doce años en el Templo.
## Fuentes: Lucas 2:41-52; Salmo 122:1 y los Cánticos de las Subidas (Salmos 120-134) que cantaban los peregrinos;
## Pirkei Avot 5:21 (a los 13 años, a los mandamientos: contexto judío); Josefo, Antigüedades 20.118 (los peregrinos galileos
## que subían por Samaria corrían peligro) y Guerra 6.9.3 (multitudes en la Pascua): contexto histórico.

const RUTAS_SUBIDA := [
	{"nombre": "Por el valle del Jordán", "desc": "el camino de los peregrinos galileos: evita Samaria, bordea el río y sube por Jericó. Largo, con ladrones.",
		"largo": 280.0, "suelo": Color(0.8, 0.7, 0.48), "arboles": "palmas", "rocas": 6, "muertos": 1, "buitres": 1,
		"mapa": [Vector2(0.5, 0.1), Vector2(0.58, 0.28), Vector2(0.6, 0.5), Vector2(0.56, 0.7), Vector2(0.5, 0.88)],
		"eventos": [{"x": 70.0, "tipo": "perros", "n": 2}, {"x": 140.0, "tipo": "ladrones", "n": 2}, {"x": 215.0, "tipo": "soldados", "n": 2}]},
	{"nombre": "Por Samaria", "desc": "el camino corto por las montañas: más rápido, pero hay tensión con los samaritanos y bandas armadas.",
		"largo": 220.0, "suelo": Color(0.7, 0.62, 0.42), "arboles": "olivos", "rocas": 10, "muertos": 2, "buitres": 2,
		"mapa": [Vector2(0.5, 0.1), Vector2(0.46, 0.3), Vector2(0.48, 0.5), Vector2(0.5, 0.7), Vector2(0.5, 0.88)],
		"eventos": [{"x": 60.0, "tipo": "ladrones", "n": 3}, {"x": 120.0, "tipo": "lobos", "n": 2}, {"x": 175.0, "tipo": "soldados", "n": 3}]},
]

var rabinos: Array = []
var nino: Node3D


func armar() -> void:
	super.armar()
	escala_ruta = 0.5
	# Pórtico del Templo: bancos de piedra y un candelabro
	var piedra: Material = _mat(Color(0.8, 0.74, 0.6))
	for k in 5:
		_caja(Vector3(1.6, 0.45, 0.5), CASA + Vector3(-2.6 + float(k % 3) * 2.6, 0.22, -1.2 - float(k / 3) * 1.4), piedra)
	for sx in [-1.0, 1.0]:
		_cilindro(0.22, 3.0, CASA + Vector3(sx * 3.3, 1.5, 2.4), piedra)
	_cilindro(0.04, 1.5, CASA + Vector3(0.0, 0.75, -3.0), _mat(Color(0.8, 0.62, 0.2)))
	for k2 in 7:
		var br: MeshInstance3D = _cilindro(0.015, 0.45, CASA + Vector3(-0.45 + float(k2) * 0.15, 1.6, -3.0), _mat(Color(0.8, 0.62, 0.2)))
		br.scale.y = 1.0


func reproducir() -> void:
	armar()
	bebe.visible = false
	await ui.fundir(1.0, 0.01)
	await Dialogos.cuento(host, ui, "dc_narr_1", "Natzrat · Pascua del año doce")
	yos = _p("Yosef", CASA + Vector3(1.4, 0, 1.2), 1, ["Idle", "Idle_Loop"], CASA + Vector3(0, 0, 4.0))
	mir = _p("Miriam", CASA + Vector3(-1.2, 0, 1.2), 5, ["Idle", "Idle_Loop"], CASA + Vector3(0, 0, 4.0))
	nino = _p("Nino", CASA + Vector3(0.1, 0, 1.6), 2, ["Idle", "Idle_Loop"], CASA + Vector3(0, 0, 4.0))
	_camara_a(CASA + Vector3(0.2, 1.7, 5.6), CASA + Vector3(0.1, 1.1, 1.4), 0.1)
	await ui.fundir(0.0, 0.8)
	ui.aviso("Capítulo 6 · El niño en el Templo")
	await Dialogos.decir(host, subs, "dc_salmo")
	# 1. La subida a Yerushalayim con la caravana de peregrinos
	acompanante2 = "Nino"
	var camino: String = await _viaje("La subida a Yerushalayim", RUTAS_SUBIDA, "Yosef")
	camara.current = true
	await ui.fundir(1.0, 0.6)
	await Dialogos.cuento(host, ui, "dc_narr_2", "Yerushalayim · La fiesta", "Volver con la caravana")
	# 2. Regreso: no lo encuentran
	yos.position = CASA + Vector3(1.4, 0, 1.2)
	mir.position = CASA + Vector3(-1.2, 0, 1.2)
	nino.visible = false
	_camara_a(CASA + Vector3(0.2, 1.7, 5.6), CASA + Vector3(0.1, 1.1, 1.4), 0.1)
	await ui.fundir(0.0, 0.8)
	ui.aviso("Un día de camino · el niño no está")
	await Dialogos.decir(host, subs, "dc_miriam_1")
	ui.aviso("Primer día de búsqueda · entre parientes y conocidos")
	await _esperar(1.6)
	await ui.fundir(1.0, 0.5)
	ui.aviso("Segundo día · las calles de Yerushalayim")
	await _esperar(1.4)
	ui.aviso("Tercer día · el Templo")
	await _esperar(1.4)
	# 3. En el Templo, entre los maestros (Lucas 2:46-47)
	yos.position = CASA + Vector3(1.8, 0, 3.6)
	mir.position = CASA + Vector3(-0.8, 0, 3.6)
	yos.look_at(CASA + Vector3(0.0, 0, 0.0), Vector3.UP)
	mir.look_at(CASA + Vector3(0.0, 0, 0.0), Vector3.UP)
	nino.position = CASA + Vector3(0.0, 0.45, -0.2)
	nino.look_at(CASA + Vector3(0.0, 0.45, 1.6), Vector3.UP)
	nino.visible = true
	Modelos.anim(nino, ["Sitting_Idle", "Sitting_Idle_Loop", "Idle_Talking", "Idle"], 0.0)
	var roles: Array = ["Perush", "Kohen", "Levi", "Perush"]
	var pos: Array = [Vector3(-2.2, 0.45, -0.4), Vector3(2.2, 0.45, -0.4), Vector3(-1.4, 0.45, -1.8), Vector3(1.4, 0.45, -1.8)]
	for k in 4:
		var r: Node3D = _p(str(roles[k]), CASA + (pos[k] as Vector3), 20 + k, ["Sitting_Idle", "Sitting_Idle_Loop", "Idle"], CASA + Vector3(0.0, 0.45, -0.2))
		rabinos.append(r)
		_banco_bajo(r)
	_banco_bajo(nino)
	_camara_a(CASA + Vector3(0.4, 1.7, 3.2), CASA + Vector3(0.0, 0.9, -0.4), 0.1)
	await ui.fundir(0.0, 0.8)
	await Dialogos.cuento(host, ui, "dc_narr_3", "El Templo · Entre los maestros", "Continuar")
	await Dialogos.decir(host, subs, "dc_rabi_1")
	ui.aviso("Todos se asombran de su entendimiento · Poder de fe +20%")
	_sumar_fe(20.0)
	# 4. Sus padres lo encuentran
	_ir(mir, CASA + Vector3(-0.6, 0, 1.4), 1.8, ["Walk", "Walk_Loop"])
	await _ir(yos, CASA + Vector3(1.0, 0, 1.4), 1.8, ["Walk", "Walk_Loop"])
	Modelos.anim(nino, ["Idle", "Idle_Loop"], 0.2)
	await Dialogos.decir(host, subs, "dc_miriam_2")
	await Dialogos.decir(host, subs, "dc_nino_1")
	ui.aviso("«¿No sabíais que en la casa de mi Padre me conviene estar?» (Lucas 2:49)")
	await _esperar(2.2)
	await Dialogos.cuento(host, ui, "dc_narr_4", "Natzrat · Sujeto a ellos", "Continuar")
	ui.aviso("Poder de fe +20%")
	_sumar_fe(20.0)
	await ui.fundir(1.0, 1.0)


## Banco de piedra blanca bajo alguien sentado: la altura se mide desde su cadera, así nadie queda sentado en el aire.
func _banco_bajo(quien: Node3D) -> void:
	await _esperar(0.5)
	if not is_instance_valid(quien):
		return
	var skel := quien.find_child("Skeleton3D", true, false) as Skeleton3D
	if skel == null or skel.find_bone("pelvis") < 0:
		return
	var cadera: Vector3 = skel.global_transform * skel.get_bone_global_pose(skel.find_bone("pelvis")).origin
	var alto: float = maxf(cadera.y - 0.08, 0.2)
	var mat: Material = _mat(Color(0.93, 0.91, 0.86))
	var banco: Node3D = _caja(Vector3(0.95, alto, 0.7), Vector3(cadera.x, alto * 0.5, cadera.z), mat)
	var borde: Node3D = _caja(Vector3(1.05, 0.06, 0.8), Vector3(cadera.x, alto + 0.03, cadera.z), _mat(Color(0.98, 0.97, 0.94)))
	if banco == null or borde == null:
		return

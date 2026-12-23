class_name Travesia
extends BeitLejem
## Tramos jugables de los capítulos 3 y 4: se elige un camino (cada uno con su longitud, sus obstáculos y
## sus peligros: perros, lobos, ladrones, soldados de Herodes) y hay que llegar al final con Miriam y el niño.
## La dificultad elegida en el menú cambia cuántos enemigos salen y qué tan rápidos son.

const BASE := Vector3(0, 0, 200)
const ANCHO := 15.0

var curso: Array = []
var comp: Node3D
## Segundo acompañante opcional (por ejemplo el niño Yahushua cuando Yosef y Miriam suben a Yerushalayim): nombre del rol, vacío = ninguno.
var acompanante2 := ""
var comp2: Node3D
var largo_viaje := 0.0
var titulo_viaje := ""
var modo_viaje := false
var avisos_hechos: Array = []
var texto_hud := ""
var buitres: Array = []
var mapa_mini: MapaRuta
var capa_mapa: CanvasLayer
var ruta_actual: Dictionary = {}
## Los caminos se recorren en TRAMOS partes; al pasar cada una se guarda un punto de descanso.
const TRAMOS := 5
## Todos los caminos se recorren a la mitad de su largo original (pedido del jugador: eran largos y aburridos).
const FACTOR_CAMINO := 0.5
var descanso := 0
## El perro de pastor que acompaña y defiende en el camino.
var guardian: Perro3D
var t_guardian := 0.0
var perro_avisado := false
## true mientras se explora la aldea libre (no hay camino ni enemigos).
var en_aldea := false
## Qué tan largo es el camino (1.0 = completo). El capítulo 4 lo acorta a la mitad.
var escala_ruta := 1.0
## Vida de Yosef en porcentaje (100 = llena). Baja con cada golpe y sube con frutas y agua.
var vida_f := 100.0
## Poder de fe (Koaj Emuná), de 0 a 100: sube al superar peligros y con los milagros.
var fe := 0.0
var capa_barras: CanvasLayer
var barra_vida: ColorRect
var barra_fe: ColorRect
var txt_vida: Label
var txt_fe: Label
var frutales: Array = []
var pozos: Array = []
var combate_activo := false
var gabriel_tramo := -1
var t_protegido := 0.0
const ANCHO_BARRA := 330.0


## El camino cinco veces más largo. Los peligros se repiten en cada tramo y aumentan hacia el final.
func _alargar(ruta: Dictionary) -> Dictionary:
	var r: Dictionary = ruta.duplicate(true)
	var base: float = float(ruta["largo"]) * escala_ruta * FACTOR_CAMINO
	r["largo"] = base * float(TRAMOS)
	for clave in ["rocas", "muertos"]:
		r[clave] = maxi(1, int(round(float(int(ruta.get(clave, 0)) * TRAMOS) * escala_ruta * FACTOR_CAMINO))) if int(ruta.get(clave, 0)) > 0 else 0
	var lista: Array = []
	for t in TRAMOS:
		for e in ruta["eventos"]:
			var ev: Dictionary = (e as Dictionary).duplicate()
			ev["x"] = float(ev["x"]) * escala_ruta * FACTOR_CAMINO + base * float(t)
			ev["n"] = int(ev["n"]) + int((t + 1) / 2)
			lista.append(ev)
		# Una bandada en medio del tramo: si la espantan, el ruido atrae a los perros
		if t > 0:
			lista.append({"x": base * (float(t) + 0.5), "tipo": "palomas", "n": 2})
	r["eventos"] = lista
	return r


static func _entre_mat(padre: Node3D, a: Vector3, b: Vector3, r1: float, r2: float, m: Material) -> void:
	Animales._entre(padre, a, b, r1, r2, Color.WHITE).material_override = m


func _sostener_nino() -> void:
	pass


func _process(d: float) -> void:
	super._process(d)
	_sostener_nino()
	for e in buitres:
		var b: Dictionary = e
		var n: Node3D = b["nodo"]
		if not is_instance_valid(n):
			continue
		b["ang"] = float(b["ang"]) + d * float(b["vel"])
		var c: Vector3 = b["centro"]
		if bool(b["sigue"]) and jug != null and is_instance_valid(jug):
			c = jug.global_position + Vector3(10.0, 0.0, 0.0)
			c.y = 0.0
		var a: float = float(b["ang"])
		n.position = c + Vector3(cos(a) * float(b["radio"]), float(b["alt"]) + sin(a * 2.0) * 1.2, sin(a) * float(b["radio"]))
		n.rotation.y = -a
		n.rotation.z = 0.22
		var ala_i: Node3D = n.get_node("AlaI") as Node3D
		var ala_d: Node3D = n.get_node("AlaD") as Node3D
		var aleteo: float = sin(a * 5.0) * 0.10
		ala_i.rotation.z = 0.12 + aleteo
		ala_d.rotation.z = -0.12 - aleteo


## Buitre con las alas abiertas que da vueltas en el cielo (alas de plumas largas, cuello pelado y pico ganchudo).
func _buitre(centro: Vector3, radio: float, alt: float, sigue: bool, semilla: int) -> void:
	var n := Node3D.new()
	add_child(n)
	var oscuro: Material = _mat(Color(0.14, 0.11, 0.09))
	var pardo: Material = _mat(Color(0.28, 0.2, 0.14))
	var piel: Material = _mat(Color(0.78, 0.55, 0.5))
	var cuerpo := MeshInstance3D.new()
	var cap := CapsuleMesh.new()
	cap.radius = 0.28
	cap.height = 1.1
	cap.radial_segments = 14
	cap.rings = 6
	cuerpo.mesh = cap
	cuerpo.material_override = oscuro
	cuerpo.rotation_degrees = Vector3(90.0, 0.0, 0.0)
	n.add_child(cuerpo)
	_entre_mat(n, Vector3(0, 0.05, -0.45), Vector3(0, 0.12, -0.8), 0.1, 0.07, piel)
	var cabeza := MeshInstance3D.new()
	cabeza.mesh = Animales._esfera(0.1)
	cabeza.material_override = piel
	cabeza.position = Vector3(0, 0.14, -0.85)
	n.add_child(cabeza)
	var pico := MeshInstance3D.new()
	var pm := CylinderMesh.new()
	pm.top_radius = 0.0
	pm.bottom_radius = 0.05
	pm.height = 0.18
	pm.radial_segments = 8
	pico.mesh = pm
	pico.material_override = _mat(Color(0.8, 0.7, 0.4))
	pico.position = Vector3(0, 0.1, -0.97)
	pico.rotation_degrees = Vector3(-110.0, 0.0, 0.0)
	n.add_child(pico)
	_entre_mat(n, Vector3(0, 0.0, 0.5), Vector3(0, -0.05, 0.9), 0.15, 0.05, oscuro)
	for lado in [-1.0, 1.0]:
		var pivote := Node3D.new()
		pivote.name = "AlaI" if lado < 0.0 else "AlaD"
		n.add_child(pivote)
		pivote.position = Vector3(lado * 0.2, 0.1, -0.1)
		# Ala: brazo ancho y plumas largas abiertas como dedos
		var brazo := MeshInstance3D.new()
		brazo.mesh = Animales._esfera(0.5)
		brazo.material_override = pardo
		brazo.scale = Vector3(1.6, 0.12, 0.8)
		brazo.position = Vector3(lado * 0.7, 0.0, 0.0)
		pivote.add_child(brazo)
		for k in 6:
			var pluma := MeshInstance3D.new()
			var pc := CapsuleMesh.new()
			pc.radius = 0.07
			pc.height = 0.95
			pc.radial_segments = 8
			pc.rings = 3
			pluma.mesh = pc
			pluma.material_override = oscuro
			pluma.position = Vector3(lado * (1.35 + float(k) * 0.1), 0.0, -0.3 + float(k) * 0.16)
			pluma.rotation_degrees = Vector3(90.0 + float(k - 3) * 4.0, 0.0, float(lado) * -88.0)
			pivote.add_child(pluma)
	n.scale = Vector3.ONE * 2.2
	buitres.append({"nodo": n, "centro": centro, "radio": radio, "alt": alt, "sigue": sigue, "ang": float(semilla) * 1.7, "vel": 0.35 + float(semilla % 3) * 0.08})


## Un animal muerto en el camino: vaca flaca tumbada (modelo hecho en Blender), con las costillas a la vista.
func _carrona(pos: Vector3, semilla: int) -> Node3D:
	var n := Node3D.new()
	add_child(n)
	n.position = pos
	n.rotation.y = float(semilla) * 1.3
	var nombres: Array = ["muerto_vaca1", "muerto_vaca2"]
	var cuerpo: Node3D = Modelos.cargar("res://assets/animales3d/%s.glb" % str(nombres[semilla % nombres.size()]))
	if cuerpo != null:
		n.add_child(cuerpo)
		cuerpo.scale = Vector3.ONE * (1.0 + float(semilla % 3) * 0.08)
	return n


## Elegir el camino sobre un mapa: se toca una ruta para verla y luego "Partir por este camino".
func _elegir_en_mapa(titulo: String, rutas: Array) -> int:
	var capa := CanvasLayer.new()
	capa.layer = 12
	add_child(capa)
	var fondo := ColorRect.new()
	fondo.color = Color(0.05, 0.04, 0.03, 0.92)
	fondo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	capa.add_child(fondo)
	var vp: Vector2 = get_viewport().get_visible_rect().size
	var ancho_mapa: float = vp.x * 0.6
	var mapa := MapaRuta.new()
	mapa.rutas = rutas
	mapa.titulo_mapa = titulo
	mapa.position = Vector2(30.0, 30.0)
	mapa.size = Vector2(ancho_mapa, vp.y - 60.0)
	capa.add_child(mapa)
	var caja := VBoxContainer.new()
	caja.position = Vector2(ancho_mapa + 50.0, 30.0)
	caja.size = Vector2(vp.x - ancho_mapa - 80.0, vp.y - 60.0)
	caja.add_theme_constant_override("separation", 10)
	capa.add_child(caja)
	var desc := Label.new()
	desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	desc.add_theme_font_size_override("font_size", 24)
	desc.custom_minimum_size = Vector2(caja.size.x, 190.0)
	caja.add_child(desc)
	var elegido: Array = [-1]
	var actualizar := func() -> void:
		var r: Dictionary = rutas[mapa.activa]
		desc.text = "%s\n\n%s\n\nDificultad: %s" % [str(r["nombre"]), str(r["desc"]), Dificultad.nombre()]
		mapa.queue_redraw()
	for i in rutas.size():
		var b := Button.new()
		b.text = str((rutas[i] as Dictionary)["nombre"])
		b.custom_minimum_size = Vector2(0, 62.0)
		b.add_theme_font_size_override("font_size", 24)
		b.pressed.connect(func() -> void:
			mapa.activa = i
			actualizar.call())
		caja.add_child(b)
	var ir := Button.new()
	ir.text = "Partir por este camino ▶"
	ir.custom_minimum_size = Vector2(0, 76.0)
	ir.add_theme_font_size_override("font_size", 28)
	ir.pressed.connect(func() -> void: elegido[0] = mapa.activa)
	caja.add_child(ir)
	actualizar.call()
	await ui.fundir(0.0, 0.4)
	while int(elegido[0]) < 0:
		await get_tree().process_frame
	capa.queue_free()
	return int(elegido[0])


## Barras de vida (porcentaje) y de poder de fe (Koaj Emuná), abajo a la izquierda.
func _crear_barras() -> void:
	if capa_barras != null and is_instance_valid(capa_barras):
		capa_barras.queue_free()
	capa_barras = CanvasLayer.new()
	capa_barras.layer = 9
	add_child(capa_barras)
	var vp: Vector2 = get_viewport().get_visible_rect().size
	var filas := [["vida", Color(0.85, 0.15, 0.12)], ["fe", Color(0.95, 0.8, 0.25)]]
	for k in 2:
		var y: float = 24.0 + float(k) * 40.0
		var fondo := ColorRect.new()
		fondo.color = Color(0, 0, 0, 0.55)
		fondo.position = Vector2(vp.x * 0.5 - ANCHO_BARRA * 0.5 - 3.0, y - 3.0)
		fondo.size = Vector2(ANCHO_BARRA + 6.0, 30.0)
		capa_barras.add_child(fondo)
		var relleno := ColorRect.new()
		relleno.color = filas[k][1]
		relleno.position = Vector2(vp.x * 0.5 - ANCHO_BARRA * 0.5, y)
		relleno.size = Vector2(ANCHO_BARRA, 24.0)
		capa_barras.add_child(relleno)
		var txt := Label.new()
		txt.position = Vector2(vp.x * 0.5 - ANCHO_BARRA * 0.5 + 8.0, y - 4.0)
		txt.add_theme_font_size_override("font_size", 20)
		txt.add_theme_color_override("font_color", Color.WHITE)
		txt.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.9))
		txt.add_theme_constant_override("outline_size", 6)
		capa_barras.add_child(txt)
		if k == 0:
			barra_vida = relleno
			txt_vida = txt
		else:
			barra_fe = relleno
			txt_fe = txt
	_hud()


func _hud() -> void:
	vida_f = clampf(vida_f, 0.0, 100.0)
	fe = clampf(fe, 0.0, 100.0)
	if barra_vida != null and is_instance_valid(barra_vida):
		barra_vida.size.x = ANCHO_BARRA * vida_f / 100.0
		txt_vida.text = "Vida %d%%" % int(round(vida_f))
	if barra_fe != null and is_instance_valid(barra_fe):
		barra_fe.size.x = ANCHO_BARRA * fe / 100.0
		txt_fe.text = "Koaj Emuná (poder de fe) %d%%" % int(round(fe))
	if en_aldea:
		return
	ui.set_objetivo("%s · %d m de %d m" % [titulo_viaje, int(maxf(jug.global_position.x - BASE.x, 0.0)) if jug != null else 0, int(largo_viaje)])


func _sumar_fe(c: float) -> void:
	fe = clampf(fe + c, 0.0, 100.0)
	if modo_viaje or en_aldea:
		_hud()


## Un golpe: baja la vida (cada nivel de dificultad aguanta más o menos golpes).
func _al_morder() -> void:
	if jug == null:
		return
	if t_protegido > 0.0:
		return
	vida_f -= 100.0 / float(maxi(Dificultad.vida(), 1))
	vida_pj = int(ceil(vida_f / (100.0 / float(maxi(Dificultad.vida(), 1)))))
	if vida_f <= 0.0:
		vida_f = 0.0
		vida_pj = 0
	_destello()
	_hud()


func _curar(c: float) -> void:
	vida_f = minf(vida_f + c, 100.0)
	vida_pj = maxi(int(ceil(vida_f / (100.0 / float(maxi(Dificultad.vida(), 1))))), 1)
	_hud()


## Frutas que caen al golpear cada tipo de árbol.
const FRUTAS := {
	"palmas": {"nombre": "un coco", "color": Color(0.45, 0.32, 0.15), "r": 0.2},
	"olivos": {"nombre": "una aceituna", "color": Color(0.2, 0.22, 0.1), "r": 0.13},
	"rocas": {"nombre": "un higo", "color": Color(0.45, 0.18, 0.35), "r": 0.15},
}


## Por cada tramo: 2 pozos con agua y 1 seco; además árboles frutales dentro del camino.
func _poner_pozos_y_frutales(ruta: Dictionary, largo: float) -> void:
	var tipo: String = str(ruta["arboles"])
	var tramo: float = largo / float(TRAMOS)
	var rng := RandomNumberGenerator.new()
	rng.seed = int(largo) * 13 + 5
	for t in TRAMOS:
		var orden: Array = [true, false, true] if t % 2 == 0 else [false, true, true]
		for k in 3:
			var x: float = tramo * float(t) + tramo * (0.2 + 0.3 * float(k)) + 6.0
			var z: float = (1.0 if (k + t) % 2 == 0 else -1.0) * rng.randf_range(3.0, ANCHO - 6.0)
			_pozo(BASE + Vector3(x, 0.0, z), bool(orden[k]), rng.randf() * TAU)
	var n: int = maxi(int(largo / 45.0), 3)
	for k in n:
		var x2: float = 30.0 + float(k) * ((largo - 60.0) / float(maxi(n - 1, 1)))
		var z2: float = (-1.0 if k % 2 == 0 else 1.0) * rng.randf_range(ANCHO - 7.0, ANCHO - 3.5)
		_arbol_frutal(BASE + Vector3(x2, 0.0, z2), tipo, k, rng.randf() * TAU)
	# Pastores con sus rebaños a la orilla del camino
	var np: int = maxi(int(largo / 80.0), 2)
	for k3 in np:
		var xp: float = 50.0 + float(k3) * ((largo - 100.0) / float(maxi(np - 1, 1)))
		var zp: float = (1.0 if k3 % 2 == 0 else -1.0) * (ANCHO - 5.5)
		Pastoreo.poner(self, BASE + Vector3(xp, 0.0, zp), k3 + int(largo))


func _sin_sombra(n: Node) -> void:
	if n is GeometryInstance3D:
		(n as GeometryInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for h in n.get_children():
		_sin_sombra(h)


func _arbol_modelo(tipo: String, pos: Vector3, giro: float) -> Node3D:
	var arbol: Node3D = null
	if tipo == "palmas":
		arbol = Palmas.crear(5.5, int(pos.x) % 17 + 3, 0.4)
	else:
		arbol = Modelos.cargar("res://assets/animales3d/%s.glb" % ("olivo_ligero" if tipo == "olivos" else "higuera"))
		if arbol != null:
			arbol.scale = Vector3.ONE * 1.15
			_sin_sombra(arbol)
	if arbol == null:
		arbol = Node3D.new()
	arbol.position = pos
	arbol.rotation.y = giro
	add_child(arbol)
	return arbol


func _cuerpo_solido(pos: Vector3, radio: float, alto: float) -> void:
	var sb := StaticBody3D.new()
	var cs := CollisionShape3D.new()
	var sh := CylinderShape3D.new()
	sh.radius = radio
	sh.height = alto
	cs.shape = sh
	sb.add_child(cs)
	add_child(sb)
	sb.position = pos + Vector3(0.0, alto * 0.5, 0.0)


func _arbol_frutal(pos: Vector3, tipo: String, _k: int, giro: float) -> void:
	_arbol_modelo(tipo, pos, giro)
	_cuerpo_solido(pos, 0.5, 3.0)
	frutales.append({"pos": pos, "alto": 4.6 if tipo == "palmas" else 3.4, "frutos": 3, "tipo": tipo, "aviso_ms": 0})


func _pozo(pos: Vector3, agua: bool, giro: float) -> void:
	var m: Node3D = Modelos.cargar("res://assets/animales3d/%s.glb" % ("pozo_agua" if agua else "pozo_seco"))
	if m != null:
		m.position = pos
		m.rotation.y = giro
		add_child(m)
	else:
		_cilindro(1.5, 1.0, pos + Vector3(0, 0.5, 0), _mat(Color(0.6, 0.58, 0.52)))
	_cuerpo_solido(pos, 1.5, 1.2)
	pozos.append({"pos": pos, "agua": agua, "hecho": false})


## Con el cayado Yosef golpea el árbol que tiene delante y cae una fruta.
func _atacar() -> void:
	super()
	if not (modo_viaje or en_aldea) or jug == null or not is_instance_valid(jug):
		return
	var f: Vector3 = -jug.cuerpo.global_transform.basis.z
	f.y = 0.0
	f = f.normalized()
	for fr in frutales:
		var d: Dictionary = fr
		var q: Vector3 = d["pos"]
		var v := Vector3(q.x - jug.global_position.x, 0.0, q.z - jug.global_position.z)
		if v.length() < 3.8 and (v.length() < 1.4 or f.dot(v.normalized()) > 0.2):
			if int(d["frutos"]) > 0:
				d["frutos"] = int(d["frutos"]) - 1
				_cae_fruta(d)
			elif Time.get_ticks_msec() > int(d["aviso_ms"]):
				d["aviso_ms"] = Time.get_ticks_msec() + 3000
				ui.aviso("Este árbol ya no tiene frutos")
			break


func _cae_fruta(d: Dictionary) -> void:
	var datos: Dictionary = FRUTAS[str(d["tipo"])]
	var q: Vector3 = d["pos"]
	var fruta := MeshInstance3D.new()
	fruta.mesh = Animales._esfera(float(datos["r"]))
	var col_f: Color = datos["color"]
	fruta.material_override = _mat(col_f, 0.5)
	add_child(fruta)
	curso.append(fruta)
	var hacia: Vector3 = jug.global_position - q
	hacia.y = 0.0
	hacia = hacia.normalized()
	fruta.position = q + Vector3(hacia.x * 0.6, float(d["alto"]), hacia.z * 0.6)
	var tw := create_tween()
	tw.tween_property(fruta, "position", q + hacia * 1.9 + Vector3(0, 0.2, 0), 0.7).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
	await tw.finished
	await get_tree().create_timer(0.35).timeout
	if not (modo_viaje or en_aldea) or jug == null or not is_instance_valid(jug) or not is_instance_valid(fruta):
		return
	# Yosef la recoge
	Modelos.anim(jug.modelo, ["Interact", "Pickup", "Push"], 0.05)
	t_anim = 0.6
	jug.escena = true
	var tw2 := create_tween()
	tw2.tween_property(fruta, "global_position", jug.global_position + Vector3(0, 1.2, 0), 0.4)
	await tw2.finished
	fruta.queue_free()
	if not (modo_viaje or en_aldea):
		return
	if _fruta_recogida(datos):
		return
	var antes: float = vida_f
	_curar(12.0)
	_curar(8.0)
	ui.aviso("Yosef recoge %s, la come y le da a Miriam: vida +%d%%" % [str(datos["nombre"]), int(round(vida_f - antes))])


## Las escenas libres pueden quedarse con la fruta (para llevarla a alguien) en vez de comerla.
func _fruta_recogida(_datos: Dictionary) -> bool:
	return false


func _beber_pozo(d: Dictionary) -> void:
	d["hecho"] = true
	if not bool(d["agua"]):
		ui.aviso("Este pozo está seco: no hay agua")
		return
	Modelos.anim(jug.modelo, ["Interact", "Pickup", "Push"], 0.05)
	t_anim = 1.1
	jug.escena = true
	ui.aviso("Yosef saca agua del pozo, bebe y le da de beber a Miriam y al niño")
	await get_tree().create_timer(1.1).timeout
	if not (modo_viaje or en_aldea):
		return
	var antes: float = vida_f
	_curar(35.0)
	ui.aviso("Han bebido agua del pozo: vida +%d%%" % int(round(vida_f - antes)))


func _revisar_comida(_dt: float) -> void:
	if jug == null or not is_instance_valid(jug):
		return
	var p: Vector3 = jug.global_position
	for o in pozos:
		var od: Dictionary = o
		if bool(od["hecho"]):
			continue
		var oq: Vector3 = od["pos"]
		if Vector2(p.x - oq.x, p.z - oq.z).length() < 3.3:
			_beber_pozo(od)


## Peligro inminente (vida muy baja): Gavriel, el mensajero de Elohim, se presenta y los protege. Una vez por tramo.
func _revisar_gabriel(rx: float, tramo: float) -> void:
	if jug == null or not is_instance_valid(jug) or vida_f <= 0.0 or vida_f > maxf(25.0, 100.0 / float(maxi(Dificultad.vida(), 1)) + 0.5):
		return
	var t_actual: int = int(rx / maxf(tramo, 1.0))
	if gabriel_tramo == t_actual:
		return
	gabriel_tramo = t_actual
	_aparece_gabriel()


const ALABANZAS := [
	"«¡Baruj Yahweh! Bendito seas, Yahweh, que nos libraste.»",
	"«Alabado sea Yahweh, nuestro escudo y nuestro refugio.»",
	"«Gracias, Yahweh, tu mano nos guardó otra vez.»",
	"«¡Aleluya! Yahweh es fiel; Él va delante de nosotros.»",
	"«Tuya es la victoria, Yahweh. A Ti sea la gloria.»",
]
var n_alabanza := 0


## Yosef da gracias a Yahweh cada vez que supera un conflicto o una prueba.
func _alabar(motivo: String) -> void:
	var frase: String = ALABANZAS[n_alabanza % ALABANZAS.size()]
	n_alabanza += 1
	ui.aviso(motivo)
	if jug != null and is_instance_valid(jug):
		Modelos.anim(jug.modelo, ["Victory", "Cheer", "Wave", "Interact"], 0.1)
		t_anim = 1.2
		jug.escena = true
	await get_tree().create_timer(1.6).timeout
	if modo_viaje or en_aldea:
		ui.aviso("Yosef: " + frase)


func _aparece_gabriel() -> void:
	t_protegido = 5.0
	var pos: Vector3 = jug.global_position + Vector3(2.4, 0.0, -1.6)
	var g: Node3D = Modelos.persona("Gavriel", 3)
	var luz := OmniLight3D.new()
	luz.light_color = Color(1.0, 0.95, 0.75)
	luz.light_energy = 3.0
	luz.omni_range = 16.0
	if g != null:
		add_child(g)
		g.position = pos
		g.look_at(Vector3(jug.global_position.x, pos.y, jug.global_position.z), Vector3.UP)
		Modelos.anim(g, ["Idle_Talking", "Idle_Talking_Loop", "Idle"], 0.0)
		Modelos.alas_cara(g, true, 0.0)
		g.add_child(luz)
		luz.position = Vector3(0.0, 2.2, 0.0)
		curso.append(g)
	else:
		add_child(luz)
		luz.position = pos + Vector3(0.0, 2.2, 0.0)
	ui.aviso("Gavriel: «Al tira, Yosef. Elohim está con ustedes»")
	# Los enemigos huyen
	for l in lobos:
		if is_instance_valid(l):
			var e: Lobo = l as Lobo
			e.hp = 1
			e.golpe(g.global_position if g != null else pos)
	_curar(60.0)
	_sumar_fe(12.0)
	var t := get_tree().create_timer(5.0)
	t.timeout.connect(func() -> void:
		if g != null and is_instance_valid(g):
			g.queue_free()
		if is_instance_valid(luz):
			luz.queue_free())



func _enemigo(tipo: String, pos: Vector3, k: int) -> void:
	var l := Lobo.new()
	add_child(l)
	curso.append(l)
	var modelo: Node3D = null
	var escala := 1.0
	var vida_e := 2
	var rapidez := 5.4
	match tipo:
		"perros":
			modelo = Perro3D.crear([2, 1, 4][k % 3])
			if modelo == null:
				modelo = Animales.perro()
			escala = 1.0
			vida_e = 1
			rapidez = 5.2
		"lobos":
			modelo = Animales.lobo()
			escala = 1.0
			vida_e = 2
			rapidez = 5.6
		"ladrones":
			modelo = Modelos.persona("Ladron", 70 + k)
			vida_e = 3
			rapidez = 4.8
		"soldados":
			modelo = Modelos.persona("Soldado", 80 + k)
			vida_e = 4
			rapidez = 5.0
		"chacales":
			modelo = Perro3D.crear(k % 4 + 1, "chacal")
			if modelo == null:
				modelo = Animales.chacal()
			escala = 1.0
			vida_e = 1
			rapidez = 6.3
	if modelo == null:
		modelo = Animales.lobo()
	l.iniciar(modelo, escala)
	l.hp = vida_e
	l.vel = rapidez * Dificultad.rapidez_lobos()
	l.ovejas = []
	l.jugador = jug
	l.fuego = Vector3(100000.0, 0.0, 100000.0)
	l.salida = pos + Vector3(60.0, 0.0, 0.0)
	l.espera = 0.3 + float(k) * 0.5
	l.position = pos
	l.mordio_jugador.connect(_al_morder)
	if tipo == "ladrones":
		l.mordio_jugador.connect(func() -> void:
			if t_protegido > 0.0:
				return
			_sumar_fe(-6.0)
			ui.aviso("¡El ladrón les roba las provisiones a Yosef y Miriam!"))
	lobos.append(l)


## Bandada posada en el camino. Se puede rodear; si el jugador se acerca, levanta el vuelo y vienen perros.
func _bandada(ev: Dictionary) -> void:
	var x0: float = jug.global_position.x + 22.0
	var z0: float = randf_range(-6.0, 6.0)
	var dado: Array = [false]
	for k in 9:
		var p: Paloma3D = Paloma3D.poner(self, Vector3(x0 + randf_range(-2.0, 2.0), 0.06, BASE.z + z0 + randf_range(-2.0, 2.0)), k % 3 + 1, false, 1.2)
		if p == null:
			return
		p.alcance = 4.0
		curso.append(p)
		p.espantada.connect(func() -> void:
			if bool(dado[0]) or not modo_viaje:
				return
			dado[0] = true
			ui.aviso("¡Las palomas los delataron!")
			_emboscada({"tipo": "perros", "n": int(ev["n"])}))
	ui.aviso("Palomas en el camino: no las espantes")


## Una paloma levanta el vuelo por delante para avisar que hay peligro.
func _aviso_paloma() -> void:
	var p: Paloma3D = Paloma3D.poner(self, jug.global_position + Vector3(6.0, -0.2, 0.0), 3, false, 1.3)
	if p == null:
		return
	p.alcance = 0.0
	curso.append(p)
	p.volar()
	ui.aviso("La paloma avisa: hay peligro adelante")


## El perro guardián sigue al jugador y corre a espantar al enemigo más cercano.
func _mover_guardian(dt: float) -> void:
	if guardian == null or not is_instance_valid(guardian):
		return
	t_guardian = maxf(t_guardian - dt, 0.0)
	var blanco: Lobo = null
	var mejor := 14.0
	for l in lobos:
		if is_instance_valid(l) and (l as Lobo).estado != "huye" and (l as Lobo).estado != "espera":
			var dd: float = (l as Lobo).global_position.distance_to(jug.global_position)
			if dd < mejor:
				mejor = dd
				blanco = l as Lobo
	if blanco == null:
		perro_avisado = false
	var destino: Vector3 = jug.global_position + Vector3(-1.2, 0.0, -1.6)
	var cerca := 0.6
	if blanco != null and t_guardian <= 0.0:
		destino = blanco.global_position
		cerca = 1.3
		if not perro_avisado:
			perro_avisado = true
			ui.aviso("¡El perro corre a defender a Yosef!")
	destino.y = 0.0
	var v: Vector3 = destino - guardian.position
	v.y = 0.0
	guardian.caminando = v.length() > cerca
	guardian.sentado = false
	if guardian.caminando:
		var dir: Vector3 = v.normalized()
		guardian.position += dir * minf(9.5 * dt, v.length())
		guardian.rotation.y = atan2(-dir.x, -dir.z)
	elif blanco != null and t_guardian <= 0.0:
		blanco.golpe(guardian.global_position)
		t_guardian = 0.9 if vida_f < 50.0 else 1.6


func _emboscada(ev: Dictionary) -> void:
	var tipo: String = str(ev["tipo"])
	if tipo == "palomas":
		_bandada(ev)
		return
	var n: int = maxi(1, int(ev["n"]) + Dificultad.lobos_extra())
	var x0: float = jug.global_position.x + 16.0
	if tipo == "cobras":
		for k in n:
			var c := Cobra.new()
			add_child(c)
			curso.append(c)
			c.armar(1.0)
			c.jugador = jug
			c.position = Vector3(x0 + float(k) * 4.5, 0.0, BASE.z + randf_range(-7.0, 7.0))
			c.mordio_jugador.connect(_al_morder)
			lobos.append(c)
		combate_activo = true
		ui.aviso("¡Cobras! Rodéalas o espántalas con el cayado")
		return
	combate_activo = true
	for k in n:
		var z: float = -8.0 + float(k) * (16.0 / float(maxi(n - 1, 1)))
		if n == 1:
			z = 0.0
		_enemigo(tipo, Vector3(x0 + float(k % 2) * 3.0, 0.0, BASE.z + z), k)
	var nombre: String = {"perros": "¡Perros sueltos!", "chacales": "¡Chacales!", "lobos": "¡Lobos!", "ladrones": "¡Ladrones en el camino!", "soldados": "¡Soldados de Herodes!"}.get(tipo, "¡Peligro!")
	ui.aviso(nombre)


## Recorre un camino. Devuelve true si llegó al final con vida.
func _recorrer(ruta: Dictionary, rol: String) -> bool:
	ruta = _alargar(ruta)
	var largo: float = float(ruta["largo"])
	var tramo: float = largo / float(TRAMOS)
	var inicio: float = tramo * float(descanso)
	largo_viaje = largo
	titulo_viaje = str(ruta["nombre"])
	var antes: Array = get_children()
	# Suelo, muros invisibles, rocas y árboles del camino
	var col: Color = ruta["suelo"]
	_solido(Vector3(largo + 40.0, 2.0, 40.0), BASE + Vector3(largo * 0.5, -1.0, 0.0), _mat(col))
	_muro_invisible(Vector3(1.0, 8.0, 40.0), BASE + Vector3(-6.0, 4.0, 0.0))
	_muro_invisible(Vector3(1.0, 8.0, 40.0), BASE + Vector3(largo + 8.0, 4.0, 0.0))
	_muro_invisible(Vector3(largo + 40.0, 8.0, 1.0), BASE + Vector3(largo * 0.5, 4.0, ANCHO))
	_muro_invisible(Vector3(largo + 40.0, 8.0, 1.0), BASE + Vector3(largo * 0.5, 4.0, -ANCHO))
	var piedra: Material = Sombreadores.piedra(Color(0.6, 0.54, 0.44))
	var rng := RandomNumberGenerator.new()
	rng.seed = int(largo) * 7 + 3
	var arboles: String = str(ruta["arboles"])
	for k in int(largo / 18.0):
		var lado: float = -1.0 if k % 2 == 0 else 1.0
		var ax: float = 5.0 + float(k) * 18.0
		var az: float = lado * (ANCHO + 3.0 + float(k % 3) * 2.0)
		if arboles == "palmas":
			var pal: Node3D = Palmas.crear(rng.randf_range(4.5, 6.5), k + 5, rng.randf_range(0.3, 1.0))
			pal.position = BASE + Vector3(ax, 0.0, az)
			pal.rotation.y = rng.randf_range(0.0, TAU)
			add_child(pal)
		else:
			_arbol_modelo(arboles, BASE + Vector3(ax, 0.0, az), rng.randf_range(0.0, TAU))
	# Animales muertos y buitres (caminos del desierto)
	var n_muertos: int = int(ruta.get("muertos", 0))
	for k in n_muertos:
		var mx: float = 20.0 + (largo - 40.0) * float(k) / float(maxi(n_muertos, 1)) + rng.randf_range(-4.0, 4.0)
		_carrona(BASE + Vector3(mx, 0.0, rng.randf_range(-ANCHO + 3.0, ANCHO - 3.0)), k)
	var n_buitres: int = int(ruta.get("buitres", 0))
	for k in n_buitres:
		_buitre(BASE, 22.0 + float(k) * 4.0, 24.0 + float(k % 3) * 3.0, true, k + 1)
	# Meta: dos pilares de piedra
	_caja(Vector3(1.0, 5.0, 1.0), BASE + Vector3(largo, 2.5, -3.0), piedra)
	_caja(Vector3(1.0, 5.0, 1.0), BASE + Vector3(largo, 2.5, 3.0), piedra)
	_caja(Vector3(1.2, 0.8, 7.0), BASE + Vector3(largo, 5.2, 0.0), piedra)
	frutales.clear()
	pozos.clear()
	_poner_pozos_y_frutales(ruta, largo)
	for nd in get_children():
		if not antes.has(nd):
			curso.append(nd)
	# Jugador y compañera
	modo_viaje = true
	vida_pj = Dificultad.vida()
	vida_f = 100.0
	t_protegido = 0.0
	combate_activo = false
	gabriel_tramo = -1
	perdidas = 0
	lobos.clear()
	rol_jugador = rol
	_poner_jugador(BASE + Vector3(inicio, 0.3, 0.0), PI * 0.5)
	_dar_cayado()
	_mando().ataque_visible = true
	_crear_barras()
	comp = Modelos.persona("Miriam", 5)
	if comp != null:
		add_child(comp)
		comp.position = BASE + Vector3(inicio - 2.5, 0.0, 1.0)
		Modelos.anim(comp, ["Idle", "Idle_Loop"], 0.0)
	if acompanante2 != "":
		comp2 = Modelos.persona(acompanante2, 3)
		if comp2 != null:
			add_child(comp2)
			comp2.position = BASE + Vector3(inicio - 3.0, 0.0, -1.2)
			Modelos.anim(comp2, ["Idle", "Idle_Loop"], 0.0)
	guardian = Perro3D.crear(3)
	if guardian != null:
		add_child(guardian)
		guardian.position = BASE + Vector3(inicio - 1.5, 0.0, -1.6)
		curso.append(guardian)
	for k in int(largo / 90.0):
		# En el desierto (caminos con animales muertos) merodean chacales; en los demás, perros
		var desierto: bool = ruta.has("muertos")
		var suelto: Perro3D = Perro3D.suelto(self, BASE + Vector3(45.0 + float(k) * 90.0, 0.0, (1.0 if k % 2 == 0 else -1.0) * (ANCHO - 4.0)), k % 4 + 1 if desierto else [1, 4, 2][k % 3], 3.0, "chacal" if desierto else "perro")
		if suelto != null:
			curso.append(suelto)
	var avisados: Array = []
	ruta_actual = ruta
	if ruta.has("mapa"):
		capa_mapa = CanvasLayer.new()
		capa_mapa.layer = 9
		add_child(capa_mapa)
		mapa_mini = MapaRuta.new()
		mapa_mini.rutas = [ruta]
		mapa_mini.activa = 0
		mapa_mini.progreso = 0.0
		mapa_mini.titulo_mapa = "Mapa"
		mapa_mini.size = Vector2(300.0, 200.0)
		mapa_mini.position = Vector2(get_viewport().get_visible_rect().size.x - 320.0, 90.0)
		mapa_mini.modulate = Color(1, 1, 1, 0.85)
		capa_mapa.add_child(mapa_mini)
	var eventos: Array = ruta["eventos"]
	var hechos: Array = []
	for e in eventos:
		hechos.append(float((e as Dictionary)["x"]) < inicio)
	_hud()
	var resultado := 0  ## 1 = llegó, 2 = cayó
	var t_hud := 0.0
	while resultado == 0:
		await get_tree().process_frame
		var dt: float = get_process_delta_time()
		t_golpe = maxf(t_golpe - dt, 0.0)
		if t_anim > 0.0:
			t_anim -= dt
			if t_anim <= 0.0 and jug != null:
				jug.escena = false
		if jug.ataque_pedido:
			jug.ataque_pedido = false
			if t_golpe <= 0.0:
				_atacar()
		var rx2: float = jug.global_position.x - BASE.x
		if descanso < TRAMOS - 1 and vida_pj > 0 and rx2 >= tramo * float(descanso + 1):
			descanso += 1
			vida_pj = Dificultad.vida()
			vida_f = 100.0
			_sumar_fe(5.0)
			_alabar("Punto de descanso %d de %d · vida al 100%%" % [descanso, TRAMOS - 1])
		_mover_guardian(dt)
		t_protegido = maxf(t_protegido - dt, 0.0)
		_revisar_comida(dt)
		_revisar_gabriel(rx2, tramo)
		if combate_activo and lobos.is_empty():
			combate_activo = false
			_sumar_fe(6.0)
			_alabar("¡Peligro superado! Poder de fe +6%")
		for i in eventos.size():
			var evx: float = float((eventos[i] as Dictionary)["x"])
			var tipo_ev: String = str((eventos[i] as Dictionary)["tipo"])
			if tipo_ev == "ladrones" or tipo_ev == "soldados":
				hechos[i] = true
				continue
			if tipo_ev != "palomas" and not bool(hechos[i]) and not avisados.has(i) and rx2 >= evx - 25.0:
				avisados.append(i)
				_aviso_paloma()
			if not bool(hechos[i]) and rx2 >= float((eventos[i] as Dictionary)["x"]):
				hechos[i] = true
				_emboscada(eventos[i] as Dictionary)
		var vivos: Array = []
		for l in lobos:
			if is_instance_valid(l):
				vivos.append(l)
		lobos = vivos
		# Miriam y el niño siguen al jugador, un poco atrás
		if comp != null and is_instance_valid(comp):
			var meta: Vector3 = jug.global_position + Vector3(-2.6, -0.3, 1.2)
			var v: Vector3 = meta - comp.position
			v.y = 0.0
			if v.length() > 0.5:
				comp.position += v.normalized() * minf(v.length() * 3.0, 6.5) * dt
				comp.look_at(Vector3(jug.global_position.x, comp.position.y, jug.global_position.z), Vector3.UP)
				Modelos.anim(comp, ["Walk", "Walk_Loop"], 0.2)
			else:
				Modelos.anim(comp, ["Idle", "Idle_Loop"], 0.2)
			comp.position.y = 0.0
		if comp2 != null and is_instance_valid(comp2):
			var meta2: Vector3 = jug.global_position + Vector3(-2.2, -0.3, -1.4)
			var v2: Vector3 = meta2 - comp2.position
			v2.y = 0.0
			if v2.length() > 0.5:
				comp2.position += v2.normalized() * minf(v2.length() * 3.0, 6.5) * dt
				comp2.look_at(Vector3(jug.global_position.x, comp2.position.y, jug.global_position.z), Vector3.UP)
				Modelos.anim(comp2, ["Walk", "Walk_Loop"], 0.2)
			else:
				Modelos.anim(comp2, ["Idle", "Idle_Loop"], 0.2)
			comp2.position.y = 0.0
		t_hud -= dt
		if t_hud <= 0.0:
			t_hud = 0.4
			_hud()
			if mapa_mini != null:
				mapa_mini.progreso = clampf(rx2 / largo, 0.0, 1.0)
				mapa_mini.queue_redraw()
		if vida_pj <= 0:
			resultado = 2
		elif rx2 >= largo - 1.5:
			resultado = 1
	modo_viaje = false
	_mando().activo = false
	_mando().soltar()
	jug.control = false
	if resultado == 1:
		ui.aviso("¡Llegaron!")
	await ui.fundir(1.0, 0.6)
	_limpiar_viaje()
	return resultado == 1


func _limpiar_viaje() -> void:
	for l in lobos:
		if is_instance_valid(l):
			(l as Node).queue_free()
	lobos.clear()
	if comp != null and is_instance_valid(comp):
		comp.queue_free()
	comp = null
	if comp2 != null and is_instance_valid(comp2):
		comp2.queue_free()
	comp2 = null
	for e in buitres:
		if is_instance_valid((e as Dictionary)["nodo"]):
			((e as Dictionary)["nodo"] as Node).queue_free()
	buitres.clear()
	if capa_mapa != null and is_instance_valid(capa_mapa):
		capa_mapa.queue_free()
	capa_mapa = null
	mapa_mini = null
	for nd in curso:
		if is_instance_valid(nd):
			(nd as Node).queue_free()
	curso.clear()
	for mu in muros_campo:
		if is_instance_valid(mu):
			(mu as Node).queue_free()
	muros_campo.clear()
	frutales.clear()
	pozos.clear()
	if capa_barras != null and is_instance_valid(capa_barras):
		capa_barras.queue_free()
	capa_barras = null
	_quitar_jugador()
	ui.set_objetivo("")


## Elige un camino y lo juega hasta llegar; si caen, se puede reintentar o cambiar de camino.
## Devuelve el nombre del camino con el que se llegó.
func _viaje(titulo: String, rutas: Array, rol: String) -> String:
	await ui.fundir(1.0, 0.5)
	var i: int = await _elegir_en_mapa(titulo, rutas)
	descanso = 0
	while true:
		var ruta: Dictionary = rutas[i]
		await ui.fundir(0.0, 0.5)
		ui.aviso(str(ruta["nombre"]))
		var llego: bool = await _recorrer(ruta, rol)
		if llego:
			return str(ruta["nombre"])
		var op: int = await ui.preguntar("No lograron pasar",
			"Los peligros del camino pudieron más esta vez. Puedes probar este mismo camino o elegir otro.",
			["Intentar este camino otra vez", "Elegir otro camino"], false)
		if op == 1:
			i = await _elegir_en_mapa(titulo, rutas)
			descanso = 0
	return ""

class_name Travesia
extends BeitLejem
## Tramos jugables de los capítulos 3 y 4: se elige un camino (cada uno con su longitud, sus obstáculos y
## sus peligros: perros, lobos, ladrones, soldados de Herodes) y hay que llegar al final con Miriam y el niño.
## La dificultad elegida en el menú cambia cuántos enemigos salen y qué tan rápidos son.

const BASE := Vector3(0, 0, 200)
const ANCHO := 15.0

var curso: Array = []
var comp: Node3D
var largo_viaje := 0.0
var titulo_viaje := ""
var modo_viaje := false
var avisos_hechos: Array = []
var texto_hud := ""


func _hud() -> void:
	if modo_viaje and jug != null:
		var falta: int = maxi(int(largo_viaje - (jug.global_position.x - BASE.x)), 0)
		ui.set_objetivo("%s · Faltan %d m · Vida %d/%d" % [titulo_viaje, falta, vida_pj, Dificultad.vida()])
	else:
		super._hud()


## Muestra los caminos y devuelve el índice elegido.
func _elegir_camino(titulo: String, rutas: Array) -> int:
	var nombres: Array = []
	var texto := "Hay varios caminos. Ninguno es igual: cambian el largo, los obstáculos y los peligros.\n"
	for r in rutas:
		var d: Dictionary = r
		nombres.append(str(d["nombre"]))
		texto += "\n• %s: %s" % [str(d["nombre"]), str(d["desc"])]
	texto += "\n\nDificultad: " + Dificultad.nombre()
	return await ui.preguntar(titulo, texto, nombres, false)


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
			modelo = Animales.lobo()
			escala = 0.7
			vida_e = 1
			rapidez = 5.2
		"lobos":
			modelo = Animales.lobo()
			escala = 1.0
			vida_e = 2
			rapidez = 5.6
		"ladrones":
			modelo = Modelos.persona("Edomita", 70 + k)
			vida_e = 3
			rapidez = 4.8
		"soldados":
			modelo = Modelos.persona("Soldado", 80 + k)
			vida_e = 4
			rapidez = 5.0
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
	lobos.append(l)


func _emboscada(ev: Dictionary) -> void:
	var tipo: String = str(ev["tipo"])
	var n: int = maxi(1, int(ev["n"]) + Dificultad.lobos_extra())
	var x0: float = jug.global_position.x + 16.0
	for k in n:
		var z: float = -8.0 + float(k) * (16.0 / float(maxi(n - 1, 1)))
		if n == 1:
			z = 0.0
		_enemigo(tipo, Vector3(x0 + float(k % 2) * 3.0, 0.0, BASE.z + z), k)
	var nombre: String = {"perros": "¡Perros sueltos!", "lobos": "¡Lobos!", "ladrones": "¡Ladrones en el camino!", "soldados": "¡Soldados de Herodes!"}.get(tipo, "¡Peligro!")
	ui.aviso(nombre)


## Recorre un camino. Devuelve true si llegó al final con vida.
func _recorrer(ruta: Dictionary, rol: String) -> bool:
	var largo: float = float(ruta["largo"])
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
	var n_rocas: int = int(ruta["rocas"])
	for k in n_rocas:
		var rx: float = 25.0 + (largo - 40.0) * float(k) / float(maxi(n_rocas, 1)) + rng.randf_range(-3.0, 3.0)
		var rz: float = rng.randf_range(-ANCHO + 3.0, ANCHO - 3.0)
		_solido(Vector3(rng.randf_range(1.6, 3.0), rng.randf_range(0.9, 1.5), rng.randf_range(2.0, 4.0)), BASE + Vector3(rx, 0.5, rz), piedra)
	var arboles: String = str(ruta["arboles"])
	for k in int(largo / 9.0):
		var lado: float = -1.0 if k % 2 == 0 else 1.0
		var ax: float = 5.0 + float(k) * 9.0
		var az: float = lado * (ANCHO + 3.0 + float(k % 3) * 2.0)
		if arboles == "palmas":
			_cilindro(0.25, 5.0, BASE + Vector3(ax, 2.5, az), _mat(Color(0.45, 0.32, 0.18)))
			_caja(Vector3(3.2, 0.2, 3.2), BASE + Vector3(ax, 5.1, az), _mat(Color(0.2, 0.5, 0.2)))
		elif arboles == "olivos":
			_olivo(BASE + Vector3(ax, 0.0, az))
		else:
			_caja(Vector3(2.0, 1.8, 2.0), BASE + Vector3(ax, 0.9, az), piedra)
	# Meta: dos pilares de piedra
	_caja(Vector3(1.0, 5.0, 1.0), BASE + Vector3(largo, 2.5, -3.0), piedra)
	_caja(Vector3(1.0, 5.0, 1.0), BASE + Vector3(largo, 2.5, 3.0), piedra)
	_caja(Vector3(1.2, 0.8, 7.0), BASE + Vector3(largo, 5.2, 0.0), piedra)
	for nd in get_children():
		if not antes.has(nd):
			curso.append(nd)
	# Jugador y compañera
	modo_viaje = true
	vida_pj = Dificultad.vida()
	perdidas = 0
	lobos.clear()
	rol_jugador = rol
	_poner_jugador(BASE + Vector3(0.0, 0.3, 0.0), PI * 0.5)
	_dar_cayado()
	_mando().ataque_visible = true
	comp = Modelos.persona("Miriam", 5)
	if comp != null:
		add_child(comp)
		comp.position = BASE + Vector3(-2.5, 0.0, 1.0)
		Modelos.anim(comp, ["Idle", "Idle_Loop"], 0.0)
	var eventos: Array = ruta["eventos"]
	var hechos: Array = []
	for e in eventos:
		hechos.append(false)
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
		for i in eventos.size():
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
		t_hud -= dt
		if t_hud <= 0.0:
			t_hud = 0.4
			_hud()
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
	for nd in curso:
		if is_instance_valid(nd):
			(nd as Node).queue_free()
	curso.clear()
	for mu in muros_campo:
		if is_instance_valid(mu):
			(mu as Node).queue_free()
	muros_campo.clear()
	_quitar_jugador()
	ui.set_objetivo("")


## Elige un camino y lo juega hasta llegar; si caen, se puede reintentar o cambiar de camino.
## Devuelve el nombre del camino con el que se llegó.
func _viaje(titulo: String, rutas: Array, rol: String) -> String:
	await ui.fundir(1.0, 0.5)
	var i: int = await _elegir_camino(titulo, rutas)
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
			i = await _elegir_camino(titulo, rutas)
	return ""

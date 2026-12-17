extends Node
var cam: Camera3D
var mando: Mando
func _esp(k: int) -> void:
	for i in k:
		await get_tree().process_frame
func _foto(nombre: String, desde: Vector3, a: Vector3) -> void:
	cam.current = true
	cam.global_position = desde
	cam.look_at(a)
	await get_tree().process_frame
	await RenderingServer.frame_post_draw
	var img: Image = get_viewport().get_texture().get_image()
	img.resize(512, 288)
	img.save_png("res://capturas/a_" + nombre + ".png")
func _ready() -> void:
	mando = Mando.new()
	add_child(mando)
	cam = Camera3D.new()
	add_child(cam)
	var w := Natzrat.new()
	add_child(w)
	w.construir(false)
	await _esp(40)
	var perros := 0
	var palomas := 0
	for n in w.find_children("*", "", true, false):
		if n is Perro3D: perros += 1
		if n is Paloma3D: palomas += 1
	print("CAMINO natzrat perros ", perros, " palomas ", palomas)
	var np: int = Natzrat.PUESTOS.size()
	var ang: float = TAU * 2.0 / float(np) + 0.2
	var dir := Vector3(cos(ang), 0, sin(ang))
	await _foto("01_tienda", dir * 3.6 + Vector3(0, 1.8, 0), dir * 7.2 + Vector3(0, 1.0, 0))
	await _foto("02_plaza", Vector3(3.6, 1.5, 3.6), Vector3(0, 0.1, 0))
	var p: Perro3D = null
	for n in w.get_children():
		if n is Perro3D:
			p = n
			break
	p.merodea = false
	p.sentado = false
	p.caminando = true
	p.rotation.y = 0.9
	await _esp(6)
	await _foto("03_perro", p.global_position + Vector3(0.2, 0.9, -1.8), p.global_position + Vector3(0, 0.4, 0))
	p.caminando = false
	p.sentado = true
	await _esp(24)
	await _foto("04_sentado", p.global_position + Vector3(0.2, 0.9, -1.8), p.global_position + Vector3(0, 0.4, 0))
	for n in w.get_children():
		if n is Paloma3D:
			n.volar()
	await _esp(14)
	await _foto("05_vuelo", Vector3(7.0, 2.5, 7.0), Vector3(0, 3.0, 0))
	w.queue_free()
	await _esp(5)
	var ui := Interfaz.new()
	add_child(ui)
	var e := Egipto.new()
	e.ui = ui
	e.host = self
	add_child(e)
	e.armar()
	for r in Egipto.RUTAS_EGIPTO:
		var l: Dictionary = e._alargar(r)
		print("CAMINO ", r["nombre"], " | largo ", r["largo"], " -> ", l["largo"], " | eventos ", (r["eventos"] as Array).size(), " -> ", (l["eventos"] as Array).size())
	e._recorrer(Egipto.RUTAS_EGIPTO[2], "Yosef")
	await _esp(30)
	print("CAMINO guardian ", e.guardian != null)
	e.vida_pj = 999
	e._emboscada({"tipo": "perros", "n": 3})
	var vida0 := 0
	for q in e.lobos: vida0 += q.hp
	await _esp(30)
	var g: Vector3 = e.guardian.global_position
	await _foto("06_guardian", g + Vector3(-3.0, 1.8, -3.5), g + Vector3(2.0, 0.3, 1.0))
	await _esp(100)
	var vida1 := 0
	for q in e.lobos:
		if is_instance_valid(q): vida1 += maxi(q.hp, 0)
	print("CAMINO vida enemigos ", vida0, " -> ", vida1)
	for q in e.lobos:
		if is_instance_valid(q): q.queue_free()
	e.vida_pj = 999
	e._emboscada({"tipo": "palomas", "n": 2})
	await _esp(8)
	var pl: Paloma3D = null
	for n in e.get_children():
		if n is Paloma3D and n.alcance > 3.0:
			pl = n
	var c: Vector3 = pl.global_position
	await _foto("07_bandada", c + Vector3(-4.5, 2.0, 4.5), c)
	e.jug.global_position = c + Vector3(-1.0, 0.3, 0.0)
	await _esp(14)
	print("CAMINO bandada volando ", pl.volando, " enemigos ", e.lobos.size())
	await _foto("08_delatan", c + Vector3(-7.0, 3.0, 7.0), c + Vector3(0, 2.0, 0))
	for q in e.lobos:
		if is_instance_valid(q): q.queue_free()
	e.lobos.clear()
	await _esp(5)
	e._emboscada({"tipo": "cobras", "n": 3})
	var cb: Node3D = null
	var nc := 0
	for q in e.lobos:
		if is_instance_valid(q) and q is Cobra:
			nc += 1
			cb = q
	print("CAMINO cobras ", nc)
	if cb != null:
		e.guardian.visible = false
		e.guardian.set_process(false)
		e.jug.global_position = cb.global_position + Vector3(-3.6, 0.3, 0.0)
		await _esp(16)
		await _foto("09_cobra", cb.global_position + Vector3(-2.4, 1.3, 2.0), cb.global_position + Vector3(0, 0.7, 0))
	for q in e.lobos:
		if is_instance_valid(q): q.queue_free()
	e.lobos.clear()
	await _esp(5)
	var o: Vector3 = Egipto.BASE + Vector3(60.0, 0.0, 0.0)
	var fila: Array = []
	for i in 4:
		var ch: Perro3D = Perro3D.crear(i + 1, "chacal")
		e.add_child(ch)
		ch.position = o + Vector3(float(i) * 0.95, 0.0, 0.0)
		ch.rotation.y = 0.85
		ch.sentado = i == 0
		ch.caminando = i == 2
		fila.append(ch)
	e.jug.visible = false
	if e.comp != null: e.comp.visible = false
	await _esp(30)
	print("CAMINO chacales ", fila.size())
	await _foto("10_chacales", o + Vector3(1.45, 0.95, -2.35), o + Vector3(1.45, 0.45, 0.0))
	for ch in fila: ch.queue_free()
	e.jug.visible = true
	e.jug.global_position.x = 530.0
	await _esp(20)
	print("DESCANSO tras 530 m: ", e.descanso)
	get_tree().quit()

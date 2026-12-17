extends Node
var n := 0
func _ready() -> void:
	var ui := Interfaz.new()
	add_child(ui)
	var s := Subtitulos.new()
	add_child(s)
	var e := BeitLejem.new()
	e.ui = ui
	e.subs = s
	e.host = self
	add_child(e)
	e.reproducir()
	escena = e
var escena: BeitLejem
var cam2: Camera3D
var t := 0
var tp := 0
func _foto(nombre: String) -> void:
	await RenderingServer.frame_post_draw
	var img: Image = get_viewport().get_texture().get_image()
	img.resize(384, 216)
	img.save_png("res://capturas/" + nombre)
func _extra() -> void:
	# primer plano del niño envuelto, y de Miriam en el asno
	if escena.bebe_envuelto != null and escena.bebe_envuelto.visible and t == 0:
		t = n
	if n == 40 or n == 41:
		if cam2 == null:
			cam2 = Camera3D.new()
			add_child(cam2)
		cam2.current = true
		var p: Vector3 = escena.burro.global_position
		cam2.position = p + Vector3(1.6, 1.3, 2.3)
		cam2.look_at(p + Vector3(0, 1.0, 0))
		if n == 41:
			_foto("z_asno.png")
	if n == 43:
		escena.camara.current = true
	if tp == 0 and t > 0 and escena.bebe.global_position.distance_to(BeitLejem.CUEVA + Vector3(1.6, 0.5, -2.2)) < 0.02:
		tp = n
	if tp > 0 and n == tp + 8:
		escena.partera.visible = false
		cam2.current = true
		cam2.position = BeitLejem.CUEVA + Vector3(1.6, 1.25, -1.25)
		cam2.look_at(BeitLejem.CUEVA + Vector3(1.6, 0.4, -2.2))
		await get_tree().process_frame
		await _foto("z_pesebre.png")
		escena.partera.visible = true
		escena.camara.current = true
	if t > 0 and n == t + 6:
		for i in 4:
			cam2.current = true
			var c: Vector3 = escena.bebe.global_position
			var a: float = i * PI / 2.0
			var b: Basis = escena.bebe.global_basis
			cam2.position = c + b * Vector3(sin(a) * 0.55, 0.35, cos(a) * 0.55)
			cam2.look_at(c)
			await get_tree().process_frame
			await _foto("z_bebe%d.png" % i)
		escena.camara.current = true
func _process(_d: float) -> void:
	n += 1
	_extra()
	if n % 12 == 0:
		await RenderingServer.frame_post_draw
		var img: Image = get_viewport().get_texture().get_image()
		img.resize(384, 216)
		img.save_png("res://capturas/f%04d.png" % n)
	if n > 2900:
		get_tree().quit()

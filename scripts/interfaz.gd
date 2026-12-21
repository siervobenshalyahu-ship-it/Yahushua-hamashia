class_name Interfaz
extends CanvasLayer
## Pantallas de texto y diálogos con opciones (await), marcador de objetivo y fundidos.

signal elegido(i: int)

var fondo: ColorRect
var margen: MarginContainer
var caja: PanelContainer
var titulo: Label
var cuerpo: Label
var botones: VBoxContainer
var scroll: ScrollContainer
var contenido: VBoxContainer
var sello: TextureRect
var firma: Label
var objetivo: Label
var aviso_label: Label
var negro: ColorRect
var aviso_tw: Tween


func _ready() -> void:
	layer = 10
	# Marcador de objetivo
	objetivo = Label.new()
	objetivo.position = Vector2(24, 18)
	objetivo.add_theme_font_size_override("font_size", 26)
	objetivo.add_theme_color_override("font_color", Color(1.0, 0.9, 0.55))
	objetivo.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.9))
	objetivo.add_theme_constant_override("outline_size", 8)
	add_child(objetivo)
	aviso_label = Label.new()
	aviso_label.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	aviso_label.position.y = 90
	aviso_label.add_theme_font_size_override("font_size", 34)
	aviso_label.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.9))
	aviso_label.add_theme_constant_override("outline_size", 10)
	aviso_label.modulate.a = 0.0
	add_child(aviso_label)
	# Fundido a negro
	negro = ColorRect.new()
	negro.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	negro.color = Color(0, 0, 0, 0)
	negro.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(negro)
	# Ventana de texto
	fondo = ColorRect.new()
	fondo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	fondo.color = Color(0, 0, 0, 0.92)
	fondo.visible = false
	add_child(fondo)
	margen = MarginContainer.new()
	margen.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for lado in ["margin_left", "margin_right"]:
		margen.add_theme_constant_override(lado, 70)
	for lado2 in ["margin_top", "margin_bottom"]:
		margen.add_theme_constant_override(lado2, 30)
	fondo.add_child(margen)
	caja = PanelContainer.new()
	var estilo := StyleBoxFlat.new()
	estilo.bg_color = Color(0.08, 0.06, 0.04, 0.0)
	estilo.set_content_margin_all(18)
	caja.add_theme_stylebox_override("panel", estilo)
	margen.add_child(caja)
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 14)
	vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	contenido = vb
	scroll = ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	caja.add_child(scroll)
	scroll.add_child(vb)
	titulo = Label.new()
	titulo.add_theme_font_size_override("font_size", 36)
	titulo.add_theme_color_override("font_color", Color(1.0, 0.85, 0.45))
	titulo.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	vb.add_child(titulo)
	cuerpo = Label.new()
	cuerpo.add_theme_font_size_override("font_size", 25)
	cuerpo.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	vb.add_child(cuerpo)
	botones = VBoxContainer.new()
	botones.add_theme_constant_override("separation", 10)
	vb.add_child(botones)
	# Sello del creador, siempre visible bajo los botones
	sello = TextureRect.new()
	sello.texture = load("res://assets/marca_benshalyahu.png")
	sello.custom_minimum_size = Vector2(72, 72)
	sello.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	sello.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	sello.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	vb.add_child(sello)
	firma = Label.new()
	firma.text = "BENSHALYAHU · El hebreo de Venezuela"
	firma.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	firma.add_theme_font_size_override("font_size", 20)
	firma.add_theme_color_override("font_color", Color(0.78, 0.74, 0.66))
	vb.add_child(firma)


## Muestra una pantalla de texto (completa) o un diálogo (abajo, sobre el juego) y espera la opción elegida.
func preguntar(t: String, texto: String, opciones: Array, dialogo: bool = false) -> int:
	titulo.text = t
	cuerpo.text = texto
	for b in botones.get_children():
		b.queue_free()
	for k in opciones.size():
		var bt := Button.new()
		bt.text = str(opciones[k])
		bt.add_theme_font_size_override("font_size", 27)
		bt.custom_minimum_size = Vector2(0, 62)
		bt.pressed.connect(_pulsar.bind(k))
		botones.add_child(bt)
	var en_menu: bool = opciones.has("Créditos")
	sello.visible = en_menu
	firma.visible = en_menu
	var estilo := caja.get_theme_stylebox("panel") as StyleBoxFlat
	if dialogo:
		fondo.color = Color(0, 0, 0, 0.0)
		estilo.bg_color = Color(0.06, 0.04, 0.03, 0.88)
		caja.size_flags_vertical = Control.SIZE_SHRINK_END
	else:
		fondo.color = Color(0, 0, 0, 0.93)
		estilo.bg_color = Color(0.08, 0.06, 0.04, 0.0)
		caja.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	fondo.mouse_filter = Control.MOUSE_FILTER_IGNORE if dialogo else Control.MOUSE_FILTER_STOP
	fondo.visible = true
	# Si la lista es más alta que la pantalla, se desplaza con el dedo
	scroll.scroll_vertical = 0
	scroll.custom_minimum_size.y = 0.0
	await get_tree().process_frame
	await get_tree().process_frame
	var alto_max: float = get_viewport().get_visible_rect().size.y - 90.0
	scroll.custom_minimum_size.y = minf(contenido.get_combined_minimum_size().y, alto_max)
	var i: int = await elegido
	fondo.visible = false
	return i


func _pulsar(i: int) -> void:
	elegido.emit(i)


func set_objetivo(t: String) -> void:
	objetivo.text = t


func aviso(t: String) -> void:
	aviso_label.text = t
	aviso_label.modulate.a = 1.0
	if aviso_tw != null and aviso_tw.is_valid():
		aviso_tw.kill()
	aviso_tw = create_tween()
	aviso_tw.tween_interval(1.8)
	aviso_tw.tween_property(aviso_label, "modulate:a", 0.0, 0.8)


func fundir(a: float, t: float) -> void:
	var tw := create_tween()
	tw.tween_property(negro, "color:a", a, t)
	await tw.finished


const CREDITOS := [
	["t", "YAHUSHUA HAMASHIA"],
	["s", ""],
	["m", "Prólogo · Natzrat, HaGalil"],
	["s", ""],
	["m", "Un juego de"],
	["img", ""],
	["g", "BENSHALYAHU"],
	["m", "el hebreo de Venezuela"],
	["s", ""],
	["h", "IDEA, GUION Y DIRECCIÓN"],
	["n", "Benshalyahu, el hebreo de Venezuela"],
	["s", ""],
	["h", "REPARTO"],
	["n", "Yosef ben Yaakov"],
	["n", "Miriam"],
	["n", "Gavriel"],
	["n", "Los vecinos de Natzrat"],
	["s", ""],
	["h", "PARKOUR EN LOS TECHOS"],
	["n", "Todas las azoteas de la aldea"],
	["s", ""],
	["h", "AGRADECIMIENTOS ESPECIALES"],
	["n", "A quienes jugaron hasta el final"],
	["n", "A quienes lo jugaron otra vez"],
	["n", "A la familia, por la paciencia"],
	["s", ""],
	["m", "Y cuando creas que se acabaron los créditos…"],
	["m", "empiezan otra vez."],
	["s", ""],
]


## Créditos de película: suben sin parar hasta que se toca «Saltar».
func creditos() -> void:
	var capa := CanvasLayer.new()
	capa.layer = 20
	add_child(capa)
	var raiz := Control.new()
	raiz.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	capa.add_child(raiz)
	var bg := ColorRect.new()
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg.color = Color(0, 0, 0, 1)
	raiz.add_child(bg)
	var clip := Control.new()
	clip.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	clip.clip_contents = true
	raiz.add_child(clip)
	var pant: Vector2 = raiz.get_viewport_rect().size
	var ancho: float = pant.x * 0.8
	var rollo := VBoxContainer.new()
	rollo.position = Vector2((pant.x - ancho) * 0.5, 0)
	rollo.custom_minimum_size = Vector2(ancho, 0)
	rollo.add_theme_constant_override("separation", 14)
	clip.add_child(rollo)
	for _i in 2:
		var esp := Control.new()
		esp.custom_minimum_size = Vector2(0, pant.y)
		rollo.add_child(esp)
		for l in CREDITOS:
			var tipo: String = l[0]
			if tipo == "s":
				var e := Control.new()
				e.custom_minimum_size = Vector2(0, 90)
				rollo.add_child(e)
			elif tipo == "img":
				var m := TextureRect.new()
				m.texture = load("res://assets/marca_benshalyahu.png")
				m.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
				m.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
				m.custom_minimum_size = Vector2(ancho, 260)
				rollo.add_child(m)
			else:
				var t := Label.new()
				t.text = str(l[1])
				t.custom_minimum_size = Vector2(ancho, 0)
				t.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
				t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
				match tipo:
					"t":
						t.add_theme_font_size_override("font_size", 46)
						t.add_theme_color_override("font_color", Color(0.83, 0.69, 0.22))
					"g":
						t.add_theme_font_size_override("font_size", 40)
						t.add_theme_color_override("font_color", Color(0.83, 0.69, 0.22))
					"h":
						t.add_theme_font_size_override("font_size", 24)
						t.add_theme_color_override("font_color", Color(0.65, 0.65, 0.65))
					"m":
						t.add_theme_font_size_override("font_size", 26)
						t.add_theme_color_override("font_color", Color(0.85, 0.85, 0.85))
					_:
						t.add_theme_font_size_override("font_size", 30)
						t.add_theme_color_override("font_color", Color(1, 1, 1))
				rollo.add_child(t)
	var b := Button.new()
	b.text = "Saltar ✕"
	b.add_theme_font_size_override("font_size", 24)
	b.custom_minimum_size = Vector2(170, 64)
	b.position = Vector2(pant.x - 190, 20)
	b.pressed.connect(_pulsar.bind(0))
	raiz.add_child(b)
	await get_tree().process_frame
	await get_tree().process_frame
	var alto: float = rollo.size.y * 0.5
	var tw := create_tween().set_loops()
	tw.tween_property(rollo, "position:y", -alto, maxf(40.0, alto / 55.0)).from(0.0)
	await elegido
	tw.kill()
	capa.queue_free()

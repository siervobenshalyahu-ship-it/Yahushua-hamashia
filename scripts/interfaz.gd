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
	caja.add_child(vb)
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

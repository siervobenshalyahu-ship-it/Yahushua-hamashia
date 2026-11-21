class_name Subtitulos
extends CanvasLayer
## Subtítulos de los diálogos: quién habla, la línea en arameo (transcrita) y la traducción al español.

signal listo

var caja: PanelContainer
var quien: Label
var arameo: Label
var espanol: Label
var salto: Button
var tanda := 0


func _ready() -> void:
	layer = 8
	var margen := MarginContainer.new()
	margen.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margen.mouse_filter = Control.MOUSE_FILTER_IGNORE
	margen.add_theme_constant_override("margin_left", 60)
	margen.add_theme_constant_override("margin_right", 60)
	margen.add_theme_constant_override("margin_bottom", 26)
	add_child(margen)
	caja = PanelContainer.new()
	caja.size_flags_vertical = Control.SIZE_SHRINK_END
	caja.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var estilo := StyleBoxFlat.new()
	estilo.bg_color = Color(0.05, 0.04, 0.03, 0.82)
	estilo.set_content_margin_all(16)
	estilo.set_corner_radius_all(14)
	caja.add_theme_stylebox_override("panel", estilo)
	margen.add_child(caja)
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 6)
	caja.add_child(vb)
	quien = Label.new()
	quien.add_theme_font_size_override("font_size", 25)
	quien.add_theme_color_override("font_color", Color(1.0, 0.85, 0.45))
	vb.add_child(quien)
	arameo = Label.new()
	arameo.add_theme_font_size_override("font_size", 27)
	arameo.add_theme_color_override("font_color", Color(0.65, 0.85, 1.0))
	arameo.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	vb.add_child(arameo)
	espanol = Label.new()
	espanol.add_theme_font_size_override("font_size", 25)
	espanol.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	vb.add_child(espanol)
	salto = Button.new()
	salto.text = "Siguiente ▶"
	salto.add_theme_font_size_override("font_size", 22)
	salto.size_flags_horizontal = Control.SIZE_SHRINK_END
	salto.pressed.connect(func(): listo.emit())
	vb.add_child(salto)
	caja.visible = false


## Muestra una línea y espera a que pase el tiempo o se toque "Siguiente".
func linea(q: String, idioma: String, lat: String, es: String, secs: float) -> void:
	quien.text = "%s  ·  %s" % [q, idioma]
	arameo.text = lat
	espanol.text = es
	caja.visible = true
	tanda += 1
	var mia: int = tanda
	get_tree().create_timer(secs).timeout.connect(func(): _vencio(mia))
	await listo
	caja.visible = false


func _vencio(n: int) -> void:
	if n == tanda and caja.visible:
		listo.emit()

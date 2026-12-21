class_name Mando
extends Control
## Controles táctiles: palanca a la izquierda, arrastrar a la derecha para mirar, y botones SALTAR / CORRER.

var jugador: Jugador
var activo := false
var palanca_id := -1
var palanca_ini := Vector2.ZERO
var palanca_pos := Vector2.ZERO
var mirar_id := -1
var correr_id := -1
var salto_id := -1
var ataque_id := -1
var ataque_visible := false


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _process(_d: float) -> void:
	# Se redibuja siempre mientras está activo, para que SALTAR / CORRER / GOLPE nunca se queden sin mostrarse
	if activo:
		queue_redraw()


func _centro_salto() -> Vector2:
	var s: Vector2 = get_viewport_rect().size
	return Vector2(s.x - 150.0, s.y - 170.0)


func _centro_ataque() -> Vector2:
	var s: Vector2 = get_viewport_rect().size
	return Vector2(s.x - 330.0, s.y - 270.0)


func _centro_correr() -> Vector2:
	var s: Vector2 = get_viewport_rect().size
	return Vector2(s.x - 330.0, s.y - 105.0)


func _input(ev: InputEvent) -> void:
	if not activo or jugador == null:
		return
	if ev is InputEventScreenTouch:
		var t := ev as InputEventScreenTouch
		if t.pressed:
			if ataque_visible and t.position.distance_to(_centro_ataque()) < 80.0:
				ataque_id = t.index
				jugador.ataque_pedido = true
			elif t.position.distance_to(_centro_salto()) < 95.0:
				salto_id = t.index
				jugador.salto_pedido = true
			elif t.position.distance_to(_centro_correr()) < 75.0:
				correr_id = t.index
				jugador.correr = true
			elif t.position.x < get_viewport_rect().size.x * 0.42 and palanca_id < 0:
				palanca_id = t.index
				palanca_ini = t.position
				palanca_pos = t.position
			elif mirar_id < 0:
				mirar_id = t.index
		else:
			if t.index == palanca_id:
				palanca_id = -1
				jugador.move_input = Vector2.ZERO
			elif t.index == mirar_id:
				mirar_id = -1
			elif t.index == correr_id:
				correr_id = -1
				jugador.correr = false
			elif t.index == salto_id:
				salto_id = -1
			elif t.index == ataque_id:
				ataque_id = -1
		queue_redraw()
	elif ev is InputEventScreenDrag:
		var d := ev as InputEventScreenDrag
		if d.index == palanca_id:
			palanca_pos = d.position
			var v: Vector2 = (palanca_pos - palanca_ini) / 110.0
			if v.length() > 1.0:
				v = v.normalized()
			jugador.move_input = v
			queue_redraw()
		elif d.index == mirar_id:
			jugador.mirar(d.relative)


func soltar() -> void:
	palanca_id = -1
	mirar_id = -1
	correr_id = -1
	salto_id = -1
	ataque_id = -1
	if jugador != null:
		jugador.move_input = Vector2.ZERO
		jugador.correr = false
	queue_redraw()


func _draw() -> void:
	if not activo:
		return
	var fondo := Color(1, 1, 1, 0.16)
	var borde := Color(1, 1, 1, 0.55)
	if palanca_id >= 0:
		draw_circle(palanca_ini, 110.0, fondo)
		draw_arc(palanca_ini, 110.0, 0.0, TAU, 40, borde, 3.0)
		draw_circle(palanca_ini + (palanca_pos - palanca_ini).limit_length(110.0), 46.0, Color(1, 1, 1, 0.4))
	else:
		var base := Vector2(190.0, get_viewport_rect().size.y - 160.0)
		draw_circle(base, 110.0, Color(1, 1, 1, 0.08))
		draw_arc(base, 110.0, 0.0, TAU, 40, Color(1, 1, 1, 0.3), 3.0)
	draw_circle(_centro_salto(), 85.0, Color(0.9, 0.7, 0.2, 0.3 if salto_id < 0 else 0.55))
	draw_arc(_centro_salto(), 85.0, 0.0, TAU, 40, borde, 3.0)
	draw_circle(_centro_correr(), 62.0, Color(0.3, 0.6, 0.9, 0.3 if correr_id < 0 else 0.55))
	draw_arc(_centro_correr(), 62.0, 0.0, TAU, 40, borde, 3.0)
	if ataque_visible:
		draw_circle(_centro_ataque(), 68.0, Color(0.85, 0.2, 0.15, 0.3 if ataque_id < 0 else 0.6))
		draw_arc(_centro_ataque(), 68.0, 0.0, TAU, 40, borde, 3.0)
		draw_string(ThemeDB.fallback_font, _centro_ataque() + Vector2(-45, 8), "GOLPE", HORIZONTAL_ALIGNMENT_CENTER, 90.0, 22, Color(1, 1, 1, 0.95))
	var f: Font = ThemeDB.fallback_font
	draw_string(f, _centro_salto() + Vector2(-50, 9), "SALTAR", HORIZONTAL_ALIGNMENT_CENTER, 100.0, 24, Color(1, 1, 1, 0.9))
	draw_string(f, _centro_correr() + Vector2(-40, 8), "CORRER", HORIZONTAL_ALIGNMENT_CENTER, 80.0, 20, Color(1, 1, 1, 0.9))

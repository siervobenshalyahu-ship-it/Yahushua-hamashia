class_name Minimapa
extends Control
## Minimapa arriba a la derecha: gira con la cámara, muestra las casas, a los personajes y la misión.

const LADO := 200.0
const ESC := 2.2

var jugador: Jugador
var mundo: Natzrat
var marcas: Array = []   # {pos: Vector3, color: Color, estrella: bool, nombre: String}
var leyenda := ""


func _ready() -> void:
	custom_minimum_size = Vector2(LADO, LADO)
	size = Vector2(LADO, LADO)
	set_anchors_preset(Control.PRESET_TOP_RIGHT)
	offset_left = -LADO - 20.0
	offset_right = -20.0
	offset_top = 16.0
	offset_bottom = 16.0 + LADO
	clip_contents = true
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _process(_d: float) -> void:
	visible = jugador != null and mundo != null
	if visible:
		queue_redraw()


func _a_pantalla(p: Vector3) -> Vector2:
	var rel: Vector3 = p - jugador.global_position
	var y: float = jugador.yaw
	var u: float = rel.x * cos(y) - rel.z * sin(y)
	var v: float = -rel.x * sin(y) - rel.z * cos(y)
	return Vector2(LADO * 0.5 + u * ESC, LADO * 0.5 - v * ESC)


func _draw() -> void:
	if jugador == null or mundo == null:
		return
	draw_rect(Rect2(Vector2.ZERO, Vector2(LADO, LADO)), Color(0.12, 0.1, 0.07, 0.72))
	# Plaza
	var cpl: Vector2 = _a_pantalla(Vector3.ZERO)
	draw_circle(cpl, 9.0 * ESC, Color(0.55, 0.5, 0.4, 0.45))
	# Casas
	for r in mundo.huellas:
		var rect: Rect2 = r
		var pts := PackedVector2Array([
			_a_pantalla(Vector3(rect.position.x, 0, rect.position.y)),
			_a_pantalla(Vector3(rect.end.x, 0, rect.position.y)),
			_a_pantalla(Vector3(rect.end.x, 0, rect.end.y)),
			_a_pantalla(Vector3(rect.position.x, 0, rect.end.y))])
		draw_colored_polygon(pts, Color(0.78, 0.68, 0.5, 0.75))
	# Marcas de misión y personajes
	var centro := Vector2(LADO * 0.5, LADO * 0.5)
	for m in marcas:
		var d: Dictionary = m
		var pos3: Vector3 = d["pos"] as Vector3
		if d.has("nodo") and is_instance_valid(d["nodo"]):
			pos3 = (d["nodo"] as Node3D).global_position
		var p: Vector2 = _a_pantalla(pos3)
		var col: Color = d["color"]
		var fuera: bool = p.x < 8.0 or p.y < 8.0 or p.x > LADO - 8.0 or p.y > LADO - 8.0
		if fuera:
			var dir: Vector2 = (p - centro).normalized()
			var q: Vector2 = centro + dir * (LADO * 0.5 - 14.0)
			draw_colored_polygon(PackedVector2Array([q + dir * 10.0, q + dir.orthogonal() * 7.0, q - dir.orthogonal() * 7.0]), col)
		elif bool(d["estrella"]):
			var pts2 := PackedVector2Array()
			for k in 10:
				var a: float = -PI * 0.5 + TAU * float(k) / 10.0
				var rr: float = 11.0 if k % 2 == 0 else 5.0
				pts2.append(p + Vector2(cos(a), sin(a)) * rr)
			draw_colored_polygon(pts2, col)
		else:
			draw_circle(p, 5.0, col)
			draw_arc(p, 5.0, 0.0, TAU, 12, Color(0, 0, 0, 0.6), 1.5)
	# Jugador (flecha hacia arriba = hacia donde mira la cámara)
	draw_colored_polygon(PackedVector2Array([centro + Vector2(0, -11), centro + Vector2(8, 9), centro + Vector2(0, 4), centro + Vector2(-8, 9)]), Color(1, 1, 1))
	draw_rect(Rect2(Vector2.ZERO, Vector2(LADO, LADO)), Color(1, 0.9, 0.6, 0.8), false, 3.0)
	var f: Font = ThemeDB.fallback_font
	draw_string(f, Vector2(LADO * 0.5 - 6.0, 22.0), "N" if absf(jugador.yaw) < 0.01 else "", HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color(1, 1, 1, 0.8))
	if leyenda != "":
		draw_string(f, Vector2(8.0, LADO - 8.0), leyenda, HORIZONTAL_ALIGNMENT_LEFT, LADO - 16.0, 17, Color(1, 0.95, 0.75))

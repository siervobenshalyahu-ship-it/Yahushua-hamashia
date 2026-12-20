class_name MapaRuta
extends Control
## Mapa de la huida a Mitsráyim: Yerushalayim y Beit Lejem arriba, el Nilo y Mitsráyim abajo a la izquierda,
## el Mar Grande a la izquierda. Cada camino es una línea; el elegido va resaltado y se puede mostrar el avance.

var rutas: Array = []
var activa := 0
var progreso := -1.0  ## 0..1 sobre el camino activo; -1 = no mostrar
var titulo_mapa := "Mapa de la huida"
const COLORES := [Color(0.95, 0.75, 0.25), Color(0.4, 0.8, 0.95), Color(0.9, 0.45, 0.4)]


func _p(n: Vector2) -> Vector2:
	return Vector2(n.x * size.x, n.y * size.y)


func _punto_en(pts: Array, f: float) -> Vector2:
	var total := 0.0
	for i in range(pts.size() - 1):
		total += (pts[i] as Vector2).distance_to(pts[i + 1] as Vector2)
	var objetivo := total * clampf(f, 0.0, 1.0)
	var acum := 0.0
	for i in range(pts.size() - 1):
		var a: Vector2 = pts[i]
		var b: Vector2 = pts[i + 1]
		var l: float = a.distance_to(b)
		if acum + l >= objetivo:
			return a.lerp(b, (objetivo - acum) / maxf(l, 0.0001))
		acum += l
	return pts[pts.size() - 1]


func _draw() -> void:
	var fuente: Font = ThemeDB.fallback_font
	var tam := size
	draw_rect(Rect2(Vector2.ZERO, tam), Color(0.86, 0.78, 0.58))
	# Mar Grande (Mediterráneo) a la izquierda y arriba
	var mar := PackedVector2Array([_p(Vector2(0, 0)), _p(Vector2(0.5, 0)), _p(Vector2(0.55, 0.12)), _p(Vector2(0.4, 0.3)), _p(Vector2(0.2, 0.46)), _p(Vector2(0.0, 0.5))])
	draw_colored_polygon(mar, Color(0.35, 0.58, 0.78))
	draw_string(fuente, _p(Vector2(0.06, 0.12)), "HaYam HaGadol", HORIZONTAL_ALIGNMENT_LEFT, -1, 20, Color(1, 1, 1, 0.85))
	# Delta y Nilo
	var nilo := PackedVector2Array([_p(Vector2(0.1, 0.52)), _p(Vector2(0.14, 0.7)), _p(Vector2(0.12, 0.85)), _p(Vector2(0.1, 1.0))])
	draw_polyline(nilo, Color(0.3, 0.55, 0.8), 6.0)
	draw_circle(_p(Vector2(0.18, 0.55)), 18.0, Color(0.55, 0.7, 0.45, 0.8))
	draw_string(fuente, _p(Vector2(0.17, 0.95)), "Nilo", HORIZONTAL_ALIGNMENT_LEFT, -1, 20, Color(0.2, 0.35, 0.6))
	# Desierto del Sinaí
	draw_string(fuente, _p(Vector2(0.4, 0.72)), "Midbar (desierto)", HORIZONTAL_ALIGNMENT_LEFT, -1, 22, Color(0.5, 0.38, 0.2, 0.9))
	# Los caminos
	for i in rutas.size():
		var pts: Array = (rutas[i] as Dictionary).get("mapa", [])
		if pts.size() < 2:
			continue
		var arr := PackedVector2Array()
		for q in pts:
			arr.append(_p(q as Vector2))
		var col: Color = COLORES[i % COLORES.size()]
		draw_polyline(arr, col if i == activa else Color(col.r, col.g, col.b, 0.35), 7.0 if i == activa else 3.5)
	# Ciudades
	var yer: Vector2 = _p(Vector2(0.64, 0.14))
	draw_circle(yer, 11.0, Color(0.9, 0.2, 0.2))
	draw_string(fuente, yer + Vector2(16, -6), "Yerushalayim", HORIZONTAL_ALIGNMENT_LEFT, -1, 22, Color(0.2, 0.1, 0.05))
	var bl: Vector2 = _p(Vector2(0.62, 0.24))
	draw_circle(bl, 13.0, Color(1.0, 0.85, 0.3))
	draw_string(fuente, bl + Vector2(16, 18), "Beit Lejem", HORIZONTAL_ALIGNMENT_LEFT, -1, 24, Color(0.2, 0.1, 0.05))
	var egi: Vector2 = _p(Vector2(0.18, 0.84))
	draw_circle(egi, 13.0, Color(0.3, 0.7, 0.35))
	draw_string(fuente, egi + Vector2(16, 6), "Mitsráyim", HORIZONTAL_ALIGNMENT_LEFT, -1, 24, Color(0.2, 0.1, 0.05))
	# Avance
	if progreso >= 0.0 and rutas.size() > 0:
		var pa: Array = (rutas[activa] as Dictionary).get("mapa", [])
		if pa.size() < 2:
			return
		var pos: Vector2 = _p(_punto_en(pa, progreso))
		draw_circle(pos, 9.0, Color(1, 1, 1))
		draw_circle(pos, 6.0, Color(0.1, 0.3, 0.8))
	draw_rect(Rect2(Vector2.ZERO, tam), Color(0.3, 0.2, 0.1), false, 4.0)
	draw_string(fuente, Vector2(14, 28), titulo_mapa, HORIZONTAL_ALIGNMENT_LEFT, -1, 22, Color(0.2, 0.1, 0.05))

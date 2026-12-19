class_name Lobo
extends Node3D
## Lobo de la noche (capítulo 2): acecha las ovejas, se las lleva si nadie lo frena,
## muerde al pastor si se acerca y huye si lo golpean o si se acerca demasiado al fuego.

signal oveja_perdida(oveja: Node3D)
signal mordio_jugador

var ovejas: Array = []
var jugador: Node3D
var fuego := Vector3.ZERO
var hp := 2
var vel := 5.4
var estado := "espera"  ## espera, acecha, come, huye
var objetivo: Node3D
var cuerpo: Node3D
var t := 0.0
var espera := 0.0
var t_come := 0.0
var t_muerde := 0.0
var salida := Vector3.ZERO
var empuje := Vector3.ZERO


func iniciar(modelo: Node3D, escala: float) -> void:
	cuerpo = modelo
	add_child(cuerpo)
	cuerpo.scale = Vector3.ONE * escala
	visible = false


func _plano(v: Vector3) -> Vector3:
	return Vector3(v.x, 0.0, v.z)


func _process(d: float) -> void:
	t += d
	if estado == "espera":
		espera -= d
		if espera <= 0.0:
			estado = "acecha"
			visible = true
		return
	t_muerde = maxf(t_muerde - d, 0.0)
	if empuje.length() > 0.1:
		position += empuje * d
		empuje = empuje.move_toward(Vector3.ZERO, 16.0 * d)
	if estado == "acecha":
		_acechar(d)
	elif estado == "come":
		_comer(d)
	elif estado == "huye":
		_huir(d)
	# El fuego los aparta
	var al_fuego: Vector3 = _plano(position - fuego)
	if al_fuego.length() < 2.6 and estado != "huye":
		position += al_fuego.normalized() * (2.6 - al_fuego.length())
	position.y = 0.0
	if cuerpo != null:
		var trote: bool = estado != "come"
		if cuerpo is Burro3D:
			(cuerpo as Burro3D).caminando = trote
		elif cuerpo is Perro3D:
			(cuerpo as Perro3D).caminando = trote
		if cuerpo.has_meta("anim"):
			# Persona (ladrón, soldado): corre con las piernas y los brazos en movimiento, no se desliza con los brazos abiertos
			if trote:
				Modelos.anim(cuerpo, ["Sprint", "Sprint_Loop", "Jog_Fwd", "Jog_Fwd_Loop", "Walk", "Walk_Loop"], 0.12)
			else:
				Modelos.anim(cuerpo, ["Idle", "Idle_Loop"], 0.15)
			cuerpo.position.y = 0.0
			cuerpo.rotation.z = 0.0
			cuerpo.rotation.x = 0.0
		else:
			cuerpo.position.y = absf(sin(t * 13.0)) * 0.05 if trote else 0.0
			cuerpo.rotation.z = sin(t * 13.0) * 0.05 if trote else 0.0
			cuerpo.rotation.x = 0.18 if estado == "come" else 0.0


func _ir(p: Vector3, rapidez: float, d: float) -> void:
	var v: Vector3 = _plano(p - position)
	var dist: float = v.length()
	if dist < 0.05:
		return
	var dir: Vector3 = v / dist
	position += dir * minf(rapidez * d, dist)
	if dist > 0.3:
		look_at(Vector3(p.x, position.y, p.z), Vector3.UP)


func _blanco() -> Node3D:
	var mejor: Node3D = null
	var dm := 1.0e9
	for o in ovejas:
		if is_instance_valid(o) and (o as Node3D).visible:
			var dd: float = _plano((o as Node3D).global_position - global_position).length()
			if dd < dm:
				dm = dd
				mejor = o as Node3D
	if jugador != null and is_instance_valid(jugador):
		var dj: float = _plano(jugador.global_position - global_position).length()
		if dj < 6.0 or mejor == null or dj < dm * 0.6:
			return jugador
	return mejor


func _acechar(d: float) -> void:
	var blanco: Node3D = _blanco()
	if blanco == null:
		estado = "huye"
		return
	var dist: float = _plano(blanco.global_position - global_position).length()
	_ir(blanco.global_position, vel, d)
	if blanco == jugador:
		if dist < 1.6 and t_muerde <= 0.0:
			t_muerde = 1.8
			mordio_jugador.emit()
	elif dist < 1.3:
		estado = "come"
		t_come = 3.2
		objetivo = blanco


func _comer(d: float) -> void:
	t_come -= d
	if objetivo == null or not is_instance_valid(objetivo) or not objetivo.visible:
		estado = "acecha"
		return
	if _plano(objetivo.global_position - global_position).length() > 2.4:
		estado = "acecha"
		return
	if t_come <= 0.0:
		oveja_perdida.emit(objetivo)
		estado = "huye"


func _huir(d: float) -> void:
	_ir(salida, 8.0, d)
	if _plano(position - fuego).length() > 30.0:
		queue_free()


## Un golpe de cayado: lo empuja hacia atrás; con el último golpe huye.
func golpe(desde: Vector3) -> void:
	if estado == "huye" or estado == "espera":
		return
	hp -= 1
	var dir: Vector3 = _plano(global_position - desde)
	if dir.length() < 0.01:
		dir = Vector3(1, 0, 0)
	empuje = dir.normalized() * 10.0
	t_muerde = 1.2
	if cuerpo != null:
		var tw := create_tween()
		tw.tween_property(cuerpo, "scale", cuerpo.scale * 1.25, 0.08)
		tw.tween_property(cuerpo, "scale", cuerpo.scale, 0.12)
	if hp <= 0:
		estado = "huye"
		salida = _plano(position - fuego).normalized() * 40.0 + fuego
	elif estado == "come":
		estado = "acecha"

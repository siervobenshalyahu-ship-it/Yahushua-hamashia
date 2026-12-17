class_name Jugador
extends CharacterBody3D
## Personaje en tercera persona con parkour: correr, saltar, trepar cornisas y colgarse de los bordes.

const GRAV := 24.0
const SALTO := 9.0
const ALCANCE_MAX := 3.6
const ALCANCE_MIN := 0.7

var move_input := Vector2.ZERO
var correr := false
var salto_pedido := false
var ataque_pedido := false
var yaw := 0.0
var pitch := -0.28
var control := false
var escena := false  ## true durante una escena animada: el cuerpo no se anima solo
var trepando := false
var enfriar := 0.0
var seguro := Vector3.ZERO
var t_seguro := 0.0
var t_agarre := 0.0
var cuerpo: Node3D
var modelo: Node3D
var cam_rig: Node3D
var camara: Camera3D
var rol := "Yosef"
var cam_dist := 4.6
var en_aire_antes := false


func _ready() -> void:
	add_to_group("jugador")
	var cs := CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = 0.35
	cap.height = 1.8
	cs.shape = cap
	cs.position = Vector3(0, 0.9, 0)
	add_child(cs)
	floor_snap_length = 0.35
	floor_max_angle = deg_to_rad(50.0)
	cuerpo = Node3D.new()
	add_child(cuerpo)
	modelo = Modelos.persona(rol, 1)
	if modelo != null:
		cuerpo.add_child(modelo)
		Modelos.anim(modelo, ["Idle", "Idle_Loop"], 0.0)
	cam_rig = Node3D.new()
	cam_rig.top_level = true
	add_child(cam_rig)
	camara = Camera3D.new()
	camara.far = 400.0
	camara.fov = 68.0
	cam_rig.add_child(camara)
	camara.position = Vector3(0, 0, cam_dist)
	camara.current = true
	cam_rig.global_position = global_position + Vector3(0, 1.55, 0)
	seguro = global_position


func mirar(delta_px: Vector2) -> void:
	yaw -= delta_px.x * 0.0042
	pitch = clampf(pitch - delta_px.y * 0.0032, -1.1, 0.5)


func _physics_process(delta: float) -> void:
	_camara(delta)
	if trepando:
		return
	enfriar = maxf(enfriar - delta, 0.0)
	var mv: Vector2 = move_input if control else Vector2.ZERO
	var salta: bool = salto_pedido and control
	salto_pedido = false
	if control:
		var kx: float = Input.get_axis("ui_left", "ui_right")
		var ky: float = Input.get_axis("ui_up", "ui_down")
		if Input.is_key_pressed(KEY_A):
			kx = -1.0
		if Input.is_key_pressed(KEY_D):
			kx = 1.0
		if Input.is_key_pressed(KEY_W):
			ky = -1.0
		if Input.is_key_pressed(KEY_S):
			ky = 1.0
		if absf(kx) + absf(ky) > 0.0:
			mv = Vector2(kx, ky)
		if Input.is_key_pressed(KEY_SPACE):
			salta = true
		if Input.is_key_pressed(KEY_F):
			ataque_pedido = true
		if Input.is_key_pressed(KEY_SHIFT):
			correr = true
	var dir := Vector3(mv.x, 0.0, mv.y).rotated(Vector3.UP, yaw)
	var mag: float = clampf(mv.length(), 0.0, 1.0)
	var vel_obj := 0.0
	if mag > 0.1:
		vel_obj = 1.8 if mag < 0.35 else (7.8 if correr else 4.8)
	var suelo: bool = is_on_floor()
	var acel: float = 16.0 if suelo else 4.5
	var h := Vector3(velocity.x, 0.0, velocity.z)
	var objetivo := Vector3.ZERO
	if dir.length() > 0.01:
		objetivo = dir.normalized() * vel_obj
	h = h.move_toward(objetivo, acel * delta)
	velocity.x = h.x
	velocity.z = h.z
	if not suelo:
		velocity.y -= GRAV * delta
	else:
		if velocity.y < 0.0:
			velocity.y = 0.0
		seguro_actualizar(delta)
		if en_aire_antes:
			en_aire_antes = false
	if suelo and salta:
		var cor: Variant = _cornisa(true)
		if cor != null and (cor as Vector3).y - global_position.y > 1.15:
			_trepar(cor as Vector3)
			return
		velocity.y = SALTO
		Modelos.anim(modelo, ["Jump_Start", "Jump"], 0.05)
		en_aire_antes = true
	elif not suelo:
		t_agarre -= delta
		if enfriar <= 0.0 and t_agarre <= 0.0 and velocity.y < 1.5:
			t_agarre = 0.06
			var cor2: Variant = _cornisa(false)
			if cor2 != null:
				_trepar(cor2 as Vector3)
				return
	move_and_slide()
	if global_position.y < -20.0:
		global_position = seguro + Vector3(0, 0.5, 0)
		velocity = Vector3.ZERO
	var plano := Vector3(velocity.x, 0.0, velocity.z)
	if plano.length() > 0.4:
		var cara: float = atan2(-plano.x, -plano.z)
		cuerpo.rotation.y = lerp_angle(cuerpo.rotation.y, cara, minf(14.0 * delta, 1.0))
	_animar_cuerpo(plano.length(), suelo)


func seguro_actualizar(delta: float) -> void:
	t_seguro += delta
	if t_seguro > 1.0:
		t_seguro = 0.0
		seguro = global_position


func _animar_cuerpo(rapidez: float, suelo: bool) -> void:
	if modelo == null or escena:
		return
	if not suelo:
		if velocity.y < -1.0:
			Modelos.anim(modelo, ["Jump", "Jump_Loop"], 0.15)
		return
	if rapidez > 6.0:
		Modelos.anim(modelo, ["Sprint", "Sprint_Loop"], 0.15)
	elif rapidez > 3.2:
		Modelos.anim(modelo, ["Jog_Fwd", "Jog_Fwd_Loop"], 0.15)
	elif rapidez > 0.4:
		Modelos.anim(modelo, ["Walk", "Walk_Loop"], 0.15)
	else:
		Modelos.anim(modelo, ["Idle", "Idle_Loop"], 0.2)


## Busca una cornisa delante: devuelve el punto de la cima o null.
func _cornisa(desde_suelo: bool) -> Variant:
	var f: Vector3 = -cuerpo.global_transform.basis.z
	f.y = 0.0
	if f.length() < 0.1:
		return null
	f = f.normalized()
	var estado := get_world_3d().direct_space_state
	var origen: Vector3 = global_position + Vector3(0, 0.9, 0)
	var q := PhysicsRayQueryParameters3D.create(origen, origen + f * 0.95, 1, [get_rid()])
	var r: Dictionary = estado.intersect_ray(q)
	if r.is_empty():
		return null
	var n: Vector3 = r["normal"]
	if absf(n.y) > 0.5:
		return null
	var p: Vector3 = (r["position"] as Vector3) - n * 0.3
	var arriba: float = global_position.y + ALCANCE_MAX + 0.3
	var q2 := PhysicsRayQueryParameters3D.create(Vector3(p.x, arriba, p.z), Vector3(p.x, global_position.y + 0.3, p.z), 1, [get_rid()])
	var r2: Dictionary = estado.intersect_ray(q2)
	if r2.is_empty():
		return null
	var top: Vector3 = r2["position"]
	if (r2["normal"] as Vector3).y < 0.7:
		return null
	var altura: float = top.y - global_position.y
	var minimo: float = 1.15 if desde_suelo else ALCANCE_MIN
	if altura < minimo or altura > ALCANCE_MAX:
		return null
	return top


func _trepar(top: Vector3) -> void:
	trepando = true
	velocity = Vector3.ZERO
	var f: Vector3 = -cuerpo.global_transform.basis.z
	f.y = 0.0
	f = f.normalized()
	var altura: float = top.y - global_position.y
	Modelos.anim(modelo, ["Interact", "Push", "Jump"], 0.1)
	var pegado := Vector3(global_position.x, top.y - 0.15, global_position.z)
	var destino: Vector3 = top + f * 0.5 + Vector3(0, 0.05, 0)
	var tw := create_tween()
	tw.tween_property(self, "global_position", pegado, 0.22 + 0.16 * altura).set_trans(Tween.TRANS_SINE)
	tw.tween_property(self, "global_position", destino, 0.32).set_trans(Tween.TRANS_SINE)
	tw.tween_callback(_fin_trepar)


func _fin_trepar() -> void:
	trepando = false
	enfriar = 0.5
	velocity = Vector3.ZERO


func _camara(_delta: float) -> void:
	var foco: Vector3 = global_position + Vector3(0, 1.55, 0)
	cam_rig.global_position = cam_rig.global_position.lerp(foco, 0.35)
	cam_rig.rotation = Vector3(pitch, yaw, 0.0)
	var objetivo: Vector3 = cam_rig.global_position + cam_rig.global_transform.basis.z * cam_dist
	var q := PhysicsRayQueryParameters3D.create(cam_rig.global_position, objetivo, 1, [get_rid()])
	var r: Dictionary = get_world_3d().direct_space_state.intersect_ray(q)
	var d: float = cam_dist
	if not r.is_empty():
		d = maxf(cam_rig.global_position.distance_to(r["position"] as Vector3) - 0.25, 0.8)
	camara.position.z = lerpf(camara.position.z, d, 0.4)

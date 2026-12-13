class_name Cobra
extends Lobo
## Cobra del desierto: no persigue, pero se yergue y muerde si te acercas. Se puede espantar con el cayado.

var cabeza: Node3D
var cuello: Node3D
var erguida := 0.0


func armar(escala: float = 1.0) -> void:
	hp = 2
	cuerpo = Node3D.new()
	add_child(cuerpo)
	cuerpo.scale = Vector3.ONE * escala
	var piel := StandardMaterial3D.new()
	piel.albedo_color = Color(0.42, 0.36, 0.14)
	piel.roughness = 0.8
	var clara := StandardMaterial3D.new()
	clara.albedo_color = Color(0.7, 0.62, 0.3)
	for k in 3:
		var aro := MeshInstance3D.new()
		var tm := TorusMesh.new()
		tm.outer_radius = 0.5 - float(k) * 0.12
		tm.inner_radius = tm.outer_radius - 0.2
		tm.rings = 20
		tm.ring_segments = 10
		aro.mesh = tm
		aro.material_override = piel
		aro.position = Vector3(0, 0.1 + float(k) * 0.14, 0)
		cuerpo.add_child(aro)
	cuello = Node3D.new()
	cuerpo.add_child(cuello)
	cuello.position = Vector3(0, 0.3, 0)
	var cu := MeshInstance3D.new()
	var cc := CylinderMesh.new()
	cc.top_radius = 0.09
	cc.bottom_radius = 0.12
	cc.height = 1.0
	cu.mesh = cc
	cu.material_override = piel
	cu.position = Vector3(0, 0.5, 0)
	cuello.add_child(cu)
	cabeza = Node3D.new()
	cuello.add_child(cabeza)
	cabeza.position = Vector3(0, 1.0, 0)
	var capucha := MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = 0.28
	sm.height = 0.56
	capucha.mesh = sm
	capucha.material_override = clara
	capucha.scale = Vector3(1.0, 1.0, 0.35)
	cabeza.add_child(capucha)
	var hocico := MeshInstance3D.new()
	var sm2 := SphereMesh.new()
	sm2.radius = 0.13
	sm2.height = 0.26
	hocico.mesh = sm2
	hocico.material_override = piel
	hocico.position = Vector3(0, 0.3, -0.08)
	cabeza.add_child(hocico)
	cuello.scale = Vector3(1.0, 0.25, 1.0)


func _process(d: float) -> void:
	t += d
	t_muerde = maxf(t_muerde - d, 0.0)
	if jugador == null or not is_instance_valid(jugador):
		return
	var v: Vector3 = _plano(jugador.global_position - global_position)
	var dist: float = v.length()
	var meta: float = 1.0 if dist < 5.0 else 0.0
	erguida = move_toward(erguida, meta, d * 2.5)
	cuello.scale = Vector3(1.0, 0.25 + erguida * 0.9, 1.0)
	cabeza.position = Vector3(0, 1.0 * (0.25 + erguida * 0.9) + sin(t * 3.0) * 0.03 * erguida, 0)
	if erguida > 0.2 and dist > 0.1:
		look_at(Vector3(jugador.global_position.x, global_position.y, jugador.global_position.z), Vector3.UP)
	if dist < 2.1 and erguida > 0.8 and t_muerde <= 0.0:
		t_muerde = 1.8
		mordio_jugador.emit()
		var tw := create_tween()
		tw.tween_property(cuerpo, "position:z", -0.6, 0.08)
		tw.tween_property(cuerpo, "position:z", 0.0, 0.25)


func golpe(_desde: Vector3) -> void:
	hp -= 1
	if hp <= 0:
		var tw := create_tween()
		tw.tween_property(self, "scale", Vector3.ONE * 0.01, 0.35)
		tw.tween_callback(queue_free)
	else:
		t_muerde = 1.0

class_name Cobra
extends Lobo
## Cobra del desierto: no persigue, pero se yergue y muerde si te acercas. Se puede espantar con el cayado.

var cabeza: Node3D
var cuello: Node3D
var erguida := 0.0
var lengua: MeshInstance3D


static func _tex(ruta: String, color: Color, rep: Vector3 = Vector3(2, 2, 1)) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(1, 1, 1)
	var t = load(ruta)
	if t != null:
		m.albedo_texture = t
		m.uv1_scale = rep
		m.texture_repeat = true
	else:
		m.albedo_color = color
	m.roughness = 0.55
	return m


func _esfera(r: float, mat: Material, pos: Vector3, esc: Vector3, padre: Node3D) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = r
	sm.height = r * 2.0
	sm.radial_segments = 16
	sm.rings = 8
	mi.mesh = sm
	mi.material_override = mat
	mi.position = pos
	mi.scale = esc
	padre.add_child(mi)
	return mi


func armar(escala: float = 1.0) -> void:
	hp = 2
	cuerpo = Node3D.new()
	add_child(cuerpo)
	cuerpo.scale = Vector3.ONE * escala
	# Texturas recortadas de las fotos de referencia (escamas reales)
	var piel := _tex("res://assets/animales/cobra_cuerpo.jpg", Color(0.3, 0.3, 0.22), Vector3(4, 1, 1))
	var vientre := _tex("res://assets/animales/cobra_vientre.jpg", Color(0.75, 0.72, 0.55), Vector3(1, 1, 1))
	var capa := _tex("res://assets/animales/cobra_capucha.jpg", Color(0.25, 0.25, 0.18), Vector3(1.5, 1.5, 1))
	# Cuerpo enrollado: tres vueltas que se achican, con la cola afuera
	for k in 3:
		var aro := MeshInstance3D.new()
		var tm := TorusMesh.new()
		tm.outer_radius = 0.55 - float(k) * 0.13
		tm.inner_radius = tm.outer_radius - (0.2 - float(k) * 0.025)
		tm.rings = 28
		tm.ring_segments = 14
		aro.mesh = tm
		aro.material_override = piel
		aro.position = Vector3(0, 0.1 + float(k) * 0.15, 0)
		cuerpo.add_child(aro)
	var cola := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = 0.01
	cm.bottom_radius = 0.08
	cm.height = 0.9
	cm.radial_segments = 10
	cola.mesh = cm
	cola.material_override = piel
	cola.position = Vector3(0.75, 0.08, 0.2)
	cola.rotation = Vector3(0, 0, deg_to_rad(80))
	cuerpo.add_child(cola)
	# Cuello: tubo de escamas con el pecho claro por delante
	cuello = Node3D.new()
	cuerpo.add_child(cuello)
	cuello.position = Vector3(0, 0.3, 0)
	var cu := MeshInstance3D.new()
	var cc := CylinderMesh.new()
	cc.top_radius = 0.1
	cc.bottom_radius = 0.14
	cc.height = 1.0
	cc.radial_segments = 14
	cu.mesh = cc
	cu.material_override = piel
	cu.position = Vector3(0, 0.5, 0)
	cuello.add_child(cu)
	_esfera(0.1, vientre, Vector3(0, 0.5, -0.05), Vector3(0.75, 5.0, 0.6), cuello)
	cabeza = Node3D.new()
	cuello.add_child(cabeza)
	cabeza.position = Vector3(0, 1.0, 0)
	# Capucha abierta: disco ancho con escamas oscuras y pecho claro delante
	_esfera(0.3, capa, Vector3(0, -0.02, 0.02), Vector3(1.35, 1.25, 0.22), cabeza)
	_esfera(0.2, vientre, Vector3(0, -0.04, -0.045), Vector3(0.95, 1.5, 0.12), cabeza)
	# Cabeza: aplastada, con ojos, lengua y colmillos
	_esfera(0.13, piel, Vector3(0, 0.3, -0.1), Vector3(1.0, 0.75, 1.35), cabeza)
	_esfera(0.095, vientre, Vector3(0, 0.27, -0.16), Vector3(1.0, 0.45, 1.2), cabeza)
	var ojo := StandardMaterial3D.new()
	ojo.albedo_color = Color(0.95, 0.75, 0.1)
	ojo.emission_enabled = true
	ojo.emission = Color(0.6, 0.45, 0.0)
	for lado in [-1.0, 1.0]:
		_esfera(0.028, ojo, Vector3(lado * 0.085, 0.33, -0.2), Vector3.ONE, cabeza)
		var col := MeshInstance3D.new()
		var cb := CylinderMesh.new()
		cb.top_radius = 0.0
		cb.bottom_radius = 0.012
		cb.height = 0.07
		col.mesh = cb
		var blanco := StandardMaterial3D.new()
		blanco.albedo_color = Color(0.95, 0.93, 0.85)
		col.material_override = blanco
		col.position = Vector3(lado * 0.04, 0.2, -0.27)
		cabeza.add_child(col)
	lengua = MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(0.012, 0.01, 0.16)
	lengua.mesh = bm
	var roja := StandardMaterial3D.new()
	roja.albedo_color = Color(0.85, 0.15, 0.25)
	lengua.material_override = roja
	lengua.position = Vector3(0, 0.24, -0.34)
	cabeza.add_child(lengua)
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
	if lengua != null:
		lengua.visible = fmod(t * 3.0, 1.0) < 0.5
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

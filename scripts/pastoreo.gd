class_name Pastoreo
extends RefCounted
## Pastores cuidando rebaños de ovejas a la orilla de los caminos.


## Pone un pastor con su rebaño (5-7 ovejas) alrededor de 'centro'. Las ovejas pastan y el pastor vigila.
static func poner(padre: Node3D, centro: Vector3, semilla: int) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = semilla * 7919 + 13
	var n: int = rng.randi_range(5, 7)
	for k in n:
		var o: Node3D = Animales.oveja(k == n - 1 and rng.randf() < 0.5)
		if o == null:
			continue
		padre.add_child(o)
		var a: float = rng.randf() * TAU
		o.position = centro + Vector3(cos(a), 0.0, sin(a)) * rng.randf_range(1.0, 4.2)
		o.rotation.y = rng.randf() * TAU
		Animales.vida(o)
	var pastor: Node3D = Modelos.persona("Aldeano", semilla + 30)
	if pastor != null:
		padre.add_child(pastor)
		pastor.position = centro + Vector3(rng.randf_range(-1.0, 1.0), 0.0, 4.8)
		pastor.look_at(Vector3(centro.x, pastor.position.y, centro.z), Vector3.UP)
		Modelos.anim(pastor, ["Idle", "Idle_Loop"], 0.0)
		# Cayado largo del pastor
		var cay := MeshInstance3D.new()
		var cm := CylinderMesh.new()
		cm.top_radius = 0.03
		cm.bottom_radius = 0.04
		cm.height = 1.9
		cay.mesh = cm
		var mt := StandardMaterial3D.new()
		mt.albedo_color = Color(0.38, 0.25, 0.12)
		cay.material_override = mt
		pastor.add_child(cay)
		cay.position = Vector3(0.45, 0.95, 0.15)

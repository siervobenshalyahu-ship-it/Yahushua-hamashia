class_name Palmas
## Palmera low-poly (tronco curvo en anillos, hojas con cortes, dátiles).
## Referencia: palmera estilizada. Todo por código, sin assets.

static func _mat(c: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.roughness = 0.9
	return m


static func _hoja(largo: float, caida: float, ancho: float, pares: int) -> ArrayMesh:
	## Hoja pinnada: eje curvo + foliolos triangulares que bajan hacia el suelo.
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var claro := Color(0.62, 0.8, 0.25)
	var oscuro := Color(0.25, 0.5, 0.16)
	for i in pares:
		var t0: float = 0.1 + 0.9 * float(i) / float(pares)
		var t1: float = 0.1 + 0.9 * float(i + 1) / float(pares)
		var p0 := Vector3(largo * t0, -caida * largo * t0 * t0, 0)
		var p1 := Vector3(largo * t1, -caida * largo * t1 * t1, 0)
		var f: float = 1.0 - 0.75 * t0
		var lf: float = ancho * f
		for lado in [-1.0, 1.0]:
			var punta := p1 + Vector3(lf * 0.35, -lf * 0.45, lado * lf)
			var col: Color = claro if (i % 2 == 0) else oscuro
			if lado < 0.0:
				col = col.darkened(0.12)
			var tri: Array = [p0, p1, punta] if lado > 0.0 else [p0, punta, p1]
			for v in tri:
				st.set_color(col)
				st.add_vertex(v)
	# eje central (tira fina)
	var n := 8
	for i in n:
		var a: float = float(i) / float(n)
		var b: float = float(i + 1) / float(n)
		var pa := Vector3(largo * a, -caida * largo * a * a, 0)
		var pb := Vector3(largo * b, -caida * largo * b * b, 0)
		var w := 0.06
		for v in [pa + Vector3(0, 0, -w), pb + Vector3(0, 0, -w), pb + Vector3(0, 0, w), pa + Vector3(0, 0, -w), pb + Vector3(0, 0, w), pa + Vector3(0, 0, w)]:
			st.set_color(Color(0.5, 0.65, 0.2))
			st.add_vertex(v)
	st.generate_normals()
	return st.commit()


## Devuelve un Node3D con la palmera. En su hijo "copa" cuelgan las hojas
## (para poder animarla). alto en metros.
static func crear(alto: float = 6.0, semilla: int = 1, inclinacion: float = 0.8) -> Node3D:
	var raiz := Node3D.new()
	var rng := RandomNumberGenerator.new()
	rng.seed = semilla
	var cafe := _mat(Color(0.52, 0.34, 0.16))
	var arena := _mat(Color(0.8, 0.6, 0.32))
	var segs := 12
	var h_seg: float = alto / float(segs)
	for i in segs:
		var t: float = (float(i) + 0.5) / float(segs)
		var x: float = inclinacion * t * t
		var pend: float = 2.0 * inclinacion * t / alto
		var r0: float = 0.42 - 0.2 * float(i) / float(segs)
		var r1: float = 0.42 - 0.2 * float(i + 1) / float(segs)
		var cil := CylinderMesh.new()
		cil.bottom_radius = r0
		cil.top_radius = r1 * 1.05
		cil.height = h_seg * 0.98
		cil.radial_segments = 8
		cil.rings = 1
		var mi := MeshInstance3D.new()
		mi.mesh = cil
		mi.material_override = cafe if i % 2 == 0 else arena
		mi.position = Vector3(x, h_seg * (float(i) + 0.5), 0)
		mi.rotation.z = -atan(pend)
		raiz.add_child(mi)
	var copa := Node3D.new()
	copa.name = "copa"
	copa.position = Vector3(inclinacion, alto, 0)
	raiz.add_child(copa)
	var mat_h := StandardMaterial3D.new()
	mat_h.vertex_color_use_as_albedo = true
	mat_h.cull_mode = BaseMaterial3D.CULL_DISABLED
	mat_h.roughness = 0.85
	var n_hojas := 11
	for k in n_hojas:
		var largo: float = rng.randf_range(2.8, 3.8)
		var mi := MeshInstance3D.new()
		mi.mesh = _hoja(largo, rng.randf_range(0.18, 0.34), rng.randf_range(0.7, 0.95), 11)
		mi.material_override = mat_h
		var eje := Node3D.new()
		copa.add_child(eje)
		eje.add_child(mi)
		eje.rotation_degrees = Vector3(0, float(k) * (360.0 / float(n_hojas)) + rng.randf_range(-10, 10), rng.randf_range(10.0, 38.0))
	# dátiles
	var dat := _mat(Color(0.55, 0.28, 0.1))
	for k in 6:
		var s := MeshInstance3D.new()
		var e := SphereMesh.new()
		e.radius = 0.17
		e.height = 0.34
		e.radial_segments = 6
		e.rings = 4
		s.mesh = e
		s.material_override = dat
		var ang: float = float(k) * 1.05
		s.position = Vector3(cos(ang) * 0.3, -0.35 - float(k % 2) * 0.12, sin(ang) * 0.3)
		copa.add_child(s)
	return raiz

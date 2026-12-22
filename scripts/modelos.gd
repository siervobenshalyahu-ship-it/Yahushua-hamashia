class_name Modelos
extends RefCounted
## Personajes de la época: Quaternius (CC0) con ropa, panos de cabeza y barba hechos con código.
## Los modelos miran hacia -Z.

const PERSONAJES := "res://assets/humanos/"
const MANIQUI := "res://assets/personajes/mannequin.glb"
static var _biblio: AnimationLibrary
static var _biblio_ruta := ""


static func cargar(ruta: String) -> Node3D:
	if not ResourceLoader.exists(ruta):
		return null
	var ps := load(ruta) as PackedScene
	if ps == null:
		return null
	return ps.instantiate() as Node3D


## Reproduce la primera animación que exista de la lista (los nombres cambian según la importación).
static func anim(raiz: Node, nombres: Array, mezcla: float = 0.2) -> void:
	if raiz == null or not raiz.has_meta("anim"):
		return
	var ap := raiz.get_meta("anim") as AnimationPlayer
	if ap == null:
		return
	for n in nombres:
		var nombre: String = str(n)
		if not ap.has_animation(nombre):
			continue
		raiz.set_meta("pedida", nombre)
		if not ap.is_inside_tree():
			return
		if str(raiz.get_meta("activa", "")) != nombre or not ap.is_playing():
			ap.play(nombre, mezcla)
			raiz.set_meta("activa", nombre)
		return


static func _al_entrar(raiz: Node, ap: AnimationPlayer) -> void:
	if not is_instance_valid(raiz) or not is_instance_valid(ap):
		return
	var n: String = str(raiz.get_meta("pedida", ""))
	if n != "" and ap.has_animation(n):
		ap.play(n, 0.0)
		raiz.set_meta("activa", n)


## Ropa y equipo hechos con piezas (cajas, cilindros, esferas). Apagado a propósito: se ven muy cuadrados.
## Mientras no haya mejores modelos, los personajes quedan con el cuerpo base. Poner en true para volver a verlos.
const PIEZAS_ROPA := false
static var _forzar_pieza := false


static func _adjuntar(skel: Skeleton3D, hueso: String, nodo: Node3D, deseado: Transform3D) -> void:
	if not PIEZAS_ROPA and not _forzar_pieza and nodo is MeshInstance3D:
		var m: Mesh = (nodo as MeshInstance3D).mesh
		if m is BoxMesh or m is CylinderMesh or m is SphereMesh or m is CapsuleMesh:
			nodo.queue_free()
			return
	var idx: int = skel.find_bone(hueso)
	if idx < 0:
		nodo.queue_free()
		return
	var ba := BoneAttachment3D.new()
	ba.bone_name = hueso
	skel.add_child(ba)
	ba.add_child(nodo)
	nodo.transform = skel.get_bone_global_rest(idx).affine_inverse() * deseado


static func _mat_pelo() -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(0.04, 0.03, 0.03)
	m.roughness = 0.8
	return m


static func _pieza(mesh: Mesh, c: Color, em: float = 0.0) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.roughness = 0.9
	if em > 0.0:
		m.emission_enabled = true
		m.emission = c
		m.emission_energy_multiplier = em
	mi.material_override = m
	return mi


## Copia las animaciones del maniquí al esqueleto del personaje (mismos huesos), ajustando las rutas.
static func _biblioteca(ruta: String) -> AnimationLibrary:
	if _biblio != null and _biblio_ruta == ruta:
		return _biblio
	var man: Node3D = cargar(MANIQUI)
	if man == null:
		return null
	var ap_m := man.find_child("AnimationPlayer", true, false) as AnimationPlayer
	var sk_m := man.find_child("Skeleton3D", true, false) as Skeleton3D
	if ap_m == null or sk_m == null:
		man.free()
		return null
	var pref: String = str(ap_m.get_node(ap_m.root_node).get_path_to(sk_m))
	var lib := AnimationLibrary.new()
	for nombre in ap_m.get_animation_list():
		var a: Animation = ap_m.get_animation(nombre).duplicate()
		for t in a.get_track_count():
			var tp: String = str(a.track_get_path(t))
			if tp.begins_with(pref):
				a.track_set_path(t, NodePath(ruta + tp.substr(pref.length())))
		lib.add_animation(nombre, a)
	man.free()
	_biblio = lib
	_biblio_ruta = ruta
	return lib


static func _animar(esc: Node3D, skel: Skeleton3D) -> AnimationPlayer:
	var lib: AnimationLibrary = _biblioteca(str(esc.get_path_to(skel)))
	if lib == null:
		return null
	var ap := AnimationPlayer.new()
	esc.add_child(ap)
	ap.add_animation_library("", lib)
	return ap


## Personaje vestido a la usanza de Galilea. Roles: Yosef, Miriam, Aldeano, Aldeana, Gavriel.
static func persona(rol: String, semilla: int = 0) -> Node3D:
	var rng := RandomNumberGenerator.new()
	rng.seed = semilla + 17
	# Los soldados romanos y los ladrones tienen sus propios modelos (4 de cada uno)
	if rol == "Soldado":
		rol = "Romano"
	if rol == "Romano" and not ResourceLoader.exists("res://assets/romano1_rig.glb"):
		rol = "Soldado"
	var mujer: bool = rol == "Miriam" or rol == "Aldeana"
	var esc: Node3D = cargar(PERSONAJES + ("Superhero_Female_FullBody.gltf" if mujer else "Superhero_Male_FullBody.gltf"))
	var nuevo: bool = esc != null
	# Personaje ya vestido, generado de una imagen y con el esqueleto de Quaternius (mismas animaciones)
	var completo := false
	var rig_nombre: String = {"Yosef": "yosef", "Miriam": "miriam", "Nino": "nino", "Edomita": "edomita", "Yahushua": "yahushua"}.get(rol, "x")
	if rol == "Aldeano" or rol == "Aldeana":
		# Cuatro modelos distintos de aldeanos y cuatro de aldeanas, ya vestidos
		rig_nombre = "%s%d" % [rol.to_lower(), (semilla % 4) + 1]
	# Mientras no haya imágenes propias, soldados y sacerdotes usan los modelos ya vestidos (nunca el cuerpo base desnudo)
	if rol == "Ladron":
		rig_nombre = "ladron2"
	elif rol == "Romano":
		rig_nombre = "romano%d" % ((semilla % 4) + 1)
	elif rol == "Soldado":
		rig_nombre = "edomita"
	elif rol == "Perush" or rol == "Kohen" or rol == "KohenGadol" or rol == "Levi":
		rig_nombre = "aldeano%d" % ((semilla % 4) + 1)
	var rig_ruta := "res://assets/%s_rig.glb" % rig_nombre
	if ResourceLoader.exists(rig_ruta):
		var otro: Node3D = cargar(rig_ruta)
		if otro != null and otro.find_child("Skeleton3D", true, false) != null:
			if esc != null:
				esc.free()
			esc = otro
			completo = true
	if esc == null:
		mujer = false
		esc = cargar(MANIQUI)
	if esc == null:
		return null
	var skel := esc.find_child("Skeleton3D", true, false) as Skeleton3D
	if skel == null:
		esc.queue_free()
		return null
	var nino: bool = rol == "Nino"
	var raiz := Node3D.new()
	esc.rotation.y = PI
	if nino:
		raiz.scale = Vector3(0.5, 0.58, 0.5)
	raiz.add_child(esc)

	# Telas teñidas con tintes naturales
	var tunicas: Array = [Color(0.82, 0.76, 0.62), Color(0.5, 0.37, 0.24), Color(0.68, 0.5, 0.24), Color(0.55, 0.53, 0.48), Color(0.72, 0.64, 0.5)]
	var fajas: Array = [Color(0.35, 0.18, 0.1), Color(0.18, 0.25, 0.42), Color(0.5, 0.15, 0.12), Color(0.25, 0.22, 0.18)]
	var tunica: Color = tunicas[rng.randi() % tunicas.size()]
	var faja: Color = fajas[rng.randi() % fajas.size()]
	var manto := Color(0, 0, 0, 0)
	var largo := 0.4
	var manga := 0.62
	var brillo := 0.0
	var pano: Color = [Color(0.9, 0.88, 0.8), Color(0.75, 0.7, 0.6), Color(0.6, 0.45, 0.3)][rng.randi() % 3]
	if rol == "Yosef":
		tunica = Color(0.66, 0.5, 0.3)
		faja = Color(0.35, 0.18, 0.1)
		manto = Color(0.4, 0.3, 0.2, 1.0)
		pano = Color(0.9, 0.88, 0.8)
	elif rol == "Miriam":
		tunica = Color(0.82, 0.78, 0.68)
		faja = Color(0.55, 0.3, 0.2)
		manto = Color(0.16, 0.24, 0.45, 1.0)
		largo = 0.1
	elif rol == "Aldeana":
		largo = 0.1
		manto = Color(0.5, 0.35, 0.25, 1.0)
	elif rol == "Perush":
		# Perush (fariseo): túnica oscura larga, manto de oración (talit) blanco, cabeza cubierta
		tunica = Color(0.2, 0.22, 0.34)
		faja = Color(0.08, 0.07, 0.07)
		manto = Color(0.95, 0.94, 0.9, 1.0)
		largo = 0.1
		pano = Color(0.14, 0.14, 0.18)
	elif rol == "Soldado":
		# Soldado romano: túnica corta roja, coraza de metal
		tunica = Color(0.62, 0.1, 0.08)
		faja = Color(0.3, 0.2, 0.1)
		largo = 0.5
		manga = 0.3
	elif rol == "Kohen":
		# Kohen: lino fino blanco, faja de tejido azul, púrpura y escarlata
		tunica = Color(0.96, 0.95, 0.9)
		faja = Color(0.3, 0.25, 0.6)
		manto = Color(0.96, 0.95, 0.9, 1.0)
		largo = 0.1
		pano = Color(0.96, 0.95, 0.9)
	elif rol == "KohenGadol":
		# Kohén Gadol: me'il azul (túnica de azul celeste), efod y pectoral; lino fino
		tunica = Color(0.96, 0.95, 0.9)
		faja = Color(0.3, 0.25, 0.6)
		manto = Color(0.12, 0.2, 0.62, 1.0)
		largo = 0.1
		pano = Color(0.96, 0.95, 0.9)
	elif rol == "Levi":
		tunica = Color(0.95, 0.94, 0.88)
		faja = Color(0.25, 0.33, 0.55)
		largo = 0.12
		pano = Color(0.96, 0.95, 0.9)
	elif rol == "Edomita":
		# Soldado edomita (idumeo) al servicio de Herodes: túnica ocre, cuero y escudo redondo
		tunica = Color(0.5, 0.38, 0.2)
		faja = Color(0.2, 0.14, 0.08)
		largo = 0.5
		manga = 0.3
	elif rol == "Nino":
		tunica = Color(0.72, 0.62, 0.45)
		faja = Color(0.35, 0.2, 0.1)
		largo = 0.55
	elif rol == "Gavriel":
		# Como el hombre de lino de Daniel: lino blanco, cinto de oro, brazos de bronce bruñido, rostro resplandeciente
		tunica = Color(0.97, 0.97, 0.94)
		faja = Color(0.95, 0.78, 0.25)
		manto = Color(1.0, 1.0, 1.0, 1.0)
		largo = 0.1
		brillo = 0.9
		pano = Color(1, 1, 1)
	var textura: Texture2D = null
	var piel_c: Color = Color(0.72, 0.52, 0.4)
	if rol == "Gavriel":
		piel_c = Color(0.85, 0.62, 0.32)
	if nuevo:
		var piel := "Piel_%s_%s.png" % ["Mujer" if mujer else "Hombre", "Oscura" if rng.randi() % 3 > 0 else "Clara"]
		if ResourceLoader.exists(PERSONAJES + piel):
			textura = load(PERSONAJES + piel) as Texture2D
	var ropa: Material = Sombreadores.ropa(tunica, faja, manto, piel_c, manga, largo, textura, brillo)
	if completo:
		var mc := StandardMaterial3D.new()
		mc.vertex_color_use_as_albedo = true
		mc.roughness = 0.95
		ropa = mc
	for mi in esc.find_children("*", "MeshInstance3D", true, false):
		var nm: String = str(mi.name)
		if nuevo and (nm.begins_with("Eyes") or nm.begins_with("Eyebrows")):
			continue
		(mi as MeshInstance3D).material_override = ropa

	var ap: AnimationPlayer
	if nuevo:
		ap = _animar(esc, skel)
	else:
		ap = esc.find_child("AnimationPlayer", true, false) as AnimationPlayer
	if ap != null:
		ap.active = true
		raiz.set_meta("anim", ap)
		ap.tree_entered.connect(func(): _al_entrar(raiz, ap))

	if completo:
		# Cabeza y manos son del esqueleto de Quaternius; se le pone pelo y barba
		var piezas: Array = ["Hair_SimpleParted.gltf", "Hair_Beard.gltf"]
		if rol == "Miriam":
			piezas = ["Hair_Long.gltf"]
		elif rol == "Nino":
			piezas = ["Hair_SimpleParted.gltf"]
		elif rol == "Edomita" or rol == "Soldado":
			piezas = ["Hair_Buzzed.gltf", "Hair_Beard.gltf"]
		elif rol == "Perush" or rol == "Kohen" or rol == "KohenGadol" or rol == "Levi":
			piezas = ["Hair_SimpleParted.gltf", "Hair_Beard.gltf"]
		elif rol == "Aldeana":
			piezas = ["Hair_Long.gltf"]
		elif rol == "Aldeano":
			piezas = ["Hair_SimpleParted.gltf"]
			if (semilla / 4) % 2 == 0:
				piezas.append("Hair_Beard.gltf")
		for pieza in ([] if (rol == "Romano" or rol == "Ladron" or rol == "Yahushua") else piezas):
			var ph: Node3D = cargar(PERSONAJES + pieza)
			if ph != null:
				for mh in ph.find_children("*", "MeshInstance3D", true, false):
					var mih := MeshInstance3D.new()
					mih.mesh = (mh as MeshInstance3D).mesh
					var mp := _mat_pelo()
					if rol == "Yosef":
						mp.albedo_color = Color(0.62, 0.6, 0.57)   # canoso: Yosef es un hombre mayor
					elif rol != "Edomita":
						mp.albedo_color = Color(0.2, 0.11, 0.06)
					mih.material_override = mp
					_adjuntar(skel, "Head", mih, Transform3D.IDENTITY)
				ph.free()
		return raiz
	var cabeza := Vector3.ZERO
	var ih: int = skel.find_bone("Head")
	if ih >= 0:
		cabeza = skel.get_bone_global_rest(ih).origin
	# Paño en la cabeza: los hombres llevan un lienzo con cordón; las mujeres, un velo largo.
	var cubre := MeshInstance3D.new()
	if nino:
		var pelo: Node3D = cargar(PERSONAJES + ("Hair_Long.gltf" if mujer else "Hair_SimpleParted.gltf"))
		if pelo != null:
			for m0 in pelo.find_children("*", "MeshInstance3D", true, false):
				var mi0 := MeshInstance3D.new()
				mi0.mesh = (m0 as MeshInstance3D).mesh
				mi0.material_override = _mat_pelo()
				_adjuntar(skel, "Head", mi0, Transform3D.IDENTITY)
			pelo.free()
	elif rol == "Soldado" or rol == "Edomita":
		var edo: bool = rol == "Edomita"
		if edo:
			# Edomita de Herodes: sombrero de ala ancha de bronce al estilo griego, sin cresta, con plumón verde
			var ala := CylinderMesh.new()
			ala.top_radius = 0.3
			ala.bottom_radius = 0.3
			ala.height = 0.02
			_adjuntar(skel, "Head", _pieza(ala, Color(0.72, 0.5, 0.18)), Transform3D(Basis.IDENTITY, cabeza + Vector3(0, 0.16, -0.01)))
			var domo := SphereMesh.new()
			domo.radius = 0.17
			domo.height = 0.28
			_adjuntar(skel, "Head", _pieza(domo, Color(0.72, 0.5, 0.18)), Transform3D(Basis.IDENTITY, cabeza + Vector3(0, 0.2, -0.01)))
			var pluma := BoxMesh.new()
			pluma.size = Vector3(0.04, 0.22, 0.04)
			_adjuntar(skel, "Head", _pieza(pluma, Color(0.1, 0.45, 0.2)), Transform3D(Basis.IDENTITY, cabeza + Vector3(0, 0.45, -0.01)))
		else:
			# Legionario romano: casco de hierro con guardas en las mejillas y cresta roja de lado a lado
			var casco := SphereMesh.new()
			casco.radius = 0.185
			casco.height = 0.36
			_adjuntar(skel, "Head", _pieza(casco, Color(0.62, 0.64, 0.68)), Transform3D(Basis.IDENTITY, cabeza + Vector3(0, 0.1, -0.01)))
			var cresta := BoxMesh.new()
			cresta.size = Vector3(0.36, 0.1, 0.05)
			_adjuntar(skel, "Head", _pieza(cresta, Color(0.7, 0.08, 0.06)), Transform3D(Basis.IDENTITY, cabeza + Vector3(0, 0.3, -0.01)))
			var carr := BoxMesh.new()
			carr.size = Vector3(0.05, 0.16, 0.12)
			for sx in [-1.0, 1.0]:
				_adjuntar(skel, "Head", _pieza(carr, Color(0.62, 0.64, 0.68)), Transform3D(Basis.IDENTITY, cabeza + Vector3(float(sx) * 0.17, -0.02, 0.0)))
		_equipo_soldado(skel, edo)
	elif rol == "Gavriel":
		var pelo2: Node3D = cargar(PERSONAJES + "Hair_SimpleParted.gltf")
		if pelo2 != null:
			for m1 in pelo2.find_children("*", "MeshInstance3D", true, false):
				var mi1 := MeshInstance3D.new()
				mi1.mesh = (m1 as MeshInstance3D).mesh
				_adjuntar(skel, "Head", mi1, Transform3D.IDENTITY)
			pelo2.free()
	elif rol == "Kohen" or rol == "Levi":
		# Migbáat: gorro cónico de lino blanco (Shemot 28:40); el levita, un lienzo sencillo
		if rol == "Kohen":
			var cono := CylinderMesh.new()
			cono.top_radius = 0.03
			cono.bottom_radius = 0.17
			cono.height = 0.24
			_adjuntar(skel, "Head", _pieza(cono, Color(0.96, 0.95, 0.9)), Transform3D(Basis.IDENTITY, cabeza + Vector3(0, 0.2, -0.01)))
		else:
			var lin := BoxMesh.new()
			lin.size = Vector3(0.35, 0.025, 0.33)
			_adjuntar(skel, "Head", _pieza(lin, Color(0.96, 0.95, 0.9)), Transform3D(Basis.IDENTITY, cabeza + Vector3(0, 0.17, -0.01)))
		if nuevo:
			var bb: Node3D = cargar(PERSONAJES + "Hair_Beard.gltf")
			if bb != null:
				for mb in bb.find_children("*", "MeshInstance3D", true, false):
					var mib := MeshInstance3D.new()
					mib.mesh = (mb as MeshInstance3D).mesh
					_adjuntar(skel, "Head", mib, Transform3D.IDENTITY)
				bb.free()
	elif rol == "KohenGadol":
		# Mitznéfet (turbante de lino) y tzitz: lámina de oro en la frente, «Kódesh LaYHWH» (Shemot 28:36-38)
		var mit := SphereMesh.new()
		mit.radius = 0.19
		mit.height = 0.26
		_adjuntar(skel, "Head", _pieza(mit, Color(0.96, 0.95, 0.9)), Transform3D(Basis.IDENTITY, cabeza + Vector3(0, 0.13, -0.01)))
		var tzitz := BoxMesh.new()
		tzitz.size = Vector3(0.16, 0.045, 0.02)
		var oro := _pieza(tzitz, Color(0.95, 0.78, 0.2))
		_adjuntar(skel, "Head", oro, Transform3D(Basis.IDENTITY, cabeza + Vector3(0, 0.1, 0.175)))
		if nuevo:
			var bg: Node3D = cargar(PERSONAJES + "Hair_Beard.gltf")
			if bg != null:
				for mg in bg.find_children("*", "MeshInstance3D", true, false):
					var mig := MeshInstance3D.new()
					mig.mesh = (mg as MeshInstance3D).mesh
					_adjuntar(skel, "Head", mig, Transform3D.IDENTITY)
				bg.free()
	elif mujer:
		# Mantilla sencilla de tela: cubre la cabeza y cae por los lados y la espalda (sin cúpula ni turbante)
		var tela: Color = manto if manto.a > 0.5 else pano
		var cima := BoxMesh.new()
		cima.size = Vector3(0.35, 0.025, 0.33)
		cubre = _pieza(cima, tela)
		_adjuntar(skel, "Head", cubre, Transform3D(Basis.IDENTITY, cabeza + Vector3(0, 0.17, -0.01)))
		for sx5 in [-1.0, 1.0]:
			var lad := BoxMesh.new()
			lad.size = Vector3(0.025, 0.3, 0.3)
			_adjuntar(skel, "Head", _pieza(lad, tela), Transform3D(Basis.IDENTITY, cabeza + Vector3(float(sx5) * 0.17, 0.03, -0.02)))
		var espalda := BoxMesh.new()
		espalda.size = Vector3(0.34, 0.62, 0.025)
		_adjuntar(skel, "Head", _pieza(espalda, tela), Transform3D(Basis.IDENTITY, cabeza + Vector3(0, -0.12, -0.17)))
	else:
		# Un lienzo sencillo contra el sol: tapa la coronilla y cae por los lados y la nuca (sin vueltas ni cordón).
		var lienzo := Vector3(0.0, 0.0, 0.0)
		var arriba := BoxMesh.new()
		arriba.size = Vector3(0.35, 0.025, 0.33)
		cubre = _pieza(arriba, pano)
		_adjuntar(skel, "Head", cubre, Transform3D(Basis.IDENTITY, cabeza + Vector3(0, 0.17, -0.01) + lienzo))
		for sx in [-1.0, 1.0]:
			var lado := BoxMesh.new()
			lado.size = Vector3(0.025, 0.24, 0.3)
			_adjuntar(skel, "Head", _pieza(lado, pano), Transform3D(Basis.IDENTITY, cabeza + Vector3(sx * 0.17, 0.06, -0.02)))
		var nuca := BoxMesh.new()
		nuca.size = Vector3(0.33, 0.3, 0.025)
		_adjuntar(skel, "Head", _pieza(nuca, pano), Transform3D(Basis.IDENTITY, cabeza + Vector3(0, 0.03, -0.17)))
		# Barba
		if nuevo:
			var b: Node3D = cargar(PERSONAJES + "Hair_Beard.gltf")
			if b != null:
				for m in b.find_children("*", "MeshInstance3D", true, false):
					var mi2 := MeshInstance3D.new()
					mi2.mesh = (m as MeshInstance3D).mesh
					_adjuntar(skel, "Head", mi2, Transform3D.IDENTITY)
				b.free()
	if nuevo and not nino and rol != "Gavriel":
		# Peinados: los judíos no se rapan el pelo (Vayikra 19:27): hombres con pelo y barba; mujeres con pelo largo o recogido.
		var arch: String = "Hair_SimpleParted.gltf"
		if mujer:
			arch = "Hair_Buns.gltf" if (semilla % 3 == 1) else "Hair_Long.gltf"
		elif rol == "Soldado" or rol == "Edomita":
			arch = "Hair_Buzzed.gltf"
		var ph: Node3D = cargar(PERSONAJES + arch)
		if ph != null:
			for mh in ph.find_children("*", "MeshInstance3D", true, false):
				var mih := MeshInstance3D.new()
				mih.mesh = (mh as MeshInstance3D).mesh
				mih.material_override = _mat_pelo()
				_adjuntar(skel, "Head", mih, Transform3D.IDENTITY)
			ph.free()
		var judio_barbado: bool = not mujer and rol != "Soldado" and rol != "Edomita" and rol != "Yosef" and rol != "Perush" and rol != "Kohen" and rol != "KohenGadol" and rol != "Levi" and (semilla % 2 == 0)
		if judio_barbado:
			var pb: Node3D = cargar(PERSONAJES + "Hair_Beard.gltf")
			if pb != null:
				for mb2 in pb.find_children("*", "MeshInstance3D", true, false):
					var mib2 := MeshInstance3D.new()
					mib2.mesh = (mb2 as MeshInstance3D).mesh
					mib2.material_override = _mat_pelo()
					_adjuntar(skel, "Head", mib2, Transform3D.IDENTITY)
				pb.free()
	if rol != "Soldado" and rol != "Edomita" and rol != "Gavriel":
		_vestir(skel, tunica, faja, manto, largo, not (rol == "Kohen" or rol == "KohenGadol" or rol == "Levi"))
	if rol == "KohenGadol":
		_ornato_kohen_gadol(skel)
	elif rol == "Levi":
		_arpa_levita(skel)
	if rol == "Perush":
		# Talit: lienzo blanco con franjas azul oscuro sobre los hombros y flecos (tzitzit) largos
		var ip2: int = skel.find_bone("spine_03")
		if ip2 >= 0:
			var sp: Vector3 = skel.get_bone_global_rest(ip2).origin
			var talit := BoxMesh.new()
			talit.size = Vector3(0.56, 0.7, 0.34)
			_adjuntar(skel, "spine_03", _pieza(talit, Color(0.95, 0.94, 0.9)), Transform3D(Basis.IDENTITY, sp + Vector3(0, -0.12, 0)))
			var franja := BoxMesh.new()
			franja.size = Vector3(0.025, 0.7, 0.36)
			for sx3 in [-1.0, 1.0]:
				for off3 in [0.1, 0.2]:
					_adjuntar(skel, "spine_03", _pieza(franja, Color(0.1, 0.16, 0.45)), Transform3D(Basis.IDENTITY, sp + Vector3(float(sx3) * off3 * 1.2, -0.12, 0)))
			var tz2 := BoxMesh.new()
			tz2.size = Vector3(0.02, 0.28, 0.02)
			for sx4 in [-1.0, 1.0]:
				for sz4 in [-1.0, 1.0]:
					_adjuntar(skel, "spine_03", _pieza(tz2, Color(0.9, 0.9, 0.85)), Transform3D(Basis.IDENTITY, sp + Vector3(float(sx4) * 0.28, -0.6, float(sz4) * 0.17)))
		var cajita := BoxMesh.new()
		cajita.size = Vector3(0.06, 0.05, 0.05)
		var tef: MeshInstance3D = _pieza(cajita, Color(0.04, 0.04, 0.04))
		_adjuntar(skel, "Head", tef, Transform3D(Basis.IDENTITY, cabeza + Vector3(0, 0.13, 0.16)))
		var ip: int = skel.find_bone("pelvis")
		if ip >= 0:
			var po: Vector3 = skel.get_bone_global_rest(ip).origin
			var fleco := BoxMesh.new()
			fleco.size = Vector3(0.02, 0.22, 0.02)
			for sx2 in [-1.0, 1.0]:
				var tz: MeshInstance3D = _pieza(fleco, Color(0.2, 0.4, 0.75))
				_adjuntar(skel, "pelvis", tz, Transform3D(Basis.IDENTITY, po + Vector3(float(sx2) * 0.3, -0.35, 0.02)))
	if rol == "Gavriel":
		_forzar_pieza = true
		_alas_y_aureola(skel, cabeza, raiz)
		_forzar_pieza = false
		var luz := OmniLight3D.new()
		luz.light_color = Color(1.0, 0.95, 0.8)
		luz.light_energy = 2.5
		luz.omni_range = 9.0
		raiz.add_child(luz)
		luz.position = Vector3(0, 1.4, 0.3)
	return raiz


## Seis alas, como los serafines de Yeshayahu 6:2: con dos se cubre el rostro, con dos los pies y con dos vuela.
## (Los textos describen así a los serafines; que Gavriel tenga esta forma es una decisión del juego.)
## Más un halo de luz sobre la cabeza.
static func _alas_y_aureola(skel: Skeleton3D, cabeza: Vector3, raiz: Node3D) -> void:
	var ie: int = skel.find_bone("spine_03")
	if ie < 0:
		ie = skel.find_bone("Spine")
	var base := Vector3(0, 1.3, 0)
	if ie >= 0:
		base = skel.get_bone_global_rest(ie).origin
	var pluma := StandardMaterial3D.new()
	pluma.albedo_color = Color(0.99, 0.98, 0.94)
	pluma.emission_enabled = true
	pluma.emission = Color(1.0, 0.97, 0.88)
	pluma.emission_energy_multiplier = 0.55
	var cara: Array = []
	for lado in [-1.0, 1.0]:
		var sx: float = float(lado)
		# Par de arriba: se abre a los lados de la cabeza o se cierra delante del rostro
		var sup := _ala(pluma, 1.1, 55.0)
		_poner_ala(skel, "spine_03", sup, base + Vector3(sx * 0.1, 0.12, -0.18), Vector3(sx * 0.35, 0.9, -0.3))
		cara.append(sup)
		# Par del medio: abiertas hacia los lados, para volar
		var med := _ala(pluma, 1.55, 95.0)
		_poner_ala(skel, "spine_03", med, base + Vector3(sx * 0.1, 0.0, -0.2), Vector3(sx * 0.9, 0.45, -0.45))
		# Par de abajo: cruzadas delante de los pies
		var inf := _ala(pluma, 1.15, 40.0)
		_poner_ala(skel, "spine_03", inf, base + Vector3(sx * 0.08, -0.25, -0.16), Vector3(-sx * 0.1, -0.85, 0.5))
	raiz.set_meta("alas_cara", cara)
	var halo := MeshInstance3D.new()
	var tm := TorusMesh.new()
	tm.inner_radius = 0.17
	tm.outer_radius = 0.2
	halo.mesh = tm
	var hm := StandardMaterial3D.new()
	hm.albedo_color = Color(1.0, 0.9, 0.5)
	hm.emission_enabled = true
	hm.emission = Color(1.0, 0.88, 0.45)
	hm.emission_energy_multiplier = 2.5
	halo.material_override = hm
	_adjuntar(skel, "Head", halo, Transform3D(Basis.IDENTITY, cabeza + Vector3(0, 0.36, 0)))


## Pone un ala en el hueso: pos y la dirección (hacia donde apunta el ala) están en el espacio del esqueleto en reposo.
static func _poner_ala(skel: Skeleton3D, hueso: String, ala: Node3D, pos: Vector3, dir: Vector3) -> void:
	var idx: int = skel.find_bone(hueso)
	if idx < 0:
		ala.queue_free()
		return
	var rest: Transform3D = skel.get_bone_global_rest(idx)
	var inv_b: Basis = rest.basis.inverse()
	var ba := BoneAttachment3D.new()
	ba.bone_name = hueso
	skel.add_child(ba)
	ba.add_child(ala)
	ala.set_meta("rest_inv", inv_b)
	ala.transform = Transform3D(inv_b * Basis(Quaternion(Vector3.UP, dir.normalized())), rest.affine_inverse() * pos)


## Una pluma facetada (como de papel doblado): punta afilada y caras planas. Mide 1 de largo y 1 de ancho; se escala al usarla.
static var _pluma_cache: ArrayMesh = null


static func _pluma_malla() -> ArrayMesh:
	if _pluma_cache != null:
		return _pluma_cache
	# Tira ancha con un pliegue al centro y la punta cortada en diagonal, como las plumas de papel doblado
	var a1 := Vector3(-0.5, 0, 0)
	var b1 := Vector3(0.5, 0, 0)
	var c1 := Vector3(0.5, 0.86, 0)
	var e1 := Vector3(-0.5, 0.93, 0)
	var r0 := Vector3(0, 0, 0.18)
	var r1 := Vector3(0.05, 1.0, 0.18)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_smooth_group(-1)
	for tri in [[a1, r0, r1], [a1, r1, e1], [r0, b1, c1], [r0, c1, r1],
			[a1, e1, r1], [a1, r1, c1], [a1, c1, b1]]:
		for v in tri:
			st.add_vertex(v)
	st.generate_normals()
	_pluma_cache = st.commit()
	return _pluma_cache


## Un ala: plumas largas y angulosas en tres capas, abiertas en abanico a lo largo de +Y (estilo papel doblado).
static func _ala(mat: Material, largo_max: float, abanico: float) -> Node3D:
	var ala := Node3D.new()
	var tonos: Array = []
	for g in [1.0, 0.9, 0.8]:
		var m2 := (mat as StandardMaterial3D).duplicate() as StandardMaterial3D
		m2.albedo_color = Color(0.99 * g, 0.98 * g, 0.96 * g)
		m2.emission_energy_multiplier = 0.3
		m2.cull_mode = BaseMaterial3D.CULL_DISABLED
		tonos.append(m2)
	var malla := _pluma_malla()
	for fila in 3:
		var n: int = 7 if fila == 0 else (6 if fila == 1 else 5)
		var f_largo: float = 1.0 if fila == 0 else (0.7 if fila == 1 else 0.4)
		for i2 in n:
			var t: float = float(i2) / float(n - 1)
			var largo: float = largo_max * (0.62 + 0.38 * sin(t * PI * 0.9 + 0.3)) * f_largo
			var ang: float = deg_to_rad(-abanico * 0.5 + t * abanico)
			var f := MeshInstance3D.new()
			f.mesh = malla
			f.scale = Vector3(0.3 if fila < 2 else 0.26, largo, 0.08)
			f.material_override = tonos[(i2 + fila) % 3]
			f.position = Basis(Vector3(0, 0, 1), ang) * Vector3(0, 0.03, 0.012 * float(fila))
			f.rotation.z = ang
			ala.add_child(f)
	return ala


## Abre o cierra el par de alas de arriba: cerrado, Gavriel se cubre el rostro con ellas.
static func alas_cara(raiz: Node3D, cubrir: bool, secs: float) -> void:
	if raiz == null or not raiz.has_meta("alas_cara"):
		return
	var alas: Array = raiz.get_meta("alas_cara")
	for k in alas.size():
		var a: Node3D = alas[k]
		if not is_instance_valid(a):
			continue
		var sx: float = -1.0 if k == 0 else 1.0
		var d := Vector3(sx * 0.35, 0.9, -0.3)
		if cubrir:
			d = Vector3(-sx * 0.3, 0.5, 0.75)
		var inv_b: Basis = a.get_meta("rest_inv", Basis.IDENTITY)
		var q: Quaternion = (inv_b * Basis(Quaternion(Vector3.UP, d.normalized()))).get_rotation_quaternion()
		if secs <= 0.0:
			a.quaternion = q
		else:
			var tw: Tween = a.create_tween()
			tw.tween_property(a, "quaternion", q, secs).set_trans(Tween.TRANS_SINE)


## Martillo suelto: el agarre está en el origen y el mango sube por +Y (0,27 m hasta la cabeza).
static func hacer_martillo() -> Node3D:
	var m := Node3D.new()
	var cil := CylinderMesh.new()
	cil.top_radius = 0.02
	cil.bottom_radius = 0.02
	cil.height = 0.3
	var mango := _pieza(cil, Color(0.45, 0.3, 0.15))
	mango.position = Vector3(0, 0.12, 0)
	m.add_child(mango)
	var cab := BoxMesh.new()
	cab.size = Vector3(0.045, 0.05, 0.15)
	var cabeza := _pieza(cab, Color(0.35, 0.35, 0.38))
	cabeza.position = Vector3(0, 0.27, 0)
	m.add_child(cabeza)
	return m


## El brazo derecho sigue a un objeto (cinemática inversa), así la mano va donde está el martillo.
static func brazo_sigue(raiz: Node3D, objetivo: Node3D) -> SkeletonIK3D:
	if raiz == null:
		return null
	var skel := raiz.find_child("Skeleton3D", true, false) as Skeleton3D
	if skel == null or skel.find_bone("hand_r") < 0 or skel.find_bone("upperarm_r") < 0:
		return null
	var ik := SkeletonIK3D.new()
	skel.add_child(ik)
	ik.root_bone = "upperarm_r"
	ik.tip_bone = "hand_r"
	ik.override_tip_basis = false
	ik.interpolation = 1.0
	ik.max_iterations = 12
	ik.target_node = ik.get_path_to(objetivo)
	ik.start()
	return ik


## Coraza de metal, escudo rojo en la espalda y lanza al hombro.
static func _equipo_soldado(skel: Skeleton3D, edo: bool = false) -> void:
	var ie: int = skel.find_bone("spine_03")
	if ie < 0:
		return
	var o: Vector3 = skel.get_bone_global_rest(ie).origin
	if edo:
		# Coraza de cuero, escudo redondo verde con borde de bronce, capa azul oscura y lanza larga
		var cc := CylinderMesh.new()
		cc.top_radius = 0.2
		cc.bottom_radius = 0.19
		cc.height = 0.4
		var cuero: MeshInstance3D = _pieza(cc, Color(0.35, 0.24, 0.12))
		cuero.scale = Vector3(1.15, 1.0, 0.8)
		_adjuntar(skel, "spine_03", cuero, Transform3D(Basis.IDENTITY, o + Vector3(0, -0.02, 0)))
		var disco := CylinderMesh.new()
		disco.top_radius = 0.36
		disco.bottom_radius = 0.36
		disco.height = 0.05
		var giro := Basis(Vector3.RIGHT, PI / 2.0)
		_adjuntar(skel, "spine_03", _pieza(disco, Color(0.15, 0.4, 0.2)), Transform3D(giro, o + Vector3(0, -0.1, -0.3)))
		var borde := CylinderMesh.new()
		borde.top_radius = 0.38
		borde.bottom_radius = 0.38
		borde.height = 0.03
		_adjuntar(skel, "spine_03", _pieza(borde, Color(0.75, 0.55, 0.2)), Transform3D(giro, o + Vector3(0, -0.1, -0.29)))
		var capa := BoxMesh.new()
		capa.size = Vector3(0.5, 0.95, 0.03)
		_adjuntar(skel, "spine_03", _pieza(capa, Color(0.15, 0.2, 0.5)), Transform3D(Basis.IDENTITY, o + Vector3(0, -0.3, 0.2)))
	else:
		# Lorica segmentada de láminas de hierro, escudo rectangular rojo, falda de tiras de cuero y gladio
		for k in 4:
			var lam := CylinderMesh.new()
			lam.top_radius = 0.2 - float(k) * 0.004
			lam.bottom_radius = 0.205
			lam.height = 0.1
			var la: MeshInstance3D = _pieza(lam, Color(0.7, 0.72, 0.76))
			la.scale = Vector3(1.15, 1.0, 0.8)
			_adjuntar(skel, "spine_03", la, Transform3D(Basis.IDENTITY, o + Vector3(0, 0.14 - float(k) * 0.1, 0)))
		var es := BoxMesh.new()
		es.size = Vector3(0.5, 0.85, 0.06)
		_adjuntar(skel, "spine_03", _pieza(es, Color(0.6, 0.08, 0.06)), Transform3D(Basis.IDENTITY, o + Vector3(0, -0.12, -0.3)))
		var tira := BoxMesh.new()
		tira.size = Vector3(0.06, 0.22, 0.02)
		for k2 in 8:
			var ang: float = TAU * float(k2) / 8.0
			_adjuntar(skel, "spine_03", _pieza(tira, Color(0.3, 0.18, 0.08)), Transform3D(Basis.IDENTITY, o + Vector3(cos(ang) * 0.24, -0.5, sin(ang) * 0.2)))
		var gl := BoxMesh.new()
		gl.size = Vector3(0.05, 0.5, 0.02)
		_adjuntar(skel, "spine_03", _pieza(gl, Color(0.75, 0.77, 0.8)), Transform3D(Basis(Vector3.BACK, 0.5), o + Vector3(-0.3, -0.5, 0.0)))
	var bo := SphereMesh.new()
	bo.radius = 0.07
	bo.height = 0.14
	var boss: MeshInstance3D = _pieza(bo, Color(0.8, 0.65, 0.25))
	_adjuntar(skel, "spine_03", boss, Transform3D(Basis.IDENTITY, o + Vector3(0, -0.1, -0.35)))
	var lz := CylinderMesh.new()
	lz.top_radius = 0.015
	lz.bottom_radius = 0.015
	lz.height = 2.3 if edo else 1.7
	var lanza: MeshInstance3D = _pieza(lz, Color(0.4, 0.28, 0.14))
	_adjuntar(skel, "spine_03", lanza, Transform3D(Basis.IDENTITY, o + Vector3(0.3, 0.1, 0.0)))
	var pu := BoxMesh.new()
	pu.size = Vector3(0.05 if edo else 0.03, 0.26 if edo else 0.14, 0.02)
	var punta: MeshInstance3D = _pieza(pu, Color(0.7, 0.72, 0.75))
	_adjuntar(skel, "spine_03", punta, Transform3D(Basis.IDENTITY, o + Vector3(0.3, 1.25 if edo else 1.0, 0.0)))
	# Calzado: el romano lleva caligae (sandalias claveteadas con correas altas); el edomita, botas de cuero
	for lado in ["l", "r"]:
		var idx: int = skel.find_bone("foot_" + lado)
		if idx < 0:
			continue
		var f: Vector3 = skel.get_bone_global_rest(idx).origin
		if edo:
			var bota := CylinderMesh.new()
			bota.top_radius = 0.085
			bota.bottom_radius = 0.075
			bota.height = 0.34
			_adjuntar(skel, "foot_" + lado, _pieza(bota, Color(0.25, 0.15, 0.07)), Transform3D(Basis.IDENTITY, Vector3(f.x, 0.17, f.z)))
		else:
			var su := BoxMesh.new()
			su.size = Vector3(0.11, 0.035, 0.29)
			_adjuntar(skel, "foot_" + lado, _pieza(su, Color(0.3, 0.18, 0.08)), Transform3D(Basis.IDENTITY, Vector3(f.x, 0.017, f.z + 0.06)))
			for q in 4:
				var co := BoxMesh.new()
				co.size = Vector3(0.12, 0.025, 0.12)
				_adjuntar(skel, "foot_" + lado, _pieza(co, Color(0.3, 0.18, 0.08)), Transform3D(Basis.IDENTITY, Vector3(f.x, 0.08 + float(q) * 0.07, f.z)))


## Túnica, faja y sandalias hechas con piezas, para que se vean siempre aunque el pintado del cuerpo falle.
static func _vestir(skel: Skeleton3D, tunica: Color, faja: Color, manto: Color, largo: float, sandalias: bool = true) -> void:
	var baja: float = clampf(largo, 0.1, 0.5)
	var alto: float = 1.03 - baja
	var falda := CylinderMesh.new()
	falda.top_radius = 0.215
	falda.bottom_radius = 0.33
	falda.height = alto
	falda.radial_segments = 20
	_adjuntar(skel, "pelvis", _pieza(falda, tunica), Transform3D(Basis.IDENTITY, Vector3(0, baja + alto * 0.5, 0)))
	var torso := CylinderMesh.new()
	torso.top_radius = 0.175
	torso.bottom_radius = 0.215
	torso.height = 0.46
	torso.radial_segments = 20
	_adjuntar(skel, "spine_02", _pieza(torso, tunica), Transform3D(Basis.IDENTITY, Vector3(0, 1.25, 0)))
	var cinto := CylinderMesh.new()
	cinto.top_radius = 0.225
	cinto.bottom_radius = 0.225
	cinto.height = 0.07
	cinto.radial_segments = 20
	_adjuntar(skel, "spine_01", _pieza(cinto, faja), Transform3D(Basis.IDENTITY, Vector3(0, 1.0, 0)))
	if manto.a > 0.5:
		var capa := BoxMesh.new()
		capa.size = Vector3(0.5, 0.12, 0.34)
		_adjuntar(skel, "spine_03", _pieza(capa, manto), Transform3D(Basis.IDENTITY, Vector3(0, 1.45, 0)))
	# Sandalias: suela de cuero y correas (los kohanim servían descalzos)
	for lado in (["l", "r"] if sandalias else []):
		var idx: int = skel.find_bone("foot_" + lado)
		if idx < 0:
			continue
		var o: Vector3 = skel.get_bone_global_rest(idx).origin
		var suela := BoxMesh.new()
		suela.size = Vector3(0.11, 0.03, 0.29)
		_adjuntar(skel, "foot_" + lado, _pieza(suela, Color(0.36, 0.23, 0.11)), Transform3D(Basis.IDENTITY, Vector3(o.x, 0.015, o.z + 0.06)))
		var correa := BoxMesh.new()
		correa.size = Vector3(0.12, 0.025, 0.04)
		var cu := Color(0.2, 0.12, 0.06)
		_adjuntar(skel, "foot_" + lado, _pieza(correa, cu), Transform3D(Basis.IDENTITY, Vector3(o.x, 0.065, o.z + 0.1)))
		var tobillo := BoxMesh.new()
		tobillo.size = Vector3(0.1, 0.025, 0.04)
		_adjuntar(skel, "foot_" + lado, _pieza(tobillo, cu), Transform3D(Basis.IDENTITY, Vector3(o.x, 0.09, o.z - 0.02)))


## Vestidura del Kohén Gadol (Shemot 28): efod con dos piedras de ónice, jóshen con doce piedras en cuatro filas, y campanillas y granadas en el borde del me'il.
static func _ornato_kohen_gadol(skel: Skeleton3D) -> void:
	var ie: int = skel.find_bone("spine_03")
	if ie < 0:
		return
	var o: Vector3 = skel.get_bone_global_rest(ie).origin
	var efod := BoxMesh.new()
	efod.size = Vector3(0.38, 0.5, 0.03)
	_adjuntar(skel, "spine_03", _pieza(efod, Color(0.55, 0.2, 0.45)), Transform3D(Basis.IDENTITY, o + Vector3(0, -0.12, 0.2)))
	var josen := BoxMesh.new()
	josen.size = Vector3(0.24, 0.24, 0.03)
	_adjuntar(skel, "spine_03", _pieza(josen, Color(0.92, 0.75, 0.2)), Transform3D(Basis.IDENTITY, o + Vector3(0, 0.0, 0.225)))
	var piedras: Array = [Color(0.8, 0.15, 0.15), Color(0.95, 0.7, 0.1), Color(0.2, 0.6, 0.35), Color(0.1, 0.35, 0.8),
		Color(0.5, 0.2, 0.6), Color(0.9, 0.9, 0.9), Color(0.85, 0.5, 0.2), Color(0.5, 0.7, 0.9),
		Color(0.9, 0.85, 0.3), Color(0.35, 0.5, 0.3), Color(0.15, 0.2, 0.55), Color(0.6, 0.45, 0.3)]
	for k in 12:
		var gm := BoxMesh.new()
		gm.size = Vector3(0.045, 0.045, 0.02)
		var fila: int = k / 4
		var col: int = k % 4
		_adjuntar(skel, "spine_03", _pieza(gm, piedras[k], 0.3), Transform3D(Basis.IDENTITY, o + Vector3((float(col) - 1.5) * 0.055, 0.075 - float(fila) * 0.055, 0.245)))
	for sx in [-1.0, 1.0]:
		var onix := SphereMesh.new()
		onix.radius = 0.04
		onix.height = 0.08
		_adjuntar(skel, "spine_03", _pieza(onix, Color(0.1, 0.1, 0.12), 0.2), Transform3D(Basis.IDENTITY, o + Vector3(float(sx) * 0.19, 0.14, 0.0)))
	var ip: int = skel.find_bone("pelvis")
	if ip >= 0:
		for k2 in 14:
			var ang: float = TAU * float(k2) / 14.0
			var bm := SphereMesh.new()
			bm.radius = 0.028
			bm.height = 0.056
			var col2: Color = Color(0.95, 0.78, 0.2) if k2 % 2 == 0 else (Color(0.12, 0.2, 0.62) if k2 % 4 == 1 else Color(0.6, 0.1, 0.2))
			_adjuntar(skel, "pelvis", _pieza(bm, col2, 0.2), Transform3D(Basis.IDENTITY, Vector3(cos(ang) * 0.33, 0.12, sin(ang) * 0.33)))


## Levita con un kinor (lira) de madera, como los cantores del Templo.
static func _arpa_levita(skel: Skeleton3D) -> void:
	var ie: int = skel.find_bone("spine_03")
	if ie < 0:
		return
	var o: Vector3 = skel.get_bone_global_rest(ie).origin
	var mad := Color(0.45, 0.28, 0.12)
	for sx in [-1.0, 1.0]:
		var brazo := BoxMesh.new()
		brazo.size = Vector3(0.03, 0.4, 0.03)
		_adjuntar(skel, "spine_03", _pieza(brazo, mad), Transform3D(Basis.IDENTITY, o + Vector3(0.28 + float(sx) * 0.11, -0.2, 0.22)))
	var yugo := BoxMesh.new()
	yugo.size = Vector3(0.28, 0.03, 0.03)
	_adjuntar(skel, "spine_03", _pieza(yugo, mad), Transform3D(Basis.IDENTITY, o + Vector3(0.28, 0.0, 0.22)))
	var caja := BoxMesh.new()
	caja.size = Vector3(0.26, 0.07, 0.07)
	_adjuntar(skel, "spine_03", _pieza(caja, mad), Transform3D(Basis.IDENTITY, o + Vector3(0.28, -0.4, 0.22)))
	for k in 5:
		var cu := BoxMesh.new()
		cu.size = Vector3(0.006, 0.38, 0.006)
		_adjuntar(skel, "spine_03", _pieza(cu, Color(0.9, 0.88, 0.8)), Transform3D(Basis.IDENTITY, o + Vector3(0.28 + (float(k) - 2.0) * 0.05, -0.2, 0.22)))


## Gira un hueso con una rotación en el espacio del esqueleto (los hijos siguen).
static func _girar_global(skel: Skeleton3D, nombre: String, delta: Basis) -> void:
	var i: int = skel.find_bone(nombre)
	if i < 0:
		return
	var p: int = skel.get_bone_parent(i)
	var pb: Basis = skel.get_bone_global_pose(p).basis.orthonormalized() if p >= 0 else Basis.IDENTITY
	var nb: Basis = delta * skel.get_bone_global_pose(i).basis.orthonormalized()
	skel.set_bone_pose_rotation(i, (pb.inverse() * nb).get_rotation_quaternion())


## Hace que el hueso apunte hacia `dir` (espacio del esqueleto), usando la dirección hacia su hijo.
static func _apuntar(skel: Skeleton3D, hueso: String, hijo: String, dir: Vector3) -> void:
	var i: int = skel.find_bone(hueso)
	var c: int = skel.find_bone(hijo)
	if i < 0 or c < 0:
		return
	var ri: Transform3D = skel.get_bone_global_rest(i)
	var rc: Transform3D = skel.get_bone_global_rest(c)
	var v_rest: Vector3 = ri.basis.inverse() * (rc.origin - ri.origin)
	var ahora: Vector3 = (skel.get_bone_global_pose(i).basis.orthonormalized() * v_rest).normalized()
	_girar_global(skel, hueso, Basis(Quaternion(ahora, dir.normalized())))


## Sentado, con los brazos cruzados sobre el pecho y la cabeza agachada. Congela la animación sentada.
static func pose_brazos_cruzados(raiz: Node) -> void:
	if raiz == null:
		return
	if raiz.has_meta("anim"):
		var ap := raiz.get_meta("anim") as AnimationPlayer
		if ap != null and ap.is_inside_tree():
			ap.pause()
	var skel := raiz.find_child("Skeleton3D", true, false) as Skeleton3D
	if skel == null:
		return
	_girar_global(skel, "spine_03", Basis(Vector3.RIGHT, 0.16))
	_girar_global(skel, "neck_01", Basis(Vector3.RIGHT, 0.22))
	_girar_global(skel, "Head", Basis(Vector3.RIGHT, 0.34))
	var il: int = skel.find_bone("upperarm_l")
	if il < 0:
		return
	var sx: float = signf(skel.get_bone_global_rest(il).origin.x)
	if sx == 0.0:
		sx = 1.0
	for lado in ["l", "r"]:
		var s: float = sx if lado == "l" else -sx
		var z_ant: float = 0.12 if lado == "l" else 0.34
		_apuntar(skel, "upperarm_" + lado, "lowerarm_" + lado, Vector3(0.1 * s, -0.8, 0.42))
		_apuntar(skel, "lowerarm_" + lado, "hand_" + lado, Vector3(-s, 0.3, z_ant))

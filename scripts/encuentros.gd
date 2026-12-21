class_name Encuentros
extends RefCounted
## Tres retenes en el camino de Yosef hacia la casa de Miriam. Cada grupo le cierra la calle, lo interroga,
## y según lo que conteste lo deja pasar o lo castiga y lo devuelve a la plaza. (Textos propios.)

const INTRO := "Hay quien no quiere que este camino se recorra. HaSatán, el Adversario, no actúa solo: se sirve de hombres con poder y con miedo para poner piedras delante de lo que YHWH ha dispuesto.\n\nEn la calle te esperan los que vigilan la Torá con dureza, los que mandan en nombre de Herodes y los que cobran para Roma. Piensa bien lo que respondes.\n\nNo todo camino va por el suelo: los techos de Natzrat se pueden recorrer, y desde arriba nadie te ve."

const DATOS := [
	{
		"titulo": "Perushim (fariseos)",
		"rol": ["Perush", "Perush"], "pos": Vector3(12.0, 0.0, -7.5), "mira": Vector3(-1, 0, 0), "ancho": Vector3(1.4, 3.0, 6.4),
		"texto": "Dos fariseos te cierran la calle.\n\n—Yosef el nagar, te han visto rondar la casa de esa joven. ¿Con qué derecho y con qué testigos? La Torá pide recato, y el pueblo habla.",
		"op": [
			["Voy con el permiso de su familia, a la luz del día y sin esconder nada.", true, "Los fariseos se miran entre sí.\n\n—Que así sea. Pasa, y que la Torá guarde tus pasos."],
			["Soy hijo de David, y a ustedes no les debo cuentas.", false, "—¡Insolente! Te llevan ante los ancianos del pueblo: te imponen ayuno y una multa, y te devuelven a la plaza."],
			["Quien tenga dudas, que me acompañe y vea que no hay nada oculto.", true, "—No hace falta. Tu respuesta es prudente. Pasa, pero vamos a estar atentos."]]
	},
	{
		"titulo": "Soldados edomitas (de Herodes)",
		"rol": ["Edomita", "Edomita"], "pos": Vector3(20.0, 0.0, -7.5), "mira": Vector3(-1, 0, 0), "ancho": Vector3(1.4, 3.0, 6.4),
		"texto": "Dos hombres de Herodes cruzan las lanzas.\n\n—Alto. Orden del rey: nadie anda sin dar cuenta de sí. Dicen que en Yisrael se espera un rey de los judíos. ¿Tú qué esperas?",
		"op": [
			["Esperamos al Mashíaj, rey de Yisrael, como todo el pueblo.", false, "—¿Otro rey? ¡Aquí manda uno solo! Te golpean con el asta de las lanzas y te sueltan lejos, en la plaza."],
			["Soy carpintero. Mire mis manos y el sello de mi gremio.", true, "Los edomitas miran tus manos callosas y se hacen a un lado, sin ganas.\n\n—Un obrero. Pasa."],
			["No me meto en política. Solo quiero ver a mi prometida.", true, "—Un hombre sensato. Pasa antes de que cambiemos de opinión."]]
	},
	{
		"titulo": "Soldados romanos",
		"rol": ["Soldado", "Soldado"], "pos": Vector3(22.5, 0.0, -10.4), "mira": Vector3(0, 0, 1), "ancho": Vector3(6.4, 3.0, 1.4),
		"texto": "Dos legionarios romanos te cierran la calle que lleva a la casa.\n\n—¡Alto, judío! ¿Dónde está el denario del tributo? En esta tierra manda el César.",
		"op": [
			["Hoy no tengo el denario. Déjenme pasar y mañana pago.", false, "—¿Sin pagar y con excusas? Te dan una paliza y te echan de vuelta a la plaza."],
			["Aquí está mi tributo, y mi trabajo de carpintero lo respalda.", true, "El legionario cuenta la moneda y gruñe.\n\n—Está bien. Circula."],
			["Roma no tiene derecho sobre la tierra de Elohim.", false, "—¡Calla! Te azotan en plena calle y te arrastran de vuelta a la plaza."]]
	},
	{
		"titulo": "Patrulla del Sanedrín y de Roma",
		"rol": ["Perush", "Soldado"], "pos": Vector3(22.5, 0.0, -20.6), "mira": Vector3(0, 0, 1), "ancho": Vector3(6.4, 3.0, 1.4),
		"texto": "Por la calle de atrás, un fariseo y un legionario vigilan juntos. El fariseo habla primero.\n\n—Aquí no se pasa. Esta calle da a la casa de una joven prometida, y no queremos escándalos en Natzrat. ¿A qué vienes por los fondos, como quien se esconde?",
		"op": [
			["Voy a hablar con mi prometida, con respeto y por la calle que quedó libre.", true, "El legionario se encoge de hombros y el fariseo asiente de mala gana.\n\n—Habla con ella, pues, pero que nadie diga que no se te advirtió."],
			["Ningún escándalo hay en visitar a mi esposa prometida. Quítense del camino.", false, "—¡Arrogante! —dice el legionario, y entre los dos te sacan a empujones hasta la plaza."],
			["Perdone. Me equivoqué de calle; volveré por donde se debe.", false, "—Eso: vuelve por donde viniste. Y que no te vean otra vez rondando por aquí."]]
	},
]


## Pone a los grupos y sus bloqueos invisibles. Devuelve la lista de retenes.
static func crear(mundo: Natzrat) -> Array:
	var lista: Array = []
	var semilla := 70
	for d in DATOS:
		var p: Vector3 = d["pos"]
		var m: Vector3 = d["mira"]
		var lat: Vector3 = Vector3(-m.z, 0, m.x)
		var nodos: Array = []
		var k := 0
		for rol in d["rol"]:
			var off: Vector3 = lat * (0.9 if k == 0 else -0.9)
			var n: Node3D = mundo.persona(str(rol), p + off, semilla, ["Idle", "Idle_Loop"], p + off + m * 5.0)
			semilla += 1
			k += 1
			if n != null:
				nodos.append(n)
		var cuerpo := StaticBody3D.new()
		var forma := CollisionShape3D.new()
		var caja := BoxShape3D.new()
		caja.size = d["ancho"]
		forma.shape = caja
		cuerpo.add_child(forma)
		mundo.add_child(cuerpo)
		cuerpo.position = p + Vector3(0, 1.5, 0)
		lista.append({"datos": d, "pos": p, "mira": m, "nodos": nodos, "bloqueo": cuerpo, "libre": false})
	return lista


static func apartar(r: Dictionary) -> void:
	var m: Vector3 = r["mira"]
	var lat: Vector3 = Vector3(-m.z, 0, m.x)
	var k := 0
	for n in r["nodos"]:
		if is_instance_valid(n):
			var nd: Node3D = n as Node3D
			var d: Vector3 = lat * (2.3 if k == 0 else -2.3)
			# Giran hacia donde van y caminan con los pies; al llegar vuelven a mirar al frente
			nd.look_at(Vector3(nd.position.x + d.x, nd.position.y, nd.position.z + d.z), Vector3.UP)
			Modelos.anim(nd, ["Walk", "Walk_Loop"], 0.15)
			var tw: Tween = nd.create_tween()
			tw.tween_property(nd, "position", nd.position + d, 2.2)
			tw.tween_callback(func() -> void:
				if is_instance_valid(nd):
					nd.look_at(Vector3(nd.position.x + m.x, nd.position.y, nd.position.z + m.z), Vector3.UP)
					Modelos.anim(nd, ["Idle", "Idle_Loop"], 0.2))
		k += 1

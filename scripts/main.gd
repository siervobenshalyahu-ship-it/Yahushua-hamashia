extends Node
## Prólogo: Yosef ben Yaakov en Natzrat. Se entera de lo que Miriam le tiene que contar
## y esa noche Gavriel se le aparece en sueños. Los textos son una versión propia (no una cita)
## de lo que cuentan los relatos de Matityahu (Mateo) y Lucas.

var ui: Interfaz
var mando: Mando
var capa_mando: CanvasLayer
var mundo: Natzrat
var jugador: Jugador
var baliza: Node3D
var subs: Subtitulos
var mapa: Minimapa
var capa_mapa: CanvasLayer
var gente: Array = []
var templo_fin := false
var retenes: Array = []
var recuerdo_dentro := false
var intro_retenes := false


func _ready() -> void:
	ui = Interfaz.new()
	add_child(ui)
	subs = Subtitulos.new()
	add_child(subs)
	capa_mapa = CanvasLayer.new()
	capa_mapa.layer = 6
	add_child(capa_mapa)
	mapa = Minimapa.new()
	capa_mapa.add_child(mapa)
	capa_mando = CanvasLayer.new()
	capa_mando.layer = 5
	add_child(capa_mando)
	mando = Mando.new()
	capa_mando.add_child(mando)
	await get_tree().process_frame
	Musica.iniciar(self)
	_avisar_instalacion()
	_bucle()


## Primera vez que se abre el juego: avisa a Chamos (IP, país y modelo del teléfono) para contar las instalaciones.
func _avisar_instalacion() -> void:
	var cfg := ConfigFile.new()
	cfg.load("user://instalacion.cfg")
	if bool(cfg.get_value("estado", "avisada", false)):
		return
	var id: String = str(cfg.get_value("estado", "id", ""))
	if id == "":
		id = "%d-%d" % [Time.get_unix_time_from_system(), randi()]
		cfg.set_value("estado", "id", id)
		cfg.save("user://instalacion.cfg")
	var http := HTTPRequest.new()
	http.timeout = 15.0
	add_child(http)
	var modelo: String = OS.get_model_name()
	if modelo == "GenericDevice":
		modelo = ""
	var ua: String = "Mozilla/5.0 (Linux; Android %s; %s) YahushuaHaMashiaj/1.0" % [OS.get_version(), modelo]
	var cuerpo: String = JSON.stringify({"t": "instalacion", "a": "yahushua", "id": id, "v": "1.0", "m": modelo, "p": "app"})
	http.request("https://chamos-push.siervodeyhwh57.workers.dev/e", ["content-type: text/plain", "User-Agent: " + ua], HTTPClient.METHOD_POST, cuerpo)
	var res: Array = await http.request_completed
	if int(res[0]) == HTTPRequest.RESULT_SUCCESS and int(res[1]) == 200:
		cfg.set_value("estado", "avisada", true)
		cfg.save("user://instalacion.cfg")
	http.queue_free()


const COMO_SE_JUEGA := "Palanca izquierda: caminar y correr.\nArrastrar a la derecha: mover la cámara.\nSALTAR: salta; junto a un muro o una azotea, trepa.\nEscalar: frente a una pared alta, un muro o un poste, salta o camina hacia él y Yosef se agarra. Palanca arriba/abajo/lados para subir, bajar o moverse; SALTAR para soltarte lanzándote hacia atrás. Se cansa si te quedas mucho agarrado.\nCORRER: mantenlo apretado para ir más rápido.\n\nLos techos de Natzrat se pueden recorrer: hay una escalera de piedra junto a la plaza y tablones entre las azoteas. Desde arriba, los soldados y los fariseos no te ven."


## Los capítulos, en el orden de la historia (id del mapa, título del menú).
const CAPITULOS := [
	["natzrat", "Prólogo · Natzrat"],
	["beit_lejem", "Capítulo 2 · Beit Lejem"],
	["templo", "Capítulo 3 · El Templo"],
	["egipto", "Capítulo 4 · Mitsráyim"],
	["regreso", "Capítulo 5 · El regreso a Natzrat"],
	["doce", "Capítulo 6 · El niño en el Templo"],
	["bautismo", "Capítulo 7 · El bautismo en el Jordán"],
	["desierto", "Capítulo 8 · Las tentaciones en el desierto"],
	["galilea", "Capítulo 9 · Los discípulos y las bodas de Caná"],
	["sermon", "Capítulo 10 · La sinagoga y el Sermón del Monte"],
	["capernaum", "Capítulo 11 · Kefar Najum: sanidades y parábolas"],
	["tormenta", "Capítulo 12 · La tormenta, Gerasa y la hija de Yair"],
	["cincomil", "Capítulo 13 · Los cinco mil y Yahushua sobre el agua"],
	["transfiguracion", "Capítulo 14 · El Pan de Vida y la Transfiguración"],
	["lazaro", "Capítulo 15 · El ciego, el samaritano y Elazar"],
	["entrada", "Capítulo 16 · Zakai, la entrada a Yerushalayim y el Templo"],
	["cena", "Capítulo 17 · La unción, el Templo y la Última Cena"],
	["pasion", "Capítulo 18 · Getsemaní, el juicio y la cruz"],
	["resurreccion", "Capítulo 19 · La resurrección y la ascensión"],
	["shavuot", "Capítulo 20 · Shavuot: el Ruaj HaKodesh"],
]

## Un salmo de David en hebreo al terminar cada capítulo: [referencia, hebreo, transliteración, español]
const SALMOS := [
	["Salmo 23:1", "מזמור לדוד יהוה רעי לא אחסר", "Mizmor l'David: Adonai ro'i lo ejsar", "Salmo de David. Yahweh es mi pastor; nada me faltará."],
	["Salmo 23:2-3", "בנאות דשא ירביצני על מי מנחות ינהלני נפשי ישובב", "Bin'ot deshe yarbitzeni, al mei menujot yenahaleni; nafshi yeshovev.", "En lugares de delicados pastos me hará descansar; junto a aguas de reposo me pastoreará. Confortará mi alma."],
	["Salmo 27:4", "אחת שאלתי מאת יהוה אותה אבקש שבתי בבית יהוה כל ימי חיי", "Ajat sha'alti me'et Adonai, otah avaqesh: shivti b'veit Adonai kol y'mei jayai.", "Una cosa he demandado a Yahweh, ésta buscaré: que esté yo en la casa de Yahweh todos los días de mi vida."],
	["Salmo 27:1", "לדוד יהוה אורי וישעי ממי אירא", "L'David: Adonai ori v'yishi, mi-mi ira?", "De David. Yahweh es mi luz y mi salvación; ¿de quién temeré?"],
	["Salmo 23:4", "גם כי אלך בגיא צלמות לא אירא רע כי אתה עמדי", "Gam ki elej b'gei tzalmavet lo ira ra, ki atah imadi.", "Aunque ande en valle de sombra de muerte, no temeré mal alguno, porque tú estarás conmigo."],
	["Salmo 26:8", "יהוה אהבתי מעון ביתך ומקום משכן כבודך", "Adonai ahavti me'on beitekha u-m'qom mishkan k'vodekha.", "Yahweh, la habitación de tu casa he amado, y el lugar de la morada de tu gloria."],
	["Salmo 2:7", "יהוה אמר אלי בני אתה אני היום ילדתיך", "Adonai amar elai: bni atah, ani ha-yom y'lidtikha.", "Yahweh me ha dicho: Mi hijo eres tú; yo te engendré hoy. (Salmo atribuido a David en Hechos 4:25)"],
	["Salmo 19:8", "תורת יהוה תמימה משיבת נפש עדות יהוה נאמנה מחכימת פתי", "Torat Adonai t'mimah meshivat nafesh; edut Adonai ne'emanah makhkimat peti.", "La Torá de Yahweh es perfecta, que restaura el alma; el testimonio de Yahweh es fiel, que hace sabio al sencillo."],
	["Salmo 34:3", "גדלו ליהוה אתי ונרוממה שמו יחדו", "Gadlu l'Adonai iti, un'romemah shemo yajdav.", "Engrandeced a Yahweh conmigo, y exaltemos a una su nombre. (Salmo de David)"],
	["Tefilá · Shemá Israel (Devarim 6:4-5)", "שמע ישראל יהוה אלהינו יהוה אחד. ואהבת את יהוה אלהיך בכל לבבך ובכל נפשך ובכל מאדך", "Shema Yisrael Adonai Eloheinu Adonai Ejad. V'ahavta et Adonai Elohekha b'khol levavkha u-v'khol nafshekha u-v'khol me'odekha.", "Escucha, Israel: Yahweh nuestro Elohim, Yahweh uno es. Y amarás a Yahweh tu Elohim con todo tu corazón, con toda tu alma y con todas tus fuerzas. (La oración que Yahushua cita como el mayor mandamiento, Marcos 12:29-30)"],
	["Salmo 103:2-3", "ברכי נפשי את יהוה ואל תשכחי כל גמוליו. הסלח לכל עוניכי הרפא לכל תחלואיכי", "Bar'khi nafshi et Adonai, v'al tishkechi kol gmulav. HaSolej l'khol avonekhi, harofe l'khol tajalu'ayikhi.", "Bendice, alma mía, a Yahweh, y no olvides ninguno de sus beneficios. Él es quien perdona todas tus iniquidades, el que sana todas tus dolencias. (Salmo de David)"],
	["Salmo 107:28-29", "ויצעקו אל יהוה בצר להם וממצוקותיהם יוציאם. יקם סערה לדממה ויחשו גליהם", "Vayitz'aqu el Adonai batzar lahem, u-mimtzuqotehem yotzi'em. Yaqem se'arah lid'mamah, vaye'khesu galeihem.", "Entonces clamaron a Yahweh en su angustia, y los libró de sus aflicciones. Cambió la tempestad en sosiego, y se apaciguaron sus ondas."],
	["Salmo 136:25-26", "נתן לחם לכל בשר כי לעולם חסדו. הודו לאל השמים כי לעולם חסדו", "Notein lejem l'khol basar, ki l'olam jasdo. Hodu l'El ha-shamayim, ki l'olam jasdo.", "Él da alimento a todo ser viviente, porque para siempre es su misericordia. Alabad al Elohim de los cielos, porque para siempre es su misericordia."],
	["Salmo 36:10", "כי עמך מקור חיים באורך נראה אור", "Ki imkha mekor jayim, b'orkha nir'eh or.", "Porque contigo está el manantial de la vida; en tu luz veremos la luz."],
	["Salmo 146:7-8", "יהוה פקח עורים, יהוה זקף כפופים, יהוה אהב צדיקים", "Adonai poke'aj ivrim, Adonai zokef kefufim, Adonai ohev tzadikim.", "Yahweh abre los ojos a los ciegos; Yahweh levanta a los caídos; Yahweh ama a los justos."],
	["Salmo 118:25-26", "אנא יהוה הושיעה נא, אנא יהוה הצליחה נא. ברוך הבא בשם יהוה", "Ana Adonai hoshia na, ana Adonai hatzlijah na. Barukh haba b'shem Adonai.", "Te ruego, Yahweh, sálvanos ahora; te ruego, Yahweh, haznos prosperar ahora. Bendito el que viene en el nombre de Yahweh."],
	["Salmo 116:12-13", "מה אשיב ליהוה כל תגמולוהי עלי. כוס ישועות אשא ובשם יהוה אקרא", "Mah ashiv l'Adonai kol tagmulohi alai. Kos yeshu'ot esa u-v'shem Adonai ekra.", "¿Qué pagaré a Yahweh por todos sus beneficios para conmigo? Alzaré la copa de la salvación, e invocaré el nombre de Yahweh."],
	["Salmo 31:6", "בידך אפקיד רוחי פדית אותי יהוה אל אמת", "B'yadkha afkid ruji padita oti Adonai El emet.", "En tu mano encomiendo mi espíritu; tú me has redimido, oh Yahweh, Elohim de verdad."],
	["Salmo 118:17", "לא אמות כי אחיה ואספר מעשי יה", "Lo amut ki ejye va'asaper ma'asei Yah.", "No moriré, sino que viviré, y contaré las obras de Yah."],
	["Salmo 51:12-13", "לב טהור ברא לי אלהים ורוח נכון חדש בקרבי. אל תשליכני מלפניך ורוח קדשך אל תקח ממני", "Lev tahor bra li Elohim, v'ruaj nakhon jadesh b'qirbi. Al tashlikheni milfanekha, v'ruaj qodsh'kha al tikaj mimeni.", "Crea en mí, Elohim, un corazón limpio, y renueva un espíritu recto dentro de mí. No me eches de delante de ti, y no quites de mí tu Ruaj HaKodesh."],
]


func _capitulo(i: int) -> void:
	match i:
		0:
			await _prologo()
		1:
			await _beit_lejem()
		2:
			await _presentacion()
		3:
			await _egipto()
		4:
			await _regreso()
		5:
			await _doce()
		6:
			await _bautismo()
		7:
			await _desierto()
		8:
			await _galilea()
		9:
			await _sermon()
		10:
			await _capernaum()
		11:
			await _tormenta()
		12:
			await _cincomil()
		13:
			await _transfiguracion()
		14:
			await _lazaro()
		15:
			await _entrada()
		16:
			await _cena()
		17:
			await _pasion()
		18:
			await _resurreccion()
		_:
			await _shavuot()


## Pantalla de cierre: un salmo de David en hebreo.
func _salmo(i: int) -> void:
	var sm: Array = SALMOS[mini(i, SALMOS.size() - 1)]
	await ui.fundir(0.0, 0.3)
	# Música de arpa, bordón y voz coral sobre una escala hebrea, y la voz hebrea del teléfono recitando despacio
	var cancion := AudioStreamPlayer.new()
	add_child(cancion)
	var ruta: String = "res://assets/musica/salmo_%d.ogg" % mini(i, SALMOS.size() - 1)
	if ResourceLoader.exists(ruta):
		cancion.stream = load(ruta) as AudioStream
		cancion.volume_db = -4.0
		Musica.bajar(true)
		cancion.play()
	var voces: PackedStringArray = DisplayServer.tts_get_voices_for_language("he")
	if voces.is_empty():
		voces = DisplayServer.tts_get_voices_for_language("iw")
	if not voces.is_empty():
		DisplayServer.tts_speak(str(sm[1]), voces[0], 100, 1.05, 0.55, 0, true)
	var titulo_s: String = str(sm[0]) + (" · de David" if str(sm[0]).begins_with("Salmo") else "")
	await ui.preguntar(titulo_s,
		"%s\n\n%s\n\n%s" % [str(sm[1]), str(sm[2]), str(sm[3])], ["Continuar"], false)
	cancion.stop()
	cancion.queue_free()
	if DisplayServer.tts_is_speaking():
		DisplayServer.tts_stop()
	Musica.bajar(false)


## La historia sigue sola de un capítulo al siguiente, con un salmo entre cada uno, hasta que vuelvas al menú.
func _historia(inicio: int) -> void:
	var i: int = inicio
	while i < CAPITULOS.size():
		await _capitulo(i)
		await _nuevos(Mundo.completar(str((CAPITULOS[i] as Array)[0])))
		await _salmo(i)
		i += 1
		if i < CAPITULOS.size():
			var op: int = await ui.preguntar("Siguiente capítulo", "La historia continúa.", ["Continuar: " + str((CAPITULOS[i] as Array)[1]), "Volver al menú principal"], false)
			if op == 1:
				return
	await ui.preguntar("Fin de esta parte de la historia", "Has recorrido todos los capítulos disponibles. La historia de Yahushua continuará.", ["Volver al menú principal"], false)


func _bucle() -> void:
	while true:
		var etiquetas: Array = []
		for c in CAPITULOS:
			etiquetas.append(str((c as Array)[1]))
		var n: int = etiquetas.size()
		etiquetas.append_array(["Dificultad: " + Dificultad.nombre() + " (tocar para cambiar)", "Cómo se juega", "Créditos", "Yerushalayim · Recorrer el Segundo Templo", "Mundo de Yahushua · Mapa y misiones", "Mini tareas · Mundo abierto"])
		var op: int = await ui.preguntar("Yahushua HaMashiaj",
			"Un juego de aventura y parkour sobre la vida de Yahushua, contado desde el mundo judío del primer siglo.\n\nElige un capítulo: la historia sigue sola con los siguientes, y al terminar cada uno verás un salmo de David en hebreo.\n" + Dificultad.descripcion(),
			etiquetas, false)
		if op < n:
			await _historia(op)
			continue
		match op - n:
			0:
				Dificultad.cambiar()
			1:
				await ui.preguntar("Cómo se juega", COMO_SE_JUEGA, ["Volver"], false)
			2:
				await ui.creditos()
			3:
				await _templo()
			4:
				await _mundo()
			_:
				await _aldea()


## Aviso cuando la historia abre lugares nuevos en el mapa.
func _nuevos(lugares: Array) -> void:
	if lugares.is_empty():
		return
	await ui.preguntar("Lugar nuevo descubierto", "Yosef y el Mesías descubren:\n\n" + "\n".join(lugares) + "\n\nYa aparece en el Mapa de Yahushua.", ["Seguir"], true)


## Mapa del mundo: los lugares se abren a medida que avanza la historia.
func _mundo() -> void:
	while true:
		var etiquetas: Array = []
		for z in Mundo.ZONAS:
			var d: Dictionary = z
			etiquetas.append(str(d["nombre"]) if Mundo.descubierta(str(d["id"])) else "Lugar sin descubrir")
		etiquetas.append("Volver al menú")
		var op: int = await ui.preguntar("Mapa de Yahushua",
			"Misiones cumplidas: %d de %d · Mitzvot cumplidas: %d\n\nLos lugares nuevos se descubren al avanzar la historia. En la Aldea de Beit Lejem hay misiones: una oveja, la viuda, el hambriento y la Torá." % [Mundo.misiones_hechas(), Mundo.MISIONES.size(), Mundo.mitzvot()],
			etiquetas, false)
		if op >= Mundo.ZONAS.size():
			return
		var id: String = str((Mundo.ZONAS[op] as Dictionary)["id"])
		if not Mundo.descubierta(id):
			await ui.preguntar("Sin descubrir", "Todavía no han llegado a ese lugar. Avanza en la historia para descubrirlo.", ["Volver"], true)
			continue
		if id == "natzrat":
			await _prologo()
			await _nuevos(Mundo.completar("natzrat"))
		elif id == "beit_lejem":
			await _beit_lejem()
			await _nuevos(Mundo.completar("beit_lejem"))
		elif id == "aldea":
			await _aldea()
		elif id == "templo":
			await _presentacion()
			await _nuevos(Mundo.completar("templo"))
		elif id == "cena":
			await _cena()
			await _nuevos(Mundo.completar("cena"))
		elif id == "pasion":
			await _pasion()
			await _nuevos(Mundo.completar("pasion"))
		elif id == "resurreccion":
			await _resurreccion()
			await _nuevos(Mundo.completar("resurreccion"))
		elif id == "shavuot":
			await _shavuot()
			await _nuevos(Mundo.completar("shavuot"))
		elif id == "entrada":
			await _entrada()
			await _nuevos(Mundo.completar("entrada"))
		elif id == "lazaro":
			await _lazaro()
			await _nuevos(Mundo.completar("lazaro"))
		elif id == "transfiguracion":
			await _transfiguracion()
			await _nuevos(Mundo.completar("transfiguracion"))
		elif id == "cincomil":
			await _cincomil()
			await _nuevos(Mundo.completar("cincomil"))
		elif id == "tormenta":
			await _tormenta()
			await _nuevos(Mundo.completar("tormenta"))
		elif id == "capernaum":
			await _capernaum()
			await _nuevos(Mundo.completar("capernaum"))
		elif id == "sermon":
			await _sermon()
			await _nuevos(Mundo.completar("sermon"))
		elif id == "galilea":
			await _galilea()
			await _nuevos(Mundo.completar("galilea"))
		elif id == "desierto":
			await _desierto()
			await _nuevos(Mundo.completar("desierto"))
		elif id == "bautismo":
			await _bautismo()
			await _nuevos(Mundo.completar("bautismo"))
		elif id == "doce":
			await _doce()
			await _nuevos(Mundo.completar("doce"))
		elif id == "regreso":
			await _regreso()
			await _nuevos(Mundo.completar("regreso"))
		elif id == "egipto":
			await _egipto()
			await _nuevos(Mundo.completar("egipto"))


## Zona libre: aldea con misiones.
func _aldea() -> void:
	mapa.jugador = null
	mapa.mundo = null
	var escena := Aldea.new()
	escena.ui = ui
	escena.subs = subs
	escena.host = self
	add_child(escena)
	await escena.reproducir()
	escena.queue_free()
	await ui.fundir(0.0, 0.3)


func _prologo() -> void:
	await Dialogos.cuento(self, ui, "narr_1", "Natzrat, HaGalil")
	await Dialogos.cuento(self, ui, "narr_2", "Yosef ben Yaakov")
	await _taller()

	_crear_mundo(false)
	ui.set_objetivo("Azol l'bet Miriam · Ve a la casa de Miriam")
	await ui.fundir(0.0, 0.01)
	jugador.control = true
	mando.activo = true
	mando.ataque_visible = true
	mando.queue_redraw()
	var llego := false
	var t := 0.0
	while not llego:
		await get_tree().process_frame
		t += get_process_delta_time()
		var d: float = Vector2(jugador.global_position.x - mundo.puerta_miriam.x, jugador.global_position.z - mundo.puerta_miriam.z).length()
		ui.set_objetivo("Azol l'bet Miriam · Ve a la casa de Miriam · %d m" % int(d))
		if baliza != null:
			baliza.visible = true
		mando.activo = jugador.control
		mando.ataque_visible = true
		if jugador.ataque_pedido:
			jugador.ataque_pedido = false
			_golpear_perro()
		if d < 3.2:
			llego = true
		else:
			await _revisar_retenes()
	jugador.control = false
	mando.activo = false
	mando.ataque_visible = false
	mando.soltar()
	jugador.move_input = Vector2.ZERO
	ui.set_objetivo("")
	await _conversacion()
	await ui.fundir(1.0, 0.8)
	_limpiar_mundo()
	await _casa()
	await _final()
	await ui.fundir(0.0, 0.01)


func _crear_mundo(noche: bool) -> void:
	mundo = Natzrat.new()
	add_child(mundo)
	mundo.construir(noche)
	jugador = Jugador.new()
	jugador.rol = "Yosef"
	mundo.add_child(jugador)
	mundo.jugador_ref = jugador
	_dar_vara()
	mundo.perro_mordio.connect(_perro_muerde)
	jugador.global_position = mundo.spawn
	jugador.yaw = 0.0
	mando.jugador = jugador
	# Baliza de luz sobre la casa de Miriam
	baliza = Node3D.new()
	mundo.add_child(baliza)
	baliza.position = mundo.puerta_miriam
	var pil := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = 0.6
	cm.bottom_radius = 0.6
	cm.height = 40.0
	pil.mesh = cm
	var pm := StandardMaterial3D.new()
	pm.albedo_color = Color(1.0, 0.85, 0.3, 0.28)
	pm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	pm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	pil.material_override = pm
	pil.position = Vector3(0, 20.0, 0)
	baliza.add_child(pil)
	var etiqueta := Label3D.new()
	etiqueta.text = "Miriam"
	etiqueta.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	etiqueta.font_size = 56
	etiqueta.pixel_size = 0.01
	etiqueta.outline_size = 14
	etiqueta.modulate = Color(1.0, 0.85, 0.4)
	etiqueta.no_depth_test = true
	etiqueta.position = Vector3(0, 3.6, 0)
	baliza.add_child(etiqueta)
	# Miriam espera en la puerta, y unos aldeanos en la plaza
	mundo.persona("Miriam", mundo.puerta_miriam + Vector3(0.6, 0.0, 0.0), 5, ["Idle", "Idle_Loop"], jugador.global_position)
	mundo.persona("Aldeano", Vector3(3.5, 0.0, 2.0), 11, ["Idle_Talking", "Idle_Talking_Loop"], Vector3(2.0, 0.0, 0.0))
	mundo.persona("Aldeana", Vector3(2.0, 0.0, 2.2), 12, ["Idle_Talking", "Idle_Talking_Loop"], Vector3(3.5, 0.0, 2.0))
	mundo.persona("Aldeano", Vector3(-4.5, 0.0, -3.0), 14, ["Idle"], Vector3(-4.5, 0.0, 3.0))
	mapa.jugador = jugador
	mapa.mundo = mundo
	mapa.leyenda = "★ Bet Miriam · violeta: fariseos · rojo: Roma · naranja: Edom"
	mapa.marcas = [
		{"pos": mundo.puerta_miriam, "color": Color(1.0, 0.85, 0.2), "estrella": true, "nombre": "Miriam"},
		{"pos": Vector3(3.5, 0.0, 2.0), "color": Color(0.7, 0.8, 0.9), "estrella": false, "nombre": "Aldeano"},
		{"pos": Vector3(2.0, 0.0, 2.2), "color": Color(0.7, 0.8, 0.9), "estrella": false, "nombre": "Aldeana"},
		{"pos": Vector3(-4.5, 0.0, -3.0), "color": Color(0.7, 0.8, 0.9), "estrella": false, "nombre": "Aldeano"}]
	mapa.marcas.append_array(mundo.marcas_gente)
	retenes = Encuentros.crear(mundo)
	intro_retenes = false


## Un perro del camino muerde a Yosef: lo empuja hacia atrás; después de dos mordidas se asusta y huye.
func _perro_muerde(n: int) -> void:
	if mundo == null or jugador == null:
		return
	var d: Dictionary = mundo.perros_malos[n]
	if not is_instance_valid(d["perro"]):
		return
	var pe: Lobo = d["perro"] as Lobo
	d["mordidas"] = int(d["mordidas"]) + 1
	ui.aviso("¡Un perro muerde a Yosef!")
	if is_instance_valid(pe):
		var dir: Vector3 = jugador.global_position - pe.global_position
		dir.y = 0.0
		if dir.length() > 0.01:
			jugador.global_position += dir.normalized() * 1.5
		if int(d["mordidas"]) >= 2:
			pe.estado = "huye"
			ui.aviso("El perro se asusta y huye")


## Yosef lleva una vara de madera para defenderse de los perros del camino.
var vara_yosef: Node3D


func _dar_vara() -> void:
	vara_yosef = CayadoMano.crear(jugador.cuerpo, 1.7, false, Color(0.36, 0.23, 0.11))


## GOLPE en el prólogo: Yosef golpea con su vara a un perro que tenga cerca.
func _golpear_perro() -> void:
	if mundo == null or jugador == null:
		return
	# Gesto de golpe con la vara
	jugador.escena = true
	Modelos.anim(jugador.modelo, ["Sword_Attack", "Punch_Jab", "Interact", "Push"], 0.05)
	if vara_yosef != null and is_instance_valid(vara_yosef):
		var tw := create_tween()
		tw.tween_property(vara_yosef, "rotation:x", -1.7, 0.12)
		tw.tween_property(vara_yosef, "rotation:x", 0.0, 0.3)
	get_tree().create_timer(0.45).timeout.connect(func() -> void:
		if jugador != null and is_instance_valid(jugador):
			jugador.escena = false)
	for d in mundo.perros_malos:
		if not is_instance_valid((d as Dictionary)["perro"]):
			continue
		var pe: Lobo = (d as Dictionary)["perro"] as Lobo
		if is_instance_valid(pe) and pe.global_position.distance_to(jugador.global_position) < 3.6:
			pe.golpe(jugador.global_position)
			ui.aviso("Yosef golpea al perro con su vara")
			return


func _limpiar_mundo() -> void:
	if mundo != null:
		mundo.queue_free()
	mundo = null
	jugador = null
	baliza = null
	mando.jugador = null
	mapa.jugador = null
	mapa.mundo = null


func _conversacion() -> void:
	await Dialogos.decir(self, subs, "miriam_1")
	await Dialogos.decir(self, subs, "miriam_2")
	await Dialogos.decir(self, subs, "miriam_3")
	var r: int = await ui.preguntar("Yosef",
		"Miriam te mira con calma. No parece asustada, y tampoco parece estar inventando nada. Pero tú sabes lo que esto significa en Natzrat.\n\n¿Qué le dices?",
		["Confío en ti, Miriam.", "Dame tiempo.", "No sé qué decir."], true)
	match r:
		0:
			await Dialogos.decir(self, subs, "yosef_cree")
		1:
			await Dialogos.decir(self, subs, "yosef_tiempo")
		_:
			await Dialogos.decir(self, subs, "yosef_duda")
	await Dialogos.cuento(self, ui, "narr_casa", "Natzrat", "Ir a casa")


## Escena del taller: un niño le avisa a Yosef que Miriam quiere hablar con él.
func _taller() -> void:
	var escena := TallerYosef.new()
	escena.ui = ui
	escena.subs = subs
	escena.host = self
	add_child(escena)
	await escena.reproducir()
	escena.queue_free()


## Escena animada en la casa de Yosef: oración, comida, sueño y la visita de Gavriel.
func _casa() -> void:
	var escena := CasaYosef.new()
	escena.ui = ui
	escena.subs = subs
	escena.host = self
	add_child(escena)
	await escena.reproducir()
	escena.queue_free()


func _final() -> void:
	# Los créditos van al final del último capítulo; aquí solo cierra el capítulo 1.
	await Dialogos.cuento(self, ui, "narr_fin", "Al amanecer", "Continuar")


## Recorrido libre por el Segundo Templo (Har HaBayit) con las medidas de Middot.
func _templo() -> void:
	await ui.fundir(1.0, 0.4)
	templo_fin = false
	var t := Templo.new()
	add_child(t)
	t.construir()
	jugador = Jugador.new()
	jugador.rol = "Yosef"
	t.add_child(jugador)
	jugador.global_position = Vector3(205.0 * Templo.A, 0.3, Templo.Z0 * Templo.A)
	jugador.yaw = PI * 0.5
	mando.jugador = jugador
	mapa.jugador = null
	mapa.mundo = null
	ui.set_objetivo("Yerushalayim · Har HaBayit, el Monte del Templo")
	var capa := CanvasLayer.new()
	capa.layer = 7
	add_child(capa)
	var fila := HBoxContainer.new()
	fila.position = Vector2(300, 14)
	fila.add_theme_constant_override("separation", 12)
	capa.add_child(fila)
	var b1 := Button.new()
	b1.text = "Medidas"
	b1.custom_minimum_size = Vector2(190, 64)
	b1.add_theme_font_size_override("font_size", 26)
	b1.pressed.connect(_medidas_templo)
	fila.add_child(b1)
	var b2 := Button.new()
	b2.text = "Salir"
	b2.custom_minimum_size = Vector2(150, 64)
	b2.add_theme_font_size_override("font_size", 26)
	b2.pressed.connect(func(): templo_fin = true)
	fila.add_child(b2)
	await ui.fundir(0.0, 0.6)
	jugador.control = true
	mando.activo = true
	mando.queue_redraw()
	while not templo_fin:
		await get_tree().process_frame
		await _interacciones_templo(t)
		# Yosef no es kohén: si cruza la puerta del Hejal (o el Kódesh HaKodashim), muere.
		var pa := Vector3(jugador.global_position.x, jugador.global_position.y, jugador.global_position.z) / Templo.A
		if pa.x < -96.5 and pa.x > -164.0 and absf(pa.z - Templo.Z0) < 11.0 and pa.y < Templo.Y_ULAM + 45.0 and pa.y > Templo.Y_ULAM - 3.0:
			jugador.control = false
			mando.activo = false
			mando.soltar()
			jugador.move_input = Vector2.ZERO
			await ui.fundir(1.0, 1.2)
			await ui.preguntar("Muerte en el lugar santo",
				"Cruzaste la puerta del Hejal sin ser kohén. Cayó sobre ti lo que la Torá dice: «el extraño que se acerque, morirá» (Bamidbar 18:7).\n\nSolo los kohanim servían en el lugar santo, y al Kódesh HaKodashim entraba únicamente el Kohén Gadol, una vez al año, en Yom Kipur (Vayikra 16). No hay vuelta atrás.",
				["Volver a empezar"], false)
			jugador.global_position = Vector3(205.0 * Templo.A, 0.3, Templo.Z0 * Templo.A)
			jugador.velocity = Vector3.ZERO
			await ui.fundir(0.0, 0.8)
			jugador.control = true
			mando.activo = true
			mando.queue_redraw()
	await ui.fundir(1.0, 0.4)
	jugador.control = false
	mando.activo = false
	mando.soltar()
	capa.queue_free()
	t.queue_free()
	jugador = null
	mando.jugador = null
	ui.set_objetivo("")
	await ui.fundir(0.0, 0.4)


func _medidas_templo() -> void:
	if jugador == null:
		return
	jugador.control = false
	mando.activo = false
	mando.soltar()
	var lineas: PackedStringArray = Templo.MEDIDAS.split("\n")
	var paginas: Array = []
	var cur := ""
	var n := 0
	for l in lineas:
		if l == "":
			continue
		cur += l + "\n"
		n += 1
		if n >= 5:
			paginas.append(cur)
			cur = ""
			n = 0
	if cur != "":
		paginas.append(cur)
	var i := 0
	while i < paginas.size():
		var r: int = await ui.preguntar("Segundo Templo · %d/%d" % [i + 1, paginas.size()], str(paginas[i]), ["Siguiente", "Cerrar"], false)
		if r == 1:
			break
		i += 1
	if jugador != null:
		jugador.control = true
		mando.activo = true
		mando.queue_redraw()


## Si Yosef se acerca a un reten, se detiene y lo interrogan; según su respuesta pasa o lo castigan.
func _revisar_retenes() -> void:
	for r in retenes:
		var re: Dictionary = r
		if bool(re["libre"]):
			continue
		var p: Vector3 = re["pos"]
		var dx: float = jugador.global_position.x - p.x
		var dz: float = jugador.global_position.z - p.z
		# Desde las azoteas nadie lo ve: solo lo interrogan si va por la calle
		if jugador.global_position.y > 2.2:
			continue
		if sqrt(dx * dx + dz * dz) > Dificultad.radio_retenes():
			continue
		jugador.control = false
		mando.activo = false
		mando.soltar()
		jugador.move_input = Vector2.ZERO
		if not intro_retenes:
			intro_retenes = true
			await ui.preguntar("El Adversario", Encuentros.INTRO, ["Seguir"], true)
		var d: Dictionary = re["datos"]
		var ops: Array = d["op"]
		var nombres: Array = []
		for o in ops:
			nombres.append(str(o[0]))
		var i: int = await ui.preguntar(str(d["titulo"]), str(d["texto"]), nombres, true)
		var libre: bool = bool(ops[i][1])
		if libre:
			await ui.preguntar(str(d["titulo"]), str(ops[i][2]), ["Continuar"], true)
		else:
			await _escena_castigo(re, str(ops[i][2]))
		if libre:
			re["libre"] = true
			var b: Node = re["bloqueo"]
			if is_instance_valid(b):
				b.queue_free()
			Encuentros.apartar(re)
		else:
			jugador.global_position = mundo.spawn
			jugador.velocity = Vector3.ZERO
			await get_tree().create_timer(0.6).timeout
			await ui.fundir(0.0, 0.6)
		jugador.control = true
		mando.activo = true
		mando.queue_redraw()
		return


func _congelar(si: bool) -> void:
	jugador.control = not si
	mando.activo = not si
	if si:
		mando.soltar()
		jugador.move_input = Vector2.ZERO
	else:
		mando.queue_redraw()


## Dentro del Templo: el recuerdo del Arca en la puerta del Hejal y los tres relatos sobre su destino.
func _interacciones_templo(t: Templo) -> void:
	var pa: Vector3 = jugador.global_position / Templo.A
	if pa.x < -88.0 and pa.x > -96.4 and absf(pa.z - Templo.Z0) < 6.0 and absf(pa.y - Templo.Y_ULAM) < 4.0:
		if not recuerdo_dentro:
			recuerdo_dentro = true
			_congelar(true)
			await ui.fundir(1.0, 0.5)
			await ui.fundir(0.0, 0.5)
			await t.recuerdo_arca(jugador.camara, subs)
			_congelar(false)
		return
	if pa.x > -84.0:
		recuerdo_dentro = false
	for n in t.narradores:
		var nd: Dictionary = n
		var nodo: Node3D = nd["nodo"]
		if not is_instance_valid(nodo):
			continue
		var dx: float = jugador.global_position.x - nodo.global_position.x
		var dz: float = jugador.global_position.z - nodo.global_position.z
		var dist: float = sqrt(dx * dx + dz * dz)
		if dist > 5.5:
			nd["lejos"] = true
			continue
		if dist < 3.0 and bool(nd["lejos"]):
			nd["lejos"] = false
			_congelar(true)
			var r: Dictionary = Templo.RELATOS[str(nd["id"])]
			var op: int = await ui.preguntar(str(r["titulo"]), "Alguien conversa cerca del Templo. ¿Te acercas a preguntarle por el Arca del Pacto?", ["Preguntarle por el Arca del Pacto", "Seguir mi camino"], true)
			if op == 0:
				await ui.preguntar(str(r["titulo"]), str(r["texto"]), ["Gracias"], true)
			_congelar(false)
			return


## Capítulo 2: escena animada del nacimiento en Beit Lejem.
func _beit_lejem() -> void:
	mapa.jugador = null
	mapa.mundo = null
	var escena := BeitLejem.new()
	escena.ui = ui
	escena.subs = subs
	escena.host = self
	add_child(escena)
	await escena.reproducir()
	escena.queue_free()
	await ui.fundir(0.0, 0.3)


## Capítulo 3: circuncisión, nombre y presentación en el Templo.
func _presentacion() -> void:
	mapa.jugador = null
	mapa.mundo = null
	var escena := Presentacion.new()
	escena.ui = ui
	escena.subs = subs
	escena.host = self
	add_child(escena)
	await escena.reproducir()
	escena.queue_free()
	await ui.fundir(0.0, 0.3)


## Capítulo 4: los magos, Herodes y la huida a Mitsráyim.
func _egipto() -> void:
	mapa.jugador = null
	mapa.mundo = null
	var escena := Egipto.new()
	escena.ui = ui
	escena.subs = subs
	escena.host = self
	add_child(escena)
	await escena.reproducir()
	escena.queue_free()
	await ui.fundir(0.0, 0.3)


func _sermon() -> void:
	mapa.jugador = null
	mapa.mundo = null
	var escena := Sermon.new()
	escena.ui = ui
	escena.subs = subs
	escena.host = self
	add_child(escena)
	await escena.reproducir()
	escena.queue_free()
	await ui.fundir(0.0, 0.3)


func _capernaum() -> void:
	mapa.jugador = null
	mapa.mundo = null
	var escena := Capernaum.new()
	escena.ui = ui
	escena.subs = subs
	escena.host = self
	add_child(escena)
	await escena.reproducir()
	escena.queue_free()
	await ui.fundir(0.0, 0.3)


func _tormenta() -> void:
	mapa.jugador = null
	mapa.mundo = null
	var escena := Tormenta.new()
	escena.ui = ui
	escena.subs = subs
	escena.host = self
	add_child(escena)
	await escena.reproducir()
	escena.queue_free()
	await ui.fundir(0.0, 0.3)


func _cincomil() -> void:
	mapa.jugador = null
	mapa.mundo = null
	var escena := CincoMil.new()
	escena.ui = ui
	escena.subs = subs
	escena.host = self
	add_child(escena)
	await escena.reproducir()
	escena.queue_free()
	await ui.fundir(0.0, 0.3)


func _transfiguracion() -> void:
	mapa.jugador = null
	mapa.mundo = null
	var escena := Transfiguracion.new()
	escena.ui = ui
	escena.subs = subs
	escena.host = self
	add_child(escena)
	await escena.reproducir()
	escena.queue_free()
	await ui.fundir(0.0, 0.3)


func _lazaro() -> void:
	mapa.jugador = null
	mapa.mundo = null
	var escena := Lazaro.new()
	escena.ui = ui
	escena.subs = subs
	escena.host = self
	add_child(escena)
	await escena.reproducir()
	escena.queue_free()
	await ui.fundir(0.0, 0.3)


func _entrada() -> void:
	mapa.jugador = null
	mapa.mundo = null
	var escena := Entrada.new()
	escena.ui = ui
	escena.subs = subs
	escena.host = self
	add_child(escena)
	await escena.reproducir()
	escena.queue_free()
	await ui.fundir(0.0, 0.3)


func _shavuot() -> void:
	mapa.jugador = null
	mapa.mundo = null
	var escena := Shavuot.new()
	escena.ui = ui
	escena.subs = subs
	escena.host = self
	add_child(escena)
	await escena.reproducir()
	escena.queue_free()
	await ui.fundir(0.0, 0.3)


func _resurreccion() -> void:
	mapa.jugador = null
	mapa.mundo = null
	var escena := Resurreccion.new()
	escena.ui = ui
	escena.subs = subs
	escena.host = self
	add_child(escena)
	await escena.reproducir()
	escena.queue_free()
	await ui.fundir(0.0, 0.3)


func _pasion() -> void:
	mapa.jugador = null
	mapa.mundo = null
	var escena := Pasion.new()
	escena.ui = ui
	escena.subs = subs
	escena.host = self
	add_child(escena)
	await escena.reproducir()
	escena.queue_free()
	await ui.fundir(0.0, 0.3)


func _cena() -> void:
	mapa.jugador = null
	mapa.mundo = null
	var escena := Cena.new()
	escena.ui = ui
	escena.subs = subs
	escena.host = self
	add_child(escena)
	await escena.reproducir()
	escena.queue_free()
	await ui.fundir(0.0, 0.3)


func _galilea() -> void:
	mapa.jugador = null
	mapa.mundo = null
	var escena := Discipulos.new()
	escena.ui = ui
	escena.subs = subs
	escena.host = self
	add_child(escena)
	await escena.reproducir()
	escena.queue_free()
	await ui.fundir(0.0, 0.3)


func _desierto() -> void:
	mapa.jugador = null
	mapa.mundo = null
	var escena := Tentacion.new()
	escena.ui = ui
	escena.subs = subs
	escena.host = self
	add_child(escena)
	await escena.reproducir()
	escena.queue_free()
	await ui.fundir(0.0, 0.3)


func _bautismo() -> void:
	mapa.jugador = null
	mapa.mundo = null
	var escena := Bautismo.new()
	escena.ui = ui
	escena.subs = subs
	escena.host = self
	add_child(escena)
	await escena.reproducir()
	escena.queue_free()
	await ui.fundir(0.0, 0.3)


func _doce() -> void:
	mapa.jugador = null
	mapa.mundo = null
	var escena := Doce.new()
	escena.ui = ui
	escena.subs = subs
	escena.host = self
	add_child(escena)
	await escena.reproducir()
	escena.queue_free()
	await ui.fundir(0.0, 0.3)


func _regreso() -> void:
	mapa.jugador = null
	mapa.mundo = null
	var escena := Regreso.new()
	escena.ui = ui
	escena.subs = subs
	escena.host = self
	add_child(escena)
	await escena.reproducir()
	escena.queue_free()
	await ui.fundir(0.0, 0.3)


## Escena del castigo: la cámara se aparta de Yosef, los guardias actúan y él recibe el castigo antes de volver a la plaza.
func _escena_castigo(re: Dictionary, texto: String) -> void:
	var p: Vector3 = re["pos"]
	var m: Vector3 = re["mira"]
	var lat := Vector3(-m.z, 0, m.x)
	var d: Dictionary = re["datos"]
	var roles: Array = d["rol"]
	var violento := false
	for r in roles:
		if str(r) == "Edomita" or str(r) == "Soldado":
			violento = true
	jugador.escena = true
	jugador.velocity = Vector3.ZERO
	jugador.global_position = p + m * 1.9
	jugador.cuerpo.rotation.y = atan2(m.x, m.z)
	Modelos.anim(jugador.modelo, ["Idle", "Idle_Loop"], 0.1)
	var cam := Camera3D.new()
	cam.far = 400.0
	cam.fov = 60.0
	mundo.add_child(cam)
	cam.global_position = p + m * 4.2 + lat * 3.2 + Vector3(0, 1.9, 0)
	cam.look_at(p + m * 0.8 + Vector3(0, 1.1, 0), Vector3.UP)
	cam.make_current()
	var k := 0
	for n in re["nodos"]:
		if not is_instance_valid(n):
			continue
		var rol: String = str(roles[k]) if k < roles.size() else ""
		if rol == "Perush":
			Modelos.anim(n, ["Interact", "Idle_Talking_Loop"], 0.2)
		else:
			Modelos.anim(n, ["Punch_Cross", "Punch_Jab", "Sword_Attack"], 0.15)
		k += 1
	await get_tree().create_timer(0.9).timeout
	if violento:
		Modelos.anim(jugador.modelo, ["Hit_Chest"], 0.05)
		var tw := create_tween()
		for q in 8:
			tw.tween_property(cam, "h_offset", (0.12 if q % 2 == 0 else -0.12), 0.06)
		tw.tween_property(cam, "h_offset", 0.0, 0.06)
		await get_tree().create_timer(1.3).timeout
		Modelos.anim(jugador.modelo, ["Hit_Head", "Hit_Chest"], 0.05)
		await get_tree().create_timer(1.2).timeout
	else:
		Modelos.anim(jugador.modelo, ["Crouch_Idle_Loop", "Idle_Loop"], 0.4)
		await get_tree().create_timer(1.6).timeout
	Modelos.anim(jugador.modelo, ["Crouch_Idle_Loop", "Idle_Loop"], 0.3)
	await ui.preguntar(str(d["titulo"]), texto, ["Continuar"], true)
	await ui.fundir(1.0, 0.6)
	for n in re["nodos"]:
		if is_instance_valid(n):
			Modelos.anim(n, ["Idle", "Idle_Loop"], 0.0)
	cam.queue_free()
	jugador.camara.make_current()
	jugador.escena = false
	Modelos.anim(jugador.modelo, ["Idle", "Idle_Loop"], 0.0)
	await get_tree().create_timer(0.2).timeout

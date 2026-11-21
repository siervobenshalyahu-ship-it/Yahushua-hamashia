class_name Dialogos
extends RefCounted
## Líneas del prólogo en arameo (o hebreo litúrgico), con su transcripción y la traducción al español.
## "he" son las letras hebreas/arameas (para la voz); "lat" se lee en pantalla.
## Pendiente: que una persona que conozca el arameo revise estas frases y grabe las voces.

const LINEAS := {
	"narr_1": {"q": "Narrador", "idioma": "Arameo", "he": "ארעא דישראל משתעבדא לאדום, ועמא מצפי למשיחא.", "lat": "Ar'a d'Yisrael meshta'badda l'Edom, ve'ama metsapei l'Meshija.", "es": "La tierra de Yisrael está sometida a Edom, y el pueblo espera al Mashíaj."},
	"narr_2": {"q": "Yosef", "idioma": "Arameo", "he": "אנא יוסף בר יעקב, נגרא, מן בית דוד. ארוס אנא למרים.", "lat": "Ana Yosef bar Yaakov, nagara, min bet David. Arís ana l'Miriam.", "es": "Yo soy Yosef, hijo de Yaakov, carpintero, de la casa de David. Estoy comprometido con Miriam."},
	"narr_casa": {"q": "Narrador", "idioma": "Arameo", "he": "אזל יוסף לביתיה, ולבביה פליג.", "lat": "Azal Yosef l'beteh, v'libbeh paleg.", "es": "Yosef se fue a su casa, y su corazón estaba dividido."},
	"narr_fin": {"q": "Narrador", "idioma": "Arameo", "he": "יוסף קם משנתיה ועבד היך דפקדיה מלאכא.", "lat": "Yosef qam mishnateh v'abad heij d'faqdeh malaja.", "es": "Yosef se levantó de su sueño e hizo como el mensajero le mandó."},
	"nino_1": {"q": "Niño", "idioma": "Arameo", "he": "יוסף! יוסף!", "lat": "¡Yosef! ¡Yosef!", "es": "¡Yosef! ¡Yosef!"},
	"nino_2": {"q": "Niño", "idioma": "Arameo", "he": "מרים בעיא למללא עמך. מצפיא לך בבית אבוהא.", "lat": "Miriam be'ya l'malala imakh. Metsapya lakh b'bet avuha.", "es": "Miriam quiere hablar contigo. Te espera en la casa de su padre."},
	"yosef_nino": {"q": "Yosef", "idioma": "Arameo", "he": "יאות, ברי. אזיל אנא לותה.", "lat": "Ya'ut, bri. Azil ana lutah.", "es": "Está bien, hijo mío. Voy donde ella."},
	"miriam_1": {"q": "Miriam", "idioma": "Arameo", "he": "שלמא עלך, יוסף. אית לי מלתא למימר לך.", "lat": "Shlama alakh, Yosef. Ait li milta lemimar lakh.", "es": "La paz sea contigo, Yosef. Tengo algo que decirte."},
	"miriam_2": {"q": "Miriam", "idioma": "Arameo", "he": "אתא לותי גבריאל, מלאכא דאלהא.", "lat": "Ata luti Gavriel, malaja d'Elaha.", "es": "Gavriel, el mensajero de Elohim, vino a mí."},
	"miriam_3": {"q": "Miriam", "idioma": "Arameo", "he": "אמר לי: תלדין ברא, ותקרין שמיה יהושוע.", "lat": "Amar li: tiladin bra, vetikrin shmeh Yahushua.", "es": "Me dijo: darás a luz un hijo y lo llamarás Yahushua."},
	"yosef_cree": {"q": "Yosef", "idioma": "Arameo", "he": "מהימנא אנא בך, מרים.", "lat": "Mehemna ana bakh, Miriam.", "es": "Confío en ti, Miriam."},
	"yosef_tiempo": {"q": "Yosef", "idioma": "Arameo", "he": "הב לי זמן. אצלי קדם אלהא.", "lat": "Hav li zman. Etsle kadam Elaha.", "es": "Dame tiempo. Voy a orar delante de Elohim."},
	"yosef_duda": {"q": "Yosef", "idioma": "Arameo", "he": "מרים... לא ידענא מה אמר.", "lat": "Miriam... la yadana ma emar.", "es": "Miriam... no sé qué decir."},
	"yosef_shema": {"q": "Yosef", "idioma": "Hebreo", "he": "שמע ישראל, יהוה אלהינו, יהוה אחד.", "lat": "Shema Yisrael, Adonai Eloheinu, Adonai Ejad.", "es": "Escucha, Yisrael: YHWH es nuestro Elohim, YHWH es uno."},
	"yosef_oracion": {"q": "Yosef", "idioma": "Arameo", "he": "אלהא דאבהתי, אנת ידע מה בלבי. אלפני ארחא.", "lat": "Elaha d'avahati, ant yada ma b'libi. Alfeni orja.", "es": "Elohim de mis padres, tú sabes lo que hay en mi corazón. Enséñame el camino."},
	"yosef_pan": {"q": "Yosef", "idioma": "Hebreo", "he": "ברוך אתה יהוה אלהינו מלך העולם, המוציא לחם מן הארץ.", "lat": "Baruj atá Adonai Eloheinu melej haolam, hamotzí lejem min haáretz.", "es": "Bendito eres, YHWH nuestro Elohim, Rey del universo, que sacas el pan de la tierra."},
	"gavriel_1": {"q": "Gavriel", "idioma": "Arameo", "he": "יוסף בר דוד, לא תדחל.", "lat": "Yosef bar David, la tidjal.", "es": "Yosef, hijo de David, no temas."},
	"gavriel_2": {"q": "Gavriel", "idioma": "Arameo", "he": "למסב ית מרים אנתתך, ארום מה דאתילד בה מן רוחא דקודשא הוא.", "lat": "Lemisav it Miriam intatakh, arum ma d'etilid bah min ruja d'qudsha hu.", "es": "Recibe a Miriam como tu esposa, porque lo que se engendró en ella viene del Espíritu de Santidad."},
	"gavriel_3": {"q": "Gavriel", "idioma": "Arameo", "he": "ותלד ברא, ותקרי שמיה יהושוע, ארום הוא יפרוק ית עמיה מחטאיהון.", "lat": "Vetelad bra, vetikri shmeh Yahushua, arum hu yifruk it ameh mejataihon.", "es": "Ella dará a luz un hijo, y le pondrás por nombre Yahushua, porque él librará a su pueblo de sus pecados."},
}


static func decir(host: Node, subs: Subtitulos, id: String) -> void:
	var l: Dictionary = LINEAS[id]
	var lat: String = str(l["lat"])
	var secs: float = Voz.hablar(host, id, str(l["he"]), str(l["q"]), lat.length())
	await subs.linea(str(l["q"]), str(l["idioma"]), lat, str(l["es"]), secs + 0.9)
	Voz.parar()


## Pantalla de narración: voz en arameo, y en pantalla la línea transcrita y su traducción.
static func cuento(host: Node, ui: Interfaz, id: String, titulo: String, boton: String = "Continuar") -> void:
	var l: Dictionary = LINEAS[id]
	var lat: String = str(l["lat"])
	Voz.hablar(host, id, str(l["he"]), str(l["q"]), lat.length())
	await ui.preguntar(titulo, "%s\n\n%s" % [lat, str(l["es"])], [boton], false)
	Voz.parar()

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
	"b_narr_1": {"q": "Narrador", "idioma": "Arameo", "he": "נפקת גזרתא מן מלכותא דאדום: לאתרשמא כל עלמא.", "lat": "Nafqat gzerta min malkuta d'Edom: l'itrashama kol alma.", "es": "Salió un decreto del reino de Edom: que se empadrone todo el mundo."},
	"b_yosef_1": {"q": "Yosef", "idioma": "Arameo", "he": "מרים, חייבין אנחנא למיזל לבית לחם, קרתא דדוד.", "lat": "Miriam, jayavin anajna lemizal l'Bet Lejem, qarta d'David.", "es": "Miriam, tenemos que ir a Beit Lejem, la ciudad de David."},
	"b_miriam_1": {"q": "Miriam", "idioma": "Arameo", "he": "עיפא אנא, יוסף. יומי דילדתא קריבין.", "lat": "Ayefa ana, Yosef. Yomei d'yaldata qarivin.", "es": "Estoy cansada, Yosef. Se acercan los días de dar a luz."},
	"b_yosef_2": {"q": "Yosef", "idioma": "Arameo", "he": "בעי אנא אתר לאנתתי, דעתידא למילד.", "lat": "Be'i ana atar l'intati, d'atida l'mailad.", "es": "Busco un lugar para mi esposa, que está por dar a luz."},
	"b_posadero_1": {"q": "Posadero", "idioma": "Arameo", "he": "לית אתר בעליתא. כלה מלי.", "lat": "Leit atar b'aliyta. Kula mele.", "es": "No hay lugar en la habitación de huéspedes. Todo está lleno."},
	"b_posadero_2": {"q": "Posadero", "idioma": "Arameo", "he": "אית אתר בדירא דבעירא. תחות ביתא.", "lat": "Ait atar b'dira d'be'ira. Tajot beta.", "es": "Hay lugar donde duermen los animales, bajo la casa."},
	"b_narr_2": {"q": "Narrador", "idioma": "Arameo", "he": "ילדת מרים ית בכורה, וכרכתיה בתכריכין, ואשכבתיה באבוסא.", "lat": "Yaladat Miriam it bejora, vejarajteh bitjrijin, ve'ashkevateh b'evusa.", "es": "Miriam dio a luz a su primogénito, lo envolvió en pañales y lo acostó en un pesebre."},
	"b_yosef_3": {"q": "Yosef", "idioma": "Arameo", "he": "יהושוע יהי שמיה.", "lat": "Yahushua yehe shmeh.", "es": "Yahushua será su nombre."},
	"b_malaj_1": {"q": "Mensajero de Elohim", "idioma": "Arameo", "he": "לא תדחלון! הא מבשר אנא לכון חדוא רבתא די תהוא לכל עמא.", "lat": "¡La tidjalun! Ha mevaser ana lejon jedva rabta di tehve l'kol ama.", "es": "¡No teman! Les anuncio una gran alegría que será para todo el pueblo."},
	"b_malaj_2": {"q": "Mensajero de Elohim", "idioma": "Arameo", "he": "יומא דנן אתילד לכון בקרתא דדוד פרוקא, הוא משיחא מרא.", "lat": "Yoma dein etilid lejon b'qarta d'David paruqa, hu Meshija Marya.", "es": "Hoy les ha nacido en la ciudad de David un Libertador: él es el Mashíaj, el Señor."},
	"b_malaj_3": {"q": "Mensajero de Elohim", "idioma": "Arameo", "he": "ודא לכון אתא: תשכחון עולימא מכרך בתכריכין ושכיב באבוסא.", "lat": "Vede lejon ata: tishkejun ulema mejrak bitjrijin veshajiv b'evusa.", "es": "Esta es la señal: hallarán un niño envuelto en pañales y acostado en un pesebre."},
	"b_malaj_4": {"q": "Mensajero de Elohim", "idioma": "Arameo", "he": "שבחא לאלהא במרומא, ועל ארעא שלמא.", "lat": "Shvaja l'Elaha b'marom, ve'al ar'a shlama.", "es": "Gloria a Elohim en lo alto, y en la tierra paz."},
	"b_ro_1": {"q": "Pastor", "idioma": "Arameo", "he": "נזל לבית לחם ונחזא מלתא הדא.", "lat": "Nizal l'Bet Lejem venejze milta hada.", "es": "Vayamos a Beit Lejem y veamos esto."},
	"b_ro_lobo1": {"q": "Pastor", "idioma": "Arameo", "he": "דיבי! דיבי! אגנו על ענא!", "lat": "¡Divei! ¡Divei! ¡Aginu al ana!", "es": "¡Lobos! ¡Lobos! ¡Defiendan el rebaño!"},
	"b_ro_lobo2": {"q": "Pastor", "idioma": "Arameo", "he": "שבחא לאלהא, ענא שלמין.", "lat": "Shvaja l'Elaha, ana shlemin.", "es": "Gloria a Elohim, el rebaño está a salvo."},
	"b_ro_corre": {"q": "Pastor", "idioma": "Arameo", "he": "רהטו! נזל לבית לחם!", "lat": "¡Ruhatu! ¡Nizal l'Bet Lejem!", "es": "¡Corran! ¡Vamos a Beit Lejem!"},
	"b_narr_3": {"q": "Narrador", "idioma": "Arameo", "he": "ומרים נטרת כל מלין אלין ומהרהרא בלבה.", "lat": "U-Miriam netrat kol milin illen u-meharhara b'libah.", "es": "Y Miriam guardaba todas estas palabras, meditándolas en su corazón."},
	"c_narr_1": {"q": "Narrador", "idioma": "Hebreo", "he": "ובמלאת שמונת ימים למולו, קראו שמו יהושוע, כאשר נאמר מפי המלאך.", "lat": "Uvimlot shmonat yamim lemulo, kar'u shmo Yahushua, ka'asher ne'emar mipi hamalaj.", "es": "Al cumplirse los ocho días para circuncidarlo, le pusieron por nombre Yahushua, como el mensajero había dicho."},
	"c_partera_1": {"q": "La anciana de Beit Lejem", "idioma": "Hebreo", "he": "זה שמן נרד. אשמור אותו בצנצנת בשביל הילד.", "lat": "Ze shemen nerd. Eshmor oto betsintsenet bishvil hayeled.", "es": "Este es aceite de nardo. Lo guardaré en un frasco para el niño. (Evangelio árabe de la infancia)"},
	"c_miriam_1": {"q": "Miriam", "idioma": "Hebreo", "he": "ארבעים יום עברו. נעלה לירושלים, להעמידו לפני האלהים.", "lat": "Arba'im yom avru. Na'ale liYerushalayim, leha'amido lifnei ha'Elohim.", "es": "Han pasado cuarenta días. Subamos a Yerushalayim a presentarlo ante Elohim."},
	"c_narr_2": {"q": "Narrador", "idioma": "Hebreo", "he": "ויעלו ירושלימה, אל הר הבית, להעמיד את הילד לפני יהוה.", "lat": "Vaya'alu Yerushalaymah, el Har HaBayit, leha'amid et hayeled lifnei Adonay.", "es": "Y subieron a Yerushalayim, al Monte del Templo, para presentar al niño ante el Eterno."},
	"c_yosef_1": {"q": "Yosef", "idioma": "Hebreo", "he": "זוג תורים, או שני בני יונה, כמו שכתוב בתורה.", "lat": "Zug torim, o shnei venei yonah, kemo shekatuv baTorah.", "es": "Un par de tórtolas o dos palominos, como está escrito en la Torá."},
	"c_kohen_1": {"q": "Kohen", "idioma": "Hebreo", "he": "כל בכור לאלהים קדוש. חמשה שקלים לפדיונו.", "lat": "Kol bejor la'Elohim kadosh. Jamisha shkalim lifdyono.", "es": "Todo primogénito es santo para Elohim. Cinco siclos por su rescate."},
	"c_shimon_1": {"q": "Shimon", "idioma": "Hebreo", "he": "רוח הקדש הבטיחה לי: לא אראה מות עד אשר אראה את משיח האלהים.", "lat": "Ruaj haKodesh hivtija li: lo er'e mavet ad asher er'e et Meshiaj ha'Elohim.", "es": "El Espíritu Santo me prometió que no vería la muerte antes de ver al Mashíaj de Elohim."},
	"c_shimon_2": {"q": "Shimon", "idioma": "Hebreo", "he": "עתה תשלח את עבדך, אדון, בשלום, כי ראו עיני את ישועתך, אור להתגלות גוים, ותפארת עמך ישראל.", "lat": "Atah teshalaj et avdejá, Adón, beshalom, ki ra'u enai et yeshu'atejá, or lehitgalut goyim, vetiferet amejá Yisra'el.", "es": "Ahora, Señor, despide en paz a tu siervo, porque han visto mis ojos tu salvación: luz para las naciones y gloria de tu pueblo Israel."},
	"c_shimon_3": {"q": "Shimon", "idioma": "Hebreo", "he": "הנה זה מוצב לנפילה ולקימה של רבים בישראל, ולאות שיתנגדו לו. וגם בנפשך תעבור חרב.", "lat": "Hine ze mutsav linfila ulkima shel rabim beYisra'el, ul'ot sheyitnagdu lo. Vegam benafshej ta'avor jerev.", "es": "Este niño será caída y levantamiento de muchos en Israel, y señal que será contradicha. Y a ti misma una espada te traspasará el alma."},
	"c_jana_1": {"q": "Janá, la profetisa", "idioma": "Hebreo", "he": "תודה לאלהים! זהו פדות ירושלים!", "lat": "Toda la'Elohim! Zehu pedut Yerushalayim!", "es": "¡Gracias a Elohim! ¡Este es la redención de Yerushalayim! (Janá bat Penuel, de la tribu de Asher)"},
	"c_narr_3": {"q": "Narrador", "idioma": "Hebreo", "he": "והילד גדל ויתחזק, מלא חכמה, וחסד אלהים עליו.", "lat": "Vehayeled gadal vayitjazek, male jojma, vejesed Elohim alav.", "es": "Y el niño crecía y se fortalecía, lleno de sabiduría, y la gracia de Elohim estaba sobre él."},
	"r_miriam_2": {"q": "Miriam", "idioma": "Hebreo", "he": "ואני רואה שני עמים לפני: האחד בוכה, והאחר שמח.", "lat": "Ve'ani ro'a shnei amim lefanai: ha'ejad bojé, vehaajer sameaj.", "es": "Veo ante mí dos pueblos: uno llora y el otro se alegra. (Protoevangelio de Santiago 17)"},
	"r_miriam_3": {"q": "Miriam", "idioma": "Hebreo", "he": "יוסף, הורידני מעל החמור, כי מה שבתוכי לוחץ לצאת.", "lat": "Yosef, horideni me'al hajamor, ki ma shebetoji lojets latset.", "es": "Yosef, bájame del asno, porque lo que llevo dentro apremia por salir. (Protoevangelio 17)"},
	"r_yosef_1": {"q": "Yosef", "idioma": "Hebreo", "he": "אל המערה הזאת אקח אותך. הישארי עם בני, ואלך לחפש מיילדת.", "lat": "El hame'ara hazot ekaj otaj. Hisha'ari im banai, ve'elej lejapes meyaledet.", "es": "Te llevaré a esta cueva. Quédate con mis hijos y buscaré una partera. (Protoevangelio 18)"},
	"r_yosef_vision": {"q": "Yosef", "idioma": "Hebreo", "he": "והנה העולם עמד מלכת: העופות תקועים באוויר, הפועלים אוכלים ואינם אוכלים, והצאן אינו מתקדם.", "lat": "Vehine ha'olam amad milejet: ha'ofot teku'im ba'avir, hapo'alim ojlim ve'einam ojlim, vehatson eino mitkadem.", "es": "Y vi que el mundo se detenía: las aves quietas en el aire, los obreros comiendo y sin comer, el rebaño sin avanzar. (Protoevangelio 18)"},
	"r_partera_1": {"q": "Partera", "idioma": "Hebreo", "he": "מי היא האישה במערה?", "lat": "Mi hi ha'isha bame'ara?", "es": "¿Quién es la mujer que está en la cueva? (Protoevangelio 19)"},
	"r_yosef_2": {"q": "Yosef", "idioma": "Hebreo", "he": "מרים, שגדלה בבית יהוה. היא מאורסת לי, והריונה מרוח הקדש.", "lat": "Miriam, shegudla beveit Adonay. Hi me'orasa li, vehiryona meRuaj haKodesh.", "es": "Miriam, la que se crió en la casa del Eterno. Es mi prometida, y su embarazo es del Espíritu Santo. (Protoevangelio 19)"},
	"r_partera_2": {"q": "Partera", "idioma": "Hebreo", "he": "נפשי גדלה היום, כי ראו עיני נפלאות: ישועה נולדה לישראל.", "lat": "Nafshi gadla hayom, ki ra'u enai nifla'ot: yeshu'a nolda leYisra'el.", "es": "Mi alma se engrandece hoy, porque mis ojos han visto maravillas: la salvación ha nacido para Israel. (Protoevangelio 19)"},
	"r_salome_1": {"q": "Shlomit", "idioma": "Hebreo", "he": "אם לא אשים אצבעי ואבחן אותה, לא אאמין כי בתולה ילדה.", "lat": "Im lo asim etsba'i ve'evjan otah, lo a'amin ki betula yaldah.", "es": "Si no pongo mi dedo y la examino, no creeré que una virgen haya dado a luz. (Protoevangelio 19-20)"},
	"r_salome_2": {"q": "Shlomit", "idioma": "Hebreo", "he": "אוי לי על חוסר אמונתי! ידי נשרפת באש ונופלת ממני!", "lat": "Oy li al josher emunati! Yadi nisrefet ba'esh venofelet mimeni!", "es": "¡Ay de mí por mi falta de fe! ¡Mi mano arde como en fuego y se me cae! (Protoevangelio 20)"},
	"r_malaj_s": {"q": "Mensajero de Elohim", "idioma": "Hebreo", "he": "גשי אל הילד, שאי אותו, והוא יושיע אותך. ואל תספרי מה ראית עד שיבוא הילד לירושלים.", "lat": "Gshi el hayeled, se'i oto, vehu yoshi'ej. Ve'al tsapri ma ra'it ad sheyavo hayeled liYerushalayim.", "es": "Acércate al niño, álzalo, y él te sanará. Y no cuentes lo que viste hasta que el niño llegue a Yerushalayim. (Protoevangelio 20)"},
	"r_narr_buey": {"q": "Narrador", "idioma": "Hebreo", "he": "ויכרעו השור והחמור לפניו, כמו שנאמר: ידע שור קנהו וחמור אבוס בעליו.", "lat": "Vayijre'u hashor vehajamor lefanav, kemo shene'emar: Yada shor konehu vajamor evus be'alav.", "es": "El buey y el asno se arrodillaron ante él, como está dicho: «El buey conoce a su dueño, y el asno el pesebre de su amo» (Yeshayahu 1:3; Pseudo-Mateo 14)."},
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

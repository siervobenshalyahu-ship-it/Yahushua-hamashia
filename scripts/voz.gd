class_name Voz
extends RefCounted
## Voz de los personajes. Si existe una grabación res://assets/voces/<id>.ogg (o .mp3/.wav), suena esa.
## Si no, se usa la voz hebrea del teléfono (el arameo de la época se escribe con las mismas letras),
## que es solo una aproximación hasta que haya voces grabadas.

static var reproductor: AudioStreamPlayer


static func _buscar_audio(id: String) -> AudioStream:
	for ext in ["ogg", "mp3", "wav"]:
		var ruta: String = "res://assets/voces/%s.%s" % [id, ext]
		if ResourceLoader.exists(ruta):
			return load(ruta) as AudioStream
	return null


## Habla la línea y devuelve cuántos segundos más o menos dura.
static func hablar(host: Node, id: String, hebreo: String, quien: String, largo_lat: int) -> float:
	parar()
	Musica.bajar(true)
	var estimado: float = maxf(2.6, 0.075 * float(largo_lat))
	var audio: AudioStream = _buscar_audio(id)
	if audio != null:
		if reproductor == null or not is_instance_valid(reproductor):
			reproductor = AudioStreamPlayer.new()
			host.add_child(reproductor)
		reproductor.stream = audio
		reproductor.play()
		return maxf(audio.get_length(), 1.5)
	var voces: PackedStringArray = DisplayServer.tts_get_voices_for_language("he")
	if voces.is_empty():
		voces = DisplayServer.tts_get_voices_for_language("iw")
	if voces.is_empty():
		return estimado
	var tono := 1.0
	var vel := 0.85
	match quien:
		"Miriam":
			tono = 1.25
		"Gavriel":
			tono = 0.8
			vel = 0.75
		_:
			tono = 0.9
	DisplayServer.tts_speak(hebreo, voces[0], 100, tono, vel, 0, true)
	return estimado


static func parar() -> void:
	Musica.bajar(false)
	if reproductor != null and is_instance_valid(reproductor):
		reproductor.stop()
	if DisplayServer.tts_is_speaking():
		DisplayServer.tts_stop()

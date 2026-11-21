class_name Musica
extends RefCounted
## Música de fondo: res://assets/musica/tema.ogg (o .mp3 / .wav). Suena en bucle y baja cuando alguien habla.

const VOL_NORMAL := -9.0
const VOL_BAJO := -19.0
static var reproductor: AudioStreamPlayer


static func iniciar(host: Node) -> void:
	if reproductor != null and is_instance_valid(reproductor):
		return
	var audio: AudioStream = null
	for ext in ["ogg", "mp3", "wav"]:
		var ruta: String = "res://assets/musica/tema.%s" % ext
		if ResourceLoader.exists(ruta):
			audio = load(ruta) as AudioStream
			break
	if audio == null:
		return
	if audio is AudioStreamOggVorbis:
		(audio as AudioStreamOggVorbis).loop = true
	elif audio is AudioStreamMP3:
		(audio as AudioStreamMP3).loop = true
	elif audio is AudioStreamWAV:
		(audio as AudioStreamWAV).loop_mode = AudioStreamWAV.LOOP_FORWARD
	reproductor = AudioStreamPlayer.new()
	reproductor.stream = audio
	reproductor.volume_db = VOL_NORMAL
	host.add_child(reproductor)
	reproductor.play()


## Baja la música mientras alguien habla y la devuelve al terminar.
static func bajar(si: bool) -> void:
	if reproductor == null or not is_instance_valid(reproductor):
		return
	var tw: Tween = reproductor.create_tween()
	tw.tween_property(reproductor, "volume_db", VOL_BAJO if si else VOL_NORMAL, 0.6)

import json, os, re, sys, subprocess
from TTS.api import TTS
voz_filtro = sys.argv[1]
lineas = [l for l in json.load(open("tools/voces/lineas.json")) if l["voz"] == voz_filtro]
ref = f"tools/voces/{voz_filtro}_ref.wav"
tts = TTS("tts_models/multilingual/multi-dataset/xtts_v2")
def fon(t):
    t = t.replace("'", "").replace("kh", "j").replace("Kh", "J").replace("tz", "ts").replace("ṣ", "s").replace("ḥ", "j")
    return t
os.makedirs("salida_voces", exist_ok=True)
for l in lineas:
    for clave, texto, sufijo in (("lat", fon(l["lat"]), ""), ("es", l["es"], "_es")):
        w = f"salida_voces/{l['id']}{sufijo}.wav"
        tts.tts_to_file(text=texto, speaker_wav=ref, language="es", file_path=w)
        subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-i", w, "-c:a", "libvorbis", "-q:a", "4", w[:-4] + ".ogg"], check=True)
        print("OK", w)

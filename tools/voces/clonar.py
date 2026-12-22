import json, os, re, sys, subprocess
from TTS.api import TTS
voz_filtro = sys.argv[1]
lineas = [l for l in json.load(open("tools/voces/lineas.json")) if l["voz"] == voz_filtro]
ref = f"tools/voces/{voz_filtro}_ref.wav"
tts = TTS("tts_models/multilingual/multi-dataset/xtts_v2")
def fon(t):
    t = t.replace("'", "").replace("kh", "j").replace("Kh", "J").replace("tz", "ts").replace("ṣ", "s").replace("ḥ", "j")
    return t
def trozos(t, maximo=90):
    # Frases cortas: XTTS se descontrola (sisea y balbucea) con textos largos
    partes = [p.strip() for p in re.split(r"(?<=[.!?;:,])\s+", t) if p.strip()]
    res, act = [], ""
    for p in partes:
        if act and len(act) + len(p) + 1 > maximo:
            res.append(act); act = p
        else:
            act = (act + " " + p).strip()
    if act: res.append(act)
    return res
os.makedirs("salida_voces", exist_ok=True)
subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-f", "lavfi", "-i", "anullsrc=r=24000:cl=mono", "-t", "0.22", "salida_voces/_sil.wav"], check=True)
for l in lineas:
    piezas = []
    for k, tr in enumerate(trozos(fon(l["lat"]))):
        w = f"salida_voces/{l['id']}_{k}.wav"
        tts.tts_to_file(text=tr, speaker_wav=ref, language="es", file_path=w)
        piezas.append(w)
    lista = f"salida_voces/{l['id']}.txt"
    with open(lista, "w") as f:
        for i, w in enumerate(piezas):
            f.write(f"file '{os.path.basename(w)}'\n")
            if i < len(piezas) - 1:
                f.write("file '_sil.wav'\n")
    sal = f"salida_voces/{l['id']}.ogg"
    subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-f", "concat", "-safe", "0", "-i", lista, "-af", "atempo=1.2", "-c:a", "libvorbis", "-q:a", "4", sal], check=True)
    print("OK", sal)

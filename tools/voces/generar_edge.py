"""Genera las voces que faltan (todas las líneas de Dialogos que no tienen audio en assets/voces).
Usa voces neuronales hebreas (el arameo de la época se escribe con las mismas letras) y cambia tono,
velocidad y efectos según quién habla, para que cada personaje suene distinto."""
import asyncio, os, re, subprocess, sys

# quién -> (voz, tono, velocidad, filtro ffmpeg)
VOCES = {
    "Narrador":            ("he-IL-AvriNeural", "-3Hz", "-8%", "aecho=0.6:0.5:60:0.15"),
    "Yosef":               ("he-IL-AvriNeural", "-9Hz", "-6%", ""),
    "Gavriel":             ("he-IL-AvriNeural", "-16Hz", "-14%", "aecho=0.8:0.8:90|180:0.4|0.25,treble=g=2"),
    "Mensajero de Elohim": ("he-IL-AvriNeural", "-16Hz", "-14%", "aecho=0.8:0.8:90|180:0.4|0.25,treble=g=2"),
    "Posadero":            ("he-IL-AvriNeural", "+5Hz", "+6%", ""),
    "Pastor":              ("he-IL-AvriNeural", "-2Hz", "+4%", ""),
    "Perush":              ("he-IL-AvriNeural", "+2Hz", "-4%", ""),
    "Soldado":             ("he-IL-AvriNeural", "-12Hz", "+2%", ""),
    "Edomita":             ("he-IL-AvriNeural", "-12Hz", "+2%", ""),
    "Aldeano":             ("he-IL-AvriNeural", "+3Hz", "+2%", ""),
    "Aldeana":             ("he-IL-HilaNeural", "+0Hz", "+0%", ""),
    "Mujer":               ("he-IL-HilaNeural", "+0Hz", "+0%", ""),
    "Miriam":              ("he-IL-HilaNeural", "-2Hz", "-6%", ""),
}
POR_DEFECTO = ("he-IL-AvriNeural", "+0Hz", "+0%", "")

src = open("scripts/dialogos.gd", encoding="utf-8").read()
lineas = re.findall(r'^\t"([a-z0-9_]+)": \{"q": "([^"]+)", "idioma": "[^"]*", "he": "([^"]+)"', src, re.M)
todas = len(sys.argv) > 1 and sys.argv[1] == "todas"
os.makedirs("salida_voces", exist_ok=True)
hechas = {f.rsplit(".", 1)[0] for f in os.listdir("assets/voces")}

async def una(id_, quien, texto):
    import edge_tts
    voz, tono, vel, filtro = VOCES.get(quien, POR_DEFECTO)
    mp3 = f"salida_voces/{id_}.mp3"
    for intento in range(4):
        try:
            await edge_tts.Communicate(texto, voz, pitch=tono, rate=vel).save(mp3)
            if os.path.getsize(mp3) > 2000:
                break
        except Exception as e:
            print("reintento", id_, e)
            await asyncio.sleep(2 + intento * 3)
    else:
        raise SystemExit(f"no se pudo generar {id_}")
    af = "silenceremove=start_periods=1:start_threshold=-45dB,loudnorm=I=-16:TP=-1.5"
    if filtro:
        af = filtro + "," + af
    subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-i", mp3, "-af", af, "-ac", "1", "-ar", "24000", "-c:a", "libvorbis", "-q:a", "4", f"salida_voces/{id_}.ogg"], check=True)
    os.remove(mp3)
    print("ok", id_, quien)

async def main():
    pend = [(i, q, t) for i, q, t in lineas if todas or i not in hechas]
    print(len(lineas), "líneas;", len(pend), "por generar")
    for i, q, t in pend:
        await una(i, q, t)

asyncio.run(main())

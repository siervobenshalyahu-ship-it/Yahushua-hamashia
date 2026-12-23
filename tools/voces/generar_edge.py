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
    "Yahushua":            ("he-IL-AvriNeural", "-4Hz", "-2%", "equalizer=f=180:t=h:width=200:g=2"),
    "Shimon":              ("he-IL-AvriNeural", "+2Hz", "+9%", ""),
    "Andrai":              ("he-IL-AvriNeural", "+7Hz", "+3%", ""),
    "Felipe":              ("he-IL-AvriNeural", "+5Hz", "-1%", ""),
    "Natanael":            ("he-IL-AvriNeural", "-5Hz", "-3%", ""),
    "Herodes":             ("he-IL-AvriNeural", "-15Hz", "-9%", "treble=g=-3"),
    "Mago":                ("he-IL-AvriNeural", "-7Hz", "-11%", "aecho=0.7:0.6:50:0.15"),
    "Maestresala":         ("he-IL-AvriNeural", "+9Hz", "+7%", ""),
    "Yair":                ("he-IL-AvriNeural", "-2Hz", "-7%", ""),
    "Kohen":               ("he-IL-AvriNeural", "-4Hz", "-7%", "aecho=0.7:0.6:70:0.15"),
    "Endemoniado":         ("he-IL-AvriNeural", "-19Hz", "+12%", "aecho=0.8:0.7:40:0.3"),
    "El adversario":       ("he-IL-AvriNeural", "-21Hz", "-11%", "aecho=0.8:0.8:60|120:0.5|0.3,lowpass=f=5000"),
    "Yaakov":              ("he-IL-AvriNeural", "-3Hz", "+2%", ""),
    "Kefa":                ("he-IL-AvriNeural", "+2Hz", "+8%", ""),
    "Ciego":               ("he-IL-AvriNeural", "-1Hz", "-3%", ""),
    "Samaritano":          ("he-IL-AvriNeural", "-2Hz", "-2%", ""),
    "Marta":               ("he-IL-HilaNeural", "+2Hz", "+2%", ""),
    "Miryam de Betania":   ("he-IL-HilaNeural", "+5Hz", "-6%", ""),
    "Zaqueo":              ("he-IL-AvriNeural", "+6Hz", "+4%", ""),
    "Padre":               ("he-IL-AvriNeural", "-6Hz", "-7%", ""),
    "Yehudah":             ("he-IL-AvriNeural", "+3Hz", "-1%", ""),
    "Yojanan":             ("he-IL-AvriNeural", "+8Hz", "-2%", ""),
    "Pilato":              ("he-IL-AvriNeural", "-8Hz", "-4%", "aecho=0.7:0.5:50:0.12"),
    "Ángel":               ("he-IL-AvriNeural", "+4Hz", "-8%", "aecho=0.8:0.8:80:0.25,treble=g=3"),
    "Miryam de Magdala":   ("he-IL-HilaNeural", "+3Hz", "-4%", ""),
    "Cleofas":             ("he-IL-AvriNeural", "-3Hz", "+0%", ""),
    "Toma":                ("he-IL-AvriNeural", "+5Hz", "+0%", ""),
    "Peregrino":           ("he-IL-AvriNeural", "+1Hz", "+3%", ""),
    "Voz del cielo":       ("he-IL-AvriNeural", "-11Hz", "-13%", "aecho=0.8:0.9:120|240:0.5|0.3,treble=g=2"),
    "Partera":             ("he-IL-HilaNeural", "+4Hz", "-4%", ""),
    "Shlomit":             ("he-IL-HilaNeural", "+7Hz", "+4%", ""),
    "La anciana de Beit Lejem": ("he-IL-HilaNeural", "-9Hz", "-16%", "tremolo=f=4:d=0.15"),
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
    for intento in range(6):
        try:
            await edge_tts.Communicate(texto, voz, pitch=tono, rate=vel).save(mp3)
            if os.path.getsize(mp3) > 2000:
                break
        except Exception as e:
            print("reintento", id_, e)
            await asyncio.sleep(4 + intento * 5)
    else:
        print("FALLO", id_); return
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
        await asyncio.sleep(0.8)

asyncio.run(main())

# Elige una referencia limpia de 8 a 12 s de la grabación y la transcribe con Whisper.
# Uso: python referencia.py grabacion.wav salida.wav   -> imprime el texto de la referencia
import sys, subprocess
from faster_whisper import WhisperModel
m = WhisperModel("small", device="cpu", compute_type="int8")
segs, _ = m.transcribe(sys.argv[1], language="es", vad_filter=True)
segs = [(s.start, s.end, s.text.strip()) for s in segs]
mejor = None
for i in range(len(segs)):
    ini, fin, txt = segs[i][0], segs[i][1], segs[i][2]
    j = i
    while fin - ini < 7.0 and j + 1 < len(segs) and segs[j + 1][0] - fin < 0.6:
        j += 1
        fin = segs[j][1]
        txt += " " + segs[j][2]
    if 7.0 <= fin - ini <= 12.5 and ini > 3.0:
        mejor = (ini, fin, txt)
        break
if mejor is None:
    ini, fin, txt = segs[1][0], min(segs[1][1], segs[1][0] + 11.0), segs[1][2]
    mejor = (ini, fin, txt)
ini, fin, txt = mejor
subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-ss", str(ini), "-to", str(fin), "-i", sys.argv[1], "-ar", "24000", "-ac", "1", sys.argv[2]], check=True)
print(txt)

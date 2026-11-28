# Genera las frases de la señora del bingo con F5-TTS (español) a partir de la voz de referencia.
# Uso: python generar_f5.py referencia.wav "texto de la referencia" carpeta_salida
import os, sys, subprocess
from huggingface_hub import hf_hub_download
from f5_tts.api import F5TTS

U = ["", "uno", "dos", "tres", "cuatro", "cinco", "seis", "siete", "ocho", "nueve", "diez", "once", "doce", "trece", "catorce", "quince",
     "dieciséis", "diecisiete", "dieciocho", "diecinueve", "veinte", "veintiuno", "veintidós", "veintitrés", "veinticuatro", "veinticinco",
     "veintiséis", "veintisiete", "veintiocho", "veintinueve"]
D = {3: "treinta", 4: "cuarenta", 5: "cincuenta", 6: "sesenta", 7: "setenta"}


def palabras(n):
    if n < 30: return U[n]
    d, u = divmod(n, 10)
    return D[d] if u == 0 else D[d] + " y " + U[u]


LET = ["Be", "I", "Ene", "Ge", "O"]
DICHOS = {1: "el solito", 7: "la suerte", 11: "los palitos", 13: "la mala suerte", 15: "la quinceañera", 22: "los patitos", 33: "la edad de Cristo",
          44: "las sillas", 55: "las manitos", 66: "el par de sextas", 69: "ay mijo", 77: "las banderitas", 88: "los gorditos", 90: "el abuelo"}
FRASES = {"bingo1": "¡Bingooo!", "bingo2": "¡Bingo, bingo, bingo!",
          "regano1": "¡Cállate la boca, que te escuché!", "regano2": "¡Otra vez tú! ¡Llévate el bingo pa tu casa!",
          "regano3": "¡Deja de gritar que ya te escuché!", "regano4": "¡Ay, qué escándalo! ¡Ya te oí, mijo!",
          "regano5": "¡Baja esa voz que me tienes sorda!", "pide": "¡Díganme un número!", "ganaste": "¡Te lo ganaste! ¡Llévatelo pa tu casa!"}
for n in range(1, 76):
    t = LET[(n - 1) // 15] + ", " + palabras(n)
    if n in DICHOS: t += ", " + DICHOS[n]
    FRASES["n%02d" % n] = t

ref, ref_texto, out = sys.argv[1], sys.argv[2], sys.argv[3]
os.makedirs(out, exist_ok=True)
ckpt = hf_hub_download("jpgallegoar/F5-Spanish", "model_1250000.safetensors")
vocab = hf_hub_download("jpgallegoar/F5-Spanish", "vocab.txt")
tts = F5TTS(model="F5TTS_Base", ckpt_file=ckpt, vocab_file=vocab, device="cpu")
import time
fragmento = int(os.environ.get("FRAGMENTO", "0"))
total = int(os.environ.get("TOTAL", "1"))
claves = ["n33", "regano1", "bingo1"] + [k for k in FRASES if k not in ("n33", "regano1", "bingo1")]
if os.environ.get("CLAVES"):
    claves = os.environ["CLAVES"].split(",")
mios = [k for i, k in enumerate(claves) if i % total == fragmento]
SEED = int(os.environ.get("SEED", "7"))
for k in mios:
    t = FRASES[k]
    t0 = time.time()
    w = os.path.join(out, k + ".wav")
    tts.infer(ref_file=ref, ref_text=ref_texto, gen_text=t, file_wave=w, nfe_step=20, speed=0.95, remove_silence=False, seed=SEED)
    mp3 = os.path.join(out, k + ".mp3")
    subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-i", w, "-af",
                    "silenceremove=start_periods=1:start_threshold=-45dB,areverse,silenceremove=start_periods=1:start_threshold=-45dB,areverse,loudnorm=I=-16:TP=-1.5",
                    "-ar", "24000", "-ac", "1", "-b:a", "48k", mp3], check=True)
    os.remove(w)
    print(k, t, "%.0f s" % (time.time() - t0), flush=True)

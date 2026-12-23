import numpy as np, wave, subprocess, os, sys
SR = 32000
rng = np.random.default_rng(7)
def midi(n): return 440.0 * 2 ** ((n - 69) / 12)

def pluck(f, dur, vol=.5):
    n = int(SR * dur); L = max(2, int(SR / f)); buf = rng.uniform(-1, 1, L); out = np.zeros(n)
    for i in range(n):
        out[i] = buf[i % L]; buf[i % L] = .4975 * (buf[i % L] + buf[(i + 1) % L])
    env = np.exp(-np.arange(n) / (SR * dur * .5))
    return out * env * vol

def voz(f, dur, vol=.35):
    n = int(SR * dur); t = np.arange(n) / SR
    vib = 1 + .012 * np.sin(2 * np.pi * 5.4 * t) * np.minimum(t / .5, 1)
    ph = 2 * np.pi * np.cumsum(f * vib) / SR; out = np.zeros(n)
    for h in range(1, 18):
        fr = f * h
        g = 1 / h ** 1.1 * (1 + 2.2 * np.exp(-((fr - 800) / 220) ** 2) + 1.6 * np.exp(-((fr - 1200) / 260) ** 2))
        out += g * np.sin(h * ph)
    a = np.minimum(t / .15, 1) * np.minimum((dur - t) / .25, 1)
    return out / 6 * a * vol

ESC = [0, 1, 4, 5, 7, 8, 10]   # Ahava Rabbah (frigio dominante), típica de la música hebrea
def nota(grado, base=62): return base + 12 * (grado // 7) + ESC[grado % 7]

MEL = [
    [4, 5, 4, 3, 2, 3, 4, 2, 1, 2, 3, 4, 3, 2, 1, 0],
    [2, 3, 4, 5, 4, 3, 2, 1, 2, 3, 2, 1, 0, 1, 2, 0],
    [4, 4, 5, 6, 5, 4, 3, 4, 5, 4, 3, 2, 3, 2, 1, 0],
    [0, 2, 4, 6, 5, 4, 3, 4, 2, 3, 1, 2, 0, 1, 2, 0],
    [4, 3, 2, 1, 2, 3, 4, 5, 4, 3, 2, 1, 0, 1, 2, 0],
    [2, 4, 5, 4, 2, 3, 4, 3, 1, 2, 3, 2, 0, 1, 2, 0],
    [0, 4, 5, 6, 5, 4, 2, 3, 4, 5, 4, 3, 2, 1, 0, 0],
    [4, 5, 6, 7, 6, 5, 4, 5, 3, 4, 2, 3, 1, 2, 0, 0],
    [0, 1, 2, 4, 4, 5, 4, 2, 3, 4, 5, 6, 5, 4, 2, 0],
    [4, 4, 3, 2, 1, 2, 3, 4, 5, 6, 5, 4, 3, 2, 1, 0],
    [0, 2, 3, 4, 5, 4, 3, 4, 6, 5, 4, 2, 3, 1, 2, 0],
    [4, 5, 6, 5, 4, 3, 2, 3, 4, 2, 1, 2, 3, 1, 0, 0],
    [0, 1, 2, 4, 5, 4, 2, 4, 6, 5, 4, 3, 2, 3, 1, 0],
    [4, 3, 4, 5, 6, 5, 4, 2, 3, 4, 2, 1, 2, 1, 0, 0],
    [0, 2, 4, 5, 4, 2, 3, 4, 6, 5, 4, 2, 1, 2, 0, 0],
    [4, 5, 4, 6, 5, 4, 3, 4, 2, 3, 1, 2, 3, 2, 0, 0],
    [0, 1, 2, 3, 4, 5, 4, 3, 4, 2, 3, 1, 2, 1, 0, 0],
    [4, 3, 2, 3, 1, 2, 0, 1, 2, 1, 0, 0],
    [0, 2, 4, 5, 6, 5, 4, 5, 6, 7, 6, 4, 2, 0, 0],
    [2, 4, 5, 4, 2, 3, 4, 6, 5, 4, 2, 1, 0, 0],
]
os.makedirs(sys.argv[1], exist_ok=True)
for k, mel in enumerate(MEL):
    bpm = 64 + (k % 3) * 4; beat = 60 / bpm; nb = len(mel)
    total = nb * beat * 1.0 + 4; M = np.zeros(int(SR * total))
    # bordón grave
    d = midi(38); tt = np.arange(len(M)) / SR
    M += .08 * (np.sin(2 * np.pi * d * tt) + .5 * np.sin(2 * np.pi * d * 1.5 * tt)) * np.minimum(tt / 2, 1) * np.minimum((total - tt) / 2, 1)
    for i, g in enumerate(mel):
        t0 = int(SR * (1 + i * beat)); f = midi(nota(g))
        v = voz(f, beat * 1.15); M[t0:t0 + len(v)] += v[:len(M) - t0]
        # arpa: arpegio de acompañamiento
        for j, gg in enumerate([g - 7, g - 5, g - 3]):
            pl = pluck(midi(nota(gg, 50)), 2.0, .35); tp = t0 + int(j * beat / 3 * SR)
            M[tp:tp + len(pl)] += pl[:max(0, len(M) - tp)]
    # reverb simple
    rv = np.zeros_like(M)
    for dl, gn in ((0.11, .35), (0.23, .25), (0.37, .18)):
        s = int(dl * SR); rv[s:] += M[:-s] * gn
    M = M + rv; M = M / (np.abs(M).max() + 1e-9) * .8
    wav = os.path.join(sys.argv[1], f'salmo_{k}.wav')
    with wave.open(wav, 'wb') as w:
        w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR); w.writeframes((M * 32767).astype(np.int16).tobytes())
    ogg = wav[:-4] + '.ogg'
    subprocess.run(['ffmpeg', '-y', '-loglevel', 'error', '-i', wav, '-c:a', 'libvorbis', '-q:a', '3', ogg], check=True)
    os.remove(wav); print('ok', ogg, round(total, 1), 's')

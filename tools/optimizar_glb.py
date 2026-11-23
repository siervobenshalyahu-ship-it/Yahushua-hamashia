# Uso: python tools/optimizar_glb.py entrada.glb salida.glb
# Aligera un GLB con esqueleto SIN cambiarle nada visible: suelda los vértices repetidos
# (la malla venía con 3 vértices por triángulo), recalcula normales suaves y quita los
# atributos que no se usan (UV2, COLOR_1...). Nodos, esqueleto, texturas y huesos quedan igual.
import json, struct, sys
import numpy as np

DT = {5126: np.float32, 5121: np.uint8, 5123: np.uint16, 5125: np.uint32, 5122: np.int16, 5120: np.int8}
NC = {"SCALAR": 1, "VEC2": 2, "VEC3": 3, "VEC4": 4, "MAT4": 16}
QUITAR = {"TEXCOORD_1", "TEXCOORD_2", "TEXCOORD_3", "COLOR_1", "TANGENT"}
SOLDAR = ["POSITION", "TEXCOORD_0", "COLOR_0", "JOINTS_0", "WEIGHTS_0"]

d = open(sys.argv[1], "rb").read()
lj = struct.unpack("<I", d[12:16])[0]
j = json.loads(d[20:20 + lj])
bn = d[20 + lj + 8:]


def acc(i):
    a = j["accessors"][i]
    bv = j["bufferViews"][a["bufferView"]]
    n = NC[a["type"]]
    return np.frombuffer(bn, dtype=DT[a["componentType"]], count=a["count"] * n,
                         offset=bv.get("byteOffset", 0) + a.get("byteOffset", 0)).reshape(-1, n)


blob = bytearray()
vistas, accs = [], []


def vista(b, target=None):
    while len(blob) % 4:
        blob.append(0)
    v = {"buffer": 0, "byteOffset": len(blob), "byteLength": len(b)}
    if target: v["target"] = target
    blob.extend(b)
    vistas.append(v)
    return len(vistas) - 1


def accesor(arr, comp, tipo, target, minmax=False):
    vi = vista(np.ascontiguousarray(arr).tobytes(), target)
    a = {"bufferView": vi, "componentType": comp, "count": int(arr.shape[0]), "type": tipo}
    if minmax:
        a["min"] = [float(x) for x in arr.min(axis=0)]
        a["max"] = [float(x) for x in arr.max(axis=0)]
    accs.append(a)
    return len(accs) - 1


# 1) lo que no es malla se copia tal cual (texturas, matrices del esqueleto)
for im in j.get("images", []):
    if "bufferView" in im:
        ov = j["bufferViews"][im["bufferView"]]
        o = ov.get("byteOffset", 0)
        im["bufferView"] = vista(bn[o:o + ov["byteLength"]])
for s in j.get("skins", []):
    if "inverseBindMatrices" in s:
        a = j["accessors"][s["inverseBindMatrices"]]
        arr = acc(s["inverseBindMatrices"])
        s["inverseBindMatrices"] = accesor(arr, a["componentType"], a["type"], None)
# 2) mallas
tot_v0 = tot_v1 = tot_t = 0
for m in j["meshes"]:
    for p in m["primitives"]:
        at = p["attributes"]
        pos = acc(at["POSITION"]).astype(np.float32)
        idx = acc(p["indices"]).astype(np.int64).ravel()
        cols = []
        for k in SOLDAR:
            if k in at:
                cols.append(acc(at[k]).astype(np.float32))
        M = np.hstack(cols)
        _, primero, inverso = np.unique(M, axis=0, return_index=True, return_inverse=True)
        inverso = inverso.ravel()
        nuevo = idx.copy()
        nuevo = inverso[idx]
        tri = nuevo.reshape(-1, 3)
        P = pos[primero]
        # normales suaves ponderadas por área
        e1 = P[tri[:, 1]] - P[tri[:, 0]]
        e2 = P[tri[:, 2]] - P[tri[:, 0]]
        fn = np.cross(e1, e2)
        N = np.zeros_like(P, dtype=np.float64)
        for k in range(3):
            np.add.at(N, tri[:, k], fn)
        ln = np.linalg.norm(N, axis=1, keepdims=True)
        ln[ln == 0] = 1.0
        N = (N / ln).astype(np.float32)
        nuevos = {}
        nuevos["POSITION"] = accesor(P, 5126, "VEC3", 34962, True)
        nuevos["NORMAL"] = accesor(N, 5126, "VEC3", 34962)
        for k in SOLDAR[1:]:
            if k in at:
                a = j["accessors"][at[k]]
                nuevos[k] = accesor(acc(at[k])[primero], a["componentType"], a["type"], 34962)
        ti = np.uint16 if len(P) < 65535 else np.uint32
        ic = 5123 if ti == np.uint16 else 5125
        p["indices"] = accesor(nuevo.astype(ti).reshape(-1, 1), ic, "SCALAR", 34963)
        p["attributes"] = nuevos
        tot_v0 += len(pos); tot_v1 += len(P); tot_t += len(tri)
        print("  malla", m.get("name"), "vértices", len(pos), "->", len(P), "triángulos", len(tri))
j["accessors"] = accs
j["bufferViews"] = vistas
j["buffers"] = [{"byteLength": len(blob)}]
js = json.dumps(j, separators=(",", ":")).encode()
js += b" " * ((4 - len(js) % 4) % 4)
while len(blob) % 4:
    blob.append(0)
out = struct.pack("<III", 0x46546C67, 2, 12 + 8 + len(js) + 8 + len(blob))
out += struct.pack("<II", len(js), 0x4E4F534A) + js + struct.pack("<II", len(blob), 0x004E4942) + bytes(blob)
open(sys.argv[2], "wb").write(out)
print(sys.argv[1], len(d), "->", len(out), "bytes; vértices", tot_v0, "->", tot_v1, "; triángulos", tot_t)

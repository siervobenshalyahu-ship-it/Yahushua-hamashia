# Uso: blender -b -P riguear2.py -- malla.glb salida.glb carpeta_renders
# Pesos copiados del cuerpo de Quaternius (superficie más cercana) y suavizados.
import bpy, sys, math, os
from mathutils import Vector, Euler
a = sys.argv[sys.argv.index("--") + 1:]
bpy.ops.wm.read_factory_settings(use_empty=True)
CUERPO = a[3] if len(a) > 3 else "Superhero_Male_FullBody.gltf"
PIEL = tuple(float(x) for x in a[4].split(",")) if len(a) > 4 else (0.5, 0.31, 0.2)
bpy.ops.import_scene.gltf(filepath="assets/humanos/" + CUERPO)
arm = [o for o in bpy.data.objects if o.type == "ARMATURE"][0]
cuerpos = [o for o in bpy.data.objects if o.type == "MESH"]
print("huesos:", [b.name for b in arm.data.bones])
print("objetos cuerpo:", [o.name for o in cuerpos])
CARAS = [o for o in cuerpos if o.name.startswith(("Eyes", "Eyebrows"))]
for o in list(cuerpos):
    if o.name.startswith("Icosphere"): bpy.data.objects.remove(o, do_unlink=True)
cuerpo = [o for o in bpy.data.objects if o.type == "MESH" and o.name.lower().startswith("superhero")][0]
print("cuerpo", cuerpo.name, len(cuerpo.data.vertices), [g.name for g in cuerpo.vertex_groups][:5])
antes = set(bpy.data.objects)
bpy.ops.import_scene.gltf(filepath=a[0])
mesh = [o for o in bpy.data.objects if o not in antes and o.type == "MESH"][0]
mesh.parent = None
# la malla miraba hacia atrás respecto al esqueleto: girarla 180° en Z
mesh.rotation_mode = "XYZ"
mesh.rotation_euler = (0, 0, math.pi)
bpy.context.view_layer.update()
def caja(o):
    vs = [o.matrix_world @ v.co for v in o.data.vertices]
    return (Vector((min(v.x for v in vs), min(v.y for v in vs), min(v.z for v in vs))),
            Vector((max(v.x for v in vs), max(v.y for v in vs), max(v.z for v in vs))))
cmin, cmax = caja(cuerpo)
mmin, mmax = caja(mesh)
f = (cmax.z - cmin.z) / (mmax.z - mmin.z)
print("cuerpo alto", cmax.z - cmin.z, "malla alto", mmax.z - mmin.z, "f", f)
mesh.scale = (f, f, f)
bpy.context.view_layer.update()
mmin, mmax = caja(mesh)
mesh.location += Vector(((cmin.x + cmax.x) / 2 - (mmin.x + mmax.x) / 2, (cmin.y + cmax.y) / 2 - (mmin.y + mmax.y) / 2, cmin.z - mmin.z))
bpy.context.view_layer.update()
bpy.ops.object.select_all(action="DESELECT")
mesh.select_set(True); bpy.context.view_layer.objects.active = mesh
bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)
print("cuerpo", caja(cuerpo), "malla", caja(mesh))

# alargar los brazos de la imagen hasta la muñeca del esqueleto (si no, las manos quedan flotando)
hb0 = arm.data.bones
sx = abs((arm.matrix_world @ hb0["upperarm_l"].head_local).x)
az = (arm.matrix_world @ hb0["upperarm_l"].head_local).z
wx = abs((arm.matrix_world @ hb0["hand_l"].head_local).x)
# la imagen trae los brazos algo caídos: levantarlos hasta quedar horizontales como el esqueleto
cand = [v for v in mesh.data.vertices if v.co.z > az - 0.7 and abs(v.co.x) > sx]
tip = max(cand, key=lambda v: abs(v.co.x))
phi = math.atan2(az - tip.co.z, abs(tip.co.x) - sx)
print("brazo caído", math.degrees(phi), "grados; punta", tuple(tip.co))
dirx, dirz = abs(tip.co.x) - sx, tip.co.z - az
nrm = math.hypot(dirx, dirz)
dirx, dirz = dirx / nrm, dirz / nrm
for v in mesh.data.vertices:
    px, pz = abs(v.co.x) - sx, v.co.z - az
    t = px * dirx + pz * dirz                      # avance a lo largo del brazo
    dist = abs(-px * dirz + pz * dirx)             # distancia a la recta del brazo
    if t > -0.02 and dist < 0.2 and abs(v.co.x) > sx:
        b = min(1.0, (abs(v.co.x) - sx) / 0.15)
        ang = phi * b
        sg = 1.0 if v.co.x > 0 else -1.0
        dx = abs(v.co.x) - sx; dz = v.co.z - az
        v.co.x = sg * (sx + dx * math.cos(ang) - dz * math.sin(ang))
        v.co.z = az + dx * math.sin(ang) + dz * math.cos(ang)
mesh.data.update()
punta = max(abs(v.co.x) for v in mesh.data.vertices if abs(v.co.z - az) < 0.3)
k = (wx - sx) / max(punta - sx, 0.05)
print("brazo: hombro", sx, "muñeca", wx, "punta malla", punta, "factor", k)
for v in mesh.data.vertices:
    if abs(v.co.x) > sx and abs(v.co.z - az) < 0.3:
        sg = 1.0 if v.co.x > 0 else -1.0
        v.co.x = sg * (sx + (abs(v.co.x) - sx) * k)
mesh.data.update()

# grupos de vértices vacíos con los nombres de los huesos
for g in cuerpo.vertex_groups:
    if g.name not in mesh.vertex_groups: mesh.vertex_groups.new(name=g.name)
mod = mesh.modifiers.new("dt", "DATA_TRANSFER")
mod.object = cuerpo
mod.use_vert_data = True
mod.data_types_verts = {"VGROUP_WEIGHTS"}
mod.vert_mapping = "POLYINTERP_NEAREST"
mod.layers_vgroup_select_src = "ALL"
mod.layers_vgroup_select_dst = "NAME"
bpy.context.view_layer.objects.active = mesh
bpy.ops.object.modifier_apply(modifier="dt")
# suavizar (promedio con vecinos) y limitar a 4 influencias
import bmesh
nom = [g.name for g in mesh.vertex_groups]
idx = {g.index: g.name for g in mesh.vertex_groups}
W = []
for v in mesh.data.vertices:
    d = {}
    for ge in v.groups:
        if ge.weight > 0: d[ge.group] = ge.weight
    W.append(d)
bm = bmesh.new(); bm.from_mesh(mesh.data); bm.verts.ensure_lookup_table()
vec = [[e.other_vert(v).index for e in v.link_edges] for v in bm.verts]
bm.free()
for _ in range(5):
    N = []
    for i, d in enumerate(W):
        acc = {}
        for g, w in d.items(): acc[g] = acc.get(g, 0) + w * 2.0
        for j in vec[i]:
            for g, w in W[j].items(): acc[g] = acc.get(g, 0) + w
        t = sum(acc.values()) or 1.0
        N.append({g: w / t for g, w in acc.items()})
    W = N
# Brazos: pesos por posición a lo largo del brazo (hombro -> codo -> muñeca), para que no se deformen
nom2idx = {g.name: g.index for g in mesh.vertex_groups}
sx0 = abs((arm.matrix_world @ arm.data.bones["upperarm_l"].head_local).x)
ex0 = abs((arm.matrix_world @ arm.data.bones["lowerarm_l"].head_local).x)
az0 = (arm.matrix_world @ arm.data.bones["upperarm_l"].head_local).z
def suave(a, b, x):
    t = max(0.0, min(1.0, (x - a) / (b - a))); return t * t * (3 - 2 * t)
for i, v in enumerate(mesh.data.vertices):
    ax = abs(v.co.x)
    if ax < sx0 - 0.04 or abs(v.co.z - az0) > 0.24: continue
    lado = "_l" if v.co.x > 0 else "_r"
    w_arm = suave(sx0 - 0.03, sx0 + 0.12, ax)
    u = 1.0 - suave(ex0 - 0.07, ex0 + 0.07, ax)
    nuevo = {nom2idx["upperarm" + lado]: w_arm * u, nom2idx["lowerarm" + lado]: w_arm * (1.0 - u)}
    d = {g: w * (1.0 - w_arm) for g, w in W[i].items()}
    for g, w in nuevo.items(): d[g] = d.get(g, 0.0) + w
    W[i] = d
# Capa/manto de la espalda: que siga solo a la pelvis y la columna, nunca a los muslos (si no, se infla como un saco al sentarse)
tors = [v.co.y for v in cuerpo.data.vertices if 0.95 < v.co.z < 1.35 and abs(v.co.x) < 0.25]
y_esp = max(tors) if tors else 0.15
cadena = [("pelvis", 0.85), ("spine_01", 1.0), ("spine_02", 1.2), ("spine_03", 1.4)]
n_capa = 0
for i, v in enumerate(mesh.data.vertices):
    if v.co.y > y_esp + 0.05 and abs(v.co.x) < 0.42 and 0.10 < v.co.z < 1.6 and not (abs(v.co.x) > sx0 and abs(v.co.z - az0) < 0.24):
        d = {}
        z = v.co.z
        for k, (nm, zc_) in enumerate(cadena):
            w = max(0.0, 1.0 - abs(z - zc_) / 0.22)
            if k == 0 and z < zc_: w = 1.0
            if k == len(cadena) - 1 and z > zc_: w = 1.0
            if w > 0: d[nom2idx[nm]] = w
        t_ = sum(d.values()) or 1.0
        W[i] = {g: w / t_ for g, w in d.items()}
        n_capa += 1
# Falda de la túnica: se mueve como un tubo (pelvis + ambos muslos por igual), sin abrirse en abanico al correr ni al sentarse
n_falda = 0
for i, v in enumerate(mesh.data.vertices):
    b = suave(0.15, 0.40, v.co.z) * (1.0 - suave(0.88, 1.0, v.co.z))
    if b <= 0 or abs(v.co.x) > 0.5: continue
    nuevo = {nom2idx["pelvis"]: 0.5, nom2idx["thigh_l"]: 0.25, nom2idx["thigh_r"]: 0.25}
    d = {g: w * (1.0 - b) for g, w in W[i].items()}
    for g, w in nuevo.items(): d[g] = d.get(g, 0.0) + w * b
    W[i] = d; n_falda += 1
print("vértices de falda:", n_falda)
print("vértices de la capa de atrás (solo pelvis/columna):", n_capa, "y_espalda", y_esp)
for g in mesh.vertex_groups: g.remove(range(len(mesh.data.vertices)))
for i, d in enumerate(W):
    top = sorted(d.items(), key=lambda kv: -kv[1])[:4]
    t = sum(w for _, w in top) or 1.0
    for g, w in top: mesh.vertex_groups[g].add([i], w / t, "REPLACE")
print("grupos con pesos:", len([g for g in mesh.vertex_groups]))

# ---------- híbrido: cabeza y manos de Quaternius, resto de la imagen ----------
import bmesh
hb = arm.data.bones
zc = (arm.matrix_world @ hb["neck_01"].head_local).z - 0.03
xm = abs((arm.matrix_world @ hb["hand_l"].head_local).x) - 0.01
print("corte cuello z", zc, "corte muñeca |x|", xm)
# ¿dónde termina la manga? donde el brazo se adelgaza (antebrazo desnudo)
sx1 = abs((arm.matrix_world @ hb["upperarm_l"].head_local).x)
az1 = (arm.matrix_world @ hb["upperarm_l"].head_local).z
banda_v = [v for v in mesh.data.vertices if abs(v.co.z - az1) < 0.25 and sx1 + 0.05 < abs(v.co.x) < xm + 0.05]
cy0 = sum(v.co.y for v in banda_v) / max(1, len(banda_v))
x_manga = xm
pasos = []
xx = sx1 + 0.08
while xx < xm:
    sl = [v for v in banda_v if xx <= abs(v.co.x) < xx + 0.03]
    if sl:
        rad = max(((v.co.y - cy0) ** 2 + (v.co.z - az1) ** 2) ** 0.5 for v in sl)
        pasos.append((round(xx, 2), round(rad, 3)))
    xx += 0.03
print("radio del brazo por tramo:", pasos)
ex1 = abs((arm.matrix_world @ hb["lowerarm_l"].head_local).x)
for k, (xx, rad) in enumerate(pasos):
    if xx > sx1 + 0.12 and rad < 0.075 and all(r2 < 0.085 for _, r2 in pasos[k:]):
        x_manga = xx; break
x_manga = min(x_manga, xm)
corto = x_manga < xm - 0.03
print("manga termina en |x| =", x_manga, "corta" if corto else "larga")
# Alinear el brazo de la imagen con la línea del brazo del esqueleto en Y (si no, la manga queda delante y la mano suelta al doblar el codo)
import statistics
_bw = lambda n: (arm.matrix_world @ hb[n].head_local)
_pts = [(abs(_bw("upperarm_l").x), _bw("upperarm_l").y), (abs(_bw("lowerarm_l").x), _bw("lowerarm_l").y), (abs(_bw("hand_l").x), _bw("hand_l").y)]
def _yb(ax_):
    if ax_ <= _pts[0][0]: return _pts[0][1]
    for (xa, ya), (xb_, yb_) in zip(_pts, _pts[1:]):
        if ax_ <= xb_: return ya + (yb_ - ya) * (ax_ - xa) / max(1e-6, xb_ - xa)
    return _pts[-1][1]
_cub = {}
for v in mesh.data.vertices:
    if abs(v.co.z - az1) < 0.2 and abs(v.co.x) > 0.3:
        _cub.setdefault((v.co.x > 0, int(abs(v.co.x) / 0.03)), []).append(v.co.y)
_dy = 0
for v in mesh.data.vertices:
    ax_ = abs(v.co.x)
    if abs(v.co.z - az1) < 0.26 and ax_ > 0.3:
        l_ = _cub.get((v.co.x > 0, int(ax_ / 0.03)))
        if l_ and len(l_) > 5:
            d_ = (statistics.median(l_) - _yb(ax_)) * suave(0.3, 0.5, ax_)
            v.co.y -= d_; _dy = max(_dy, abs(d_))
print("desplazamiento Y del brazo (máx):", _dy)
# cerrar el cuello: estrechar el cuello de la imagen hasta el grosor del cuello de Quaternius (si no, queda una grieta)
def radio_y_centro(vs):
    cx = sum(v[0] for v in vs) / len(vs); cy = sum(v[1] for v in vs) / len(vs)
    return max(((v[0] - cx) ** 2 + (v[1] - cy) ** 2) ** 0.5 for v in vs), cx, cy
nq = [tuple(v.co) for v in cuerpo.data.vertices if abs(v.co.x) < 0.25 and zc - 0.02 < v.co.z < zc + 0.10]
ni = [tuple(v.co) for v in mesh.data.vertices if abs(v.co.x) < 0.25 and zc - 0.04 < v.co.z <= zc]
if nq and ni:
    rq, cqx, cqy = radio_y_centro(nq)
    ri, cix, ciy = radio_y_centro(ni)
    sc_n = min(1.0, rq / max(ri, 1e-4))
    print("cuello: radio Quaternius", rq, "radio imagen", ri, "factor", sc_n)
    banda = 0.12
    for v in mesh.data.vertices:
        if v.co.z > zc - banda and abs(v.co.x) < 0.4:
            t = min(1.0, (v.co.z - (zc - banda)) / banda)
            dx = v.co.x - cix; dy = v.co.y - ciy
            r = (dx * dx + dy * dy) ** 0.5
            fade = max(0.0, min(1.0, 1.0 - (r - ri * 1.1) / 0.15))   # solo el cuello y el cuello de la túnica
            f = 1.0 + (sc_n - 1.0) * t * t * fade
            v.co.x = cqx + (v.co.x - cix) * f + (cix - cix)
            v.co.y = cqy + (v.co.y - ciy) * f
    mesh.data.update()
# quitar de la malla de la imagen: de cuello para arriba y de las muñecas hacia afuera
bm = bmesh.new(); bm.from_mesh(mesh.data)
zcorte = zc - 0.10
z_pie = (arm.matrix_world @ hb["foot_l"].head_local).z + 0.03
print("corte de pies z <", z_pie)
borrar = [v for v in bm.verts if (v.co.z > zcorte and abs(v.co.x) < 0.11) or (v.co.z > zc + 0.09 and abs(v.co.x) < 0.30) or abs(v.co.x) > (x_manga if corto else xm) or v.co.z < z_pie]
bmesh.ops.delete(bm, geom=borrar, context="VERTS")
# tapar los bordes abiertos (cuello y muñecas) con un abanico de triángulos, para que no se vea el hueco
dl2 = bm.verts.layers.deform.verify()
capas = list(bm.loops.layers.color)
cl = bm.loops.layers.color.active or (capas[0] if capas else None)
bm.verts.ensure_lookup_table()
cen = sum((v.co for v in bm.verts), Vector()) / max(1, len(bm.verts))
bordes = [e for e in bm.edges if e.is_boundary]
ady = {}
for e in bordes:
    a_, b_ = e.verts
    ady.setdefault(a_, []).append(b_); ady.setdefault(b_, []).append(a_)
vistos = set(); comps = []
for v0 in list(ady):
    if v0 in vistos: continue
    comp = []; pila = [v0]; vistos.add(v0)
    while pila:
        x = pila.pop(); comp.append(x)
        for y in ady[x]:
            if y not in vistos: vistos.add(y); pila.append(y)
    comps.append(comp)
print("bordes abiertos:", len(comps), [len(c) for c in comps])
for comp in comps:
    if len(comp) < 6: continue
    c = sum((v.co for v in comp), Vector()) / len(comp)
    if c.z > zcorte - 0.05 and abs(c.x) < 0.1:
        c = Vector((c.x, c.y, zc + 0.02))     # cuello: el abanico sube hasta la base del cuello
    nv = bm.verts.new(c)
    acc = {}
    for v in comp:
        for g, w in v[dl2].items(): acc[g] = acc.get(g, 0.0) + w / len(comp)
    for g, w in acc.items(): nv[dl2][g] = w
    col = None
    if cl is not None:
        cs = [v.link_loops[0][cl] for v in comp if v.link_loops]
        if cs: col = [sum(q[k] for q in cs) / len(cs) for k in range(4)]
    out = (c - cen).normalized()
    ids = set(comp)
    for e in bordes:
        if e.verts[0] in ids:
            try:
                f = bm.faces.new((e.verts[0], e.verts[1], nv))
            except ValueError:
                continue
            f.normal_update()
            if f.normal.dot(out) < 0: f.normal_flip()
            if col is not None:
                for lp in f.loops: lp[cl] = col
bm.to_mesh(mesh.data); bm.free()
nombre_col = mesh.data.color_attributes.active_color.name if mesh.data.color_attributes else "Color"
print("atributo de color", nombre_col)
# quedarse con la cabeza y las manos del cuerpo de Quaternius
def es_mano(n): return n.startswith(("hand_", "index_", "middle_", "ring_", "pinky_", "thumb_"))
bm = bmesh.new(); bm.from_mesh(cuerpo.data); bm.verts.ensure_lookup_table()
nombres = {g.index: g.name for g in cuerpo.vertex_groups}
dl = bm.verts.layers.deform.active
borrar = []
for v in bm.verts:
    d = v[dl]
    if not d: borrar.append(v); continue
    g = nombres[max(d.keys(), key=lambda k: d[k])]
    ok_ = g in ("Head", "neck_01") or es_mano(g)
    if g.startswith(("foot_", "ball_")) or (g in ("calf_l", "calf_r") and v.co.z < z_pie + 0.25): ok_ = True   # pies de Quaternius
    if corto and g in ("lowerarm_l", "lowerarm_r") and abs(v.co.x) > x_manga - 0.05: ok_ = True   # antebrazo desnudo
    if not ok_: borrar.append(v)
bmesh.ops.delete(bm, geom=borrar, context="VERTS")
bm.to_mesh(cuerpo.data); bm.free()
print("vértices de Quaternius que se conservan:", len(cuerpo.data.vertices))
# color de piel en esos vértices
for ca in list(cuerpo.data.color_attributes): cuerpo.data.color_attributes.remove(ca)
ca = cuerpo.data.color_attributes.new(nombre_col, "FLOAT_COLOR", "POINT")
for i in range(len(cuerpo.data.vertices)): ca.data[i].color = (PIEL[0], PIEL[1], PIEL[2], 1.0)
cuerpo.data.color_attributes.active_color = ca
# unir a la malla de la imagen (que queda como activa para conservar su modificador)
cuerpo.parent = None
bpy.ops.object.select_all(action="DESELECT")
cuerpo.select_set(True); mesh.select_set(True)
bpy.context.view_layer.objects.active = mesh
bpy.ops.object.join()
mesh = bpy.context.view_layer.objects.active
cuerpo = None
mesh.modifiers.new("Armature", "ARMATURE").object = arm
mesh.parent = arm
mesh.matrix_parent_inverse = arm.matrix_world.inverted()

# ---------- renders de prueba ----------
carpeta = a[2] if len(a) > 2 else "renders"
os.makedirs(carpeta, exist_ok=True)
sc = bpy.context.scene
sc.render.engine = "BLENDER_WORKBENCH"
sc.display.shading.light = "STUDIO"
sc.display.shading.color_type = "VERTEX"
sc.render.resolution_x = 700; sc.render.resolution_y = 700
cam = bpy.data.objects.new("cam", bpy.data.cameras.new("cam"))
sc.collection.objects.link(cam); sc.camera = cam
cam.data.type = "ORTHO"; cam.data.ortho_scale = 2.6
def foto(nombre, lado=False):
    cam.location = Vector((4, 0.0, 0.95)) if lado else Vector((0, -4, 0.95))
    cam.rotation_euler = Euler((math.radians(90), 0, math.radians(90 if lado else 0)))
    sc.render.filepath = os.path.join(carpeta, nombre + ".png")
    bpy.ops.render.render(write_still=True)
def pose(**r):
    for pb in arm.pose.bones: pb.rotation_mode = "XYZ"; pb.rotation_euler = (0, 0, 0)
    for n, e in r.items():
        arm.pose.bones[n].rotation_euler = Euler([math.radians(x) for x in e])
    bpy.context.view_layer.update()
foto("0_reposo_f"); foto("0_reposo_l", True)
cam.data.ortho_scale = 0.6; cam.location = Vector((0, -4, 1.62)); sc.render.filepath = os.path.join(carpeta, "3_cara.png"); bpy.ops.render.render(write_still=True)
cam.location = Vector((0.7, -4, 1.4)); sc.render.filepath = os.path.join(carpeta, "3_mano.png"); bpy.ops.render.render(write_still=True)
cam.data.ortho_scale = 2.6
pose(thigh_l=(-90, 0, 0), thigh_r=(-90, 0, 0), calf_l=(90, 0, 0), calf_r=(90, 0, 0))
foto("1_sentado_l", True)
pose(spine_01=(25, 0, 0), spine_02=(15, 0, 0), upperarm_l=(0, 0, -60), upperarm_r=(0, 0, 60), lowerarm_l=(0, 0, -50))
foto("2_brazos_f"); foto("2_brazos_l", True)
pose(upperarm_l=(0, 0, -65), upperarm_r=(0, 0, 65), thigh_l=(25, 0, 0), thigh_r=(-25, 0, 0))
foto("4_camina_f"); foto("4_camina_l", True)
pose(upperarm_r=(-55, 0, 65), lowerarm_r=(0, 0, 85), upperarm_l=(0, 0, -65), spine_01=(15, 0, 0))
foto("5_martilla_f"); foto("5_martilla_l", True)
pose(upperarm_r=(0, 70, 0), lowerarm_r=(0, 0, 80))
foto("5_a_f"); foto("5_a_l", True)
pose(upperarm_r=(0, -70, 0), lowerarm_r=(0, 0, 80))
foto("5_b_f"); foto("5_b_l", True)
pose(upperarm_r=(70, 0, 0), lowerarm_r=(0, 0, 80))
foto("5_c_f"); foto("5_c_l", True)
pose()

# ---------- animaciones reales del juego (las del maniquí de Quaternius) ----------
try:
    antes_o = set(bpy.data.objects)
    bpy.ops.import_scene.gltf(filepath="assets/personajes/mannequin.glb")
    nuevos = [o for o in bpy.data.objects if o not in antes_o]
    for ac in bpy.data.actions: ac.use_fake_user = True
    for o in nuevos: bpy.data.objects.remove(o, do_unlink=True)
    nombres_ac = sorted(ac.name for ac in bpy.data.actions)
    print("ANIMACIONES:", nombres_ac)
    def usar(ac, fr):
        for pb in arm.pose.bones:
            pb.rotation_mode = "QUATERNION"; pb.rotation_quaternion = (1, 0, 0, 0); pb.location = (0, 0, 0)
        if arm.animation_data is None: arm.animation_data_create()
        arm.animation_data.action = ac
        if hasattr(arm.animation_data, "action_slot") and getattr(ac, "slots", None):
            try: arm.animation_data.action_slot = ac.slots[0]
            except Exception as e: print("slot", e)
        sc.frame_set(fr)
        bpy.context.view_layer.update()
    n_i = 0
    for clave in ("Sitting_Idle", "Sprint", "Walk", "Idle_Talking", "Jog_Fwd", "Idle", "Sitting_Exit"):
        ac = next((x for x in bpy.data.actions if x.name.startswith(clave)), None)
        if ac is None: print("sin animación", clave); continue
        lo, hi = int(ac.frame_range[0]), int(ac.frame_range[1])
        for etiqueta, fr in (("a", lo + (hi - lo) // 3), ("b", lo + 2 * (hi - lo) // 3)):
            usar(ac, fr)
            foto("A_%s_%s_f" % (clave, etiqueta)); foto("A_%s_%s_l" % (clave, etiqueta), True)
        if clave == "Sitting_Idle":
            usar(ac, lo)
            # el juego estira el brazo derecho hasta el martillo con un IK de dos huesos
            for k, d in enumerate(((-0.10, -0.35, 0.25), (-0.25, -0.45, 0.10), (0.05, -0.30, 0.35))):
                usar(ac, lo)
                hp = arm.matrix_world @ arm.pose.bones["hand_r"].head
                emp = bpy.data.objects.new("objetivo", None); sc.collection.objects.link(emp)
                emp.location = hp + Vector(d)
                pbl = arm.pose.bones["lowerarm_r"]
                ik = pbl.constraints.new("IK"); ik.target = emp; ik.chain_count = 2
                bpy.context.view_layer.update()
                _hb = arm.pose.bones["hand_r"]
                print("DBG IK", k, "objetivo", tuple(round(c,2) for c in emp.location), "codo-muneca", tuple(round(c,2) for c in (arm.matrix_world @ pbl.tail)), "mano head", tuple(round(c,2) for c in (arm.matrix_world @ _hb.head)), "padre", _hb.parent.name if _hb.parent else None)
                try:
                    dg = bpy.context.evaluated_depsgraph_get(); me_ = mesh.evaluated_get(dg).to_mesh()
                    gn = {g.index: g.name for g in mesh.vertex_groups}
                    acc = {}
                    for vi, v0 in enumerate(mesh.data.vertices):
                        if not v0.groups: continue
                        gdom = gn[max(v0.groups, key=lambda q: q.weight).group]
                        if gdom in ("upperarm_r", "lowerarm_r", "hand_r") and k == 1:
                            acc.setdefault(gdom, []).append((mesh.matrix_world @ me_.vertices[vi].co, mesh.matrix_world @ v0.co))
                    for gname, lst in acc.items():
                        n_ = len(lst); c1 = sum((a_[0] for a_ in lst), Vector()) / n_; c0 = sum((a_[1] for a_ in lst), Vector()) / n_
                        print("DBG VERTS", gname, n_, "reposo", tuple(round(c, 2) for c in c0), "tras IK", tuple(round(c, 2) for c in c1))
                    if k == 1:
                        cnt = {}
                        for vi, v0 in enumerate(mesh.data.vertices):
                            pt = mesh.matrix_world @ me_.vertices[vi].co
                            if pt.z > 1.0 and pt.x < -0.15 and pt.y < -0.2 and v0.groups:
                                gd = gn[max(v0.groups, key=lambda q: q.weight).group]
                                cnt.setdefault(gd, []).append((round(pt.x, 2), round(pt.y, 2), round(pt.z, 2), round(v0.co.x, 2)))
                        for gd, l_ in cnt.items(): print("DBG ALTO", gd, len(l_), l_[:3], "xrep min", min(q[3] for q in l_))
                except Exception as e_: print("DBG err", e_)
                foto("M_martillo%d_f" % k); foto("M_martillo%d_l" % k, True)
                pbl.constraints.remove(ik); bpy.data.objects.remove(emp, do_unlink=True)
    arm.animation_data.action = None
    for pb in arm.pose.bones:
        pb.rotation_mode = "XYZ"; pb.rotation_euler = (0, 0, 0); pb.location = (0, 0, 0)
except Exception as e:
    import traceback; traceback.print_exc()

# ---------- exportar ----------
bpy.data.objects.remove(cam, do_unlink=True)
bpy.ops.object.select_all(action="SELECT")
ok = False
for kw in ({"export_vertex_color": "ACTIVE"}, {"export_colors": True}, {}):
    try:
        bpy.ops.export_scene.gltf(filepath=a[1], export_format="GLB", export_animations=False, export_skins=True, **kw)
        ok = True; print("exportado con", kw); break
    except TypeError as e:
        print("sin", kw, e)
print("ok", ok)

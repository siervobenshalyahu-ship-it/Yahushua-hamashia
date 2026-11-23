# Uso: blender -b -P riguear_burro.py -- malla.glb salida.glb carpeta_renders
# Orienta el burro (cabeza al frente, +Y en Blender = -Z en Godot), lo aligera y le pone un esqueleto
# de cuadrúpedo con pesos por distancia a cada hueso.
import bpy, bmesh, sys, math, os
import numpy as np
from mathutils import Vector, Euler, Matrix
a = sys.argv[sys.argv.index("--") + 1:]
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath=a[0])
mesh = [o for o in bpy.data.objects if o.type == "MESH"][0]
mesh.parent = None
bpy.ops.object.select_all(action="DESELECT")
mesh.select_set(True)
bpy.context.view_layer.objects.active = mesh
bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)
print("caras antes:", len(mesh.data.polygons))
# aligerar a unas 12000 caras
objetivo = 12000
if len(mesh.data.polygons) > objetivo:
    m = mesh.modifiers.new("dec", "DECIMATE")
    m.ratio = objetivo / len(mesh.data.polygons)
    bpy.ops.object.modifier_apply(modifier="dec")
print("caras:", len(mesh.data.polygons))


def coords():
    return np.array([v.co[:] for v in mesh.data.vertices], dtype=np.float64)


# ---- orientar: eje largo -> Y, cabeza (extremo más alto) -> +Y
co = coords()
xy = co[:, :2] - co[:, :2].mean(axis=0)
w, vec = np.linalg.eigh(np.cov(xy.T))
e1 = vec[:, np.argmax(w)]
phi = math.atan2(e1[1], e1[0])
mesh.data.transform(Matrix.Rotation(math.pi / 2 - phi, 4, "Z"))
co = coords()
y0, y1 = co[:, 1].min(), co[:, 1].max()
L = y1 - y0
t = (co[:, 1] - y0) / L
alto_frente = co[t > 0.85, 2].max()
alto_atras = co[t < 0.15, 2].max()
if alto_atras > alto_frente:
    mesh.data.transform(Matrix.Rotation(math.pi, 4, "Z"))
    co = coords()
# al suelo y centrado en x
mesh.data.transform(Matrix.Translation((-(co[:, 0].max() + co[:, 0].min()) / 2, 0, -co[:, 2].min())))
mesh.data.update()
co = coords()
y0, y1 = co[:, 1].min(), co[:, 1].max()
L = y1 - y0
H = co[:, 2].max()
print("largo", L, "alto", H, "ancho", co[:, 0].max() - co[:, 0].min())

# ---- patas: dos grupos por y (traseras / delanteras) y lado por x
bajo = co[co[:, 2] < 0.2 * H]
yr, yf = y0 + 0.2 * L, y0 + 0.65 * L
for _ in range(12):
    g1 = bajo[np.abs(bajo[:, 1] - yr) < np.abs(bajo[:, 1] - yf)]
    g2 = bajo[np.abs(bajo[:, 1] - yr) >= np.abs(bajo[:, 1] - yf)]
    if len(g1): yr = g1[:, 1].mean()
    if len(g2): yf = g2[:, 1].mean()
print("patas y:", yr, yf)
ancho_pata = {}
for nom, yy in (("t", yr), ("d", yf)):
    cerca = bajo[np.abs(bajo[:, 1] - yy) < 0.08 * L]
    xl = cerca[cerca[:, 0] < 0][:, 0]
    xr = cerca[cerca[:, 0] >= 0][:, 0]
    ancho_pata[nom] = (xl.mean() if len(xl) else -0.1, xr.mean() if len(xr) else 0.1)
print("patas x:", ancho_pata)
# altura del lomo en el medio del cuerpo
medio = co[(co[:, 1] > yr) & (co[:, 1] < yf)]
Hb = medio[:, 2].max()
print("lomo", Hb)

# ---- esqueleto
bpy.ops.object.armature_add(enter_editmode=True, location=(0, 0, 0))
arm = bpy.context.object
arm.name = "Burro"
ed = arm.data.edit_bones
for b in list(ed): ed.remove(b)
HUESOS = {}


def hueso(nombre, cabeza, cola, padre=None):
    b = ed.new(nombre)
    b.head = Vector(cabeza)
    b.tail = Vector(cola)
    if padre: b.parent = ed[padre]
    HUESOS[nombre] = (np.array(cabeza), np.array(cola))
    return b


cab_base = (0, y1 - 0.2 * L, 0.86 * H)
hueso("raiz", (0, (yr + yf) / 2, 0.3 * Hb), (0, (yr + yf) / 2, 0.45 * Hb))
hueso("cadera", (0, yr - 0.06 * L, 0.93 * Hb), (0, (yr + yf) / 2, 0.97 * Hb), "raiz")
hueso("pecho", (0, (yr + yf) / 2, 0.97 * Hb), (0, yf, 0.97 * Hb), "cadera")
hueso("cuello", (0, yf, 0.97 * Hb), cab_base, "pecho")
hueso("cabeza", cab_base, (0, y1 - 0.02 * L, 0.66 * H), "cuello")
for lado, sx in (("i", -1), ("d", 1)):
    hueso("oreja_" + lado, (sx * 0.03 * L, y1 - 0.22 * L, 0.92 * H), (sx * 0.05 * L, y1 - 0.24 * L, H), "cabeza")
hueso("cola", (0, y0 + 0.02 * L, 0.9 * Hb), (0, y0 - 0.0 * L, 0.4 * Hb), "cadera")
for nom, yy, pad in (("t", yr, "cadera"), ("d", yf, "pecho")):
    for lado, xx in zip(("i", "d"), ancho_pata[nom]):
        p = "pata_%s%s" % (nom, lado)
        hueso(p + "_1", (xx, yy, 0.62 * Hb), (xx, yy, 0.32 * Hb), pad)
        hueso(p + "_2", (xx, yy, 0.32 * Hb), (xx, yy, 0.1 * Hb), p + "_1")
        hueso(p + "_3", (xx, yy, 0.1 * Hb), (xx, yy, 0.0), p + "_2")
bpy.ops.object.mode_set(mode="OBJECT")

# ---- pesos por distancia a los huesos
nombres = [n for n in HUESOS if n != "raiz"]
d = np.zeros((len(co), len(nombres)))
for j, n in enumerate(nombres):
    p, q = HUESOS[n]
    pq = q - p
    tt = np.clip(((co - p) @ pq) / (pq @ pq), 0.0, 1.0)
    d[:, j] = np.linalg.norm(co - (p + tt[:, None] * pq), axis=1)
K = 3
idx = np.argsort(d, axis=1)[:, :K]
bm = bmesh.new()
bm.from_mesh(mesh.data)
dl = bm.verts.layers.deform.verify()
grupos = {n: mesh.vertex_groups.new(name=n) for n in HUESOS}
bm.verts.ensure_lookup_table()
for i, v in enumerate(bm.verts):
    ws = [(nombres[j], 1.0 / (d[i, j] + 0.015) ** 4) for j in idx[i]]
    tot = sum(x[1] for x in ws)
    for n, wv in ws:
        v[dl][grupos[n].index] = wv / tot
bm.to_mesh(mesh.data)
bm.free()
mesh.modifiers.new("Armature", "ARMATURE").object = arm
mesh.parent = arm

# ---- renders de prueba
carpeta = a[2] if len(a) > 2 else "renders"
os.makedirs(carpeta, exist_ok=True)
sc = bpy.context.scene
sc.render.engine = "BLENDER_WORKBENCH"
sc.display.shading.light = "STUDIO"
sc.display.shading.color_type = "VERTEX"
sc.render.resolution_x = 700
sc.render.resolution_y = 700
cam = bpy.data.objects.new("cam", bpy.data.cameras.new("cam"))
sc.collection.objects.link(cam)
sc.camera = cam
cam.data.type = "ORTHO"
cam.data.ortho_scale = max(L, H) * 1.35


def foto(nombre, vista):
    ym = (y0 + y1) / 2
    if vista == "lado":
        cam.location = Vector((5, ym, H / 2)); cam.rotation_euler = Euler((math.radians(90), 0, math.radians(90)))
    elif vista == "frente":
        cam.location = Vector((0, y1 + 5, H / 2)); cam.rotation_euler = Euler((math.radians(90), 0, math.radians(180)))
    else:
        cam.location = Vector((3.5, ym + 3.5, H * 0.8)); cam.rotation_euler = Euler((math.radians(70), 0, math.radians(135)))
    sc.render.filepath = os.path.join(carpeta, nombre + ".png")
    bpy.ops.render.render(write_still=True)


def pose(**r):
    for pb in arm.pose.bones:
        pb.rotation_mode = "XYZ"; pb.rotation_euler = (0, 0, 0)
    for n, e in r.items():
        arm.pose.bones[n].rotation_euler = Euler([math.radians(x) for x in e])
    bpy.context.view_layer.update()


try:
    bpy.context.view_layer.objects.active = arm
    pose()
    foto("B_reposo_lado", "lado"); foto("B_reposo_34", "tres"); foto("B_reposo_frente", "frente")
    pose(cuello=(35, 0, 0), pata_di_1=(-35, 0, 0), pata_ti_1=(30, 0, 0), cola=(0, 0, 40), oreja_d=(0, 0, 35))
    foto("B_pose_lado", "lado"); foto("B_pose_34", "tres")
    pose(cuello=(-35, 0, 0), pata_dd_1=(-35, 0, 0), pata_td_1=(30, 0, 0))
    foto("B_pose2_lado", "lado")
    pose()
except Exception:
    import traceback; traceback.print_exc()

# ---- exportar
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

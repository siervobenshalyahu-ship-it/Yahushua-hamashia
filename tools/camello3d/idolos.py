# Ídolos de piedra de Mitsráyim: estatuas faceteadas con tocado, barba, base con jeroglíficos.
# Uso: blender -b -P idolos.py -- carpeta_glb carpeta_vistas
import bpy, bmesh, math, random, sys, os
from mathutils import Vector
sal, vis = sys.argv[sys.argv.index('--') + 1:]
os.makedirs(sal, exist_ok=True); os.makedirs(vis, exist_ok=True)

def lin(h):
    r = [int(h[i:i+2], 16) / 255 for i in (0, 2, 4)]
    return [x / 12.92 if x < .04045 else ((x + .055) / 1.055) ** 2.4 for x in r]

MATS = {}
def mat(h):
    if h not in MATS:
        m = bpy.data.materials.new('c_' + h); m.use_nodes = True
        b = m.node_tree.nodes['Principled BSDF']
        b.inputs['Base Color'].default_value = (*lin(h), 1); b.inputs['Roughness'].default_value = .95
        m.use_backface_culling = False
        MATS[h] = m
    return MATS[h]

class Pieza:
    def __init__(self):
        self.bm = bmesh.new(); self.cols = {}
    def tubo(self, pts, radios, color, n=8, jit=.06):
        """Tubo que pasa por los puntos pts con radios (a, b) en cada uno; color: hex, lista o función(centro)."""
        filas = []
        pts = [Vector(p) for p in pts]
        for i, c in enumerate(pts):
            d = (pts[min(i + 1, len(pts) - 1)] - pts[max(i - 1, 0)]).normalized()
            up = Vector((0, 0, 1)) if abs(d.z) < .9 else Vector((1, 0, 0))
            u = d.cross(up).normalized(); w = d.cross(u).normalized()
            ra, rb = radios[i]
            f = []
            for k in range(n):
                a = 2 * math.pi * (k + .5) / n
                j = Vector([random.uniform(-jit, jit) * min(ra, rb) for _ in range(3)])
                f.append(self.bm.verts.new(c + u * math.cos(a) * ra + w * math.sin(a) * rb + j))
            filas.append(f)
        caras = []
        for a, b in zip(filas, filas[1:]):
            for k in range(n):
                q = [a[k], a[(k+1) % n], b[(k+1) % n], b[k]]
                if random.random() < .5: q = q[1:] + q[:1]
                caras.append(self.bm.faces.new(q[:3])); caras.append(self.bm.faces.new([q[0], q[2], q[3]]))
        caras.append(self.bm.faces.new(filas[0])); caras.append(self.bm.faces.new(filas[-1][::-1]))
        for f in caras:
            if callable(color): self.cols[f] = color(f.calc_center_median())
            elif isinstance(color, str): self.cols[f] = color
            else: self.cols[f] = random.choice(color)
    def cara(self, pts, h):
        f = self.bm.faces.new([self.bm.verts.new(p) for p in pts]); self.cols[f] = h
    def caja(self, c, s, color, arriba=1.0, jit=.012):
        """Prisma: centro c, tamaño s=(ancho, fondo, alto); la cara de arriba se escala por 'arriba' (tronco de pirámide)."""
        cx, cy, cz = c; sx, sy, sz = s[0] / 2, s[1] / 2, s[2] / 2
        v = []
        for k, (dx, dy) in enumerate(((-1, -1), (1, -1), (1, 1), (-1, 1))):
            v.append(self.bm.verts.new((cx + dx * sx + random.uniform(-jit, jit), cy + dy * sy + random.uniform(-jit, jit), cz - sz)))
        for k, (dx, dy) in enumerate(((-1, -1), (1, -1), (1, 1), (-1, 1))):
            v.append(self.bm.verts.new((cx + dx * sx * arriba + random.uniform(-jit, jit), cy + dy * sy * arriba + random.uniform(-jit, jit), cz + sz)))
        for q in ((0, 3, 2, 1), (4, 5, 6, 7), (0, 1, 5, 4), (1, 2, 6, 5), (2, 3, 7, 6), (3, 0, 4, 7)):
            f = self.bm.faces.new([v[i] for i in q])
            self.cols[f] = color if isinstance(color, str) else random.choice(color)


    def objeto(self, nombre, raiz):
        me = bpy.data.meshes.new(nombre)
        orden = []
        for f, h in self.cols.items():
            if h not in orden: orden.append(h)
            f.material_index = orden.index(h); f.smooth = False
        bmesh.ops.recalc_face_normals(self.bm, faces=self.bm.faces[:])
        self.bm.to_mesh(me); self.bm.free()
        for h in orden: me.materials.append(mat(h))
        o = bpy.data.objects.new(nombre, me); bpy.context.collection.objects.link(o)
        o.parent = raiz
        return o


def idolo(v):
    raiz = bpy.data.objects.new('idolo', None); bpy.context.collection.objects.link(raiz)
    P, P2, NA, OS = v['piedra'], v['piedra2'], v['naranja'], v['oscuro']
    p = Pieza()
    # Base con friso de jeroglíficos al frente (-Y)
    p.caja((0, 0, .18), (1.7, 1.1, .36), P2, .97)
    for i in range(9):
        x = -.68 + i * .17
        p.caja((x, -.56, .2), (.09, .03, .2 + (i % 3) * .03), OS, 1.0, .004)
        p.caja((x, -.56, .3), (.12, .03, .03), NA, 1.0, .004)
    # Falda y piernas (bloque que se ensancha abajo)
    p.caja((0, 0, .9), (.95, .62, 1.05), P, .86)
    p.caja((0, -.32, 1.0), (.26, .05, .8), NA if v['faja'] else P, 1.0, .004)   # banda central
    # Cinturón y torso
    p.caja((0, 0, 1.5), (1.0, .62, .18), NA, 1.0)
    p.caja((0, 0, 1.95), (1.0, .56, .75), P, 1.12)
    # Hombros achaflanados y brazos
    for l in (-1, 1):
        p.caja((l * .62, 0, 2.12), (.34, .5, .46), P2, .85)
        if v['brazos'] == 'cruzados':
            p.caja((l * .62, -.05, 1.8), (.3, .4, .5), P, .95)
        else:
            p.caja((l * .62, -.06, 1.78), (.3, .42, .5), P, .95)
        p.caja((l * .62, -.04, 1.98), (.37, .54, .1), NA, 1.0, .004)   # brazalete
    if v['brazos'] == 'cruzados':
        p.caja((-.18, -.36, 1.88), (.7, .2, .22), P2, .95); p.caja((.18, -.4, 1.76), (.7, .2, .22), P2, .95)
        p.caja((-.46, -.38, 1.88), (.28, .22, .26), P, .9); p.caja((.46, -.42, 1.76), (.28, .22, .26), P, .9)
    else:
        for l in (-1, 1):   # manos abiertas hacia adelante, apoyadas en las rodillas
            p.caja((l * .55, -.34, 1.62), (.28, .5, .2), P2, .95)
            for d in range(4):
                p.caja((l * (.45 + d * .07), -.62, 1.6), (.055, .22, .12), P, .9, .004)
    # Cuello, cabeza, rostro
    p.caja((0, 0, 2.5), (.36, .36, .2), P2, 1.0)
    p.caja((0, -.02, 2.82), (.56, .5, .55), P2, .9)
    p.caja((0, -.3, 2.8), (.12, .1, .26), P2, .5, .006)                      # nariz
    for l in (-1, 1):
        p.caja((l * .14, -.29, 2.9), (.19, .04, .05), OS, 1.0, .004)          # ojos
        p.caja((l * .14, -.285, 2.96), (.22, .03, .03), P, 1.0, .004)         # cejas
        p.caja((l * .31, 0, 2.82), (.06, .12, .2), P2, 1.0, .006)             # orejas
    p.caja((0, -.3, 2.64), (.2, .03, .03), OS, 1.0, .004)                       # boca
    if v['barba']:
        for i in range(5):
            p.caja((0, -.31, 2.6 - i * .05), (.2 - i * .01, .06, .045), P, 1.0, .004)
    else:
        p.caja((0, -.33, 2.5), (.1, .1, .26), P, .8)
    # Nemes: lados con rayas y respaldo
    for l in (-1, 1):
        for i in range(7):
            p.caja((l * .34, -.06 - i * .004, 2.98 - i * .075), (.2, .34, .05), P if i % 2 == 0 else P2, 1.0, .004)
        for i in range(6):
            p.caja((l * .3, -.14, 2.38 - i * .06), (.22 - i * .004, .08, .045), NA if i % 2 == 0 else P, 1.0, .004)
    p.caja((0, .22, 2.8), (.8, .14, .72), P2, 1.0)
    # Corona escalonada con banda y plaqueta de uraeus
    p.caja((0, -.02, 3.22), (.66, .56, .12), NA, 1.0)
    p.caja((0, -.02, 3.5), (.62, .52, .44), P, .82)
    p.caja((0, -.02, 3.78), (.46, .42, .14), P2, .8)
    p.caja((0, -.29, 3.24), (.12, .04, .2), NA, .8, .004)
    if v['cuernos']:
        for l in (-1, 1):
            pts = [(l * .34, 0, 3.3), (l * .52, 0, 3.4), (l * .66, 0, 3.62), (l * .6, 0, 3.88)]
            p.tubo(pts, [(.1, .1), (.085, .085), (.06, .06), (.012, .012)], [NA, P2], 5, .03)
    p.objeto('idolo', raiz)
    return raiz

IDOLOS = [
    dict(piedra=['9c9a94', 'a8a59d', '8f8d87'], piedra2=['b3b0a6', 'c0bcb0'], naranja=['b9763f', 'c98a4b'], oscuro=['3b3732'], faja=False, brazos='abiertos', barba=True, cuernos=True),
    dict(piedra=['d9c49c', 'e2cda6', 'cdb88f'], piedra2=['e7d5b0', 'f0e0bc'], naranja=['d4892c', 'e49d3c'], oscuro=['4a3a28'], faja=True, brazos='cruzados', barba=False, cuernos=False),
    dict(piedra=['d8d4c6', 'e0dccf', 'cfcabb'], piedra2=['eae6d8', 'f2eee2'], naranja=['c9b98f', 'd8c9a0'], oscuro=['5a5448'], faja=False, brazos='abiertos', barba=True, cuernos=False),
]

def guardar(nombre, v):
    bpy.ops.wm.read_factory_settings(use_empty=True); MATS.clear(); random.seed(7)
    idolo(v)
    bpy.ops.export_scene.gltf(filepath=f'{sal}/{nombre}.glb', export_format='GLB')
    sc = bpy.context.scene
    suelo = bpy.data.meshes.new('suelo')
    bm = bmesh.new(); bmesh.ops.create_grid(bm, x_segments=1, y_segments=1, size=5); bm.to_mesh(suelo); bm.free()
    so = bpy.data.objects.new('suelo', suelo); sc.collection.objects.link(so); so.location = (0, 0, -.005)
    so.data.materials.append(mat('c9a96a'))
    cam = bpy.data.objects.new('cam', bpy.data.cameras.new('cam')); sc.collection.objects.link(cam); sc.camera = cam
    cam.location = Vector((-2.4, -5.2, 2.6))
    cam.rotation_euler = (Vector((0, 0, 1.9)) - cam.location).to_track_quat('-Z', 'Y').to_euler()
    sol = bpy.data.objects.new('sol', bpy.data.lights.new('sol', 'SUN')); sc.collection.objects.link(sol)
    sol.data.energy = 3.2; sol.rotation_euler = (.9, -.3, -.5)
    sc.world = bpy.data.worlds.new('w'); sc.world.use_nodes = True
    sc.world.node_tree.nodes['Background'].inputs[0].default_value = (.7, .78, .9, 1)
    sc.view_settings.view_transform = 'Standard'
    sc.render.engine = 'CYCLES'; sc.cycles.samples = 16; sc.cycles.use_denoising = False
    sc.render.resolution_x, sc.render.resolution_y = 480, 560
    sc.render.filepath = f'{vis}/{nombre}.png'; bpy.ops.render.render(write_still=True)

for i, v in enumerate(IDOLOS):
    guardar(f'idolo{i+1}', v)

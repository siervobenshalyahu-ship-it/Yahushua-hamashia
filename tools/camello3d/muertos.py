# Animales muertos en el desierto (vaca flaca como la de la foto, burro y oveja), de papel facetado.
# Cuerpo tumbado de lado, costillas marcadas, huesos de la cadera salidos, patas estiradas y cabeza en el suelo.
# Uso: blender -b -P muertos.py -- carpeta_glb carpeta_vistas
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

def cadaver(v):
    """Animal tumbado de lado, mirando a +Y (en Godot, hacia -Z). v: colores y proporciones."""
    raiz = bpy.data.objects.new('muerto', None); bpy.context.collection.objects.link(raiz)
    s = v['escala']; piel, sombra, hueso, osc = v['piel'], v['sombra'], v['hueso'], v['oscuro']
    L = v['largo']; H = v['alto']
    y0, y1 = -L * .5, L * .5
    def forma(t):
        return math.sin(math.pi * min(max(t * .8 + .1, 0), 1))
    def semiancho(t): return H * (.42 + .22 * forma(t))
    def semialto(t): return H * (.34 + .2 * forma(t))
    def zc(t): return semialto(t) * .92
    def tope(t): return zc(t) + semialto(t)
    # Tronco: barril flaco, con costillas marcadas (anillos que se alternan) y flancos hundidos
    p = Pieza()
    pts, rad = [], []
    n_r = 34
    for i in range(n_r + 1):
        t = i / n_r
        r = 1.0
        if .2 < t < .82:
            r = 1.0 + (.07 if i % 2 == 0 else -.05)
        elif t > .82:
            r = 1.0 - (t - .82) * .5
        pts.append((0, y0 + L * t, zc(t))); rad.append((semiancho(t) * r, semialto(t) * r))
    def ccuerpo(c):
        t = (c.y - y0) / L
        costilla = .2 < t < .82
        if costilla and math.sin(t * n_r * math.pi) < -.1: return random.choice(sombra)
        return random.choice(piel)
    p.tubo(pts, rad, ccuerpo, 12, .03)
    p.objeto('cuerpo', raiz)
    # Costillas de hueso asomando por el costado de arriba
    p = Pieza()
    for i in range(8):
        t = .26 + i * .075
        y = y0 + L * t
        arco = []
        for k in range(7):
            ang = -.2 + k * .2
            arco.append((math.sin(ang) * semiancho(t) * 1.02, y, zc(t) + math.cos(ang) * semialto(t) * 1.02))
        p.tubo(arco, [(.02 * s, .02 * s)] * 7, hueso, 5, .02)
    # Columna marcada y huesos de la cadera y del hombro que sobresalen
    p.tubo([(0, y0 + L * t_, tope(t_) + .03) for t_ in (.06, .25, .5, .75, .92)], [(.035 * s, .03 * s)] * 5, hueso, 6, .05)
    for lado in (-1, 1):
        th = .12
        p.tubo([(lado * semiancho(th) * .5, y0 + L * th, tope(th) - .02), (lado * semiancho(th) * .62, y0 + L * th, tope(th) + .14 * s)], [(.07 * s, .06 * s), (.03 * s, .03 * s)], hueso, 6, .08)
        th = .7
        p.tubo([(lado * semiancho(th) * .35, y0 + L * th, tope(th) - .02), (lado * semiancho(th) * .4, y0 + L * th, tope(th) + .1 * s)], [(.06 * s, .05 * s), (.03 * s, .03 * s)], hueso, 6, .08)
    p.objeto('huesos', raiz)
    # Cuello estirado y cabeza apoyada en el suelo
    p = Pieza()
    base = (0, y1 - L * .02, zc(.98) + .02)
    cuello = [base, (H * .12, y1 + L * .1, H * .34), (H * .28, y1 + L * .22, H * .22), (H * .38, y1 + L * .33, H * .17)]
    p.tubo(cuello, [(H * .26, H * .24), (H * .2, H * .19), (H * .17, H * .15), (H * .16, H * .14)], piel, 10, .04)
    p.objeto('cuello', raiz)
    p = Pieza()
    cx, cy = H * .38, y1 + L * .33
    p.tubo([(cx, cy, H * .17), (cx + H * .08, cy + H * .35, H * .15), (cx + H * .12, cy + H * .75, H * .1), (cx + H * .13, cy + H * .98, H * .07)],
           [(H * .2, H * .2), (H * .17, H * .17), (H * .11, H * .1), (H * .08, H * .06)], lambda c: random.choice(piel + (hueso if c.y > cy + H * .45 else [])), 10, .04)
    p.objeto('cabeza', raiz)
    p = Pieza()
    for lado in (-1, 1):
        ex = cx + lado * H * .19
        p.cara([(ex, cy + H * .16, H * .27), (ex + lado * .02, cy + H * .26, H * .24), (ex, cy + H * .3, H * .28)], osc[0])   # cuenca del ojo
        p.cara([(cx + lado * H * .15, cy - H * .08, H * .27), (cx + lado * H * .5, cy - H * .2, H * .18), (cx + lado * H * .16, cy - H * .2, H * .18)], sombra[0])   # oreja caída
        if v['cuernos']:
            p.tubo([(cx + lado * H * .14, cy + H * .0, H * .3), (cx + lado * H * .3, cy - H * .08, H * .4), (cx + lado * H * .4, cy + H * .08, H * .58)],
                   [(H * .055, H * .055), (H * .035, H * .035), (H * .008, H * .008)], hueso, 6, .05)
    p.objeto('detalles_cabeza', raiz)
    # Patas rígidas estiradas: las de adelante hacia la cabeza y las de atrás hacia la cola, con la pezuña oscura
    p = Pieza()
    for (t_, d) in ((.8, 1), (.16, -1)):
        yy = y0 + L * t_
        for lado in (-1, 1):
            hombro = (lado * semiancho(t_) * .55, yy, zc(t_) + semialto(t_) * .55)
            rodilla = (lado * (semiancho(t_) * .9 + H * .15), yy + d * H * .55, H * (.42 if lado > 0 else .22))
            casco = (lado * (semiancho(t_) * 1.0 + H * .3), yy + d * H * 1.2, H * (.3 if lado > 0 else .1))
            p.tubo([hombro, rodilla, casco], [(H * .13, H * .13), (H * .075, H * .075), (H * .06, H * .06)], sombra + piel, 8, .05)
            p.tubo([casco, (casco[0] + lado * H * .03, casco[1] + d * H * .17, casco[2] - H * .03)], [(H * .075, H * .06), (H * .06, H * .04)], osc, 6, .05)
    p.objeto('patas', raiz)
    # Cola larga sobre el suelo con borla
    p = Pieza()
    p.tubo([(0, y0 + L * .02, tope(.02) - .05), (-H * .12, y0 - L * .1, H * .3), (-H * .4, y0 - L * .22, H * .06), (-H * .6, y0 - L * .3, H * .04)],
           [(H * .05, H * .05), (H * .04, H * .04), (H * .035, H * .035), (H * .1, H * .06)], [osc[0]] + sombra, 6)
    p.objeto('cola', raiz)
    # Mancha oscura de tierra revuelta bajo el cuerpo
    p = Pieza()
    ncirc = 10
    pts = [Vector((math.cos(a) * L * .8 * random.uniform(.85, 1.1), math.sin(a) * L * .6 * random.uniform(.85, 1.1), .012)) for a in [2 * math.pi * k / ncirc for k in range(ncirc)]]
    p.cara(pts, '5b4a3a')
    p.objeto('mancha', raiz)
    return raiz

ANIMALES = {
    'muerto_vaca1': dict(escala=1.0, largo=1.9, alto=.62, cuernos=True, piel=['d8d0bf', 'cfc5b1', 'e2dac8'], sombra=['a89d89', '8f8574'], hueso=['efe9da', 'ddd5c0'], oscuro=['2a211a', '3d3028']),
    'muerto_vaca2': dict(escala=1.0, largo=1.8, alto=.6, cuernos=False, piel=['b79a74', 'a8896a', 'c4a984'], sombra=['7d6648', '6b563d'], hueso=['e8e0cc', 'd6ccb4'], oscuro=['2a1f17', '40322a']),
    'muerto_burro': dict(escala=.75, largo=1.4, alto=.5, cuernos=False, piel=['9a948a', '8d877d', 'aaa497'], sombra=['6e695f', '5b574f'], hueso=['e6dfcf', 'd5ccb8'], oscuro=['1f1a16', '32291f']),
    'muerto_oveja': dict(escala=.5, largo=1.0, alto=.38, cuernos=True, piel=['e6e0d2', 'd9d2c0', 'cfc7b3'], sombra=['aaa28e', '8e866f'], hueso=['f0ead9', 'dcd3bc'], oscuro=['2b221c', '3f332a']),
}

def guardar(nombre, v):
    bpy.ops.wm.read_factory_settings(use_empty=True); MATS.clear(); random.seed(5)
    cadaver(v)
    bpy.ops.export_scene.gltf(filepath=f'{sal}/{nombre}.glb', export_format='GLB')
    sc = bpy.context.scene
    suelo = bpy.data.meshes.new('suelo')
    bm = bmesh.new(); bmesh.ops.create_grid(bm, x_segments=1, y_segments=1, size=6); bm.to_mesh(suelo); bm.free()
    so = bpy.data.objects.new('suelo', suelo); sc.collection.objects.link(so); so.location = (0, 0, -.005)
    so.data.materials.append(mat('8f7a5c'))
    cam = bpy.data.objects.new('cam', bpy.data.cameras.new('cam')); sc.collection.objects.link(cam); sc.camera = cam
    cam.location = Vector((-2.6, -3.0, 1.9)) * (v['largo'] / 1.9 + .3)
    cam.rotation_euler = (Vector((0, .3, .2)) - cam.location).to_track_quat('-Z', 'Y').to_euler()
    sol = bpy.data.objects.new('sol', bpy.data.lights.new('sol', 'SUN')); sc.collection.objects.link(sol)
    sol.data.energy = 3; sol.rotation_euler = (.7, -.4, .3)
    sc.world = bpy.data.worlds.new('w'); sc.world.use_nodes = True
    sc.world.node_tree.nodes['Background'].inputs[0].default_value = (.75, .78, .82, 1)
    sc.view_settings.view_transform = 'Standard'
    sc.render.engine = 'CYCLES'; sc.cycles.samples = 16; sc.cycles.use_denoising = False
    sc.render.resolution_x, sc.render.resolution_y = 560, 400
    sc.render.filepath = f'{vis}/{nombre}.png'; bpy.ops.render.render(write_still=True)

for nombre, v in ANIMALES.items():
    guardar(nombre, v)

# Escenario: olivo, higuera, pozos y templos faceteados.
# Uso: blender -b -P escenario.py -- carpeta_glb carpeta_vistas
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


# ---------- piezas nuevas ----------
def _rj(j): return random.uniform(-j, j)

def _quads(p, v, color):
    for q in ((0, 3, 2, 1), (4, 5, 6, 7), (0, 1, 5, 4), (1, 2, 6, 5), (2, 3, 7, 6), (3, 0, 4, 7)):
        f = p.bm.faces.new([v[i] for i in q]); p.cols[f] = color if isinstance(color, str) else random.choice(color)

def caja8(self, pts, color):
    _quads(self, [self.bm.verts.new(q) for q in pts], color)

def bloque(self, a, da, r0, r1, z0, z1, color, jit=.025):
    a0, a1 = a - da / 2, a + da / 2
    def V(r, ang, z): return self.bm.verts.new((math.cos(ang) * r + _rj(jit), math.sin(ang) * r + _rj(jit), z + _rj(jit)))
    v = [V(r0, a0, z0), V(r1, a0, z0), V(r1, a1, z0), V(r0, a1, z0), V(r0, a0, z1), V(r1, a0, z1), V(r1, a1, z1), V(r0, a1, z1)]
    _quads(self, v, color)

def disco(self, c, r, color, n=14, jit=.02):
    vs = [self.bm.verts.new((c[0] + math.cos(2 * math.pi * k / n) * r, c[1] + math.sin(2 * math.pi * k / n) * r, c[2] + _rj(jit))) for k in range(n)]
    f = self.bm.faces.new(vs); self.cols[f] = color if isinstance(color, str) else random.choice(color)

def esfera(self, c, r, color, esc=(1, 1, 1), jit=.1, sub=1):
    try: g = bmesh.ops.create_icosphere(self.bm, subdivisions=sub, radius=1.0)
    except TypeError: g = bmesh.ops.create_icosphere(self.bm, subdivisions=sub, diameter=1.0)
    fs = set()
    for v in g['verts']:
        co = v.co.normalized() * (1 + _rj(jit))
        v.co = Vector((c[0] + co.x * r * esc[0], c[1] + co.y * r * esc[1], c[2] + co.z * r * esc[2]))
        fs.update(v.link_faces)
    for f in fs: self.cols[f] = color if isinstance(color, str) else random.choice(color)

def tri_prisma(self, pts, y0, y1, color):
    a = [self.bm.verts.new((x, y0, z)) for x, z in pts]; b = [self.bm.verts.new((x, y1, z)) for x, z in pts]
    fs = [self.bm.faces.new(a), self.bm.faces.new(b[::-1])]
    n = len(pts)
    for k in range(n): fs.append(self.bm.faces.new([a[k], a[(k + 1) % n], b[(k + 1) % n], b[k]]))
    for f in fs: self.cols[f] = color if isinstance(color, str) else random.choice(color)

def hoja(self, base, d, largo, ancho, color):
    d = Vector(d).normalized(); up = Vector((0, 0, 1)) if abs(d.z) < .9 else Vector((1, 0, 0))
    u = d.cross(up).normalized(); n = u.cross(d).normalized()
    b = Vector(base); m = b + d * largo * .45; t = b + d * largo + Vector((0, 0, -largo * .12))
    m1 = m + u * ancho + n * ancho * .25; m2 = m - u * ancho + n * ancho * .25
    self.cara([b, m1, t], color); self.cara([b, t, m2], color)

def hoja_higo(self, base, d, s, color):
    d = Vector(d).normalized(); up = Vector((0, 0, 1)) if abs(d.z) < .9 else Vector((1, 0, 0))
    u = d.cross(up).normalized()
    b = Vector(base); pts = []
    for ang, rr in ((-85, .45), (-62, .85), (-40, .5), (-20, 1.0), (0, .55), (20, 1.05), (40, .5), (62, .85), (85, .45)):
        a = math.radians(ang)
        pts.append(b + d * math.cos(a) * rr * s + u * math.sin(a) * rr * s + Vector((0, 0, -.18 * rr * s)))
    for k in range(len(pts) - 1): self.cara([b, pts[k], pts[k + 1]], color)

for _f in (caja8, bloque, disco, esfera, tri_prisma, hoja, hoja_higo): setattr(Pieza, _f.__name__, _f)

# ---------- árboles ----------
def tronco(p, H, giro, r0, colores, fase):
    pts, rad = [], []
    for i in range(7):
        t = i / 6; a = fase + t * giro
        pts.append((math.cos(a) * .22 * t, math.sin(a) * .22 * t, H * t)); r = r0 * (1 - .5 * t) * (1 + .35 * max(0, .25 - t) * 4); rad.append((r, r * .9))
    p.tubo(pts, rad, colores, 7, .12)
    for k in range(4):
        a = fase + k * 1.6 + _rj(.3)
        p.tubo([(math.cos(a) * .15, math.sin(a) * .15, .7), (math.cos(a) * .55, math.sin(a) * .55, .22), (math.cos(a) * 1.0, math.sin(a) * 1.0, 0)], [(.2, .2), (.16, .14), (.05, .05)], colores, 5, .1)
    return Vector(pts[-1])

def rama(p, ini, ang, largo, alto, r, colores):
    d = Vector((math.cos(ang), math.sin(ang), 0))
    pts = [ini, ini + d * largo * .4 + Vector((0, 0, alto * .5)), ini + d * largo * .8 + Vector((0, 0, alto * .85)), ini + d * largo + Vector((0, 0, alto))]
    p.tubo([tuple(x) for x in pts], [(r, r), (r * .75, r * .75), (r * .5, r * .5), (r * .15, r * .15)], colores, 5, .12)
    return pts[-1]

def olivo(v):
    """Olivo antiguo de tronco retorcido y hueco, raíces anchas, dos ramas maestras y ramitas con hojas lanceoladas."""
    lite = (v == 'lite')
    raiz = bpy.data.objects.new('olivo', None); bpy.context.collection.objects.link(raiz)
    p = Pieza(); madera = ['8a5a34', '9c6a3e', 'b08458', 'c9a273', '7a4e2c', 'a67c52']
    corteza = ['b9a07c', 'c9b48c', 'a58c68', '9a7a52']
    # Tronco: base muy ancha y retorcida
    pts, rad = [], []
    for i in range(9):
        t = i / 8; a = .6 + t * 2.6
        pts.append((math.cos(a) * .28 * t, math.sin(a) * .28 * t, 2.1 * t))
        r = .62 * (1 - .52 * t) * (1 + .6 * max(0, .3 - t) * 3.0)
        rad.append((r, r * .85))
    p.tubo(pts, rad, corteza + madera, 9, .16)
    # Raíces anchas que se abren sobre el suelo
    for k in range(6):
        a = k * 1.05 + _rj(.25)
        p.tubo([(math.cos(a) * .25, math.sin(a) * .25, .85), (math.cos(a) * .75, math.sin(a) * .75, .28), (math.cos(a) * 1.5, math.sin(a) * 1.5, .0)],
               [(.24, .13), (.2, .1), (.06, .04)], corteza, 5, .14)
    # Hueco oscuro en el frente (-Y), con el borde de corteza
    p.caja((0.0, -.52, .85), (.46, .12, .95), '1c1410', .55, .03)
    p.caja((-.28, -.5, .85), (.14, .16, 1.05), corteza, .8, .03); p.caja((.28, -.5, .85), (.14, .16, 1.05), corteza, .8, .03)
    top = Vector(pts[-1])
    verdes = ['7d8a45', '8f9c52', '65733a', 'a2ad62', '5a6a34', 'b5bb6a']; fr = ['2a2030', '3a2c42', '2a2030', '8c9a2e']
    def ramita(ini, d, largo, grosor):
        d = Vector(d).normalized()
        q = [ini + d * largo * t + Vector((0, 0, math.sin(t * 2.2) * largo * .08)) for t in (0, .35, .7, 1)]
        p.tubo([tuple(x) for x in q], [(grosor, grosor), (grosor * .8, grosor * .8), (grosor * .55, grosor * .55), (grosor * .2, grosor * .2)], madera, 4, .1)
        n = int(largo / (.22 if lite else .09))
        lado = Vector((-d.y, d.x, 0)).normalized()
        for i in range(2, n):
            t = i / n; c = ini + d * largo * t + Vector((0, 0, math.sin(t * 2.2) * largo * .08))
            for sg in (-1, 1):
                dir_h = (lado * sg * .8 + d * .7 + Vector((0, 0, .35 + _rj(.15)))).normalized()
                hoja(p, c, dir_h, (.8 if lite else .62) - .12 * t + _rj(.05), .15 if lite else .1, random.choice(verdes))
        c = ini + d * largo
        hoja(p, c, d + Vector((0, 0, .2)), .45, .07, random.choice(verdes))
        if random.random() < .8:
            for _ in range(random.randint(1, 3)):
                b = ini + d * largo * random.uniform(.4, .9) + Vector((_rj(.05), _rj(.05), -.18))
                p.tubo([tuple(b + Vector((0, 0, .17))), tuple(b)], [(.008, .008), (.008, .008)], '4a3a22', 3, 0)
                esfera(p, (b.x, b.y, b.z - .05), .07, random.choice(fr), (.75, .75, 1.2), .08, 0)
    # Dos ramas maestras en V, cada una con tres ramas
    for sg, base in ((-1, .6), (1, 3.2)):
        ang = base + _rj(.2)
        d1 = Vector((math.cos(ang), math.sin(ang), 0))
        m = top + Vector((0, 0, -.25))
        codo = m + d1 * .8 + Vector((0, 0, .8))
        fin = codo + d1 * .7 + Vector((0, 0, .9))
        p.tubo([tuple(m), tuple(codo), tuple(fin)], [(.3, .26), (.2, .18), (.12, .12)], madera + corteza, 6, .16)
        for j in range(4):
            a2 = ang + (j - 1.5) * .75 + _rj(.2)
            d2 = Vector((math.cos(a2), math.sin(a2), 0))
            ini = codo + (fin - codo) * (j / 4.0)
            punta = ini + d2 * 1.5 + Vector((0, 0, .5 + .25 * j))
            p.tubo([tuple(ini), tuple((ini + punta) / 2 + Vector((0, 0, .25))), tuple(punta)], [(.1, .1), (.075, .075), (.04, .04)], madera, 5, .14)
            for k in range(3 if lite else 10):
                a3 = a2 + _rj(1.2)
                ramita(punta - (punta - ini) * random.uniform(0, .6), (math.cos(a3), math.sin(a3), .3 + random.random() * .6), 1.1 + random.random() * .7, .03)
    p.objeto('olivo', raiz); return raiz

def higuera(v):
    raiz = bpy.data.objects.new('higuera', None); bpy.context.collection.objects.link(raiz)
    p = Pieza(); madera = ['8f5f3a', '7c4d2c', 'a8794c', '6b4426', 'b99468']
    top = tronco(p, 1.6, -2.0, .46, madera, 1.1)
    verdes = ['6f8a2f', '86a03c', '5a7428', '9db44c', '4f6a26']
    for k in range(4):
        ang = k * 1.57 + .3 + _rj(.3)
        fin = rama(p, top, ang, 1.9 + _rj(.3), .9 + _rj(.3), .16, madera)
        c = fin + Vector((0, 0, .15))
        for _ in range(15):
            u = Vector((_rj(1), _rj(1), random.random() * .8)).normalized()
            b = c + Vector((u.x * .55, u.y * .55, u.z * .45))
            hoja_higo(p, b, u + Vector((0, 0, .35)), 1.1 + random.random() * .4, random.choice(verdes))
        for _ in range(3):
            b = c + Vector((_rj(.6), _rj(.6), -.3 - random.random() * .15))
            esfera(p, b, .13, ['6a2a7a', '7d3a8c', '582068'], (1, 1, 1.25), .1, 1)
    p.objeto('higuera', raiz); return raiz

# ---------- pozos ----------
def pozo(agua):
    """Brocal ancho de bloques de piedra caliza en tres hileras, borde de losas grandes y agua azul abajo."""
    raiz = bpy.data.objects.new('pozo', None); bpy.context.collection.objects.link(raiz)
    p = Pieza(); PI = ['cfc7b2', 'c2baa4', 'd8d0bb', 'b0aa98', 'c9c0a8']; OX = ['dcc08e', 'd6b27a']
    for cap in range(3):
        n = 16 + cap * 2; off = (cap % 2) * .5
        for k in range(n):
            a = 2 * math.pi * (k + off) / n
            bloque(p, a, 2 * math.pi / n * .94, 1.0, 1.55 + cap * .02, cap * .3, cap * .3 + .3, random.choice(PI + (OX if random.random() < .2 else [])), .03)
    n = 18
    for k in range(n):
        a = 2 * math.pi * (k + .5) / n
        bloque(p, a, 2 * math.pi / n * .95, 1.02, 1.7, .9, 1.22, random.choice(PI + OX[:1]), .04)
    # Revestimiento interior que baja hasta el agua
    for k in range(14):
        a = 2 * math.pi * k / 14
        bloque(p, a, 2 * math.pi / 14 * .95, .93, 1.0, .2, 1.0, random.choice(PI), .02)
    if agua:
        disco(p, (0, 0, .5), .98, ['4aa3c8', '5db6d6', '3a8fb8'], 18, .015)
    else:
        for k in range(12):
            a = 2 * math.pi * k / 12
            bloque(p, a, 2 * math.pi / 12 * .95, .72, 1.0, -1.4, 0, ['6b6860', '56534d', '7a766d'])
        disco(p, (0, 0, -1.4), .95, '1d1b19', 12, .02)
    for _ in range(9):
        a = random.random() * 6.28; r = 2.0 + random.random() * .9
        esfera(p, (math.cos(a) * r, math.sin(a) * r, .1), .12 + random.random() * .14, random.choice(PI + OX), (1, 1, .7), .2, 0)
    p.objeto('pozo', raiz); return raiz

# ---------- templos ----------
def columna(p, x, y, z0, alto, k, P, P2, NA):
    nd = 4; h = alto / nd
    for d in range(nd):
        t0, t1 = d / nd, (d + 1) / nd; r0 = .5 - .15 * t0; r1 = .5 - .15 * t1
        col = NA if (d == 0 and k % 2) or (d == 1 and k % 3 == 0) else P
        p.tubo([(x, y, z0 + d * h + .01), (x, y, z0 + (d + 1) * h - .01)], [(r0, r0), (r1, r1)], col, 8, .05)
    p.caja((x, y, z0 + .12), (1.3, 1.3, .24), P2, .9)
    p.caja((x, y, z0 + alto + .12), (.95, .95, .24), P2, 1.35)
    p.caja((x, y, z0 + alto + .34), (1.4, 1.4, .18), P, 1.0)

def templo_columnas(v):
    raiz = bpy.data.objects.new('templo', None); bpy.context.collection.objects.link(raiz)
    p = Pieza(); P = ['9a9890', 'a9a69c', '8f8d86']; P2 = ['b8b5aa', 'c2bfb3']; NA = ['b9763f', 'c98a4b']; OS = '1e1a16'
    W, D, H = 9.0, 12.0, 5.2; z0 = 1.2
    p.caja((0, 0, .15), (W + 3.2, D + 3.2, .3), P, 1.0, .03)
    p.caja((0, 0, .75), (W + 2.4, D + 2.4, 1.2), P2, .98, .03)
    yf = -(D + 2.4) / 2
    for i in range(6):
        h = (i + 1) * .2
        p.caja((0, yf - .275 - (5 - i) * .55, h / 2), (3.4, .55, h), P2, 1.0, .01)
    for l in (-1, 1): p.caja((l * 1.9, yf - 1.65, .55), (.5, 3.3, 1.1), P, .9)
    xs = [-4, -4 / 3, 4 / 3, 4]; k = 0
    for y in (-5.5, 5.5):
        for x in xs: columna(p, x, y, z0, H, k, P, P2, NA); k += 1
    for x in (-4, 4):
        for y in (-1.83, 1.83): columna(p, x, y, z0, H, k, P, P2, NA); k += 1
    cz = z0 + H / 2
    p.caja((-2.8, .8, cz), (.5, 8.0, H), P, 1.0); p.caja((2.8, .8, cz), (.5, 8.0, H), P, 1.0); p.caja((0, 4.8, cz), (6.1, .5, H), P, 1.0)
    p.caja((-1.95, -3.2, cz), (2.2, .5, H), P, 1.0); p.caja((1.95, -3.2, cz), (2.2, .5, H), P, 1.0); p.caja((0, -3.2, z0 + 4.2), (1.7, .5, 2.0), P2, 1.0)
    p.caja((0, -2.9, z0 + 1.6), (1.5, .1, 3.2), OS, 1.0, .004)
    p.caja((0, 0, z0 + .05), (5.6, 7.6, .1), '55524b', 1.0, .004)
    zt = z0 + H + .7
    for y in (-5.5, 5.5): p.caja((0, y, zt), (W + 1.2, 1.1, .7), P2, 1.0, .02)
    for x in (-4, 4): p.caja((x, 0, zt), (1.1, D, .7), P2, 1.0, .02)
    for i in range(14): p.caja((-4.55 + i * .7, -6.08, zt - .05), (.34, .08, .4), NA, 1.0, .004)
    p.caja((0, 0, zt + .5), (W + 1.0, D + .2, .35), P, 1.0, .02)
    zb = zt + .65; We = W / 2 + .95; De = D / 2 + .5; h = 2.6; t = .4
    n = Vector((h, 0, We)).normalized()
    for l in (-1, 1):
        o = (l * n.x * 0 , 0, 0)
        bot = [(l * We, -De, zb), (0, -De, zb + h), (0, De, zb + h), (l * We, De, zb)]
        nz = Vector((-l * h, 0, We)).normalized() * t
        top = [(x + nz.x, y, z + nz.z) for x, y, z in bot]
        p.caja8(bot + top, ['b3b0a4', 'a5a297', 'bdbaae'])
    p.tri_prisma([(-We + .45, zb), (We - .45, zb), (0, zb + h - .25)], -De + .55, -De + 1.05, P2)
    p.tri_prisma([(-We + .45, zb), (We - .45, zb), (0, zb + h - .25)], De - 1.05, De - .55, P2)
    p.tri_prisma([(-W / 2, zb), (W / 2, zb), (0, zb + h - .6)], -De + 1.05, De - 1.05, P)
    p.caja((0, -De + .8, zb + .02), (We * 2 - .8, .22, .12), NA, 1.0, .004)
    for _ in range(10):
        a = random.random() * 6.28; r = 8.8 + random.random() * 2.2; s = .5 + random.random() * .8
        p.caja((math.cos(a) * r * .9, math.sin(a) * r * 1.1, s / 2), (s * 1.2, s, s), random.choice(P + NA), .9, .05)
    p.objeto('templo', raiz); return raiz

def templo_roca(v):
    raiz = bpy.data.objects.new('templo_roca', None); bpy.context.collection.objects.link(raiz)
    p = Pieza(); S = ['e0b777', 'd9ab68', 'e8c58a', 'd0a05c']; S2 = ['c98f4a', 'bf8340', 'd29a58']; S3 = ['efd09c', 'f3d8a8']; OS = '2a1d14'
    z0 = .8
    # Acantilado de fondo
    for i in range(16):
        x = -9 + i * 1.2 + _rj(.4); h = 5.5 + random.random() * 4 + (1.5 if abs(x) > 5 else 0)
        p.caja((x, 3.2 + _rj(.8), h / 2), (1.7 + random.random() * .6, 3.2, h), random.choice(S2 + S), .85, .12)
    p.caja((-8, 1, 3.5), (4, 3, 7), S2, .8, .12); p.caja((8, 1, 3.0), (4, 3, 6), S2, .8, .12)
    # Plataforma y escalera
    p.caja((0, -1.4, z0 / 2), (12.6, 5.4, z0), S3, .98, .03)
    yf = -1.4 - 2.7
    for i in range(4):
        h = (i + 1) * .2
        p.caja((0, yf - .3 - (3 - i) * .6, h / 2), (3.6, .6, h), S3, 1.0, .01)
    for l in (-1, 1): p.caja((l * 2.1, yf - 1.2, .45), (.6, 2.6, .9), S, .9)
    # Fachada con puerta
    p.caja((-3.3, 1.2, z0 + 2.8), (4.6, 1.2, 5.6), S, 1.0, .03); p.caja((3.3, 1.2, z0 + 2.8), (4.6, 1.2, 5.6), S, 1.0, .03)
    p.caja((0, 1.2, z0 + 4.6), (2.2, 1.2, 2.0), S, 1.0, .02)
    p.caja((0, 1.9, z0 + 1.7), (2.0, .3, 3.4), OS, 1.0, .004)
    for l in (-1, 1): p.caja((l * 1.15, .55, z0 + 1.75), (.3, .3, 3.5), S3, 1.0, .006)
    p.caja((0, .55, z0 + 3.6), (2.6, .3, .3), S3, 1.0, .006)
    # Pilares cuadrados del pórtico
    for i, x in enumerate((-4.1, -1.45, 1.45, 4.1)):
        a = 1.2 if abs(x) > 3 else 1.0
        p.caja((x, -.6, z0 + .25), (1.7 * a, 1.6, .5), S2, .96)
        p.caja((x, -.6, z0 + 2.7), (1.15 * a, 1.1, 4.4), random.choice([S, S3]), .86, .03)
        p.caja((x, -.6, z0 + 5.1), (1.7 * a, 1.6, .5), S3, 1.0)
    p.caja((0, -.6, z0 + 5.55), (11.2, 1.5, .8), S, 1.0, .03)
    p.caja((0, -.3, z0 + 6.2), (12.0, 2.4, .5), S3, 1.0, .03)
    for i in range(9): p.caja((-5 + i * 1.25, -1.45, z0 + 6.05), (.9, .2, .3), S2, 1.0, .01)
    for _ in range(9):
        a = random.uniform(-1.2, 1.2); r = 7 + random.random() * 3; s = .4 + random.random() * .8
        p.caja((math.sin(a) * r * 1.3, -4.5 - random.random() * 4, s / 2), (s * 1.3, s, s), random.choice(S + S2), .88, .05)
    p.objeto('templo_roca', raiz); return raiz

def guardar(nombre, fn, cam, tgt, suelo='c9a96a', tam=8):
    bpy.ops.wm.read_factory_settings(use_empty=True); MATS.clear(); random.seed(11)
    fn()
    bpy.ops.export_scene.gltf(filepath=f'{sal}/{nombre}.glb', export_format='GLB')
    sc = bpy.context.scene
    suelo_m = bpy.data.meshes.new('suelo')
    bm = bmesh.new(); bmesh.ops.create_grid(bm, x_segments=1, y_segments=1, size=tam * 2); bm.to_mesh(suelo_m); bm.free()
    so = bpy.data.objects.new('suelo', suelo_m); sc.collection.objects.link(so); so.location = (0, 0, -.005)
    so.data.materials.append(mat(suelo))
    c = bpy.data.objects.new('cam', bpy.data.cameras.new('cam')); sc.collection.objects.link(c); sc.camera = c
    c.location = Vector(cam)
    c.rotation_euler = (Vector(tgt) - c.location).to_track_quat('-Z', 'Y').to_euler()
    sol = bpy.data.objects.new('sol', bpy.data.lights.new('sol', 'SUN')); sc.collection.objects.link(sol)
    sol.data.energy = 3.2; sol.rotation_euler = (.9, -.3, -.5)
    sc.world = bpy.data.worlds.new('w'); sc.world.use_nodes = True
    sc.world.node_tree.nodes['Background'].inputs[0].default_value = (.7, .78, .9, 1)
    sc.view_settings.view_transform = 'Standard'
    sc.render.engine = 'CYCLES'; sc.cycles.samples = 16; sc.cycles.use_denoising = False
    sc.render.resolution_x, sc.render.resolution_y = 560, 480
    sc.render.filepath = f'{vis}/{nombre}.png'; bpy.ops.render.render(write_still=True)

guardar('olivo', lambda: olivo(None), (-6.5, -10.5, 4.0), (0, 0, 2.6), tam=8)
guardar('olivo_ligero', lambda: olivo('lite'), (-6.5, -10.5, 4.0), (0, 0, 2.6), tam=8)
guardar('higuera', lambda: higuera(None), (-4.5, -7.5, 3.2), (0, 0, 2.0), tam=6)
guardar('pozo_agua', lambda: pozo(True), (-3.2, -4.2, 3.2), (0, 0, .3), tam=5)
guardar('pozo_seco', lambda: pozo(False), (-3.2, -4.2, 3.2), (0, 0, .3), tam=5)
guardar('templo_columnas', lambda: templo_columnas(None), (-16, -24, 12), (0, 0, 3.8), tam=16)
guardar('templo_roca', lambda: templo_roca(None), (-9, -17, 6.5), (0, 0, 3.2), tam=16)

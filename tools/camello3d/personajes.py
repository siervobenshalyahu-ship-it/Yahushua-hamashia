# Ladrones del desierto y soldados romanos: personajes faceteados, vestidos y atados al esqueleto de Quaternius.
# Uso (desde la raíz del repo): blender -b -P tools/camello3d/personajes.py -- carpeta_glb carpeta_vistas
import bpy, bmesh, math, random, sys, os
from mathutils import Vector
sal, vis = sys.argv[sys.argv.index('--') + 1:]
os.makedirs(sal, exist_ok=True); os.makedirs(vis, exist_ok=True)

def lin(h):
    r = [int(h[i:i+2], 16) / 255 for i in (0, 2, 4)]
    return [x / 12.92 if x < .04045 else ((x + .055) / 1.055) ** 2.4 for x in r]

class M:
    def __init__(s):
        s.bm = bmesh.new(); s.cols = {}; s.rangos = []; s.h = None; s.n0 = 0
    def hueso(s, h):
        s.cerrar(); s.h = h; s.n0 = len(s.bm.verts)
    def cerrar(s):
        if s.h and len(s.bm.verts) > s.n0: s.rangos.append((s.h, s.n0, len(s.bm.verts)))
        s.h = None
    def _c(s, f, color):
        s.cols[f] = color if isinstance(color, str) else random.choice(color)
    def tubo(s, pts, radios, color, n=8, jit=.03):
        pts = [Vector(p) for p in pts]; filas = []
        for i, c in enumerate(pts):
            d = (pts[min(i + 1, len(pts) - 1)] - pts[max(i - 1, 0)]).normalized()
            up = Vector((0, 0, 1)) if abs(d.z) < .9 else Vector((1, 0, 0))
            u = d.cross(up).normalized(); w = d.cross(u).normalized(); ra, rb = radios[i]; f = []
            for k in range(n):
                a = 2 * math.pi * (k + .5) / n
                j = Vector([random.uniform(-jit, jit) * min(ra, rb) for _ in range(3)])
                f.append(s.bm.verts.new(c + u * math.cos(a) * ra + w * math.sin(a) * rb + j))
            filas.append(f)
        fs = []
        for a, b in zip(filas, filas[1:]):
            for k in range(n):
                q = [a[k], a[(k + 1) % n], b[(k + 1) % n], b[k]]
                if random.random() < .5: q = q[1:] + q[:1]
                fs.append(s.bm.faces.new(q[:3])); fs.append(s.bm.faces.new([q[0], q[2], q[3]]))
        fs.append(s.bm.faces.new(filas[0])); fs.append(s.bm.faces.new(filas[-1][::-1]))
        for f in fs: s._c(f, color)
    def esfera(s, c, r, color, esc=(1, 1, 1), jit=.06, sub=1):
        try: g = bmesh.ops.create_icosphere(s.bm, subdivisions=sub, radius=1.0)
        except TypeError: g = bmesh.ops.create_icosphere(s.bm, subdivisions=sub, diameter=1.0)
        fs = set()
        for v in g['verts']:
            co = v.co.normalized() * (1 + random.uniform(-jit, jit))
            v.co = Vector((c[0] + co.x * r * esc[0], c[1] + co.y * r * esc[1], c[2] + co.z * r * esc[2])); fs.update(v.link_faces)
        for f in fs: s._c(f, color)
    def cajao(s, c, ej, tam, color, top=1.0):
        """Caja con ejes ej=(x,y,z) vectores unitarios y tamaño tam; la cara +z se escala por 'top'."""
        c = Vector(c); v = []
        for sz in (-1, 1):
            for dx, dy in ((-1, -1), (1, -1), (1, 1), (-1, 1)):
                k = top if sz == 1 else 1
                v.append(s.bm.verts.new(c + ej[0] * dx * tam[0] / 2 * k + ej[1] * dy * tam[1] / 2 * k + ej[2] * sz * tam[2] / 2))
        for q in ((0, 3, 2, 1), (4, 5, 6, 7), (0, 1, 5, 4), (1, 2, 6, 5), (2, 3, 7, 6), (3, 0, 4, 7)):
            s._c(s.bm.faces.new([v[i] for i in q]), color)

EJES = (Vector((1, 0, 0)), Vector((0, 1, 0)), Vector((0, 0, 1)))

def ejes_hueso(a, b, fwd):
    d = (b - a).normalized(); f = (fwd - d * fwd.dot(d)).normalized(); l = d.cross(f).normalized()
    return (l, f, d)

def construir(E, nombre, arm):
    random.seed(abs(hash(nombre)) % 9999)
    def H(n): return arm.matrix_world @ arm.data.bones[n].head_local
    def T(n): return arm.matrix_world @ arm.data.bones[n].tail_local
    p = M()
    fwd = (H('ball_l') - H('foot_l')); fwd.z = 0; fwd = fwd.normalized()
    lat = Vector((fwd.y, -fwd.x, 0)) * -1   # hacia la izquierda del personaje
    if (H('upperarm_l') - H('upperarm_r')).dot(lat) < 0: lat = -lat
    W = (H('upperarm_l') - H('upperarm_r')).length
    print('DBG',nombre,'W',round(W,3),{k:tuple(round(x,2) for x in H(k)) for k in ('pelvis','spine_01','spine_02','spine_03','neck_01','Head','upperarm_l','thigh_l','foot_l')},'headtail',tuple(round(x,2) for x in T('Head')))
    piel = E.get('piel', ['c68a5e', 'b97a50'])
    tun, pan, bot = E['tunica'], E['pantalon'], E['botas']
    larga = E.get('larga', False); romano = E['tipo'] == 'romano'
    hip, cin, pec = W * .42, W * .38, W * .52
    # ---- tronco
    sc = E.get('armadura', tun) if romano else tun
    pel, s1, s2, s3, nk = H('pelvis'), H('spine_01'), H('spine_02'), H('spine_03'), H('neck_01')
    p.hueso('pelvis'); p.tubo([pel + Vector((0, 0, -.06)), s1], [(hip * .62, hip), (cin * .6, cin)], pan if romano else tun, 8)
    p.hueso('spine_01'); p.tubo([s1, s2], [(cin * .6, cin), (cin * .62, cin * 1.05)], tun if romano else tun, 8)
    p.hueso('spine_02'); p.tubo([s2, s3], [(cin * .62, cin * 1.05), (pec * .6, pec)], sc, 8)
    p.hueso('spine_03'); p.tubo([s3, nk], [(pec * .6, pec), (pec * .5, pec * .85)], sc, 8)
    for l, sg in (('l', 1), ('r', -1)):
        p.hueso('clavicle_' + l); p.tubo([nk + lat * sg * .02, H('upperarm_' + l)], [(pec * .38, pec * .38), (pec * .36, pec * .36)], sc if romano else tun, 6)
    p.hueso('neck_01'); p.tubo([nk, H('Head')], [(.05, .05), (.045, .045)], piel, 6)
    # ---- brazos y piernas
    for l, sg in (('l', 1), ('r', -1)):
        ua, la = H('upperarm_' + l), H('lowerarm_' + l); ha = H('hand_' + l)
        p.hueso('upperarm_' + l); p.tubo([ua, la], [(.062, .062), (.052, .052)], piel if romano else E.get('manga', tun), 7)
        if romano:
            p.hueso('upperarm_' + l); p.tubo([ua, ua + (la - ua) * .45], [(.075, .075), (.07, .07)], E['rojo'], 7)
        p.hueso('lowerarm_' + l); p.tubo([la, ha], [(.052, .052), (.042, .042)], E.get('guante', piel) if not romano else piel, 7)
        if E.get('braza', None):
            p.tubo([la + (ha - la) * .1, la + (ha - la) * .75], [(.062, .062), (.056, .056)], E['braza'], 7)
        p.hueso('hand_' + l); p.cajao((ha + (T('hand_' + l) - ha) * .55), ejes_hueso(ha, T('hand_' + l), fwd), (.07, .045, (T('hand_' + l) - ha).length * 1.7), E.get('guante', piel) if l == 'r' or not E.get('guante') else E['guante'], .85)
        th, ca, fo, ba = H('thigh_' + l), H('calf_' + l), H('foot_' + l), H('ball_' + l)
        rt = .105 if larga else .09
        p.hueso('thigh_' + l); p.tubo([th, ca], [(rt, rt), (.07, .07)], piel if (romano and not E.get('mallas')) else pan, 7)
        p.hueso('calf_' + l); p.tubo([ca, fo], [(.07, .07), (.052, .052)], E.get('grebas', pan) if romano else pan, 7)
        if romano:
            p.tubo([ca + (fo - ca) * .05, ca + (fo - ca) * .9], [(.082, .082), (.065, .065)], E['grebas'], 7)
            p.hueso('thigh_' + l); p.esfera(ca + Vector((0, 0, .02)) + fwd * .05, .07, E['grebas'], (1, 1, 1))
        p.hueso('foot_' + l); p.cajao((fo + ba) / 2 + Vector((0, 0, -.0)) , ejes_hueso(fo, ba, fwd), (.1, .22, (ba - fo).length + .06), bot, .9)
        p.cajao(fo + (ba - fo) * -.1 + Vector((0, 0, .08)), EJES, (.1, .1, .16), bot, 1.0)
    # ---- cabeza
    hd, ht = H('Head'), T('Head'); hl = .25; cen = hd + Vector((0, 0, .06))
    p.hueso('Head'); p.esfera(cen, hl * .46, piel, (.9, .95, 1.05), .04, 1)
    for sg in (-1, 1):
        p.cajao(cen + fwd * hl * .42 + lat * sg * hl * .16 + Vector((0, 0, hl * .08)), (lat, fwd, Vector((0, 0, 1))), (hl * .12, .02, hl * .07), '1b1512')
        p.cajao(cen + fwd * hl * .42 + lat * sg * hl * .16 + Vector((0, 0, hl * .16)), (lat, fwd, Vector((0, 0, 1))), (hl * .15, .02, hl * .03), '2b1d14')
    if E.get('mascara'):
        p.cajao(cen + fwd * hl * .33 + Vector((0, 0, -hl * .17)), (lat, fwd, Vector((0, 0, 1))), (hl * .72, hl * .3, hl * .4), E['mascara'], .75)
    if E.get('turbante'):
        t = E['turbante']
        p.esfera(cen + Vector((0, 0, hl * .3)), hl * .55, t, (1.05, 1.0, .85), .1, 1)
        for k in range(3):
            p.tubo([cen + Vector((0, 0, hl * (.1 + k * .13))) + fwd * 0 + lat * hl * .56, cen + Vector((0, 0, hl * (.14 + k * .13))) + fwd * hl * .52, cen + Vector((0, 0, hl * (.1 + k * .13))) - lat * hl * .56], [(.03, .03)] * 3, t, 5, .2)
        p.tubo([cen + Vector((0, 0, -hl * .05)) - fwd * hl * .1, cen + Vector((0, 0, -hl * .35)) - fwd * hl * .35 + lat * hl * .1], [(.03, hl * .3), (.02, hl * .2)], E['bufanda'], 5, .1)
    if E.get('capucha'):
        p.esfera(cen + Vector((0, 0, hl * .05)) - fwd * hl * .1, hl * .62, E['capucha'], (1, 1.05, 1.1), .06, 1)
        p.cajao(cen + Vector((0, 0, -hl * .3)) - fwd * hl * .15, (lat, fwd, Vector((0, 0, 1))), (hl * 1.0, hl * .9, hl * .4), E['capucha'], .9)
    if E.get('casco'):
        c = E['casco']
        p.esfera(cen + Vector((0, 0, hl * .15)), hl * .56, c, (1, 1.02, .9), .03, 1)
        p.cajao(cen + fwd * hl * .02 + Vector((0, 0, hl * .32)), (lat, fwd, Vector((0, 0, 1))), (hl * 1.12, hl * 1.1, hl * .08), E['oro'], 1.0)
        for sg in (-1, 1):
            p.cajao(cen + lat * sg * hl * .45 + fwd * hl * .1 + Vector((0, 0, -hl * .1)), (lat, fwd, Vector((0, 0, 1))), (.03, hl * .5, hl * .55), c, .8)
        p.cajao(cen + fwd * hl * .46 + Vector((0, 0, -hl * .02)), (lat, fwd, Vector((0, 0, 1))), (hl * .12, .03, hl * .45), c, 1.0)
        if E.get('cresta'):
            p.cajao(cen + Vector((0, 0, hl * .72)), (lat, fwd, Vector((0, 0, 1))), (hl * .12, hl * .85, hl * .45), E['cresta'], .9)
    # ---- cinturón, bolsa, espada
    p.hueso('spine_01'); p.tubo([s1 + Vector((0, 0, -.03)), s1 + Vector((0, 0, .05))], [(cin * .68, cin * 1.08)] * 2, E['cinto'], 8)
    if E.get('monedas'):
        for k in range(5):
            p.esfera(s1 + fwd * cin * .7 + lat * (k - 2) * .05 + Vector((0, 0, .01)), .02, 'e0b030', (1, .5, 1), .05, 0)
    p.hueso('pelvis')
    if E.get('bolsa'):
        p.cajao(pel + lat * -hip * 1.15 + fwd * .04 + Vector((0, 0, .02)), (lat, fwd, Vector((0, 0, 1))), (.05, .1, .12), E['cuero'], .9)
    ev = pel + lat * hip * 1.1 + Vector((0, 0, -.05))
    if E.get('espada', True):
        hoja = '8e8e94' if romano else '4a4a52'
        p.tubo([ev + Vector((0, 0, -.35)) + fwd * -.05, ev + Vector((0, 0, -.02))], [(.018, .03), (.02, .035)], '2a2018' if not romano else '5a3a22', 5, .05)
        p.cajao(ev + Vector((0, 0, .06)), (lat, fwd, Vector((0, 0, 1))), (.09, .03, .02), E['oro'] if romano else '9a8a6a')
        p.cajao(ev + Vector((0, 0, .11)), (lat, fwd, Vector((0, 0, 1))), (.03, .03, .09), '5a3a22')
    if romano:
        for k in range(10):
            a = 2 * math.pi * k / 10
            d = Vector((math.cos(a), math.sin(a), 0))
            p.cajao(pel + d * hip * 1.15 + Vector((0, 0, -.17)), (Vector((-d.y, d.x, 0)), d, Vector((0, 0, 1))), (.075, .035, .22), E['rojo'] if k % 2 == 0 else E.get('rojo2', E['rojo']), .9)
    elif larga:
        p.tubo([pel + Vector((0, 0, .02)), pel + Vector((0, 0, -.55))], [(hip * .8, hip * 1.05), (hip * 1.05, hip * 1.5)], E.get('falda', tun), 8, .05)
    # ---- capa
    if E.get('capa'):
        p.hueso('spine_03'); L = E.get('capa_largo', .85)
        p.cajao(s3 - fwd * pec * .65 + Vector((0, 0, -L * .45)), (lat, fwd, Vector((0, 0, 1))), (pec * 2.3, .03, L), E['capa'], 1.0)
        p.cajao(s3 + Vector((0, 0, -.04)) - fwd * .01, (lat, fwd, Vector((0, 0, 1))), (pec * 2.3, pec * 1.4, .09), E['capa'], .9)
    if E.get('cuerda'):
        p.hueso('spine_03')
        for sg in (-1, 1):
            p.tubo([nk + lat * sg * pec * .45 + fwd * pec * .3, s1 - lat * sg * cin * .8 + fwd * cin * .4], [(.016, .035)] * 2, E['cuero'], 4, .02)
    if E.get('arco'):
        p.hueso('spine_03')
        p.tubo([s3 - fwd * .12 + lat * .1 + Vector((0, 0, -.35)), s3 - fwd * .16 + lat * .12, s3 - fwd * .12 + lat * .1 + Vector((0, 0, .45))], [(.018, .018)] * 3, '6b3f22', 5, .05)
        p.cajao(s3 - fwd * .14 + lat * -.08 + Vector((0, 0, -.15)), (lat, fwd, Vector((0, 0, 1))), (.08, .08, .3), 'a9a9a9', 1)
    if E.get('bolso_mano'):
        p.hueso('hand_r'); p.esfera(H('hand_r') + Vector((0, 0, -.12)), .1, 'c9a96a', (.9, .9, 1.1), .1, 1)
    # ---- escudo y lanza
    if E.get('escudo'):
        p.hueso('lowerarm_l'); a, b = H('lowerarm_l'), H('hand_l'); m = (a + b) / 2
        ex = ejes_hueso(a, b, fwd)  # l (lateral), f (frente), d (a lo largo)
        f = ex[1]
        if E['escudo'] == 'scutum':
            p.cajao(m + f * .09 + ex[2] * -.05, (ex[0], ex[1], ex[2]), (.36, .05, .85), E['rojo'], 1.0)
            p.cajao(m + f * .12 + ex[2] * -.05, (ex[0], ex[1], ex[2]), (.4, .02, .89), '2a2a2a', 1.0)
            p.cajao(m + f * .125 + ex[2] * -.05, (ex[0], ex[1], ex[2]), (.34, .02, .83), E['rojo'], 1.0)
            p.esfera(m + f * .15 + ex[2] * -.05, .07, 'b0b0b0', (1, .5, 1), .08, 1)
            p.cajao(m + f * .14 + ex[2] * -.05, (ex[0], ex[1], ex[2]), (.04, .02, .8), E['oro'], 1.0)
        else:
            p.tubo([m + f * .08 + ex[2] * -.02, m + f * .12 + ex[2] * -.02], [(.34, .34), (.32, .32)], E['escudo_c'], 10, .02)
            p.esfera(m + f * .16 + ex[2] * -.02, .07, 'b0b0b0', (1, .6, 1), .08, 1)
    if E.get('lanza'):
        p.hueso('hand_r'); h0 = H('hand_r')
        p.tubo([h0 + Vector((0, 0, -.8)), h0 + Vector((0, 0, 1.0))], [(.017, .017), (.017, .017)], '8a5a36', 5, .03)
        p.cajao(h0 + Vector((0, 0, 1.12)), (lat, fwd, Vector((0, 0, 1))), (.07, .018, .26), '9a9aa0', .2)

    # ---- detalles del ladrón de las imágenes: bufanda enrollada, capa rasgada, tabardo, correa cruzada, botella y vendas
    if E.get('detalle'):
        beige = ['d8c8a0', 'cdbb90', 'e0d2ac']
        p.hueso('neck_01')
        for k in range(3):
            c0 = nk + Vector((0, 0, .05 + k * .045))
            ring = [c0 + lat * math.cos(a) * (.15 + k * .01) + fwd * math.sin(a) * (.15 + k * .01) for a in [i * math.pi / 5 for i in range(11)]]
            p.tubo([tuple(q) for q in ring], [(.05, .05)] * len(ring), beige, 5, .3)
        p.hueso('Head')
        for k in range(4):
            z = .02 + k * .045
            ring = [cen + Vector((0, 0, z)) + lat * math.cos(a) * hl * (.56 - k * .02) + fwd * math.sin(a) * hl * (.56 - k * .02) + Vector((0, 0, math.sin(a * 2) * .02)) for a in [i * math.pi / 5 for i in range(11)]]
            p.tubo([tuple(q) for q in ring], [(.035, .035)] * len(ring), beige, 5, .3)
        p.hueso('spine_03')
        # capucha de la capa detrás de la cabeza
        p.esfera(nk - fwd * .08 + Vector((0, 0, .06)), .2, E['capa'], (1.15, .8, .8), .1, 1)
        # borde rasgado de la capa: tiras de distinto largo
        cap0 = s3 - fwd * pec * .65
        for k in range(9):
            lx = (k - 4) * (pec * .5)
            largo_t = random.uniform(.55, 1.05)
            p.cajao(cap0 + lat * lx + Vector((0, 0, -.1 - largo_t / 2)) - fwd * .03, (lat, fwd, Vector((0, 0, 1))), (pec * .5, .02, largo_t), E['capa'], .85)
        p.hueso('pelvis')
        # tabardo marrón rasgado al frente
        for k in range(7):
            lx = (k - 3) * hip * .3
            largo_t = random.uniform(.32, .62)
            p.cajao(pel + lat * lx + fwd * hip * 1.05 + Vector((0, 0, -.06 - largo_t / 2)), (lat, fwd, Vector((0, 0, 1))), (hip * .3, .02, largo_t), E['cuero_t'], .8)
        # botella a la derecha
        p.tubo([pel - lat * hip * 1.2 + Vector((0, 0, -.04)), pel - lat * hip * 1.2 + Vector((0, 0, .1))], [(.035, .035)] * 2, 'c8791e', 6, .03)
        p.cajao(pel - lat * hip * 1.2 + Vector((0, 0, .14)), (lat, fwd, Vector((0, 0, 1))), (.03, .03, .05), '2a2a2c')
        p.hueso('spine_02')
        # correa cruzada del hombro derecho a la cadera izquierda, con hebilla
        a0 = nk - lat * pec * .55 + fwd * .08
        a1 = pel + lat * hip * 1.0 + fwd * .06
        mid = (a0 + a1) / 2 + fwd * .12
        p.tubo([tuple(a0), tuple(mid), tuple(a1)], [(.018, .03)] * 3, '5a3a22', 4, .02)
        p.cajao(mid + fwd * .02, (lat, fwd, Vector((0, 0, 1))), (.05, .02, .05), 'b8b8bc')
        # vendas en los antebrazos y en las botas
        for l, sgn in (('l', 1), ('r', -1)):
            p.hueso('lowerarm_' + l); la, ha = H('lowerarm_' + l), H('hand_' + l)
            for k in range(4):
                c0 = la + (ha - la) * (.35 + k * .13)
                p.tubo([tuple(c0 - Vector((0, 0, .015))), tuple(c0 + Vector((0, 0, .015)))], [(.062, .062)] * 2, '6b4a30' if l == 'r' else 'd0c098', 6, .1)
            p.hueso('calf_' + l); ca, fo = H('calf_' + l), H('foot_' + l)
            for k in range(2):
                c0 = ca + (fo - ca) * (.55 + k * .15)
                p.tubo([tuple(c0 - Vector((0, 0, .02))), tuple(c0 + Vector((0, 0, .02)))], [(.075, .075)] * 2, 'd0c098', 6, .1)
    p.cerrar()
    return p

def guardar(nombre, E):
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.import_scene.gltf(filepath='assets/humanos/Superhero_Male_FullBody.gltf')
    arm = [o for o in bpy.data.objects if o.type == 'ARMATURE'][0]
    for o in list(bpy.data.objects):
        if o.type == 'MESH': bpy.data.objects.remove(o, do_unlink=True)
    bpy.context.view_layer.update()
    p = construir(E, nombre, arm)
    bm = p.bm
    idx = {f: i for i, f in enumerate(bm.faces)}
    cols = [p.cols.get(f, 'c0a080') for f in bm.faces]
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces[:])
    me = bpy.data.meshes.new(nombre)
    for f in bm.faces: f.smooth = False
    bm.to_mesh(me); bm.free()
    ca = me.color_attributes.new(name='Col', type='FLOAT_COLOR', domain='CORNER')
    for pol in me.polygons:
        c = lin(cols[pol.index])
        for li in pol.loop_indices: ca.data[li].color = (*c, 1)
    ob = bpy.data.objects.new(nombre, me); bpy.context.collection.objects.link(ob)
    for h, a, b in p.rangos:
        vg = ob.vertex_groups.new(name=h); vg.add(list(range(a, b)), 1.0, 'REPLACE')
    m = bpy.data.materials.new('vc'); m.use_nodes = True
    n = m.node_tree.nodes; at = n.new('ShaderNodeAttribute'); at.attribute_name = 'Col'
    bs = n['Principled BSDF']; m.node_tree.links.new(at.outputs['Color'], bs.inputs['Base Color']); bs.inputs['Roughness'].default_value = .9
    me.materials.append(m)
    ob.parent = arm
    md = ob.modifiers.new('Armature', 'ARMATURE'); md.object = arm
    bpy.ops.object.select_all(action='SELECT')
    ok = False
    for kw in ({'export_colors': True}, {'export_vertex_color': 'ACTIVE'}, {}):
        try:
            bpy.ops.export_scene.gltf(filepath=f'{sal}/{nombre}_rig.glb', export_format='GLB', export_animations=False, export_skins=True, **kw)
            ok = True; print('exportado', nombre, kw); break
        except TypeError as e:
            print('sin', kw, e)
    # vista previa
    sc = bpy.context.scene
    suelo = bpy.data.meshes.new('suelo'); b2 = bmesh.new(); bmesh.ops.create_grid(b2, x_segments=1, y_segments=1, size=4); b2.to_mesh(suelo); b2.free()
    so = bpy.data.objects.new('suelo', suelo); sc.collection.objects.link(so); so.location = (0, 0, -.005)
    ms = bpy.data.materials.new('s'); ms.use_nodes = True; ms.node_tree.nodes['Principled BSDF'].inputs['Base Color'].default_value = (.55, .42, .22, 1); so.data.materials.append(ms)
    cam = bpy.data.objects.new('cam', bpy.data.cameras.new('cam')); sc.collection.objects.link(cam); sc.camera = cam
    cam.location = Vector((-2.2, -3.6, 1.5)); cam.rotation_euler = (Vector((0, 0, .9)) - cam.location).to_track_quat('-Z', 'Y').to_euler()
    sol = bpy.data.objects.new('sol', bpy.data.lights.new('sol', 'SUN')); sc.collection.objects.link(sol); sol.data.energy = 3; sol.rotation_euler = (.9, -.3, -.5)
    sc.world = bpy.data.worlds.new('w'); sc.world.use_nodes = True; sc.world.node_tree.nodes['Background'].inputs[0].default_value = (.7, .78, .9, 1)
    sc.view_settings.view_transform = 'Standard'
    sc.render.engine = 'CYCLES'; sc.cycles.samples = 16; sc.cycles.use_denoising = False
    sc.render.resolution_x, sc.render.resolution_y = 420, 560
    sc.render.filepath = f'{vis}/{nombre}.png'; bpy.ops.render.render(write_still=True)

LAD = dict(tipo='ladron', cuero='6b3f22', cinto='5a3a22', bolsa=True)
ROM = dict(tipo='romano', oro='d4a62a', cinto='6b4a2a', cuero='6b4a2a', escudo='scutum', mallas=False)
PERSONAJES = {
    'ladron1': dict(LAD, tunica='ece6d6', pantalon='3a3a3c', botas='6b4a2f', turbante=['d8c08e', 'e6d4a8', 'c8b07e'], bufanda='a8703a', mascara='2a2a2c', capa='a8703a', capa_largo=1.0, cuerda=True, larga=True, falda='ece6d6'),
    'ladron2': dict(LAD, detalle=True, cuero_t='9a5a2c', tunica='efe3c8', pantalon='6b4a3a', botas='6e4a30', turbante=['d9c79a', 'e6d6aa'], bufanda='c8b27c', mascara='a58c64', capa='a0522d', capa_largo=.95, cuerda=True, monedas=True, braza='c8b27c', falda='efe3c8'),
    'ladron3': dict(LAD, tunica=['d98a2a', 'e8a040', 'c97a22'], pantalon='6b4a38', botas='7a4a30', turbante=['dcc79a', 'e8d6a8'], bufanda='c8a060', mascara='8b4a2b', capa='a0522d', capa_largo=.5, monedas=True, larga=True, falda=['d98a2a', 'e8a040'], manga=['d98a2a', 'e8a040']),
    'ladron4': dict(LAD, tunica='efe0bc', pantalon='dcc89a', botas='8a5a36', capucha='efe0bc', guante='7a4a30', arco=True, cuerda=True, bolso_mano=True),
    'romano1': dict(ROM, tipo='romano', tunica='a63a28', rojo='a63a28', pantalon='a63a28', armadura='a9a9a9', grebas='a0a0a8', casco='a9a9b0', cresta='a63a28', botas='8a4a2a', escudo='scutum'),
    'romano2': dict(ROM, tunica='e8dcb4', rojo='e8dcb4', pantalon='e8dcb4', armadura='9a948a', grebas='a09a90', casco='b0aaa0', cresta='a8532e', botas='c09060', escudo='redondo', escudo_c='8c6a46', lanza=True, capa='a8532e', capa_largo=.6, espada=False),
    'romano3': dict(ROM, tunica='c0392b', rojo='c0392b', pantalon='c0392b', armadura='b4b4b8', grebas='aaaaaa', casco='b4b4b8', botas='8a4a2a', capa='c0392b', capa_largo=.5, escudo='scutum'),
    'romano4': dict(ROM, tunica='a83a2a', rojo='a83a2a', rojo2='7a4a30', pantalon='a83a2a', armadura='b8b8bc', grebas='b0b0b4', casco='b8b8bc', cresta='c0302a', botas='8a4a2a', capa='9c1c1c', capa_largo=1.1, escudo='scutum'),
}
for k, v in PERSONAJES.items():
    guardar(k, v)

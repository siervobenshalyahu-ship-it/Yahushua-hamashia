# Perros y palomas low-poly de papel facetado, por piezas (para animarlos en Godot girando cada pieza).
# Uso: blender -b -P animales.py -- carpeta_glb carpeta_vistas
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
        b.inputs['Base Color'].default_value = (*lin(h), 1); b.inputs['Roughness'].default_value = .9
        m.use_backface_culling = False
        MATS[h] = m
    return MATS[h]

class Pieza:
    def __init__(self):
        self.bm = bmesh.new(); self.cols = {}
    def loft(self, anillos, eje, color, n=8):
        """anillos: (centro, radio_a, radio_b); eje 'y' o 'z'. color: función(centro de cara) o hex."""
        filas = []
        for c, ra, rb in anillos:
            f = []
            for k in range(n):
                a = 2 * math.pi * (k + .5) / n
                u, w = math.cos(a) * ra, math.sin(a) * rb
                d = Vector((u, 0, w)) if eje == 'y' else Vector((u, w, 0))
                j = Vector([random.uniform(-.07, .07) * min(ra, rb) for _ in range(3)])
                f.append(self.bm.verts.new(Vector(c) + d + j))
            filas.append(f)
        caras = []
        for a, b in zip(filas, filas[1:]):
            for k in range(n):
                q = [a[k], a[(k+1) % n], b[(k+1) % n], b[k]]
                if random.random() < .5: q = q[1:] + q[:1]
                caras.append(self.bm.faces.new(q[:3])); caras.append(self.bm.faces.new([q[0], q[2], q[3]]))
        caras.append(self.bm.faces.new(filas[0])); caras.append(self.bm.faces.new(filas[-1][::-1]))
        for f in caras:
            self.cols[f] = color if isinstance(color, str) else color(f.calc_center_median())
    def cara(self, pts, h):
        f = self.bm.faces.new([self.bm.verts.new(p) for p in pts]); self.cols[f] = h
    def objeto(self, nombre, origen, padre, origen_padre):
        me = bpy.data.meshes.new(nombre)
        orden = []
        for f, h in self.cols.items():
            if h not in orden: orden.append(h)
            f.material_index = orden.index(h); f.smooth = False
        for v in self.bm.verts: v.co -= Vector(origen)
        bmesh.ops.recalc_face_normals(self.bm, faces=self.bm.faces[:])
        self.bm.to_mesh(me); self.bm.free()
        for h in orden: me.materials.append(mat(h))
        o = bpy.data.objects.new(nombre, me); bpy.context.collection.objects.link(o)
        o.parent = padre; o.location = Vector(origen) - Vector(origen_padre)
        return o

def elegir(*hs):
    return lambda c: random.choice(hs)

def perro(v):
    pelo, osc, claro, pata, oreja = v['pelo'], v['osc'], v['claro'], v['pata'], v['oreja']
    raiz = bpy.data.objects.new('perro', None); bpy.context.collection.objects.link(raiz)
    O = (0, 0, .45)
    p = Pieza()
    def ccuerpo(c):
        if c.z < .39 or (c.y > .2 and c.z < .5): return random.choice(claro)
        return random.choice(pelo if random.random() < .7 else osc)
    p.loft([((0,-.34,.47),.07,.08), ((0,-.26,.46),.125,.14), ((0,-.08,.45),.115,.13), ((0,.1,.44),.14,.165), ((0,.24,.46),.135,.16), ((0,.32,.5),.08,.1)], 'y', ccuerpo)
    cuerpo = p.objeto('cuerpo', O, raiz, (0,0,0))
    N = (0, .27, .53)
    p = Pieza()
    p.loft([((0,.24,.49),.095,.115), ((0,.34,.6),.075,.09), ((0,.40,.67),.072,.08)], 'y', lambda c: random.choice(claro if c.z < .55 else pelo))
    p.loft([((0,.35,.69),.075,.075), ((0,.42,.71),.1,.095), ((0,.50,.70),.095,.085), ((0,.555,.665),.062,.055), ((0,.64,.645),.05,.045), ((0,.69,.64),.04,.038)], 'y',
           lambda c: random.choice(v['hocico'] if c.y > .555 else pelo))
    p.loft([((0,.68,.655),.038,.03), ((0,.715,.652),.028,.022)], 'y', v['nariz'], 6)
    for s in (-1, 1):
        p.cara([(s*.094,.497,.742), (s*.098,.517,.754), (s*.092,.537,.74), (s*.097,.517,.727)], '120b06')
        a, b, c_, d = (s*.075,.41,.785), (s*.085,.49,.775), (s*.15,.48,.64), (s*.14,.41,.67)
        p.cara([a, b, c_], oreja[0]); p.cara([a, c_, d], oreja[1])
    cab = p.objeto('cabeza', N, cuerpo, O)
    T = (0, -.33, .5)
    p = Pieza()
    pts = [((0,-.31,.5),.038), ((0,-.41,.43),.032), ((0,-.48,.34),.024), ((0,-.54,.27),.006)] if not v['cola_alta'] else [((0,-.31,.5),.04), ((0,-.39,.58),.038), ((0,-.45,.69),.028), ((0,-.46,.79),.005)]
    p.loft([(c, r, r) for c, r in pts], 'y' if not v['cola_alta'] else 'z', elegir(*pelo, *osc), 5)
    p.objeto('cola', T, cuerpo, O)
    for nom, x, y, atras in (('pata_di',-.095,.22,False), ('pata_dd',.095,.22,False), ('pata_ti',-.095,-.25,True), ('pata_td',.095,-.25,True)):
        dy = -.06 if atras else 0
        h = (x, y, .43); k = (x, y + dy, .22)
        p = Pieza()
        g = .075 if atras else .052
        p.loft([((x,y+dy,.19),.033,.038), ((x,y+dy*.5,.31),.042,g*.8), ((x,y,.43),.05,g), ((x,y,.49),.04,g*.8)], 'z', elegir(*(pata + pelo)), 6)
        sup = p.objeto(nom, h, cuerpo, O)
        p = Pieza()
        p.loft([((x,y+dy*.2,.025),.04,.06), ((x,y+dy*.2,.065),.03,.038), ((x,y+dy*.6,.15),.027,.03), ((x,y+dy,.25),.032,.036)], 'z',
               lambda c: random.choice(v['pie'] if c.z < .09 else pata), 6)
        p.objeto(nom + '_2', k, sup, h)
    return raiz

def chacal(v):
    pelo, osc, claro, pata = v['pelo'], v['osc'], v['claro'], v['pata']
    raiz = bpy.data.objects.new('chacal', None); bpy.context.collection.objects.link(raiz)
    O = (0, 0, .45)
    p = Pieza()
    def ccuerpo(c):
        if c.z < .405 or (c.y > .22 and c.z < .52): return random.choice(claro)
        return random.choice(pelo if random.random() < .72 else osc)
    p.loft([((0,-.33,.47),.055,.065), ((0,-.25,.465),.1,.12), ((0,-.07,.465),.085,.1), ((0,.1,.45),.108,.14), ((0,.23,.47),.105,.14), ((0,.31,.51),.065,.09)], 'y', ccuerpo)
    cuerpo = p.objeto('cuerpo', O, raiz, (0,0,0))
    N = (0, .26, .54)
    p = Pieza()
    p.loft([((0,.23,.5),.075,.105), ((0,.32,.63),.056,.075), ((0,.37,.71),.056,.066)], 'y', lambda c: random.choice(claro if c.z < .6 or random.random() < .45 else pelo))
    p.loft([((0,.33,.735),.065,.065), ((0,.40,.755),.092,.085), ((0,.47,.74),.082,.072), ((0,.53,.705),.047,.043), ((0,.62,.68),.033,.032), ((0,.68,.672),.024,.025)], 'y',
           lambda c: random.choice(claro if c.z < (.7 if c.y > .5 else .71) else pelo))
    p.loft([((0,.675,.684),.027,.023), ((0,.708,.68),.017,.015)], 'y', '2e1d18', 6)
    for s in (-1, 1):
        p.cara([(s*.084,.467,.764), (s*.088,.492,.78), (s*.077,.517,.758), (s*.087,.492,.746)], '120b06')
        bi, bf, bo = Vector((s*.028,.415,.815)), Vector((s*.082,.455,.79)), Vector((s*.095,.375,.785))
        tip = Vector((s*.14,.39,1.045)); mi = Vector((s*.048,.43,.93)); mo = Vector((s*.155,.405,.91))
        fondo = Vector((s*.092,.375,.875))
        borde = [bi, mi, tip, mo, bf]
        for a, b in zip(borde, borde[1:]):
            p.cara([a, b, fondo], random.choice(v['oreja_in']))
        atras = Vector((s*.098,.335,.89))
        for a, b in zip([bi, mi, tip, mo, bo], [mi, tip, mo, bo, bi]):
            p.cara([a, b, atras], random.choice(v['oreja']))
    p.objeto('cabeza', N, cuerpo, O)
    T = (0, -.31, .49)
    p = Pieza()
    punta = v['punta']
    p.loft([((0,-.29,.5),.035,.035), ((0,-.39,.43),.062,.065), ((0,-.51,.33),.078,.08), ((0,-.63,.24),.06,.062), ((0,-.75,.17),.006,.006)], 'y',
           lambda c: random.choice(punta if c.y < -.64 else pelo + osc), 6)
    p.objeto('cola', T, cuerpo, O)
    for nom, x, y, atras_ in (('pata_di',-.075,.21,False), ('pata_dd',.075,.21,False), ('pata_ti',-.078,-.24,True), ('pata_td',.078,-.24,True)):
        dy = -.07 if atras_ else 0
        h = (x, y, .43); k = (x, y + dy, .22)
        p = Pieza()
        g = .068 if atras_ else .042
        p.loft([((x,y+dy,.19),.023,.028), ((x,y+dy*.5,.31),.032,g*.8), ((x,y,.43),.04,g), ((x,y,.49),.031,g*.8)], 'z', elegir(*(pata + pelo)), 6)
        sup = p.objeto(nom, h, cuerpo, O)
        p = Pieza()
        p.loft([((x,y+dy*.2,.022),.03,.05), ((x,y+dy*.2,.058),.021,.028), ((x,y+dy*.6,.15),.018,.021), ((x,y+dy,.25),.023,.027)], 'z',
               lambda c: random.choice(v['pie'] if c.z < .08 else pata + claro[:1]), 6)
        p.objeto(nom + '_2', k, sup, h)
    return raiz

CHACALES = [
  dict(pelo=['9d9189','b7aaa0','c9b394'], osc=['857a73'], claro=['f3eadc','e2d4be'], pata=['c48a50','e0ab72'], pie=['a9713f'], oreja=['a9754c','6b4b3a'], oreja_in=['ead9bd','a9754c','5e2c0c'], punta=['e5dccd']),
  dict(pelo=['e59a4e','d2823b','f2ab5e'], osc=['a95f30'], claro=['f8e3bb','e6cda4'], pata=['c47231','d98f4a'], pie=['9d5526','f3dfb5'], oreja=['8d4512','c9702c'], oreja_in=['e7cf9f','9a5018','5c2208'], punta=['f8e3b4']),
  dict(pelo=['f0c97a','e0b35f','f8dc97'], osc=['bd8a33'], claro=['f4e7cf','e3ceaa'], pata=['d9a94f','e8c27a'], pie=['c4913c'], oreja=['b8761c','e6a02f'], oreja_in=['ecdcbc','b9741c','6e3304'], punta=['e6d8bf']),
  dict(pelo=['e0a060','c4884e','eab274'], osc=['8d5230'], claro=['fce9c6','ecd3a8'], pata=['b9713a','d8924c'], pie=['a2622f'], oreja=['8a4a27','b96b32'], oreja_in=['f0dab3','9b551d','4d1b05'], punta=['4a2618','2e160d']),
]

def paloma(v):
    B, S, pecho, pl, pie = v['blanco'], v['sombra'], v['pecho'], v['plumas'], v['pie']
    raiz = bpy.data.objects.new('paloma', None); bpy.context.collection.objects.link(raiz)
    O = (0, 0, .11)
    p = Pieza()
    def cc(c):
        if c.y > .055 and c.z > .1: return random.choice(pecho)
        return random.choice(B if c.z > .11 else S)
    p.loft([((0,-.14,.115),.022,.022), ((0,-.09,.11),.055,.055), ((0,0,.11),.075,.078), ((0,.07,.135),.066,.075), ((0,.11,.175),.042,.05), ((0,.125,.205),.03,.035)], 'y', cc)
    cuerpo = p.objeto('cuerpo', O, raiz, (0,0,0))
    p = Pieza()
    p.loft([((0,.095,.215),.03,.033), ((0,.135,.235),.045,.046), ((0,.175,.232),.038,.038), ((0,.2,.22),.02,.02)], 'y', elegir(*B))
    p.loft([((0,.195,.22),.016,.015), ((0,.24,.208),.002,.002)], 'y', v['pico'], 5)
    for s in (-1, 1):
        p.loft([((s*.036,.162,.243),.009,.009), ((s*.047,.165,.243),.006,.006)], 'y', '0b0706', 6)
    p.objeto('cabeza', (0,.115,.2), cuerpo, O)
    p = Pieza()
    for i in range(7):
        a = (i - 3) * .17
        d = Vector((math.sin(a), -math.cos(a), 0)); t = Vector((d.y, -d.x, 0)) * .022
        b0 = Vector((0, -.11, .115)); e = b0 + d * .17 + Vector((0, 0, .002 * i))
        p.cara([b0, e - t, e + d * .015, e + t], random.choice(pl + S))
    p.objeto('cola', (0,-.11,.115), cuerpo, O)
    for s, l in ((-1, 'i'), (1, 'd')):
        H = (s*.06, .03, .155)
        p = Pieza()
        a, b, c_, d = Vector((s*.06,.085,.155)), Vector((s*.19,.1,.165)), Vector((s*.2,.01,.165)), Vector((s*.06,-.06,.15))
        p.cara([a, b, c_], B[0]); p.cara([a, c_, d], S[0])
        for i in range(8):
            t0 = i / 7
            base = c_.lerp(b, t0) if i > 3 else d.lerp(c_, i / 3.5)
            ang = -1.45 + 1.5 * t0
            dr = Vector((s * math.cos(ang), math.sin(ang), .06 * t0)); n_ = Vector((-dr.y * s, dr.x * s, 0)) * .022
            e = base + dr * (.13 + .15 * t0)
            p.cara([base - n_, e - n_ * .8, e + dr * .02, e + n_ * .8, base + n_], (pl + S)[i % len(pl + S)])
        p.objeto('ala_' + l, H, cuerpo, O)
        p = Pieza()
        x = s * .078
        p.cara([(x,.075,.165), (x*1.12,0,.17), (x,0,.09)], B[0])
        p.cara([(x*1.12,0,.17), (x*.95,-.09,.15), (x,0,.09)], S[0])
        for i in range(4):
            z = .16 - i * .022
            p.cara([(x*1.1,-.01,z), (x*.75,-.21+i*.015,z-.005), (x*1.02,-.02,z-.026)], (pl + S)[i % len(pl + S)])
        p.objeto('cerrada_' + l, H, cuerpo, O)
        p = Pieza()
        px = s * .032
        p.loft([((px,.01,.008),.008,.008), ((px,0,.06),.01,.01)], 'z', pie[0], 5)
        for dx, dyy in ((-.022,.04), (0,.05), (.022,.04), (0,-.03)):
            p.cara([(px-.006,.008,.012), (px+.006,.008,.012), (px+dx,.008+dyy,.001)], pie[1])
        p.objeto('pata_' + l, (px,0,.06), cuerpo, O)
    return raiz

PERROS = [
  dict(pelo=['b06a2e','9a5523','c27a38'], osc=['6e3b1f','7d4524'], claro=['b3a08a','8f847a','cbb99b'], pata=['a8622a','c98a45'], pie=['e3bd84'], oreja=['6b3d2d','815040'], hocico=['9a8d86','e8d2b0'], nariz='4a302b', cola_alta=False),
  dict(pelo=['2e2a2b','393435','242021'], osc=['1b1819'], claro=['b5763f','2e2a2b'], pata=['b06e38','9a5b2c'], pie=['a86a35'], oreja=['393435','b5763f'], hocico=['bd7f45','a56a37'], nariz='17110f', cola_alta=False),
  dict(pelo=['f2ece0','e7dfd1','fbf7ee'], osc=['d9b98d'], claro=['ece3d2','d8cbb7'], pata=['efe7d8','e0d3bd'], pie=['e8ddca'], oreja=['d5ae7c','ecca97'], hocico=['f5efe4','e4dacb'], nariz='7a5546', cola_alta=False),
  dict(pelo=['8d5229','a8652f','6f3f27'], osc=['5a352a','8b807c'], claro=['d9bd97','8f8380','c4a887'], pata=['b9743a','c9ad8b'], pie=['e6d3b0'], oreja=['6a4033','8a5737'], hocico=['6b5a57','e4cfaa'], nariz='3b2a27', cola_alta=True),
]
PALOMAS = [
  dict(blanco=['f4f3f1','e6e5e3'], sombra=['b9b9bb','d2d2d3'], pecho=['8c2f31','b65a53','d98575'], plumas=['9d9da0','8a8a8e'], pico='b65a48', pie=['9b4034','7a2a24']),
  dict(blanco=['f8f3ef','eae2de'], sombra=['cfc4c0','e8d8ca'], pecho=['a9603f','d08a63','8f4732'], plumas=['9a5e41','7f4330','c48d6e'], pico='b85f3a', pie=['b25c38','8b3b27']),
  dict(blanco=['f7f6f4','e8e8ec'], sombra=['b9bec8','d0d3db'], pecho=['f0efec','dcdde2'], plumas=['4f6d93','3f5a80','8b95a6'], pico='bb4e45', pie=['a83a38','7e2829']),
]

def guardar(nombre, fn, v, escala_vista):
    bpy.ops.wm.read_factory_settings(use_empty=True); MATS.clear(); random.seed(11)
    fn(v)
    bpy.ops.export_scene.gltf(filepath=f'{sal}/{nombre}.glb', export_format='GLB')
    if fn is paloma:
        for o in bpy.data.objects:
            if o.name.startswith('cerrada_' if nombre == 'paloma1' else 'ala_'): o.hide_render = True
    sc = bpy.context.scene
    cam = bpy.data.objects.new('cam', bpy.data.cameras.new('cam')); sc.collection.objects.link(cam); sc.camera = cam
    cam.location = Vector((-1.35, 1.5, .95)) * escala_vista
    cam.rotation_euler = (Vector((0, .05, .14 if fn is paloma else .45)) - cam.location).to_track_quat('-Z', 'Y').to_euler()
    sol = bpy.data.objects.new('sol', bpy.data.lights.new('sol', 'SUN')); sc.collection.objects.link(sol)
    sol.data.energy = 3; sol.rotation_euler = (.6, -.5, 0)
    sc.world = bpy.data.worlds.new('w'); sc.world.use_nodes = True
    sc.world.node_tree.nodes['Background'].inputs[0].default_value = (.5, .5, .5, 1)
    sc.view_settings.view_transform = 'Standard'
    sc.render.engine = 'CYCLES'; sc.cycles.samples = 16; sc.cycles.use_denoising = False
    sc.render.resolution_x, sc.render.resolution_y = 480, 400
    sc.render.filepath = f'{vis}/{nombre}.png'; bpy.ops.render.render(write_still=True)

for i, v in enumerate(PERROS): guardar(f'perro{i+1}', perro, v, .95)
for i, v in enumerate(CHACALES): guardar(f'chacal{i+1}', chacal, v, 1.15)
for i, v in enumerate(PALOMAS): guardar(f'paloma{i+1}', paloma, v, .42)

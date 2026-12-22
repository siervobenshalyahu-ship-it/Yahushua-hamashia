# Yahushua HaMashiaj: personaje principal, modelado según los tres bocetos (túnica crema, manto café, talit con franja,
# cinto, collar con borla, sandalias, barba y cabello ondulado) y atado al esqueleto de Quaternius.
# Piel, cabeza y manos suaves y redondeadas; telas con pliegues facetados (como en el boceto).
# Uso: blender -b -P tools/camello3d/yahushua.py -- carpeta_glb carpeta_vistas
import sys, os, math, random
src = open('tools/camello3d/personajes.py', encoding='utf-8').read()
src = src[:src.index("LAD = dict(")]
exec(compile(src, 'personajes_base', 'exec'))

def pano(s, o, across, down, nrm, ancho, largo, color, nx=7, ny=5, amp=.025, ondas=3, estrecha=.8, curva=0.0, grosor=.012):
    """Tela colgante: rejilla con pliegues senoidales, estrechándose hacia abajo; doble cara para verse por ambos lados."""
    o = Vector(o); caras = []
    capas = []
    for capa in (0, 1):
        filas = []
        for j in range(ny + 1):
            t = j / ny; fila = []
            w = ancho * (1 - (1 - estrecha) * t)
            for i in range(nx + 1):
                u = i / nx - .5
                fold = (math.sin((u * ondas + t * .7) * math.pi * 2) * .5 + .5) * amp * (.5 + t)
                pos = o + across * u * w + down * t * largo + nrm * (fold + curva * math.sin(t * math.pi)) - nrm * grosor * capa
                fila.append(s.bm.verts.new(pos))
            filas.append(fila)
        capas.append(filas)
    for ci, filas in enumerate(capas):
        for j in range(ny):
            for i in range(nx):
                q = [filas[j][i], filas[j][i + 1], filas[j + 1][i + 1], filas[j + 1][i]]
                if ci == 1: q = q[::-1]
                for tri in ((q[0], q[1], q[2]), (q[0], q[2], q[3])):
                    try: caras.append(s.bm.faces.new(tri))
                    except ValueError: pass
    for f in caras:
        s.cols[f] = color if isinstance(color, str) else random.choice(color)

def yahu(E, nombre, arm):
    random.seed(7)
    def H(n): return arm.matrix_world @ arm.data.bones[n].head_local
    def T(n): return arm.matrix_world @ arm.data.bones[n].tail_local
    p = M()
    suaves = set()
    fwd = (H('ball_l') - H('foot_l')); fwd.z = 0; fwd = fwd.normalized()
    lat = Vector((fwd.y, -fwd.x, 0)) * -1
    if (H('upperarm_l') - H('upperarm_r')).dot(lat) < 0: lat = -lat
    UP = Vector((0, 0, 1))
    W = (H('upperarm_l') - H('upperarm_r')).length
    piel, crema, cafe = 'd49c6c', 'f1ead9', 'b57a45'
    hip, cin, pec = W * .42, W * .38, W * .52
    pel, s1, s2, s3, nk = H('pelvis'), H('spine_01'), H('spine_02'), H('spine_03'), H('neck_01')
    def suave(desde):
        p.bm.faces.ensure_lookup_table()
        for f in p.bm.faces[desde:]: suaves.add(f)
    # ---- cuerpo: túnica crema larga hasta los tobillos
    n0 = len(p.bm.faces)
    p.hueso('pelvis'); p.tubo([pel + Vector((0, 0, -.06)), s1], [(hip * .62, hip), (cin * .6, cin)], crema, 12, 0)
    p.hueso('spine_01'); p.tubo([s1, s2], [(cin * .6, cin), (cin * .62, cin * 1.05)], crema, 12, 0)
    p.hueso('spine_02'); p.tubo([s2, s3], [(cin * .62, cin * 1.05), (pec * .6, pec)], crema, 12, 0)
    p.hueso('spine_03'); p.tubo([s3, nk], [(pec * .6, pec), (pec * .5, pec * .85)], crema, 12, 0)
    for l, sg in (('l', 1), ('r', -1)):
        p.hueso('clavicle_' + l); p.tubo([nk + lat * sg * .02, H('upperarm_' + l)], [(pec * .4, pec * .4), (pec * .38, pec * .38)], crema, 8, 0)
    suave(n0)
    n0 = len(p.bm.faces)
    p.hueso('neck_01'); p.tubo([nk + Vector((0, 0, -.03)), H('Head')], [(.052, .052), (.047, .047)], piel, 10, 0)
    suave(n0)
    # falda larga de la túnica con vuelo
    p.hueso('pelvis')
    fo = H('foot_l'); dobladillo = fo.z + .13
    p.tubo([pel + Vector((0, 0, .02)), pel + Vector((0, 0, -(pel.z - dobladillo) * .5)), Vector((pel.x, pel.y, dobladillo))],
           [(hip * .85, hip * 1.05), (hip * 1.0, hip * 1.4), (hip * 1.25, hip * 1.7)], crema, 14, .0)
    # ---- brazos: mangas largas amplias, manos de piel
    for l, sg in (('l', 1), ('r', -1)):
        ua, la, ha = H('upperarm_' + l), H('lowerarm_' + l), H('hand_' + l)
        n0 = len(p.bm.faces)
        p.hueso('upperarm_' + l); p.tubo([ua, la], [(.068, .068), (.06, .06)], crema, 10, 0)
        p.hueso('lowerarm_' + l); p.tubo([la, ha + (la - ha) * .1], [(.06, .06), (.075, .075)], crema, 10, 0)
        suave(n0)
        p.tubo([ha + (la - ha) * .14, ha + (la - ha) * .08], [(.078, .078)] * 2, 'c9a05a', 10, 0)   # galón del puño
        n0 = len(p.bm.faces)
        p.hueso('hand_' + l); th = T('hand_' + l); ex = ejes_hueso(ha, th, fwd)
        dd = (th - ha).normalized(); Lh = (th - ha).length; e = max(Lh * .55 / .05, 1.2)
        p.esfera(ha + (th - ha) * .5, .05, piel, (.7 + (e - .7) * abs(dd.x), .7 + (e - .7) * abs(dd.y), .45 + (e - .45) * abs(dd.z)), 0, 2)
        p.esfera(ha + (th - ha) * .35 + ex[0] * .035 * sg + ex[1] * .02, .022, piel, (.8, .8, 1.5), 0, 1)
        suave(n0)
        # piernas, sandalias
        th_, ca, fo_, ba = H('thigh_' + l), H('calf_' + l), H('foot_' + l), H('ball_' + l)
        n0 = len(p.bm.faces)
        p.hueso('thigh_' + l); p.tubo([th_, ca], [(.09, .09), (.065, .065)], crema, 9, 0)
        p.hueso('calf_' + l); p.tubo([ca, fo_], [(.065, .065), (.05, .05)], piel, 9, 0)
        suave(n0)
        p.hueso('foot_' + l)
        ef = ejes_hueso(fo_, ba, fwd)
        p.cajao((fo_ + ba) / 2 + Vector((0, 0, .012)), ef, (.085, .2, (ba - fo_).length + .05), piel, .85)
        p.cajao((fo_ + ba) / 2 + Vector((0, 0, -.03)), ef, (.1, .22, (ba - fo_).length + .07), 'a9713d', .95)
        p.cajao((fo_ + ba) / 2 + Vector((0, 0, .04)), ef, (.098, .06, .022), '6f4426', 1)
        p.cajao((fo_ + ba) / 2 + ef[1] * .05 + Vector((0, 0, .04)), ef, (.098, .05, .022), '6f4426', 1)
    # ---- cabeza redondeada
    hd = H('Head'); cen = hd + Vector((0, 0, .1)); R = .145
    zc = lambda dz: Vector((0, 0, dz))
    n0 = len(p.bm.faces)
    p.hueso('Head'); p.esfera(cen, R, piel, (.9, .95, 1.07), 0, 2)
    for sg in (-1, 1):
        p.esfera(cen + lat * sg * R * .88 + zc(-.005), .03, piel, (.35, .7, 1.0), 0, 1)           # orejas
    suave(n0)
    # cara: ojos, cejas, nariz
    cara = cen + fwd * R * .9
    for sg in (-1, 1):
        p.cajao(cara + fwd * .012 + lat * sg * .05 + zc(.02), (lat, fwd, UP), (.032, .014, .04), 'f2ede2')
        p.cajao(cara + fwd * .02 + lat * sg * .05 + zc(.02), (lat, fwd, UP), (.02, .012, .034), '1b1512')
        p.cajao(cara + fwd * .016 + lat * sg * .05 + zc(.058), (lat, fwd, UP), (.058, .016, .014), '3a2618')
    p.cajao(cara + fwd * .024 + zc(-.012), (lat, fwd, UP), (.028, .05, .06), 'c68a5c', .55)
    # barba, bigote y patillas
    n0 = len(p.bm.faces)
    p.esfera(cen + fwd * R * .42 + zc(-.115), R * .6, '4b3226', (1.0, .78, .72), .0, 2)
    p.esfera(cen + fwd * R * .8 + zc(-.062), .04, '4b3226', (1.5, .6, .35), .0, 1)           # bigote
    for sg in (-1, 1):
        p.tubo([cen + lat * sg * R * .82 + zc(.03), cen + lat * sg * R * .8 + fwd * R * .1 + zc(-.07)], [(.02, .02), (.032, .032)], '4b3226', 6, 0)
    suave(n0)
    p.cajao(cen + fwd * R * .9 + zc(-.098), (lat, fwd, UP), (.034, .012, .01), 'a8604a', .9)   # boca
    # cabello castaño ondulado hasta los hombros
    n0 = len(p.bm.faces)
    pelo = ['5a3b2a', '4f3324', '634330']
    p.esfera(cen - fwd * R * .3 + zc(.035), R * 1.04, pelo, (.98, 1.0, 1.0), .015, 2)
    for k in range(9):
        a = math.radians(-100 + k * 25)   # alrededor de la nuca y los lados, sin tapar la cara
        base = cen + lat * math.sin(a) * R * 1.0 - fwd * math.cos(a) * R * .75 * (1 if abs(a) > .9 else .6) + zc(.02)
        pts = []
        for j in range(5):
            t = j / 4
            pts.append(base + zc(-t * .24) + lat * math.sin(a) * t * .03 + lat * math.sin(t * 7 + k) * .015 - fwd * t * .02)
        p.tubo(pts, [(.045 - j * .006, .04 - j * .005) for j in range(5)], pelo, 6, 0)
    for sg in (-1, 1):   # mechones al frente que enmarcan el rostro
        p.tubo([cen + lat * sg * R * .5 + fwd * R * .78 + zc(.095), cen + lat * sg * R * .85 + fwd * R * .5 + zc(.03), cen + lat * sg * R * .95 + fwd * R * .35 + zc(-.06)],
               [(.03, .025), (.032, .028), (.026, .022)], pelo, 6, 0)
    suave(n0)
    # ---- collar con borla
    p.hueso('neck_01')
    ring = [nk + zc(-.04) + lat * math.cos(a) * .082 + fwd * math.sin(a) * .09 for a in [i * math.pi / 6 for i in range(13)]]
    p.tubo([tuple(q) for q in ring], [(.006, .006)] * len(ring), '4a2a1c', 4, 0)
    p.tubo([nk + fwd * .09 + zc(-.04), s3 + fwd * pec * .9 + zc(-.02)], [(.008, .008)] * 2, '4a2a1c', 4, 0)
    p.esfera(s3 + fwd * pec * .92 + zc(-.05), .018, 'a9713d', (1, 1, 1.5), .02, 1)
    # ---- cinto ancho de cuero con hebilla
    p.hueso('spine_01')
    p.tubo([s1 + zc(-.07), s1 + zc(.04)], [(cin * .7, cin * 1.1)] * 2, '6b4326', 12, 0)
    p.cajao(s1 + fwd * cin * 1.1 + zc(-.01), (lat, fwd, UP), (.05, .02, .045), 'c9c9cc')
    p.cajao(s1 + fwd * cin * 1.1 + lat * -.07 + zc(-.04), (lat, fwd, UP), (.04, .02, .07), '85552e')
    # ---- talit crema sobre el hombro izquierdo (lado l) y manto café sobre el derecho
    p.hueso('spine_03')
    p.esfera(nk + zc(-.01) - fwd * .01, .15, crema, (1.15, 1.05, .55), .015, 2)         # cuello envuelto
    ancho = pec * 1.15
    # talit: panel delantero (lado izquierdo) y trasero
    o_izq = nk + lat * pec * .55 + fwd * pec * .98 + zc(-.04)
    pano(p, o_izq + lat * .02, lat, -UP, fwd, ancho * .8, .95, crema, 6, 7, .02, 1.4, .88)
    pano(p, nk + zc(-.04) - fwd * pec * 1.0, lat, -UP, -fwd, pec * 2.1, .72, crema, 9, 6, .018, 2, .88)
    # franja decorativa del borde del talit
    for k in range(12):
        z = -.1 - k * .075
        p.cajao(o_izq + lat * (ancho * .8 * .5 + .01) + fwd * .018 + zc(z) * 1.0 - zc(.0), (lat, fwd, UP), (.02, .008, .038), 'c9a05a' if k % 2 == 0 else '8a5a30')
    # manto café: panel delantero (lado derecho) con tres capas de pliegues, y banda diagonal a la espalda
    o_der = nk - lat * pec * .5 + fwd * pec * 1.06 + zc(-.03)
    pano(p, o_der - lat * .06, lat, -UP, fwd, ancho * .95, .98, ['b57a45', 'ad7040'], 6, 8, .03, 1.5, .85)
    pano(p, o_der - lat * .16 + fwd * .045, lat, -UP, fwd, ancho * .45, .82, '9a6334', 5, 7, .03, 1.2, .78)
    pano(p, o_der + lat * .1 + fwd * .06, lat, -UP, fwd, ancho * .3, .7, 'c48a52', 4, 6, .025, 1.0, .75)
    p.esfera(H('upperarm_r') + zc(.03), .095, 'b57a45', (1.1, 1.0, .85), .02, 1)       # hombro cubierto por el manto
    a0 = nk - lat * pec * .55 - fwd * pec * 1.2 + zc(-.02)
    a1 = pel + lat * hip * 1.3 - fwd * hip * 1.55 + zc(-.1)
    d = (a1 - a0).normalized(); ac = d.cross(fwd).normalized()
    pano(p, a0, ac, d, -fwd, .36, (a1 - a0).length, ['b57a45', 'ad7040'], 6, 8, .025, 1.4, .85)
    p.cerrar()
    p.suaves = suaves
    return p

construir_base = construir
def construir(E, nombre, arm):
    if E.get('yahushua'):
        return yahu(E, nombre, arm)
    return construir_base(E, nombre, arm)

guardar('yahushua', dict(yahushua=True, tipo='yahushua', tunica='f1ead9', pantalon='f1ead9', botas='a9713d'))
sc = bpy.context.scene
cam = bpy.data.objects['cam']
for nombre_v, loc in (('frente', Vector((0, -3.4, 1.25))), ('atras', Vector((0, 3.4, 1.25))), ('lado', Vector((3.4, 0, 1.25)))):
    cam.location = loc; cam.rotation_euler = (Vector((0, 0, .95)) - cam.location).to_track_quat('-Z', 'Y').to_euler()
    sc.render.filepath = f'{vis}/yahushua_{nombre_v}.png'; bpy.ops.render.render(write_still=True)

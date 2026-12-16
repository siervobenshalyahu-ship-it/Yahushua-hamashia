# Pesebre de piedra con mantas, mantas dobladas y paños. Uso: blender -b -P pesebre.py -- carpeta
import bpy, bmesh, random, sys
from mathutils import Vector
sal = sys.argv[sys.argv.index('--') + 1]
random.seed(11)
bpy.ops.wm.read_factory_settings(use_empty=True)
cache = {}
def mat(c):
    if c not in cache:
        m = bpy.data.materials.new('m%d' % len(cache)); m.use_nodes = True
        b = m.node_tree.nodes['Principled BSDF']
        b.inputs['Base Color'].default_value = (*c, 1); b.inputs['Roughness'].default_value = 0.95
        cache[c] = m
    return cache[c]
def bloque(piezas, centro, tam, c, ruido=.012, corte=1):
    bm = bmesh.new()
    bmesh.ops.create_cube(bm, size=1)
    bmesh.ops.subdivide_edges(bm, edges=bm.edges[:], cuts=corte, use_grid_fill=True)
    for v in bm.verts:
        v.co = Vector([v.co[i] * tam[i] + random.uniform(-ruido, ruido) for i in range(3)]) + Vector(centro)
    bmesh.ops.triangulate(bm, faces=bm.faces[:])
    me = bpy.data.meshes.new('p'); bm.to_mesh(me); bm.free()
    me.materials.append(mat(c))
    o = bpy.data.objects.new('p', me); bpy.context.collection.objects.link(o); piezas.append(o)
def manta(piezas, x, y, z, L, A, H, c, raya=None):
    h = H / 3
    for k in range(3):
        bloque(piezas, (x, y, z + h * (k + .5)), (L - k * .012, A - k * .012, h * .9), c, .004, 3)
    bloque(piezas, (x - L / 2, y, z + H / 2), (.025, A * .98, H * .95), c, .003, 2)
    if raya:
        for f in (-.3, .3):
            bloque(piezas, (x + f * L, y, z + H + .002), (L * .09, A * .97, .008), raya, .001, 3)
cafe, crema, blanco = (.50, .20, .06), (.78, .62, .40), (.88, .86, .78)
azul, rojo, celeste, verde = (.20, .35, .52), (.38, .025, .045), (.33, .55, .80), (.42, .55, .15)
piedras = [(.33, .32, .30), (.58, .53, .44), (.38, .17, .06), (.62, .48, .26), (.48, .46, .43)]
grupos = {}
P = grupos['pesebre'] = []
L, A = 1.14, .68
for fila in range(3):
    z = .085 + fila * .165
    for s in (-1, 1):
        n = 6 if fila % 2 else 5
        for k in range(n):
            bloque(P, (-L / 2 + (k + .5) * L / n, s * (A / 2 - .06), z), (L / n * .95, .125, .158), random.choice(piedras))
        n = 3 if fila % 2 else 2
        for k in range(n):
            w = (A - .25) / n
            bloque(P, (s * (L / 2 - .06), -(A - .25) / 2 + (k + .5) * w, z), (.125, w * .95, .158), random.choice(piedras))
bloque(P, (0, 0, .14), (L - .22, A - .22, .28), (.66, .58, .42), .006, 3)
manta(P, 0, 0, .28, .84, .42, .09, cafe)
bloque(P, (.33, 0, .375), (.17, .415, .015), crema, .003, 3)
manta(P, -.02, 0, .37, .70, .39, .065, blanco, crema)
M = grupos['mantas'] = []
manta(M, 0, 0, 0, .58, .42, .10, azul)
manta(M, .01, 0, .10, .55, .40, .085, rojo)
S = grupos['panos'] = []
for k, c in enumerate([verde, celeste, crema, blanco]):
    manta(S, random.uniform(-.01, .01), 0, k * .032, .27, .25, .032, c)
sc = bpy.context.scene
for nombre, objs in grupos.items():
    bpy.ops.object.select_all(action='DESELECT')
    for o in objs: o.select_set(True)
    bpy.context.view_layer.objects.active = objs[0]
    bpy.ops.object.join()
    o = bpy.context.view_layer.objects.active; o.name = nombre
    bpy.ops.object.select_all(action='DESELECT'); o.select_set(True)
    bpy.ops.export_scene.gltf(filepath=f'{sal}/{nombre}.glb', export_format='GLB', use_selection=True)
    grupos[nombre] = o
grupos['mantas'].location = (1.0, -.25, 0)
grupos['panos'].location = (.55, -.75, 0)
cam = bpy.data.objects.new('cam', bpy.data.cameras.new('cam')); sc.collection.objects.link(cam); sc.camera = cam
cam.location = (1.55, -2.35, 1.75)
cam.rotation_euler = (Vector((.35, -.2, .2)) - cam.location).to_track_quat('-Z', 'Y').to_euler()
sol = bpy.data.objects.new('sol', bpy.data.lights.new('sol', 'SUN')); sc.collection.objects.link(sol)
sol.data.energy = 4; sol.rotation_euler = (.7, .2, .5)
sc.world = bpy.data.worlds.new('w'); sc.world.use_nodes = True
sc.world.node_tree.nodes['Background'].inputs[0].default_value = (.7, .7, .7, 1)
sc.render.engine = 'CYCLES'; sc.cycles.samples = 24; sc.cycles.use_denoising = False
sc.render.resolution_x, sc.render.resolution_y = 800, 560
sc.render.filepath = f'{sal}/vista.png'; bpy.ops.render.render(write_still=True)

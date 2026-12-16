# Bulto de paja amarrado con cuerda, estilo papel facetado. Uso: blender -b -P paca.py -- salida.glb vista.png
import bpy, bmesh, math, random, sys
from mathutils import Vector, Matrix
sal, vista = sys.argv[sys.argv.index('--') + 1:]
random.seed(7)
bpy.ops.wm.read_factory_settings(use_empty=True)
def mat(nombre, c):
    m = bpy.data.materials.new(nombre); m.use_nodes = True
    b = m.node_tree.nodes['Principled BSDF']
    b.inputs['Base Color'].default_value = (*c, 1); b.inputs['Roughness'].default_value = 0.95
    m.use_backface_culling = False
    return m
mats = [mat('cuerpo', (.48, .25, .07)), mat('paja1', (.85, .58, .16)), mat('paja2', (.92, .72, .30)), mat('paja3', (.70, .36, .05)), mat('cuerda', (.30, .19, .09))]
L, A, H = 0.95, 0.52, 0.46
me = bpy.data.meshes.new('paca'); bm = bmesh.new()
bmesh.ops.create_cube(bm, size=1)
bmesh.ops.subdivide_edges(bm, edges=bm.edges[:], cuts=4, use_grid_fill=True)
for v in bm.verts:
    edge = sum(1 for x in v.co if abs(abs(x) - .5) < 1e-4)
    k = {1: 1.0, 2: .985, 3: .97}.get(edge, 1.0)
    v.co = Vector((v.co.x * L * k, v.co.y * A * k, v.co.z * H * k)) + Vector([random.uniform(-.012, .012) for _ in range(3)])
    v.co.z += H / 2
bmesh.ops.triangulate(bm, faces=bm.faces[:])
def quad(p, i):
    f = bm.faces.new([bm.verts.new(x) for x in p]); f.material_index = i
half = Vector((L / 2, A / 2, H / 2))
for n in range(700):
    ax = random.choices([0, 1, 2], [A * H, L * H, L * A])[0]
    s = random.choice([-1, 1])
    if ax == 2: s = 1
    u, w = [j for j in range(3) if j != ax]
    c = Vector((0, 0, 0))
    c[ax] = s * (half[ax] + .008); c[u] = random.uniform(-.93, .93) * half[u]; c[w] = random.uniform(-.93, .93) * half[w]
    a = random.uniform(0, math.pi)
    d = Vector((0, 0, 0)); d[u] = math.cos(a); d[w] = math.sin(a)
    out = Vector((0, 0, 0)); out[ax] = s
    lift = random.choice([0.05] * 6 + [0.8])
    d = (d + out * lift).normalized()
    t = d.cross(out).normalized() * random.uniform(.005, .010)
    l = random.uniform(.06, .17)
    c.z += H / 2
    p0, p1 = c - d * l * (.5 if lift < .5 else 0), c + d * l * (.5 if lift < .5 else .6)
    quad([p0 - t, p0 + t, p1 + t * .6, p1 - t * .6], random.choice([1, 1, 2, 2, 3]))
r = .009
def cuerda(pts):
    for p, q in zip(pts, pts[1:] + pts[:1]):
        d = (q - p).normalized()
        e1 = d.orthogonal().normalized(); e2 = d.cross(e1)
        ring = [e1 * r * math.cos(k * math.pi / 3) + e2 * r * math.sin(k * math.pi / 3) for k in range(6)]
        for k in range(6):
            quad([p + ring[k], p + ring[(k + 1) % 6], q + ring[(k + 1) % 6], q + ring[k]], 4)
g = .004
for x in (-.25, .25):
    y, b, t_ = A / 2 + g, -0.0, H + g
    cuerda([Vector((x, -y, b)), Vector((x, y, b)), Vector((x, y, t_)), Vector((x, -y, t_))])
for yy in (-.1, .1):
    x = L / 2 + g
    cuerda([Vector((-x, yy, 0)), Vector((x, yy, 0)), Vector((x, yy, H + g)), Vector((-x, yy, H + g))])
bm.to_mesh(me); bm.free()
for m in mats: me.materials.append(m)
o = bpy.data.objects.new('paca', me); bpy.context.collection.objects.link(o)
bpy.ops.export_scene.gltf(filepath=sal, export_format='GLB')
sc = bpy.context.scene
cam = bpy.data.objects.new('cam', bpy.data.cameras.new('cam')); sc.collection.objects.link(cam); sc.camera = cam
cam.location = (1.35, -1.55, 1.15)
cam.rotation_euler = (Vector((0, 0, .2)) - cam.location).to_track_quat('-Z', 'Y').to_euler()
sol = bpy.data.objects.new('sol', bpy.data.lights.new('sol', 'SUN')); sc.collection.objects.link(sol)
sol.data.energy = 4; sol.rotation_euler = (.7, .2, .5)
sc.world = bpy.data.worlds.new('w'); sc.world.use_nodes = True
sc.world.node_tree.nodes['Background'].inputs[0].default_value = (.7, .7, .7, 1)
sc.render.engine = 'CYCLES'; sc.cycles.samples = 24; sc.cycles.use_denoising = False
sc.render.resolution_x, sc.render.resolution_y = 640, 480
sc.render.filepath = vista; bpy.ops.render.render(write_still=True)

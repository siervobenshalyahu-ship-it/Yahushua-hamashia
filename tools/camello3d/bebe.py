# Niño envuelto en pañales, estilo papel facetado. Cabeza hacia +Y (en Godot -Z), cara hacia arriba. Uso: blender -b -P bebe.py -- carpeta
import bpy, bmesh, sys, math
from mathutils import Vector
sal = sys.argv[sys.argv.index('--') + 1]
bpy.ops.wm.read_factory_settings(use_empty=True)
def mat(n, c):
    m = bpy.data.materials.new(n); m.use_nodes = True
    b = m.node_tree.nodes['Principled BSDF']
    b.inputs['Base Color'].default_value = (*c, 1); b.inputs['Roughness'].default_value = 0.9
    return m
piel, tela, pliegue = mat('piel', (.78, .46, .33)), mat('tela', (.90, .88, .82)), mat('pliegue', (.72, .69, .61))
ojo, labio = mat('ojo', (.06, .02, .01)), mat('labio', (.60, .19, .16))
objs = []
def pieza(c, r, m, sub=2, rot=(0, 0, 0)):
    bpy.ops.mesh.primitive_ico_sphere_add(subdivisions=sub, radius=1, location=c, rotation=rot)
    o = bpy.context.object; o.scale = r; o.data.materials.append(m); objs.append(o)
pieza((0, -.055, -.005), (.092, .195, .064), tela)
for k, y in enumerate((.075, .005, -.075)):
    pieza((0, y, .004), (.096, .045, .066), pliegue if k % 2 else tela, 2, (0, 0, .5 - k * .4))
pieza((0, .19, .012), (.078, .092, .076), piel)
for s in (-1, 1):
    pieza((s * .078, .185, .005), (.015, .024, .022), piel, 1)
    pieza((s * .030, .200, .083), (.018, .0045, .006), ojo, 1, (0, 0, s * .15))
    pieza((s * .032, .100, .062), (.020, .026, .016), piel, 1)
pieza((0, .172, .089), (.011, .018, .013), piel, 1)
pieza((0, .137, .079), (.020, .006, .008), labio, 1)
bpy.ops.object.select_all(action='DESELECT')
for o in objs: o.select_set(True)
bpy.context.view_layer.objects.active = objs[0]
bpy.ops.object.join()
o = bpy.context.object
bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)
bpy.ops.export_scene.gltf(filepath=f'{sal}/bebe.glb', export_format='GLB', use_selection=True)
sc = bpy.context.scene
cam = bpy.data.objects.new('cam', bpy.data.cameras.new('cam')); sc.collection.objects.link(cam); sc.camera = cam
cam.location = (.55, -.25, .62)
cam.rotation_euler = (Vector((0, .02, 0)) - cam.location).to_track_quat('-Z', 'Y').to_euler()
sol = bpy.data.objects.new('sol', bpy.data.lights.new('sol', 'SUN')); sc.collection.objects.link(sol)
sol.data.energy = 3.5; sol.rotation_euler = (.5, .2, .5)
sc.world = bpy.data.worlds.new('w'); sc.world.use_nodes = True
sc.world.node_tree.nodes['Background'].inputs[0].default_value = (.6, .6, .6, 1)
sc.render.engine = 'CYCLES'; sc.cycles.samples = 24; sc.cycles.use_denoising = False
sc.render.resolution_x, sc.render.resolution_y = 640, 480
sc.render.filepath = f'{sal}/vista.png'; bpy.ops.render.render(write_still=True)

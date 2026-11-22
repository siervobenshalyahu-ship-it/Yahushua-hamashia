# Uso: blender -b -P riguear.py -- malla.glb salida.glb
import bpy, sys
a = sys.argv[sys.argv.index("--") + 1:]
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath="assets/humanos/Superhero_Male_FullBody.gltf")
arm = [o for o in bpy.data.objects if o.type == "ARMATURE"][0]
for o in list(bpy.data.objects):
    if o.type == "MESH":
        bpy.data.objects.remove(o, do_unlink=True)
antes = set(bpy.data.objects)
bpy.ops.import_scene.gltf(filepath=a[0])
mesh = [o for o in bpy.data.objects if o not in antes and o.type == "MESH"][0]
print("huesos:", [b.name for b in arm.data.bones][:12], len(arm.data.bones))
# escala: la cabeza del esqueleto debe quedar a la altura de la cabeza de la malla
cab = arm.data.bones["Head"]
z_cab = (arm.matrix_world @ cab.tail_local).z
zs = [(mesh.matrix_world @ v.co).z for v in mesh.data.vertices]
alto = max(zs) - min(zs)
f = (z_cab * 1.08) / alto
print("alto malla", alto, "cabeza esqueleto", z_cab, "factor", f)
mesh.scale = (f, f, f)
bpy.context.view_layer.update()
bpy.ops.object.select_all(action="DESELECT")
mesh.select_set(True)
bpy.context.view_layer.objects.active = mesh
bpy.ops.object.transform_apply(location=False, rotation=True, scale=True)
zmin = min((mesh.matrix_world @ v.co).z for v in mesh.data.vertices)
mesh.location.z -= zmin
bpy.ops.object.transform_apply(location=True, rotation=False, scale=False)
bpy.ops.object.select_all(action="DESELECT")
mesh.select_set(True)
arm.select_set(True)
bpy.context.view_layer.objects.active = arm
bpy.ops.object.parent_set(type="ARMATURE_AUTO")
print("grupos de vértices:", len(mesh.vertex_groups))
bpy.ops.object.select_all(action="SELECT")
ok = False
for kw in ({"export_colors": True}, {"export_vertex_color": "ACTIVE"}, {}):
    try:
        bpy.ops.export_scene.gltf(filepath=a[1], export_format="GLB", export_animations=False, export_skins=True, **kw)
        ok = True
        print("exportado con", kw)
        break
    except TypeError as e:
        print("sin", kw, e)
print("ok", ok)

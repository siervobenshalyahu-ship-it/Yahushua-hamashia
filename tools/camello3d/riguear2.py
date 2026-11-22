# Uso: blender -b -P riguear2.py -- malla.glb salida.glb carpeta_renders
# Pesos copiados del cuerpo de Quaternius (superficie más cercana) y suavizados.
import bpy, sys, math, os
from mathutils import Vector, Euler
a = sys.argv[sys.argv.index("--") + 1:]
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath="assets/humanos/Superhero_Male_FullBody.gltf")
arm = [o for o in bpy.data.objects if o.type == "ARMATURE"][0]
cuerpos = [o for o in bpy.data.objects if o.type == "MESH"]
print("huesos:", [b.name for b in arm.data.bones])
# unir mallas del cuerpo en una sola de referencia
bpy.ops.object.select_all(action="DESELECT")
for o in cuerpos: o.select_set(True)
bpy.context.view_layer.objects.active = cuerpos[0]
if len(cuerpos) > 1: bpy.ops.object.join()
cuerpo = bpy.context.view_layer.objects.active
print("cuerpo", cuerpo.name, len(cuerpo.data.vertices), [g.name for g in cuerpo.vertex_groups][:5])
antes = set(bpy.data.objects)
bpy.ops.import_scene.gltf(filepath=a[0])
mesh = [o for o in bpy.data.objects if o not in antes and o.type == "MESH"][0]
mesh.parent = None
def caja(o):
    vs = [o.matrix_world @ v.co for v in o.data.vertices]
    return (Vector((min(v.x for v in vs), min(v.y for v in vs), min(v.z for v in vs))),
            Vector((max(v.x for v in vs), max(v.y for v in vs), max(v.z for v in vs))))
cmin, cmax = caja(cuerpo)
mmin, mmax = caja(mesh)
f = (cmax.z - cmin.z) / (mmax.z - mmin.z)
print("cuerpo alto", cmax.z - cmin.z, "malla alto", mmax.z - mmin.z, "f", f)
mesh.scale = (f, f, f)
bpy.context.view_layer.update()
mmin, mmax = caja(mesh)
mesh.location += Vector(((cmin.x + cmax.x) / 2 - (mmin.x + mmax.x) / 2, (cmin.y + cmax.y) / 2 - (mmin.y + mmax.y) / 2, cmin.z - mmin.z))
bpy.context.view_layer.update()
bpy.ops.object.select_all(action="DESELECT")
mesh.select_set(True); bpy.context.view_layer.objects.active = mesh
bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)
print("cuerpo", caja(cuerpo), "malla", caja(mesh))

# grupos de vértices vacíos con los nombres de los huesos
for g in cuerpo.vertex_groups:
    if g.name not in mesh.vertex_groups: mesh.vertex_groups.new(name=g.name)
mod = mesh.modifiers.new("dt", "DATA_TRANSFER")
mod.object = cuerpo
mod.use_vert_data = True
mod.data_types_verts = {"VGROUP_WEIGHTS"}
mod.vert_mapping = "POLYINTERP_NEAREST"
mod.layers_vgroup_select_src = "ALL"
mod.layers_vgroup_select_dst = "NAME"
bpy.context.view_layer.objects.active = mesh
bpy.ops.object.modifier_apply(modifier="dt")
# suavizar y limitar a 4 influencias
bpy.ops.object.mode_set(mode="WEIGHT_PAINT")
bpy.ops.object.mode_set(mode="OBJECT")
bpy.ops.object.vertex_group_smooth(group_select_mode="ALL", repeat=6, factor=0.5, expand=0.0)
bpy.ops.object.vertex_group_limit_total(group_select_mode="ALL", limit=4)
bpy.ops.object.vertex_group_normalize_all(group_select_mode="ALL", lock_active=False)
print("grupos con pesos:", len([g for g in mesh.vertex_groups]))

mesh.modifiers.new("Armature", "ARMATURE").object = arm
mesh.parent = arm
mesh.matrix_parent_inverse = arm.matrix_world.inverted()

# ---------- renders de prueba ----------
carpeta = a[2] if len(a) > 2 else "renders"
os.makedirs(carpeta, exist_ok=True)
sc = bpy.context.scene
sc.render.engine = "BLENDER_WORKBENCH"
sc.display.shading.light = "STUDIO"
sc.display.shading.color_type = "VERTEX"
sc.render.resolution_x = 700; sc.render.resolution_y = 700
cam = bpy.data.objects.new("cam", bpy.data.cameras.new("cam"))
sc.collection.objects.link(cam); sc.camera = cam
cam.data.type = "ORTHO"; cam.data.ortho_scale = 2.6
def foto(nombre, lado=False):
    cam.location = Vector((4, 0.0, 0.95)) if lado else Vector((0, -4, 0.95))
    cam.rotation_euler = Euler((math.radians(90), 0, math.radians(90 if lado else 0)))
    sc.render.filepath = os.path.join(carpeta, nombre + ".png")
    bpy.ops.render.render(write_still=True)
cuerpo.hide_render = True
def pose(**r):
    for pb in arm.pose.bones: pb.rotation_mode = "XYZ"; pb.rotation_euler = (0, 0, 0)
    for n, e in r.items():
        arm.pose.bones[n].rotation_euler = Euler([math.radians(x) for x in e])
    bpy.context.view_layer.update()
foto("0_reposo_f"); foto("0_reposo_l", True)
pose(thigh_l=(-90, 0, 0), thigh_r=(-90, 0, 0), calf_l=(90, 0, 0), calf_r=(90, 0, 0))
foto("1_sentado_l", True)
pose(spine_01=(25, 0, 0), spine_02=(15, 0, 0), upperarm_l=(0, 0, -60), upperarm_r=(0, 0, 60), lowerarm_l=(0, 0, -50))
foto("2_brazos_f"); foto("2_brazos_l", True)
pose()

# ---------- exportar ----------
bpy.ops.object.select_all(action="DESELECT")
cuerpo.select_set(False)
bpy.data.objects.remove(cuerpo, do_unlink=True)
bpy.data.objects.remove(cam, do_unlink=True)
bpy.ops.object.select_all(action="SELECT")
ok = False
for kw in ({"export_vertex_color": "ACTIVE"}, {"export_colors": True}, {}):
    try:
        bpy.ops.export_scene.gltf(filepath=a[1], export_format="GLB", export_animations=False, export_skins=True, **kw)
        ok = True; print("exportado con", kw); break
    except TypeError as e:
        print("sin", kw, e)
print("ok", ok)

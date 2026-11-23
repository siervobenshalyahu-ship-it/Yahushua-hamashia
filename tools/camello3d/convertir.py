import sys, numpy as np, torch
from PIL import Image
import rembg
sys.path.insert(0, "TripoSR")
from tsr.system import TSR
from tsr.utils import remove_background, resize_foreground

torch.set_num_threads(4)
ENTRADA = sys.argv[1] if len(sys.argv) > 1 else "tools/camello3d/camello_ref.png"
SALIDA = sys.argv[2] if len(sys.argv) > 2 else "camello.glb"
ALTO = float(sys.argv[3]) if len(sys.argv) > 3 else 2.2
RES = int(sys.argv[4]) if len(sys.argv) > 4 else 192
img = Image.open(ENTRADA).convert("RGB")
sesion = rembg.new_session()
img = remove_background(img, sesion)
img = resize_foreground(img, 0.85)
a = np.array(img).astype(np.float32) / 255.0
a = a[:, :, :3] * a[:, :, 3:4] + (1 - a[:, :, 3:4]) * 0.5
img = Image.fromarray((a * 255).astype(np.uint8))
img.save("recorte_" + SALIDA + ".png")
model = TSR.from_pretrained("stabilityai/TripoSR", config_name="config.yaml", weight_name="model.ckpt")
model.renderer.set_chunk_size(4096)
model.to("cpu")
with torch.no_grad():
    codes = model([img], device="cpu")
mesh = model.extract_mesh(codes, True, resolution=RES)[0]
print("caras:", len(mesh.faces))
import trimesh
if RES > 192:
    trimesh.smoothing.filter_taubin(mesh, lamb=0.5, nu=-0.53, iterations=12)   # quita el rayado de la malla
import trimesh
mesh.apply_transform(trimesh.transformations.rotation_matrix(-np.pi / 2, [1, 0, 0]))
mesh.apply_transform(trimesh.transformations.rotation_matrix(np.pi / 2, [0, 1, 0]))
# Godot: Y arriba, hacia -Z; TripoSR da Y arriba. Se centra en el suelo y se escala a 2,2 m de alto.
v = mesh.vertices
v = v - np.array([(v[:, 0].max() + v[:, 0].min()) / 2, v[:, 1].min(), (v[:, 2].max() + v[:, 2].min()) / 2])
alto = v[:, 1].max()
mesh.vertices = v * (ALTO / alto)
mesh.export(SALIDA)
print("listo")

"""Render de prueba de un .glb (frente, 3/4 y primer plano de la cara) para revisar.
    blender -b --python preview_glb.py -- in.glb out.png
"""
import bpy, sys, math
from mathutils import Vector

argv = sys.argv[sys.argv.index("--") + 1:]
src, out = argv[0], argv[1]
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath=src)
sc = bpy.context.scene
sc.render.engine = "BLENDER_EEVEE"
sc.render.resolution_x = 640
sc.render.resolution_y = 900
sc.world = bpy.data.worlds.new("w")
sc.world.use_nodes = True
sc.world.node_tree.nodes["Background"].inputs[0].default_value = (0.32, 0.3, 0.33, 1)
sc.world.node_tree.nodes["Background"].inputs[1].default_value = 0.6
for d, e, rot in [("key", 3.5, (math.radians(55), 0, math.radians(-35))), ("rim", 2.0, (math.radians(60), 0, math.radians(150)))]:
    l = bpy.data.lights.new(d, "SUN")
    l.energy = e
    o = bpy.data.objects.new(d, l)
    sc.collection.objects.link(o)
    o.rotation_euler = rot
cam = bpy.data.cameras.new("cam")
co = bpy.data.objects.new("cam", cam)
sc.collection.objects.link(co)
sc.camera = co
shots = [("full", Vector((0, -3.4, 0.95)), Vector((0, 0, 0.9)), 50), ("q", Vector((-1.6, -2.6, 1.2)), Vector((0, 0, 0.95)), 50),
         ("face", Vector((0.18, -0.75, 1.62)), Vector((0, 0, 1.56)), 50)]
import os
base, ext = os.path.splitext(out)
for name, pos, look, lens in shots:
    co.location = pos
    d = look - pos
    co.rotation_euler = d.to_track_quat("-Z", "Y").to_euler()
    cam.lens = lens
    sc.render.filepath = f"{base}_{name}.png"
    bpy.ops.render.render(write_still=True)
print("DONE")

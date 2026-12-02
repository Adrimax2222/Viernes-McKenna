"""Salón de Aleix montado en Blender con modelos y texturas CC0 de Poly Haven.
    blender -b --python salon_hd.py -- salida.glb
Mantiene la distribución del salón del juego (sofá al fondo, tele a la
izquierda, ventana a la derecha, puerta en la pared izquierda junto a la salida).
"""
import bpy, sys, os, math
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from set_kit import *

OUT = sys.argv[sys.argv.index("--") + 1]
reset()
W, D, H = 4.5, 4.0, 2.75

floor = pbr("Floor", "herringbone_parquet", 1.0)
GAME = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", "game", "assets", "models")
def imgmat(name, png, rough=0.7, emit=0.0):
    m = bpy.data.materials.new(name)
    m.use_nodes = True
    nt = m.node_tree
    p = nt.nodes["Principled BSDF"]
    t = nt.nodes.new("ShaderNodeTexImage")
    t.image = bpy.data.images.load(os.path.join(GAME, png), check_existing=True)
    nt.links.new(t.outputs["Color"], p.inputs["Base Color"])
    p.inputs["Roughness"].default_value = rough
    if emit > 0:
        nt.links.new(t.outputs["Color"], p.inputs["Emission Color"])
        p.inputs["Emission Strength"].default_value = emit
    return m
# papel pintado del salón original (identidad) con relieve de yeso de Poly Haven
wall = pbr("Wall", "plastered_wall_02", 0.7)
wp = imgmat("Wallpaper", "salon_1.png", 0.8)
ceil = pbr("Ceiling", "ceiling_interior", 0.5)
rug = imgmat("Rug", "salon_2.png", 0.95)
skirt = flat("Skirting", (0.85, 0.82, 0.75), 0.5)
wood_dark = flat("DoorWood", (0.35, 0.2, 0.12), 0.55)

box("Floor", (W * 2, 0.1, D * 2), (0, -0.05, 0), floor)
box("Ceiling", (W * 2, 0.1, D * 2), (0, H + 0.05, 0), ceil)
box("Wall_back", (W * 2, H, 0.12), (0, H / 2, -D), wp)
box("Wall_front", (W * 2, H, 0.12), (0, H / 2, D), wp)
# pared derecha con ventana (z -1.1..1.1, altura 0.9..2.2)
box("Wall_R_a", (0.12, H, D - 1.1), (W, H / 2, -(D + 1.1) / 2), wp)
box("Wall_R_b", (0.12, H, D - 1.1), (W, H / 2, (D + 1.1) / 2), wp)
box("Wall_R_low", (0.12, 0.9, 2.2), (W, 0.45, 0), wall)
box("Wall_R_top", (0.12, H - 2.2, 2.2), (W, 2.2 + (H - 2.2) / 2, 0), wall)
box("WinFrame_t", (0.16, 0.06, 2.3), (W - 0.02, 2.2, 0), skirt)
box("WinFrame_b", (0.25, 0.05, 2.3), (W - 0.06, 0.9, 0), skirt)
box("WinFrame_m", (0.14, 1.3, 0.06), (W - 0.02, 1.55, 0), skirt)
# ciudad de noche detrás del cristal (plano luminoso)
city = imgmat("City", "salon_11.png", 1.0, 1.2)
bpy.ops.mesh.primitive_plane_add(size=1, location=g2b(W + 2.5, 1.6, 0))
cp = bpy.context.active_object; cp.name = "City"; cp.scale = (6.0, 3.6, 1); cp.rotation_euler = (math.pi / 2, 0, math.radians(-90)); cp.data.materials.append(city)
for i, (z, y, w) in enumerate([(-1.8, 1.4, 0.4), (-0.9, 2.0, 0.3), (0.2, 1.2, 0.5), (1.1, 1.8, 0.3), (1.9, 1.5, 0.4), (-0.3, 2.6, 0.2)]):
    box(f"CityWin{i}", (0.06, 0.25, w), (W + 2.95, y, z), flat(f"CW{i}", (1.0, 0.8, 0.45), 1.0, 0, 3.0))
# pared izquierda con puerta (z 2.15..3.05)
box("Wall_L_a", (0.12, H, D + 2.15), (-W, H / 2, (-D + 2.15) / 2), wp)
box("Wall_L_b", (0.12, H, D - 3.05), (-W, H / 2, (D + 3.05) / 2), wall)
box("Wall_L_top", (0.12, H - 2.1, 0.9), (-W, 2.1 + (H - 2.1) / 2, 2.6), wall)
# puerta con bisagra (door_pivot gira en Y de Godot = Z de Blender)
piv = bpy.data.objects.new("door_pivot", None)
bpy.context.collection.objects.link(piv)
piv.location = g2b(-W + 0.03, 0, 2.15)
door = box("Door", (0.05, 2.05, 0.88), (-W + 0.03, 1.025, 2.6), wood_dark)
door.parent = piv
door.matrix_parent_inverse = piv.matrix_world.inverted()
knob = box("Knob", (0.08, 0.05, 0.05), (-W + 0.09, 1.0, 2.95), flat("Brass", (0.8, 0.6, 0.3), 0.3, 0.9))
knob.parent = piv
knob.matrix_parent_inverse = piv.matrix_world.inverted()
for side in (-1, 1):
    box(f"DoorCase{side}", (0.16, 2.15, 0.06), (-W + 0.02, 1.07, 2.6 + side * 0.47), skirt)
box("DoorCaseTop", (0.16, 0.06, 1.0), (-W + 0.02, 2.13, 2.6), skirt)
# rodapiés
for z in (-D + 0.07, D - 0.07):
    box("Skirt", (W * 2, 0.1, 0.02), (0, 0.05, z), skirt)
# alfombra
bpy.ops.mesh.primitive_cylinder_add(vertices=48, radius=1.45, depth=0.012, location=g2b(0.0, 0.006, -0.2))
rg = bpy.context.active_object; rg.name = "Rug"; rg.data.materials.append(rug)
bpy.ops.object.mode_set(mode="EDIT"); bpy.ops.uv.cylinder_project(direction="ALIGN_TO_OBJECT") if False else None; bpy.ops.object.mode_set(mode="OBJECT")
me = rg.data
uvl = me.uv_layers.active.data
for poly in me.polygons:
    for li in poly.loop_indices:
        co = me.vertices[me.loops[li].vertex_index].co
        uvl[li].uv = (co.x / 2.9 + 0.5, co.y / 2.9 + 0.5)
def poster(name, png, pos, ry, w=0.62, h=0.86):
    bpy.ops.mesh.primitive_plane_add(size=1, location=g2b(*pos))
    o = bpy.context.active_object; o.name = name
    o.scale = (w, h, 1); o.rotation_euler = (math.pi / 2, 0, math.radians(ry))
    o.data.materials.append(imgmat(name, png, 0.6))
poster("PosterAbrete", "salon_14.png", (-0.4, 1.75, -D + 0.075), 0)
poster("PosterPanaderos", "salon_15.png", (0.65, 1.8, -D + 0.075), 0, 0.7, 0.7)
poster("PosterVuela", "salon_16.png", (W - 0.075, 1.6, 2.3), -90)
# pantalla de la tele con el menú de pausa (la consola encendida)
bpy.ops.mesh.primitive_plane_add(size=1, location=g2b(-3.72, 0.84, -0.6))
tvs = bpy.context.active_object; tvs.name = "TVScreen"; tvs.scale = (0.46, 0.3, 1); tvs.rotation_euler = (math.pi / 2, 0, math.radians(-90))
tvs.data.materials.append(imgmat("TVScreen", "salon_13.png", 0.2, 2.0))
# guirnalda de luces a lo largo de la pared del fondo y la de la ventana
bulb = flat("Bulb", (1.0, 0.78, 0.45), 0.3, 0, 8.0)
for i in range(34):
    x = -W + 0.3 + i * 0.25
    y = 2.5 - 0.12 * math.sin(math.pi * ((i % 9) / 8.0))
    bpy.ops.mesh.primitive_uv_sphere_add(segments=8, ring_count=5, radius=0.022, location=g2b(x, y, -D + 0.12))
    bpy.context.active_object.data.materials.append(bulb)
for i in range(22):
    z = -D + 0.4 + i * 0.25
    y = 2.5 - 0.12 * math.sin(math.pi * ((i % 9) / 8.0))
    bpy.ops.mesh.primitive_uv_sphere_add(segments=8, ring_count=5, radius=0.022, location=g2b(W - 0.12, y, z))
    bpy.context.active_object.data.materials.append(bulb)

# Muebles (Poly Haven, CC0)
model("sofa_02", (-1.2, 0, -3.35), 0)
model("CoffeeTable_01", (-0.9, 0, -1.6), 0)
model("Television_01", (-4.05, 0.55, -0.6), 90)
model("side_table_01", (-4.05, 0, -0.6), 90, fit_height=0.55)
model("wooden_bookshelf_worn", (1.6, 0, -3.65), 0, fit_height=1.9)
model("ArmChair_01", (2.9, 0, -2.4), -40)
model("potted_plant_02", (3.9, 0, -3.5), 0)
model("potted_plant_01", (4.05, 0.9, 1.6), 0, fit_height=0.4, on_floor=False)
model("boombox", (1.2, 1.15, -3.6), 0, fit_height=0.22, on_floor=False)
model("portable_cassette_player", (-0.8, 0.45, -1.5), 25, fit_height=0.06, on_floor=False)
model("cardboard_box_01", (3.7, 0, 3.2), 15, fit_height=0.45)
model("cardboard_box_01", (3.3, 0, 3.5), -20, fit_height=0.35)
model("plastic_crate_01", (-3.8, 0, -3.4), 10, fit_height=0.35)
model("trashbag", (-3.9, 0, 3.6), 0, fit_height=0.6)
model("desk_lamp_arm_01", (2.2, 1.9, -3.6), 30, fit_height=0.4, on_floor=False)
export(OUT)

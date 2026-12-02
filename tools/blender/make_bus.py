"""Volvo 7900 Hybrid (12 m, rígido) de TMESA Terrassa, línea L2, para la
cinemática de la parada. Modelado por código con piezas biseladas, estilo PS2.

    blender -b --python make_bus.py -- <salida.glb>

Ejes en Blender: X = hacia delante, Y = izquierda, Z = arriba. Las puertas
están a la derecha (lado -Y). En Godot el frente queda hacia +X.
Piezas con nombre para animarlas en Godot:
  door_f_a, door_f_b, door_m_a, door_m_b   hojas de las puertas (giran hacia fuera)
  wheel_fl, wheel_fr, wheel_rl, wheel_rr   ruedas (giran en su eje)
  sign_front, sign_side                    letreros LED
"""
import bpy
import bmesh
import math
import sys
from mathutils import Vector

OUT = sys.argv[sys.argv.index("--") + 1]

L, W, H = 12.0, 2.55, 3.0          # largo, ancho, alto de la carrocería
FLOOR = 0.34                        # piso bajo
X0, X1 = -L / 2, L / 2

bpy.ops.wm.read_factory_settings(use_empty=True)
scene = bpy.context.scene


def mat(name, col, rough=0.6, metal=0.0, emit=None, alpha=1.0):
    m = bpy.data.materials.new(name)
    m.use_nodes = True
    b = m.node_tree.nodes["Principled BSDF"]
    b.inputs["Base Color"].default_value = (*col, 1.0)
    b.inputs["Roughness"].default_value = rough
    b.inputs["Metallic"].default_value = metal
    if emit:
        b.inputs["Emission Color"].default_value = (*emit, 1.0)
        b.inputs["Emission Strength"].default_value = 3.0
    if alpha < 1.0:
        b.inputs["Alpha"].default_value = alpha
        m.blend_method = "BLEND"
    return m


def srgb(h):
    h = h.lstrip("#")
    c = [int(h[i:i + 2], 16) / 255 for i in (0, 2, 4)]
    return tuple((x / 12.92) if x <= 0.04045 else ((x + 0.055) / 1.055) ** 2.4 for x in c)


RED = mat("tmesa_red", srgb("#c8141e"), 0.35)
RED_D = mat("tmesa_red_dark", srgb("#8e0e15"), 0.45)
GLASS = mat("glass", srgb("#10161c"), 0.06, 0.0)
GLASS_D = mat("glass_door", srgb("#1a232b"), 0.08, 0.0, alpha=0.85)
BLACK = mat("trim_black", srgb("#141416"), 0.5)
GREY = mat("grey_skirt", srgb("#3c3f44"), 0.55)
SILVER = mat("silver", srgb("#b8bcc2"), 0.3, 0.8)
TIRE = mat("tire", srgb("#18181a"), 0.85)
WHITE = mat("white", srgb("#f2f2f0"), 0.4)
HEAD = mat("headlight", srgb("#e8eef5"), 0.1, 0.0, emit=srgb("#fff6e0"))
TAIL = mat("taillight", srgb("#a00010"), 0.2, 0.0, emit=srgb("#ff2010"))
LED = mat("led_sign", srgb("#120800"), 0.3, 0.0, emit=srgb("#ffa21a"))
YELLOW = mat("handrail_yellow", srgb("#f0c400"), 0.4)


def box(name, cx, cy, cz, sx, sy, sz, m, bevel=0.0, seg=2):
    bpy.ops.mesh.primitive_cube_add(size=1, location=(cx, cy, cz))
    o = bpy.context.object
    o.name = name
    o.scale = (sx, sy, sz)
    bpy.ops.object.transform_apply(scale=True)
    if bevel > 0:
        md = o.modifiers.new("bevel", "BEVEL")
        md.width = bevel
        md.segments = seg
        md.limit_method = "ANGLE"
        bpy.ops.object.modifier_apply(modifier="bevel")
    o.data.materials.append(m)
    for p in o.data.polygons:
        p.use_smooth = bevel > 0
    return o


def cyl(name, cx, cy, cz, r, depth, m, axis="Y", verts=20):
    bpy.ops.mesh.primitive_cylinder_add(vertices=verts, radius=r, depth=depth, location=(cx, cy, cz))
    o = bpy.context.object
    o.name = name
    if axis == "Y":
        o.rotation_euler = (math.pi / 2, 0, 0)
    elif axis == "X":
        o.rotation_euler = (0, math.pi / 2, 0)
    bpy.ops.object.transform_apply(rotation=True)
    o.data.materials.append(m)
    for p in o.data.polygons:
        p.use_smooth = True
    return o


def text_mesh(name, txt, size, loc, rot, m, align="CENTER"):
    bpy.ops.object.text_add(location=loc, rotation=rot)
    t = bpy.context.object
    t.data.body = txt
    t.data.size = size
    t.data.align_x = align
    t.data.align_y = "CENTER"
    t.data.extrude = 0.004
    bpy.ops.object.convert(target="MESH")
    t.name = name
    t.data.materials.clear()
    t.data.materials.append(m)
    return t


# --- carrocería principal ------------------------------------------------------
body = box("body", 0, 0, FLOOR + (H - FLOOR) / 2 + 0.05, L, W, H - FLOOR, RED, bevel=0.12, seg=3)
# frontal: morro algo inclinado (se achaflana la parte alta del frente)
bm = bmesh.new()
bm.from_mesh(body.data)
for v in bm.verts:
    if v.co.x > X1 - 0.3 and v.co.z > 1.4:
        v.co.x -= (v.co.z - 1.4) * 0.12          # parabrisas inclinado hacia atrás
    if v.co.x < X0 + 0.2 and v.co.z > 2.2:
        v.co.x += (v.co.z - 2.2) * 0.06
bm.to_mesh(body.data)
bm.free()

# faldón gris oscuro abajo y paragolpes
box("skirt", 0, 0, FLOOR + 0.12, L + 0.02, W + 0.02, 0.24, GREY, bevel=0.05)
box("bumper_f", X1 + 0.04, 0, FLOOR + 0.22, 0.22, W - 0.05, 0.42, BLACK, bevel=0.08)
box("bumper_r", X0 - 0.04, 0, FLOOR + 0.22, 0.2, W - 0.05, 0.4, BLACK, bevel=0.08)

# techo: carcasa de baterías del híbrido (delante) y carenado trasero
box("roof_pod", X1 - 3.0, 0, H + 0.2, 4.6, W - 0.35, 0.36, RED, bevel=0.14, seg=3)
box("roof_ac", -1.0, 0, H + 0.14, 2.6, W - 0.6, 0.24, WHITE, bevel=0.1, seg=2)
box("roof_rear", X0 + 1.2, 0, H + 0.12, 2.0, W - 0.5, 0.2, RED, bevel=0.08)

# --- parabrisas y luneta -----------------------------------------------------------
wind = box("windshield", X1 + 0.05, 0, 1.92, 0.05, W - 0.16, 1.72, GLASS, bevel=0.03)
bm = bmesh.new()
bm.from_mesh(wind.data)
for v in bm.verts:
    # misma inclinación que el morro y un poco curvo en las esquinas
    v.co.x -= max(0.0, v.co.z - 1.4) * 0.12
    v.co.x -= (abs(v.co.y) / (W / 2)) ** 4 * 0.1
bm.to_mesh(wind.data)
bm.free()
box("rear_window", X0 + 0.02, 0, 2.35, 0.06, W - 0.5, 0.75, GLASS, bevel=0.04)
# marco negro alrededor del parabrisas (el frente del 7900 es casi todo cristal)
box("front_black", X1 + 0.03 - 0.1, 0, 1.92, 0.04, W - 0.04, 1.8, BLACK)
fb = bpy.context.object
bm = bmesh.new(); bm.from_mesh(fb.data)
for v in bm.verts:
    v.co.x -= max(0.0, v.co.z - 1.4) * 0.12
bm.to_mesh(fb.data); bm.free()
# letrero LED de destino (arriba, detrás del cristal)
box("sign_bg_front", X1 - 0.13, 0, 2.6, 0.04, W - 0.5, 0.26, BLACK)
text_mesh("sign_front", "2  LES ARENES", 0.17, (X1 - 0.1, 0, 2.6), (math.pi / 2, 0, math.pi / 2), LED)

# --- ventanas laterales: banda negra continua con cristales --------------------------
for side, sy in (("l", W / 2), ("r", -W / 2)):
    s = 1 if sy > 0 else -1
    box(f"window_band_{side}", -0.2, sy + s * 0.005, 2.15, L - 1.6, 0.04, 1.25, BLACK)
    # cristales (huecos de puertas a la derecha)
    xs = [(-5.0, -3.2), (-3.1, -1.3), (-1.2, 0.6), (0.7, 2.2), (2.3, 4.1)]
    if side == "l":
        xs = [(-5.0, -3.2), (-3.1, -1.3), (-1.2, 0.6), (0.7, 2.5), (2.6, 4.4), (4.5, 5.4)]
    for i, (a, b) in enumerate(xs):
        box(f"window_{side}{i}", (a + b) / 2, sy + s * 0.03, 2.18, b - a - 0.06, 0.03, 1.1, GLASS, bevel=0.03)
    # franja blanca de TMESA bajo las ventanas
    box(f"stripe_{side}", -0.3, sy + s * 0.012, 1.42, L - 1.2, 0.02, 0.08, WHITE)
    # rueda y paso de rueda
    for ax, xw in (("f", X1 - 2.6), ("r", X0 + 3.2)):
        arch = cyl(f"arch_{side}{ax}", xw, sy + s * 0.01, 0.55, 0.62, 0.06, BLACK, verts=24)
        w = cyl(f"wheel_{ax}{side}", xw, sy - s * 0.12, 0.5, 0.5, 0.32, TIRE, verts=22)
        hub = cyl(f"hub_{ax}{side}", xw, sy - s * 0.12 + s * 0.17, 0.5, 0.3, 0.03, SILVER, verts=16)
        hub.parent = w
        # tuercas
        for k in range(8):
            a = k / 8 * math.tau
            n = cyl(f"nut_{ax}{side}{k}", xw + math.cos(a) * 0.2, sy - s * 0.12 + s * 0.19, 0.5 + math.sin(a) * 0.2, 0.025, 0.03, BLACK, verts=6)
            n.parent = w
        w.location  # la rueda gira sobre su eje Y (en Godot, Z)

# --- puertas (lado derecho): delantera y central, dobles, de cristal ---------------------
def door(name, xc):
    for k, off in (("a", -0.32), ("b", 0.32)):
        d = box(f"{name}_{k}", xc + off, -W / 2 - 0.02, 1.55, 0.6, 0.05, 2.3, GLASS_D, bevel=0.03)
        fr = box(f"{name}_{k}_frame", xc + off, -W / 2 - 0.03, 1.55, 0.64, 0.03, 2.34, BLACK, bevel=0.02)
        fr.parent = d
        bar = box(f"{name}_{k}_bar", xc + off, -W / 2 - 0.06, 1.4, 0.5, 0.03, 0.04, SILVER)
        bar.parent = d
        # pivote en el borde exterior de cada hoja (para abrirlas girando hacia fuera)
        pivot_x = xc + off + (-0.3 if k == "a" else 0.3)
        bpy.context.scene.cursor.location = (pivot_x, -W / 2 - 0.02, 1.55)
        bpy.context.view_layer.objects.active = d
        for o in bpy.context.selected_objects:
            o.select_set(False)
        d.select_set(True)
        bpy.ops.object.origin_set(type="ORIGIN_CURSOR")
    box(f"{name}_step", xc, -W / 2 + 0.25, FLOOR + 0.04, 1.3, 0.5, 0.06, GREY)


door("door_f", X1 - 1.15)
door("door_m", -0.25)

# --- detalles del frente -----------------------------------------------------------
for s in (1, -1):
    box(f"headlight_{'l' if s > 0 else 'r'}", X1 + 0.1, s * (W / 2 - 0.35), FLOOR + 0.55, 0.05, 0.42, 0.16, HEAD, bevel=0.03)
    box(f"daylight_{'l' if s > 0 else 'r'}", X1 + 0.11, s * (W / 2 - 0.35), FLOOR + 0.7, 0.04, 0.4, 0.03, HEAD)
    box(f"taillight_{'l' if s > 0 else 'r'}", X0 - 0.06, s * (W / 2 - 0.12), 1.4, 0.04, 0.14, 0.8, TAIL, bevel=0.02)
    # retrovisores tipo "orejas de conejo"
    arm = box(f"mirror_arm_{'l' if s > 0 else 'r'}", X1 + 0.15, s * (W / 2 + 0.05), 2.7, 0.35, 0.04, 0.04, BLACK)
    box(f"mirror_{'l' if s > 0 else 'r'}", X1 + 0.32, s * (W / 2 + 0.12), 2.35, 0.08, 0.22, 0.55, BLACK, bevel=0.03)
# logo de Volvo (diagonal) y rejilla
cyl("volvo_ring", X1 + 0.1, 0, FLOOR + 0.62, 0.09, 0.03, SILVER, axis="X", verts=24)
d = box("volvo_bar", X1 + 0.11, 0, FLOOR + 0.62, 0.02, 0.34, 0.035, SILVER)
d.rotation_euler = (math.radians(32), 0, 0)
box("grille", X1 + 0.1, 0, FLOOR + 0.35, 0.03, 1.3, 0.12, BLACK)
# letrero lateral y rótulos TMESA
box("sign_bg_side", X1 - 2.2, -W / 2 - 0.01, 2.55, 1.4, 0.03, 0.22, BLACK)
text_mesh("sign_side", "2 LES ARENES", 0.14, (X1 - 2.2, -W / 2 - 0.03, 2.55), (math.pi / 2, 0, 0), LED)
for side, sy, rz in (("l", W / 2 + 0.01, math.pi), ("r", -W / 2 - 0.01, 0)):
    s = 1 if sy > 0 else -1
    text_mesh(f"tmesa_{side}", "TMESA", 0.32, (X0 + 2.4, sy + s * 0.01, 1.05), (math.pi / 2, 0, rz), WHITE)
    text_mesh(f"terrassa_{side}", "Terrassa", 0.2, (X0 + 4.6, sy + s * 0.01, 1.07), (math.pi / 2, 0, rz), WHITE)
text_mesh("hybrid", "HYBRID", 0.14, (X1 - 4.4, -W / 2 - 0.02, 1.62), (math.pi / 2, 0, 0), WHITE)
text_mesh("route_num_rear", "2", 0.3, (X0 - 0.06, 0, 2.85), (math.pi / 2, 0, -math.pi / 2), LED)

# --- interior mínimo visible por los cristales ------------------------------------
box("interior_floor", 0, 0, FLOOR + 0.02, L - 0.6, W - 0.2, 0.04, GREY)
for i in range(9):
    x = X0 + 1.6 + i * 1.05
    for s in (1, -1):
        if s < 0 and (abs(x - (X1 - 1.15)) < 0.9 or abs(x + 0.25) < 0.9):
            continue
        box(f"seat_{i}{'l' if s > 0 else 'r'}", x, s * 0.72, 0.85, 0.45, 0.9, 0.5, RED_D, bevel=0.05)
    cyl(f"pole_{i}", x + 0.5, 0.0, 1.6, 0.025, 2.4, YELLOW, axis="Z", verts=8)

# --- unir lo que no se anima para tener pocas mallas -----------------------------
keep = {"door_f_a", "door_f_b", "door_m_a", "door_m_b", "wheel_fl", "wheel_fr", "wheel_rl", "wheel_rr", "sign_front", "sign_side"}
static = [o for o in scene.objects if o.type == "MESH" and o.parent is None and o.name not in keep]
for o in scene.objects:
    o.select_set(False)
for o in static:
    o.select_set(True)
bpy.context.view_layer.objects.active = static[0]
bpy.ops.object.join()
bpy.context.object.name = "bus_body"

# raíz
bpy.ops.object.empty_add(location=(0, 0, 0))
root = bpy.context.object
root.name = "Bus"
for o in scene.objects:
    if o.parent is None and o != root:
        o.parent = root

bpy.ops.export_scene.gltf(filepath=OUT, export_format="GLB", export_apply=True, export_yup=True)
print("bus ok", OUT)

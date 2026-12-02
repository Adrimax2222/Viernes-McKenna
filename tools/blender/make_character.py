"""Genera un personaje de Viernes McKenna con MPFB (MakeHuman para Blender)
y lo exporta a .glb para Godot.

    blender -b --python make_character.py -- <id> <salida.glb>

Las fichas de cada personaje están en CHARACTERS (abajo). Cada ficha dice:
  phenotype   cuerpo (sexo, edad, músculo, peso, altura, proporciones, etnia)
  skin        piel de MakeHuman
  hair / eyebrows / eyes / clothes   recursos CC0 del paquete de MakeHuman
  tint        recolorea las texturas de la ropa/pelo (multiplica en HSV)
  extras      piezas modeladas aquí: gafas, barba, auriculares, gorro...
El esqueleto es el "game_engine" de MPFB (nombres de hueso tipo Unreal), así
Godot puede reutilizar animaciones de captura de movimiento.
"""
import bpy, bmesh, sys, os, math, colorsys
import numpy as np
from mathutils import Vector

argv = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
CID = argv[0] if argv else "adri"
OUT = argv[1] if len(argv) > 1 else os.path.abspath(f"{CID}.glb")

import addon_utils
addon_utils.enable("bl_ext.user_default.mpfb", default_set=True)
from bl_ext.user_default.mpfb.services.humanservice import HumanService
from bl_ext.user_default.mpfb.services.objectservice import ObjectService


def age(years):
    if years < 25:
        return 0.1875 + (years - 11) / 14.0 * 0.3125
    return 0.5 + (years - 25) / 65.0 * 0.5


CAUC = {"caucasian": 0.9, "asian": 0.05, "african": 0.05}
CHARACTERS = {
    "adri": {
        "phenotype": {"gender": 1.0, "age": age(19), "muscle": 0.5, "weight": 0.55, "height": 0.55, "proportions": 0.6, "race": CAUC},
        "skin": "young_caucasian_male/young_caucasian_male.mhmat", "eyes": "brown",
        "hair": "short02/short02.mhclo", "hair_tint": (0.0, 0.0, 0.18),
        "eyebrows": "eyebrow001/eyebrow001.mhclo",
        "clothes": ["male_casualsuit02/male_casualsuit02.mhclo", "shoes05/shoes05.mhclo"],
        "tint": {"male_casualsuit02": {"top": (0.0, 0.0, 0.16)}},
        "extras": ["glasses_black", "beard_dark"],
    },
    "victor": {
        "phenotype": {"gender": 1.0, "age": age(20), "muscle": 0.45, "weight": 0.45, "height": 0.62, "proportions": 0.6, "race": CAUC},
        "skin": "young_caucasian_male2/young_caucasian_male2.mhmat", "eyes": "brownlight",
        "hair": "long01/long01.mhclo", "hair_tint": (0.11, 0.5, 0.55),
        "eyebrows": "eyebrow005/eyebrow005.mhclo",
        "clothes": ["male_casualsuit05/male_casualsuit05.mhclo", "shoes02/shoes02.mhclo"],
        "tint": {"male_casualsuit05": {"top": (0.07, 0.45, 0.42)}},
        "extras": ["glasses_clear", "stubble"],
    },
    "aleix": {
        "phenotype": {"gender": 1.0, "age": age(20), "muscle": 0.45, "weight": 0.5, "height": 0.52, "proportions": 0.6, "race": CAUC},
        "skin": "young_caucasian_male/young_caucasian_male.mhmat", "eyes": "brown",
        "hair": "long01/long01.mhclo", "hair_tint": (0.06, 0.45, 0.1),
        "eyebrows": "eyebrow009/eyebrow009.mhclo",
        "clothes": ["male_casualsuit02/male_casualsuit02.mhclo", "shoes06/shoes06.mhclo"],
        "tint": {"male_casualsuit02": {"top": (0.98, 0.65, 0.45)}},
        "extras": ["goatee", "headphones"],
    },
    "gabriel": {
        "phenotype": {"gender": 1.0, "age": age(19), "muscle": 0.8, "weight": 0.55, "height": 0.55, "proportions": 0.65, "race": CAUC},
        "skin": "young_caucasian_male2/young_caucasian_male2.mhmat", "eyes": "blue",
        "hair": "short04/short04.mhclo", "hair_tint": (0.12, 0.55, 0.55),
        "eyebrows": "eyebrow002/eyebrow002.mhclo",
        "clothes": ["male_casualsuit06/male_casualsuit06.mhclo", "shoes05/shoes05.mhclo"],
        "tint": {"male_casualsuit06": {"top": (0.0, 0.0, 0.14)}},
        "extras": ["glasses_round_gold"],
    },
    "dalmau": {
        "phenotype": {"gender": 1.0, "age": age(42), "muscle": 0.4, "weight": 0.25, "height": 0.92, "proportions": 0.7, "race": CAUC},
        "skin": "middleage_caucasian_male/middleage_caucasian_male.mhmat", "eyes": "brown",
        "hair": "short03/short03.mhclo", "hair_tint": (0.0, 0.0, 0.07),
        "eyebrows": "eyebrow006/eyebrow006.mhclo",
        "clothes": ["male_elegantsuit01/male_elegantsuit01.mhclo", "shoes03/shoes03.mhclo"],
        "tint": {},
        "extras": [],
    },
    "joan": {
        "phenotype": {"gender": 1.0, "age": age(55), "muscle": 0.3, "weight": 0.7, "height": 0.25, "proportions": 0.35, "race": CAUC},
        "skin": "old_caucasian_male/old_caucasian_male.mhmat", "eyes": "brownlight",
        "hair": "", "eyebrows": "eyebrow011/eyebrow011.mhclo",
        "clothes": ["male_casualsuit05/male_casualsuit05.mhclo", "shoes01/shoes01.mhclo"],
        "tint": {"male_casualsuit05": {"top": (0.12, 0.75, 0.75)}},
        "extras": ["glasses_small", "comb_over"],
    },
    "valero": {
        "phenotype": {"gender": 1.0, "age": age(68), "muscle": 0.35, "weight": 0.75, "height": 0.4, "proportions": 0.4, "race": CAUC},
        "skin": "old_caucasian_male/old_caucasian_male.mhmat", "eyes": "brown",
        "hair": "short01/short01.mhclo", "hair_tint": (0.0, 0.0, 0.62),
        "eyebrows": "eyebrow011/eyebrow011.mhclo",
        "clothes": ["male_worksuit01/male_worksuit01.mhclo", "shoes03/shoes03.mhclo"],
        "tint": {"male_worksuit01": {"all": (0.0, 0.0, 0.95)}},
        "extras": ["mustache_white", "chef_hat"],
    },
    "quimet": {
        "phenotype": {"gender": 1.0, "age": age(74), "muscle": 0.3, "weight": 0.45, "height": 0.45, "proportions": 0.4, "race": CAUC},
        "skin": "old_caucasian_male/old_caucasian_male.mhmat", "eyes": "grey",
        "hair": "", "eyebrows": "eyebrow011/eyebrow011.mhclo",
        "clothes": ["male_casualsuit05/male_casualsuit05.mhclo", "shoes02/shoes02.mhclo"],
        "tint": {"male_casualsuit05": {"top": (0.17, 0.4, 0.3)}},
        "extras": ["beard_white", "beanie"],
    },
}

C = CHARACTERS[CID]

# ---------------------------------------------------------------------------
# Escena vacía y humano de MPFB
# ---------------------------------------------------------------------------
bpy.ops.wm.read_factory_settings(use_empty=True)
addon_utils.enable("bl_ext.user_default.mpfb", default_set=True)

info = HumanService._create_default_human_info_dict()
info["phenotype"].update({k: v for k, v in C["phenotype"].items() if k != "race"})
info["phenotype"]["race"] = C["phenotype"]["race"]
info["rig"] = "game_engine"
info["eyes"] = "high-poly/high-poly.mhclo"
info["eyebrows"] = C.get("eyebrows", "")
info["eyelashes"] = "eyelashes02/eyelashes02.mhclo"
info["teeth"] = ""
info["tongue"] = ""
info["hair"] = C.get("hair", "")
info["clothes"] = C["clothes"]
info["skin_mhmat"] = C["skin"]
info["skin_material_type"] = "MAKESKIN"
info["eyes_material_type"] = "MAKESKIN"
info["eyes_material_settings"] = {}
info["alternative_materials"] = {}
info["clothes_material_type"] = "MAKESKIN"
settings = HumanService.get_default_deserialization_settings()
settings["subdiv_levels"] = 0
settings["override_skin_model"] = "MAKESKIN"
settings["material_instances"] = "NEVER"
basemesh = HumanService.deserialize_from_dict(info, settings)
rig = ObjectService.find_object_of_type_amongst_nearest_relatives(basemesh, "Skeleton")
print("HUMAN", basemesh.name, "RIG", rig.name if rig else None)

# ---------------------------------------------------------------------------
# Texturas: todo se trabaja sobre las imágenes (así llega bien a Godot)
# ---------------------------------------------------------------------------
TEX_MAX = 1024   # texturas a 1024 como mucho: más estilo PS2 y menos peso


def img_array(img):
    w, h = img.size
    return np.array(img.pixels[:], dtype=np.float32).reshape(h, w, 4)


def img_store(img, px, name):
    new = bpy.data.images.new(f"{CID}_{name}", img.size[0], img.size[1], alpha=True)
    new.pixels[:] = px.ravel()
    new.pack()
    return new


def uv_mask(ob, face_pred, size):
    """Máscara (h, w) de los triángulos UV de las caras que cumplen face_pred(centro_mundo)"""
    w, h = size
    mask = np.zeros((h, w), dtype=np.float32)
    me = ob.data
    uvl = me.uv_layers.active.data
    mw = ob.matrix_world
    for poly in me.polygons:
        cen = mw @ poly.center
        if not face_pred(cen, poly):
            continue
        uvs = [uvl[li].uv for li in poly.loop_indices]
        for k in range(1, len(uvs) - 1):
            tri = np.array([uvs[0], uvs[k], uvs[k + 1]], dtype=np.float32) * np.array([w, h], dtype=np.float32)
            x0, y0 = np.floor(tri.min(axis=0)).astype(int)
            x1, y1 = np.ceil(tri.max(axis=0)).astype(int)
            x0 = max(x0, 0); y0 = max(y0, 0); x1 = min(x1, w - 1); y1 = min(y1, h - 1)
            if x1 < x0 or y1 < y0:
                continue
            xs, ys = np.meshgrid(np.arange(x0, x1 + 1) + 0.5, np.arange(y0, y1 + 1) + 0.5)
            a, b, c = tri
            d = (b[1] - c[1]) * (a[0] - c[0]) + (c[0] - b[0]) * (a[1] - c[1])
            if abs(d) < 1e-9:
                continue
            l1 = ((b[1] - c[1]) * (xs - c[0]) + (c[0] - b[0]) * (ys - c[1])) / d
            l2 = ((c[1] - a[1]) * (xs - c[0]) + (a[0] - c[0]) * (ys - c[1])) / d
            l3 = 1 - l1 - l2
            inside = (l1 >= -0.01) & (l2 >= -0.01) & (l3 >= -0.01)
            mask[y0:y1 + 1, x0:x1 + 1][inside] = 1.0
    return mask


def blur(m, r):
    """Desenfoque de caja separable (bordes suaves para barbas y costuras)"""
    if r <= 0:
        return m
    k = 2 * r + 1
    p = np.pad(m, r, mode="edge")
    c = np.cumsum(p, axis=1)
    m2 = (c[:, k - 1:] - np.concatenate([np.zeros((p.shape[0], 1)), c[:, :-k]], axis=1)) / k
    c = np.cumsum(m2, axis=0)
    return (c[k - 1:, :] - np.concatenate([np.zeros((1, m2.shape[1])), c[:-k, :]], axis=0)) / k


def tint_pixels(px, mask, hsv):
    """Recolorea conservando el sombreado/detalle de la textura original"""
    rgb = px[..., :3]
    lum = rgb @ np.array([0.299, 0.587, 0.114], dtype=np.float32)
    sel = mask > 0.5
    m = float(lum[sel].mean()) if sel.any() else 0.5
    rel = np.clip(lum / max(m, 1e-3), 0.0, 2.2)
    r, g, b = colorsys.hsv_to_rgb(*hsv)
    target = np.stack([rel * r, rel * g, rel * b], axis=-1)
    k = mask[..., None]
    px[..., :3] = np.clip(rgb * (1 - k) + target * k, 0, 1)
    return px


def diffuse_node(ob):
    for slot in ob.material_slots:
        mt = slot.material
        if not mt or not mt.use_nodes:
            continue
        for n in mt.node_tree.nodes:
            if n.type == "TEX_IMAGE" and n.image and "normal" not in n.image.name.lower() and "_ao" not in n.image.name.lower():
                return n
    return None


def obj_with(part):
    for ob in bpy.data.objects:
        if ob.type == "MESH" and part in ob.name.lower():
            return ob
    return None


# referencias de la cara a partir de los ojos
eyes_ob = obj_with("high-poly")
ev = [eyes_ob.matrix_world @ v.co for v in eyes_ob.data.vertices]
eye_c = Vector((sum(p.x for p in ev) / len(ev), sum(p.y for p in ev) / len(ev), sum(p.z for p in ev) / len(ev)))
eye_front = min(p.y for p in ev)
eye_half = (max(p.x for p in ev) - min(p.x for p in ev)) / 2
print("EYES", eye_c, eye_front, eye_half)
print("BODY_UV", [u.name for u in basemesh.data.uv_layers], basemesh.data.uv_layers.active.name, [m.type for m in basemesh.modifiers])
helper_gi = None
for name in ("HelperGeometry", "helper-geometry", "joint-ground"):
    if basemesh.vertex_groups.get(name):
        helper_gi = basemesh.vertex_groups[name].index
        break


def body_face(poly):
    if helper_gi is None:
        return True
    me = basemesh.data
    for vi in poly.vertices:
        for g in me.vertices[vi].groups:
            if g.group == helper_gi and g.weight > 0.1:
                return False
    return True


def beard_region(top, width=1.0, chin_only=False, lip_only=False):
    def pred(cen, poly):
        if not body_face(poly):
            return False
        rel = cen - eye_c
        if rel.y > 0.05:          # solo la parte delantera de la cara
            return False
        if lip_only:
            return -0.07 < rel.z < -0.045 and abs(rel.x) < 0.03 * width
        if chin_only:
            return -0.15 < rel.z < -0.075 and abs(rel.x) < 0.025 * width
        return -0.17 < rel.z < top and abs(rel.x) < 0.075 * width and not (-0.08 < rel.z < -0.05 and abs(rel.x) < 0.022)
    return pred


def paint_skin(region_pred, color, strength, noise=0.5, soft=6):
    mwb = basemesh.matrix_world
    sel = [p for p in basemesh.data.polygons if region_pred(mwb @ p.center, p)]
    print("PAINT faces", len(sel), "left", sum(1 for p in sel if (mwb @ p.center).x < 0), "right", sum(1 for p in sel if (mwb @ p.center).x > 0))
    node = diffuse_node(basemesh)
    if node is None:
        return
    img = node.image
    px = img_array(img)
    m = blur(uv_mask(basemesh, region_pred, img.size), soft)
    rng = np.random.default_rng(3)
    nz = rng.random(m.shape).astype(np.float32)
    nz = blur(nz, 1)
    k = np.clip(m * strength * (1 - noise + noise * nz * 1.6), 0, 1)[..., None]
    px[..., :3] = px[..., :3] * (1 - k) + np.array(color, dtype=np.float32) * k
    node.image = img_store(img, px, "skin")
    if os.environ.get("VMK_DEBUG"):
        dbg = img_store(img, np.dstack([m, m, m, np.ones_like(m)]).astype(np.float32), "mask_skin")
        dbg.filepath_raw = os.path.join(os.path.dirname(OUT), f"dbg_{CID}_skinmask.png"); dbg.file_format = "PNG"; dbg.save()
        node.image.filepath_raw = os.path.join(os.path.dirname(OUT), f"dbg_{CID}_skin.png"); node.image.file_format = "PNG"; node.image.save()


def tint_object(part, regions):
    ob = obj_with(part)
    if ob is None:
        return
    node = diffuse_node(ob)
    if node is None:
        return
    img = node.image
    px = img_array(img)
    waist = eye_c.z - 0.62   # altura de la cintura aprox.
    for region, hsv in regions.items():
        if region == "top":
            m = uv_mask(ob, lambda c, p: c.z > waist, img.size)
        elif region == "bottom":
            m = uv_mask(ob, lambda c, p: c.z <= waist, img.size)
        else:
            m = np.ones(px.shape[:2], dtype=np.float32)
        px = tint_pixels(px, blur(m, 2), hsv)
    node.image = img_store(img, px, part)
    if os.environ.get("VMK_DEBUG"):
        print("UVLAYERS", part, [u.name for u in ob.data.uv_layers], ob.data.uv_layers.active.name)
        node.image.filepath_raw = os.path.join(os.path.dirname(OUT), f"dbg_{CID}_{part}.png"); node.image.file_format = "PNG"; node.image.save()


for part, regions in C.get("tint", {}).items():
    tint_object(part, regions)
if C.get("hair") and "hair_tint" in C:
    tint_object(C["hair"].split("/")[0], {"all": C["hair_tint"]})

# ---------------------------------------------------------------------------
# Piezas extra modeladas aquí, pegadas al hueso de la cabeza
# ---------------------------------------------------------------------------
def mat(name, color, rough=0.5, metal=0.0, alpha=1.0):
    m = bpy.data.materials.new(f"{CID}_{name}")
    m.use_nodes = True
    p = m.node_tree.nodes.get("Principled BSDF")
    p.inputs["Base Color"].default_value = (*color, 1.0)
    p.inputs["Roughness"].default_value = rough
    p.inputs["Metallic"].default_value = metal
    if alpha < 1.0:
        p.inputs["Alpha"].default_value = alpha
    return m


def attach(ob, bone="head"):
    mwi = ob.matrix_world.copy()
    ob.parent = rig
    ob.parent_type = "BONE"
    ob.parent_bone = bone
    bpy.context.view_layer.update()
    ob.matrix_world = mwi


def glasses(frame_col, lens_alpha, round_=False, small=False):
    ez = eye_c.z + 0.002
    fy = eye_front - 0.016
    sep = eye_half - 0.0125                # centro de cada ojo
    r = 0.021 if not small else 0.016
    th = 0.0022 if round_ else 0.0032
    parts = []
    frame = mat("frame", frame_col, 0.35, 0.7 if round_ else 0.0)
    for sx in (-1, 1):
        bpy.ops.mesh.primitive_torus_add(major_radius=r, minor_radius=th, major_segments=32, minor_segments=8,
            location=(eye_c.x + sx * sep, fy, ez), rotation=(math.pi / 2, 0, 0))
        t = bpy.context.active_object
        if not round_:
            t.scale = (1.2, 1.0, 0.85)
        t.data.materials.append(frame)
        parts.append(t)
        bpy.ops.mesh.primitive_circle_add(vertices=32, radius=r * 0.96, fill_type="NGON", location=(eye_c.x + sx * sep, fy + 0.0005, ez), rotation=(math.pi / 2, 0, 0))
        lens = bpy.context.active_object
        if not round_:
            lens.scale = (1.2, 1.0, 0.85)
        lens.data.materials.append(mat("lens", (0.8, 0.88, 0.92), 0.05, 0.0, lens_alpha))
        parts.append(lens)
        # patilla hasta la oreja
        tx = eye_c.x + sx * (sep + r * (1.2 if not round_ else 1.0))
        bpy.ops.mesh.primitive_cylinder_add(vertices=6, radius=0.0018, depth=0.105, location=(tx, fy + 0.052, ez + 0.004), rotation=(math.pi / 2, 0, 0))
        tm = bpy.context.active_object
        tm.data.materials.append(frame)
        parts.append(tm)
    bpy.ops.mesh.primitive_cylinder_add(vertices=6, radius=0.0018, depth=max(0.004, sep * 2 - r * 2.2), location=(eye_c.x, fy, ez + 0.006), rotation=(0, math.pi / 2, 0))
    br = bpy.context.active_object
    br.data.materials.append(frame)
    parts.append(br)
    for p in parts:
        attach(p)


DARK = (0.035, 0.028, 0.022)
for ex in C.get("extras", []):
    if ex == "glasses_black":
        glasses((0.02, 0.02, 0.02), 0.12)
    elif ex == "glasses_clear":
        glasses((0.78, 0.8, 0.84), 0.08)
    elif ex == "glasses_round_gold":
        glasses((0.85, 0.65, 0.25), 0.08, round_=True)
    elif ex == "glasses_small":
        glasses((0.25, 0.2, 0.15), 0.1, round_=True, small=True)
    elif ex == "beard_dark":
        paint_skin(beard_region(-0.035), DARK, 0.8, 0.55, 16)
    elif ex == "stubble":
        paint_skin(beard_region(-0.04), (0.45, 0.33, 0.2), 0.3, 0.8, 14)
    elif ex == "goatee":
        paint_skin(beard_region(0, chin_only=True, width=1.3), DARK, 0.85, 0.45, 10)
        paint_skin(beard_region(0, lip_only=True, width=1.4), DARK, 0.8, 0.45, 8)
    elif ex == "beard_white":
        paint_skin(beard_region(-0.03, width=1.1), (0.86, 0.84, 0.8), 0.9, 0.4, 14)
    elif ex == "mustache_white":
        paint_skin(beard_region(0, lip_only=True, width=1.8), (0.9, 0.88, 0.84), 0.9, 0.35, 10)
    elif ex == "comb_over":
        paint_skin(lambda c, p: body_face(p) and (c - eye_c).z > 0.07 and (c - eye_c).y > 0.0, (0.3, 0.26, 0.22), 0.45, 0.85, 3)
    elif ex == "headphones":
        neck_z = eye_c.z - 0.17
        bpy.ops.mesh.primitive_torus_add(major_radius=0.085, minor_radius=0.011, major_segments=32, minor_segments=10,
            location=(eye_c.x, eye_c.y + 0.07, neck_z), rotation=(0.25, 0, 0))
        hp = bpy.context.active_object
        hp.data.materials.append(mat("headphones", (0.93, 0.93, 0.9), 0.3))
        attach(hp, "neck_01")
    elif ex == "beanie":
        bpy.ops.mesh.primitive_uv_sphere_add(segments=28, ring_count=14, radius=0.105, location=(eye_c.x, eye_c.y + 0.065, eye_c.z + 0.065))
        b = bpy.context.active_object
        b.scale = (1.0, 1.08, 0.86)
        b.data.materials.append(mat("beanie", (0.42, 0.1, 0.08), 0.95))
        attach(b)
        bpy.ops.mesh.primitive_uv_sphere_add(segments=12, ring_count=8, radius=0.028, location=(eye_c.x, eye_c.y + 0.06, eye_c.z + 0.165))
        pp = bpy.context.active_object
        pp.data.materials.append(mat("pompom", (0.9, 0.86, 0.8), 1.0))
        attach(pp)
    elif ex == "chef_hat":
        bpy.ops.mesh.primitive_cylinder_add(vertices=28, radius=0.1, depth=0.07, location=(eye_c.x, eye_c.y + 0.06, eye_c.z + 0.1))
        band = bpy.context.active_object
        band.data.materials.append(mat("chef", (0.95, 0.95, 0.93), 0.8))
        attach(band)
        bpy.ops.mesh.primitive_uv_sphere_add(segments=28, ring_count=14, radius=0.12, location=(eye_c.x, eye_c.y + 0.06, eye_c.z + 0.17))
        top = bpy.context.active_object
        top.scale = (1.0, 1.0, 0.7)
        top.data.materials.append(mat("chef2", (0.97, 0.97, 0.95), 0.85))
        attach(top)

# Texturas más ligeras (estilo PS2)
for img in bpy.data.images:
    if img.size[0] > TEX_MAX:
        img.scale(TEX_MAX, TEX_MAX * img.size[1] // img.size[0])
        img.pack()

# ---------------------------------------------------------------------------
# Limpieza y exportación
# ---------------------------------------------------------------------------
# las mallas de ayuda (helpers) se ocultan con un modificador Mask: se aplica al exportar
for ob in bpy.data.objects:
    if ob.type == "MESH":
        for m in ob.modifiers:
            if m.type == "SUBSURF":
                m.levels = 0
                m.render_levels = 0

# Animaciones de captura (Universal Animation Library, CC0) horneadas en este esqueleto
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from bake_anims import bake_library
UAL = os.environ.get("VMK_UAL", r"C:\Users\adrim\Documents\ViernesAssets\downloads\UAL\Universal Animation Library[Standard]\Unreal-Godot\UAL1_Standard.glb")
if os.path.exists(UAL) and not os.environ.get("VMK_NO_ANIM"):
    bake_library(rig, UAL)

bpy.ops.object.select_all(action="SELECT")
os.makedirs(os.path.dirname(OUT), exist_ok=True)
bpy.ops.export_scene.gltf(
    filepath=OUT, export_format="GLB", use_selection=True,
    export_apply=True, export_skins=True, export_animations=True, export_animation_mode="NLA_TRACKS", export_force_sampling=True, export_optimize_animation_size=True,
    export_yup=True, export_image_format="AUTO", export_materials="EXPORT",
)
print("EXPORTED", OUT)

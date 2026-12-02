"""Utilidades para montar decorados en Blender con recursos CC0 de Poly Haven.
Coordenadas en "estilo Godot" (x derecha, y arriba, z hacia la cámara) para que
cuadren con los scripts del juego: Blender (x, y, z) = Godot (x, -z, y).
"""
import bpy, os, math
from mathutils import Vector

PH = r"C:\Users\adrim\Documents\ViernesAssets\polyhaven"


def g2b(x, y, z):
    return Vector((x, -z, y))


def reset():
    bpy.ops.wm.read_factory_settings(use_empty=True)


def pbr(name, tex, scale=1.0, tint=None, rough=None):
    """Material PBR con texturas de Poly Haven (diff/nor/rough) y coordenadas de caja"""
    m = bpy.data.materials.new(name)
    m.use_nodes = True
    nt = m.node_tree
    p = nt.nodes["Principled BSDF"]
    d = os.path.join(PH, "textures", tex)
    def img(kind, colorspace):
        for ext in ("jpg", "png"):
            f = os.path.join(d, f"{tex}_{kind}.{ext}")
            if os.path.exists(f):
                n = nt.nodes.new("ShaderNodeTexImage")
                n.image = bpy.data.images.load(f, check_existing=True)
                n.image.colorspace_settings.name = colorspace
                return n
        return None
    uv = nt.nodes.new("ShaderNodeUVMap")
    mp = nt.nodes.new("ShaderNodeMapping")
    mp.inputs["Scale"].default_value = (scale, scale, scale)
    nt.links.new(uv.outputs["UV"], mp.inputs["Vector"])
    dif = img("diff", "sRGB")
    if dif:
        nt.links.new(mp.outputs["Vector"], dif.inputs["Vector"])
        nt.links.new(dif.outputs["Color"], p.inputs["Base Color"])
    ro = img("rough", "Non-Color")
    if ro and rough is None:
        nt.links.new(mp.outputs["Vector"], ro.inputs["Vector"])
        nt.links.new(ro.outputs["Color"], p.inputs["Roughness"])
    elif rough is not None:
        p.inputs["Roughness"].default_value = rough
    no = img("nor", "Non-Color")
    if no:
        nm = nt.nodes.new("ShaderNodeNormalMap")
        nt.links.new(mp.outputs["Vector"], no.inputs["Vector"])
        nt.links.new(no.outputs["Color"], nm.inputs["Color"])
        nt.links.new(nm.outputs["Normal"], p.inputs["Normal"])
    return m


def flat(name, color, rough=0.6, metal=0.0, emit=0.0):
    m = bpy.data.materials.new(name)
    m.use_nodes = True
    p = m.node_tree.nodes["Principled BSDF"]
    p.inputs["Base Color"].default_value = (*color, 1)
    p.inputs["Roughness"].default_value = rough
    p.inputs["Metallic"].default_value = metal
    if emit > 0:
        p.inputs["Emission Color"].default_value = (*color, 1)
        p.inputs["Emission Strength"].default_value = emit
    return m


def box(name, size_g, pos_g, mat, uv_world=True):
    """Caja con tamaño/posición en coordenadas Godot; UVs en metros (texturas a escala real)"""
    sx, sy, sz = size_g
    bpy.ops.mesh.primitive_cube_add(size=1, location=g2b(*pos_g))
    o = bpy.context.active_object
    o.name = name
    o.scale = (sx, sz, sy)
    bpy.ops.object.transform_apply(scale=True)
    if uv_world:
        cube_uv(o)
    o.data.materials.append(mat)
    return o


def cube_uv(o, s=1.0):
    """Proyección de caja en coordenadas del mundo: 1 unidad UV = 1 metro"""
    me = o.data
    if not me.uv_layers:
        me.uv_layers.new()
    uv = me.uv_layers.active.data
    mw = o.matrix_world
    for poly in me.polygons:
        n = poly.normal
        ax = max(range(3), key=lambda i: abs(n[i]))
        for li in poly.loop_indices:
            co = mw @ me.vertices[me.loops[li].vertex_index].co
            if ax == 0:
                uv[li].uv = (co.y * s, co.z * s)
            elif ax == 1:
                uv[li].uv = (co.x * s, co.z * s)
            else:
                uv[li].uv = (co.x * s, co.y * s)


def model(name, pos_g, rot_y_deg=0.0, scale=1.0, on_floor=True, fit_height=None):
    """Importa un modelo glTF de Poly Haven y lo coloca (posición Godot, giro Y Godot)"""
    d = os.path.join(PH, "models", name)
    f = next((os.path.join(d, x) for x in os.listdir(d) if x.endswith(".gltf")), None)
    before = set(bpy.data.objects)
    bpy.ops.import_scene.gltf(filepath=f)
    new = [o for o in bpy.data.objects if o not in before]
    root = bpy.data.objects.new(name, None)
    bpy.context.collection.objects.link(root)
    for o in new:
        if o.parent is None:
            o.parent = root
    bpy.context.view_layer.update()
    # medidas para apoyar en el suelo y ajustar altura
    pts = []
    for o in new:
        if o.type == "MESH":
            pts += [o.matrix_world @ Vector(c) for c in o.bound_box]
    mn = Vector((min(p.x for p in pts), min(p.y for p in pts), min(p.z for p in pts)))
    mx = Vector((max(p.x for p in pts), max(p.y for p in pts), max(p.z for p in pts)))
    k = scale
    if fit_height:
        k = fit_height / max(mx.z - mn.z, 1e-4)
    root.scale = (k, k, k)
    root.rotation_euler = (0, 0, math.radians(rot_y_deg))
    root.location = g2b(*pos_g) - Vector((0, 0, mn.z * k if on_floor else 0))
    bpy.context.view_layer.update()
    print("MODEL", name, "size", tuple(round(v, 2) for v in (mx - mn) * k))
    return root


def export(path):
    os.makedirs(os.path.dirname(path), exist_ok=True)
    bpy.ops.object.select_all(action="SELECT")
    bpy.ops.export_scene.gltf(filepath=path, export_format="GLB", use_selection=True, export_apply=True,
                              export_lights=False, export_cameras=False, export_image_format="JPEG", export_jpeg_quality=88)
    print("EXPORTED", path)

"""Reasigna animaciones de captura (Universal Animation Library, CC0) al
esqueleto de un personaje de MPFB y las hornea como acciones propias.

Método: para cada hueso, la rotación en el mundo del personaje es la del
esqueleto de origen multiplicada por la diferencia entre las dos posturas de
reposo (A-pose de ambos). La cadera se mueve escalada por la altura.
Se usa desde make_character.py: bake_library(rig, ual_path, nombres)
"""
import bpy
from mathutils import Matrix, Quaternion, Vector

import os
LOCAL_COPY = os.environ.get("VMK_LEG_LOCAL", "0") == "1"   # probado: peor (piernas abiertas)

DEFAULT = {
    "Idle_Loop": "idle", "Idle_Talking_Loop": "talk", "Walk_Loop": "walk", "Jog_Fwd_Loop": "run",
    "Walk_Formal_Loop": "walk_formal", "Sitting_Idle_Loop": "sit", "Sitting_Talking_Loop": "sit_talk",
    "Sitting_Enter": "sit_down", "Sitting_Exit": "stand_up", "Interact": "interact",
    "PickUp_Table": "pick_up", "Driving_Loop": "drive", "Hit_Chest": "flinch", "Crouch_Idle_Loop": "crouch",
    "Fixing_Kneeling": "kneel",
}


def _world_rot(arm, pb):
    return (arm.matrix_world @ pb.matrix).to_quaternion()


def bake_library(tgt_arm, ual_path, names=None):
    names = names or DEFAULT
    before = set(bpy.data.objects)
    acts_before = set(bpy.data.actions)
    bpy.ops.import_scene.gltf(filepath=ual_path)
    new_objs = [o for o in bpy.data.objects if o not in before]
    src_arm = next(o for o in new_objs if o.type == "ARMATURE")
    src_actions = {a.name: a for a in bpy.data.actions if a not in acts_before}
    print("UAL actions", len(src_actions))
    # correspondencia de huesos por nombre (sin mayúsculas)
    src_by_low = {b.name.lower(): b.name for b in src_arm.data.bones}
    pairs = []
    for b in tgt_arm.data.bones:
        sname = src_by_low.get(b.name.lower())
        if sname:
            pairs.append((b.name, sname))
    print("mapped bones", len(pairs), "of", len(tgt_arm.data.bones))
    tgt_bones = tgt_arm.data.bones
    src_bones = src_arm.data.bones
    tw = tgt_arm.matrix_world.to_quaternion()
    sw = src_arm.matrix_world.to_quaternion()
    # rotaciones de reposo en el mundo
    rest_t = {n: tw @ tgt_bones[n].matrix_local.to_quaternion() for n, _ in pairs}
    rest_s = {s: sw @ src_bones[s].matrix_local.to_quaternion() for _, s in pairs}
    # las posturas de reposo no son iguales (A-pose vs T-pose): se gira el reposo del
    # personaje para que cada hueso apunte como el de origen, y así copiar direcciones
    align = {}
    for t, s in pairs:
        dt = rest_t[t] @ Vector((0, 1, 0))
        ds = rest_s[s] @ Vector((0, 1, 0))
        align[t] = dt.rotation_difference(ds)
    # escala de la cadera (altura de la pelvis en reposo)
    def hip_h(arm, name):
        return (arm.matrix_world @ arm.data.bones[name].head_local).z
    hip_t_name = next((t for t, s in pairs if t.lower() == "pelvis"), None)
    hip_s_name = src_by_low.get("pelvis")
    hscale = hip_h(tgt_arm, hip_t_name) / max(hip_h(src_arm, hip_s_name), 1e-4) if hip_t_name else 1.0
    order = [b.name for b in tgt_bones]   # padres antes que hijos
    mapped = dict(pairs)
    tgt_arm.animation_data_create()
    src_arm.animation_data_create()
    out = []
    sc = bpy.context.scene
    for sname, short in names.items():
        act = src_actions.get(sname)
        if act is None:
            # el importador a veces añade sufijos
            act = next((a for n, a in src_actions.items() if n.startswith(sname)), None)
        if act is None:
            print("missing", sname)
            continue
        src_arm.animation_data.action = act
        f0, f1 = int(act.frame_range[0]), int(act.frame_range[1])
        new = bpy.data.actions.new(short)
        new.use_fake_user = True
        tgt_arm.animation_data.action = new
        for fr in range(f0, f1 + 1):
            sc.frame_set(fr)
            # rotación deseada en el espacio de la armadura del personaje
            want = {}
            for t, s in pairs:
                ws = _world_rot(src_arm, src_arm.pose.bones[s])
                wt = ws @ rest_s[s].inverted() @ align[t] @ rest_t[t]
                want[t] = tw.inverted() @ wt
            posed = {}
            for name in order:
                bone = tgt_bones[name]
                pb = tgt_arm.pose.bones[name]
                par = bone.parent
                rest_local = bone.matrix_local.to_quaternion()
                if par is not None:
                    par_rest = par.matrix_local.to_quaternion()
                    par_pose = posed.get(par.name, par_rest)
                    base = par_pose @ (par_rest.inverted() @ rest_local)
                else:
                    base = rest_local
                if name in want:
                    q = base.inverted() @ want[name]
                    if LOCAL_COPY and any(name.startswith(p) for p in ("thigh", "calf", "foot", "ball")):
                        # piernas: mismo convenio de ejes (tipo Unreal) en los dos esqueletos
                        sp = src_arm.pose.bones[mapped[name]]
                        sp_q = sp.rotation_quaternion if sp.rotation_mode == "QUATERNION" else sp.rotation_euler.to_quaternion()
                        q = sp_q.copy()
                    pb.rotation_mode = "QUATERNION"
                    pb.rotation_quaternion = q
                    pb.keyframe_insert("rotation_quaternion", frame=fr - f0)
                    posed[name] = base @ q
                else:
                    posed[name] = base @ pb.rotation_quaternion
            # cadera: posición
            if hip_t_name and hip_s_name:
                spb = src_arm.pose.bones[hip_s_name]
                sw_head = src_arm.matrix_world @ spb.head
                src_rest_head = src_arm.matrix_world @ src_bones[hip_s_name].head_local
                delta = (sw_head - src_rest_head) * hscale
                tgt_rest_head = tgt_arm.matrix_world @ tgt_bones[hip_t_name].head_local
                want_head = tgt_arm.matrix_world.inverted() @ (tgt_rest_head + delta)
                tb = tgt_bones[hip_t_name]
                loc = tb.matrix_local.inverted() @ want_head
                tpb = tgt_arm.pose.bones[hip_t_name]
                tpb.location = loc
                tpb.keyframe_insert("location", frame=fr - f0)
        out.append(new)
        print("baked", short, f1 - f0 + 1, "frames")
    # fuera el esqueleto de origen
    for o in new_objs:
        bpy.data.objects.remove(o, do_unlink=True)
    for a in src_actions.values():
        bpy.data.actions.remove(a)
    # cada acción en su pista NLA para que el exportador las saque todas
    tgt_arm.animation_data.action = None
    for a in out:
        tr = tgt_arm.animation_data.nla_tracks.new()
        tr.name = a.name
        st = tr.strips.new(a.name, 0, a)
    for pb in tgt_arm.pose.bones:
        pb.rotation_quaternion = Quaternion()
        pb.location = Vector()
    return out

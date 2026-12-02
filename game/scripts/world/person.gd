class_name Person
extends CharacterBody3D
## Personaje 3D. Cada uno es una escena en scenes/characters/<id>.tscn:
##   Person (este script)  -> cuerpo físico (cápsula) que choca con el escenario
##     Model               -> el modelo assets/models/characters/<id>.glb
##     Shape               -> la cápsula de colisión
##     Shadow              -> sombra suave bajo los pies
## Articulaciones del modelo: hips, torso, neck, head, thigh_R/L, knee_R/L,
## shoulder_R/L, elbow_R/L, hand_R/L. Índice 0 = derecha, 1 = izquierda.
## Cara pintada con texturas por expresión, boca y parpadeo (assets/faces).

const LOOKS := {
	"adri": {"height": 1.0, "blip": 1}, "victor": {"height": 1.03, "blip": 2},
	"aleix": {"height": 1.0, "blip": 3}, "gabriel": {"height": 1.0, "blip": 4},
	"dalmau": {"height": 1.1, "blip": 1}, "joan": {"height": 0.9, "blip": 3},
	"valero": {"height": 0.96, "blip": 0},
}
const POSES := {
	"stand": {"hipsY": 0.92, "thigh": 0.0, "knee": 0.0, "torso": 0.0},
	"sofa": {"hipsY": 0.6, "thigh": -1.25, "knee": 1.25, "torso": -0.08},
	"floorSit": {"hipsY": 0.12, "thigh": -1.45, "knee": 0.15, "torso": 0.05},
	"lying": {"hipsY": 0.12, "thigh": -1.55, "knee": 0.02, "torso": -1.5},
	"lean": {"hipsY": 0.88, "thigh": -0.3, "knee": 0.35, "torso": 0.62},
	"bench": {"hipsY": 0.62, "thigh": -1.45, "knee": 1.4, "torso": -0.06},
}

## Identificador del personaje (adri, victor, aleix, gabriel, dalmau, joan, valero)
@export var id := ""
## Postura inicial
@export_enum("stand", "sofa", "floorSit", "lying", "lean", "bench") var start_pose := "stand"
var height := 1.0
var blip_index := 1
var hips: Node3D
var torso: Node3D
var neck: Node3D
var head: Node3D
var thighs: Array[Node3D] = []
var knees: Array[Node3D] = []
var shoulders: Array[Node3D] = []
var elbows: Array[Node3D] = []
var hands: Array[Node3D] = []
var face_mat: StandardMaterial3D
var pose := {}
var walk := 0.0
var phase := 0.0
var run_k := 0.0
var expr := "neutral"
var talking := false
var holding := false
var busy := false
var look_target = null       # Vector3 o null
var _blink_t := 2.0
var _t := 0.0
var _face_cache := {}


static func create(person_id: String) -> Person:
	var p: Person = load("res://scenes/characters/%s.tscn" % person_id).instantiate()
	return p


func _ready() -> void:
	if hips == null:
		if id == "":
			id = String(name).to_lower()
		if not force_legacy and ResourceLoader.exists(HD_PATH % id):
			_setup_hd()
			return
		var model := get_node_or_null("Model")
		if model:
			_setup(model)


# ---------------------------------------------------------------------------
# Modo HD: personaje generado en Blender (MPFB) con animaciones de captura.
# Mantiene la misma interfaz (stride, set_pose, look_at_point, hands, head...)
# para que las escenas no tengan que cambiar: las poses y el andar se
# convierten en animaciones, y lo que antes eran giros de articulaciones a mano
# se ignora (de eso se encargan ahora las animaciones).
# ---------------------------------------------------------------------------
const HD_PATH := "res://assets/characters/%s.glb"
static var force_legacy := false   # pruebas: usar los modelos antiguos
var hd := false
var hd_model: Node3D
var skel: Skeleton3D
var anim: AnimationPlayer
var _base_anim := "idle"
var _cur_anim := ""
var _head_bone := -1
var _neck_bone := -1
var _look_yaw := 0.0
var _look_pitch := 0.0
var _look_on := 0.0
var _lying := false


func _attach(bone: String, n: String) -> Node3D:
	var ba := BoneAttachment3D.new()
	ba.name = n
	ba.bone_name = bone
	skel.add_child(ba)
	return ba


func _setup_hd() -> void:
	hd = true
	motion_mode = CharacterBody3D.MOTION_MODE_FLOATING
	var old := get_node_or_null("Model")
	if old:
		old.free()
	hd_model = load(HD_PATH % id).instantiate()
	hd_model.name = "HD"
	add_child(hd_model)
	skel = hd_model.find_children("*", "Skeleton3D", true, false)[0]
	anim = hd_model.find_children("*", "AnimationPlayer", true, false)[0]
	anim.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
	for a in ["idle", "walk", "run", "sit", "talk", "sit_talk", "drive", "crouch", "walk_formal", "kneel"]:
		if anim.has_animation(a):
			anim.get_animation(a).loop_mode = Animation.LOOP_LINEAR
	_head_bone = skel.find_bone("head")
	_neck_bone = skel.find_bone("neck_01")
	head = _attach("head", "HeadAttach")
	neck = _attach("neck_01", "NeckAttach")
	torso = _attach("spine_03", "ChestAttach")
	hips = _attach("pelvis", "HipsAttach")
	hands.append(_attach("hand_r", "HandR"))
	hands.append(_attach("hand_l", "HandL"))
	# piezas "falsas" para que el código de poses a mano no falle
	for arr in [thighs, knees, shoulders, elbows]:
		for i in 2:
			var d := Node3D.new()
			d.name = "Unused"
			add_child(d)
			arr.append(d)
	var look: Dictionary = LOOKS.get(id, {})
	blip_index = look.get("blip", 1)
	set_pose(start_pose)
	anim.seek(randf() * 1.5, true)


func _play(a: String, blend := 0.25, spd := 1.0) -> void:
	if not anim or not anim.has_animation(a):
		return
	if a != _cur_anim:
		anim.play(a, blend)
		_cur_anim = a
	anim.speed_scale = spd


func _hd_pose(kind: String) -> void:
	_lying = kind == "lying"
	match kind:
		"sofa", "bench":
			_base_anim = "sit"
		"floorSit":
			# sentado en el suelo: de rodillas (antes era agachado en cuclillas y se veía raro)
			_base_anim = "kneel" if anim.has_animation("kneel") else ("crouch" if anim.has_animation("crouch") else "sit")
		_:
			_base_anim = "idle"
	hd_model.rotation = Vector3(-PI / 2, 0, 0) if _lying else Vector3.ZERO
	hd_model.position = Vector3(0, 0.12, -0.85) if _lying else Vector3.ZERO
	_play(_base_anim, 0.0 if _cur_anim == "" else 0.35)


func _process_hd(dt: float) -> void:
	_t += dt
	# andar / correr / quieto (con o sin hablar)
	var seated := _base_anim == "sit"
	if walk > 0.5 and not _lying:
		if run_k > 0.5:
			_play("run", 0.2, clampf(phase_speed / 3.6, 0.7, 1.4))
		else:
			_play("walk", 0.2, clampf(phase_speed / 1.5, 0.6, 1.5))
	elif talking and not _lying:
		_play("sit_talk" if seated else "talk", 0.3)
	else:
		_play(_base_anim, 0.35)
	anim.advance(dt)
	# cámara subjetiva: si la escena oculta la cabeza (head.visible = false), en el
	# modelo HD se encoge el hueso de la cabeza para que la cámara no quede dentro
	if _head_bone >= 0 and head and not head.visible:
		skel.set_bone_pose_scale(_head_bone, Vector3.ONE * 0.001)
	# la cabeza mira por encima de la animación
	_look_on = maxf(0.0, _look_on - dt * 1.5)
	if _head_bone >= 0 and _look_on > 0.0:
		var q := Quaternion.from_euler(Vector3(_look_pitch, _look_yaw, 0) * minf(1.0, _look_on))
		skel.set_bone_pose_rotation(_head_bone, skel.get_bone_pose_rotation(_head_bone) * q)


var phase_speed := 0.0


func _setup(model: Node) -> void:
	motion_mode = CharacterBody3D.MOTION_MODE_FLOATING
	if id == "":
		id = String(name).to_lower()
	var look: Dictionary = LOOKS.get(id, {})
	height = look.get("height", 1.0)
	blip_index = look.get("blip", 1)
	hips = model.find_child("hips", true, false)
	torso = model.find_child("torso", true, false)
	neck = model.find_child("neck", true, false)
	head = model.find_child("head", true, false)
	for s in ["R", "L"]:
		thighs.append(model.find_child("thigh_" + s, true, false))
		knees.append(model.find_child("knee_" + s, true, false))
		shoulders.append(model.find_child("shoulder_" + s, true, false))
		elbows.append(model.find_child("elbow_" + s, true, false))
		hands.append(model.find_child("hand_" + s, true, false))
	# three.js usa orden de Euler XYZ; Godot por defecto YXZ
	for n in [hips, torso, neck, head] + thighs + knees + shoulders + elbows + hands:
		if n:
			n.rotation_order = EULER_ORDER_XYZ
	var fm := model.find_child("face_mesh", true, false) as MeshInstance3D
	if fm:
		var m := fm.get_active_material(0)
		if m is StandardMaterial3D:
			face_mat = m.duplicate()
			fm.set_surface_override_material(0, face_mat)
	set_pose(start_pose)
	_blink_t = randf_range(1.0, 4.0)


func set_pose(kind: String) -> void:
	pose = POSES[kind]
	if hd:
		_hd_pose(kind)
		return
	apply_pose(pose)


func apply_pose(P: Dictionary, spread := 0.08) -> void:
	if hd:
		_hd_pose("stand" if P.hipsY > 0.8 else ("bench" if P.hipsY > 0.4 else ("lying" if P.torso < -1.0 else "floorSit")))
		return
	hips.position.y = P.hipsY * height if P.hipsY > 0.8 else P.hipsY
	torso.rotation.x = P.torso
	for i in 2:
		thighs[i].rotation.x = P.thigh
		knees[i].rotation.x = P.knee
		thighs[i].rotation.z = (1.0 if i == 1 else -1.0) * spread * (1.2 if P.thigh < -1.0 else 0.3)


static func lerp_pose(A: Dictionary, B: Dictionary, k: float) -> Dictionary:
	var o := {}
	for key in A:
		o[key] = lerpf(A[key], B[key], k)
	return o


## Brazo: índice 0 derecha / 1 izquierda (rotaciones como en la web)
func set_arm(i: int, sx: float, sz: float, ex: float) -> void:
	if hd:
		return
	shoulders[i].rotation = Vector3(sx, 0, sz)
	elbows[i].rotation = Vector3(ex, 0, 0)


func tween_arm(i: int, sx: float, sz: float, ex: float, d := 0.5) -> Tween:
	if hd:
		var tw0 := create_tween()
		tw0.tween_interval(d)
		return tw0
	var tw := create_tween().set_parallel(true).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tw.tween_property(shoulders[i], "rotation", Vector3(sx, 0, sz), d)
	tw.tween_property(elbows[i], "rotation", Vector3(ex, 0, 0), d)
	return tw


func side(i: int) -> float:
	return -1.0 if i == 0 else 1.0


## Ciclo de andar/correr (velocidad real en m/s)
func stride(dt: float, speed: float) -> void:
	if hd:
		walk += ((1.0 if speed > 0.05 else 0.0) - walk) * minf(1.0, dt * 8.0)
		run_k += (clampf((speed - 2.2) / 1.2, 0.0, 1.0) - run_k) * minf(1.0, dt * 6.0)
		phase_speed = speed
		return
	walk += ((1.0 if speed > 0.05 else 0.0) - walk) * minf(1.0, dt * 6.0)
	var target_run := clampf((speed - 1.9) / 1.6, 0.0, 1.0)
	run_k += (target_run - run_k) * minf(1.0, dt * 5.0)
	var rk := run_k
	phase += dt * speed * (5.2 - rk * 1.6)
	var w := walk
	var ph := phase
	for i in 2:
		var s := sin(ph + i * PI)
		thighs[i].rotation.x = pose.thigh * (1.0 - w) + (s * (0.5 + rk * 0.35) - rk * 0.15) * w
		knees[i].rotation.x = pose.knee * (1.0 - w) + maxf(0.0, -cos(ph + i * PI)) * (0.85 + rk * 0.7) * w + rk * 0.15 * w
	if not holding and not busy:
		for i in 2:
			var sh := shoulders[i]
			sh.rotation.x = -sin(ph + i * PI) * (0.4 + rk * 0.35) * w + (1.0 - w) * sh.rotation.x * 0.98
			sh.rotation.z = side(i) * (0.08 + rk * 0.06) * w + (1.0 - w) * sh.rotation.z
			elbows[i].rotation.x = (-0.25 - rk * 0.9 - maxf(0.0, sin(ph + i * PI)) * 0.3) * w + (1.0 - w) * elbows[i].rotation.x
	hips.position.y = pose.hipsY * (height if pose.hipsY > 0.8 else 1.0) - absf(cos(ph)) * (0.025 + rk * 0.03) * w
	torso.rotation.y = sin(ph) * (0.06 + rk * 0.04) * w
	torso.rotation.x = pose.torso * (1.0 - w) + (rk * 0.2 + 0.03) * w
	hips.rotation.y = -sin(ph) * 0.07 * w


## Gesto al hablar (levanta un brazo y vuelve)
func gesture() -> void:
	if hd:
		return
	if busy or holding:
		return
	var i := randi() % 2
	busy = true
	var s0 := shoulders[i].rotation
	var e0 := elbows[i].rotation
	var tw := create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tw.tween_property(shoulders[i], "rotation", Vector3(-0.6, 0, side(i) * 0.25), 0.35)
	tw.parallel().tween_property(elbows[i], "rotation", Vector3(-1.4, 0, 0), 0.35)
	tw.tween_interval(0.9)
	tw.tween_property(shoulders[i], "rotation", s0, 0.5)
	tw.parallel().tween_property(elbows[i], "rotation", e0, 0.5)
	tw.tween_callback(func(): busy = false)


func look_at_point(target: Vector3, k: float) -> void:
	if head == null:
		return
	if hd:
		var l := to_local(target) - to_local(head.global_position)
		var yaw := clampf(atan2(l.x, l.z), -1.0, 1.0)
		var pitch := clampf(-atan2(l.y, Vector2(l.x, l.z).length()), -0.5, 0.5)
		_look_yaw += (yaw - _look_yaw) * k
		_look_pitch += (pitch - _look_pitch) * k
		_look_on = 1.0
		return
	var local := neck.to_local(target)
	var d := local - head.position
	var yaw := clampf(atan2(d.x, d.z), -1.1, 1.1)
	var pitch := clampf(-atan2(d.y, Vector2(d.x, d.z).length()), -0.6, 0.6)
	head.rotation.y += (yaw - head.rotation.y) * k
	head.rotation.x += (pitch - head.rotation.x) * k


func head_pos() -> Vector3:
	return head.global_position if head else global_position + Vector3(0, 1.6, 0)


func _face(e: String, mouth: bool, blink: bool) -> Texture2D:
	var key := "%s_%s_%d%d" % [id, e, int(mouth), int(blink)]
	if not _face_cache.has(key):
		var path := "res://assets/faces/%s.jpg" % key
		_face_cache[key] = load(path) if ResourceLoader.exists(path) else null
	return _face_cache[key]


func _process(dt: float) -> void:
	if hd:
		_process_hd(dt)
		return
	if hips == null:
		return
	_t += dt
	# respiración
	if walk < 0.01:
		torso.rotation.z = sin(_t * 0.9 + id.length()) * 0.015
	neck.scale.y = 1.0 + sin(_t * 2.0 + id.length()) * 0.01
	# vida en reposo: cambio de peso lento, hombros que acompañan y cabeza que asiente al hablar
	var idle := 1.0 - walk
	var ph := _t * 0.55 + id.length() * 1.7
	if idle > 0.01 and pose.get("hipsY", 0.0) > 0.8:
		hips.rotation.z = sin(ph) * 0.025 * idle
		torso.rotation.z += -sin(ph) * 0.02 * idle
		if not holding and not busy:
			for i in 2:
				shoulders[i].rotation.z += (side(i) * (0.06 + sin(ph + i) * 0.015) - shoulders[i].rotation.z) * minf(1.0, get_process_delta_time() * 1.5) * idle
	if talking and head:
		head.rotation.x += sin(_t * 5.3 + id.length()) * 0.012
		head.rotation.z = sin(_t * 1.9) * 0.03
	# cara: parpadeo y boca
	_blink_t -= dt
	var blink := false
	if _blink_t < 0.0:
		blink = true
		if _blink_t < -0.12:
			_blink_t = randf_range(2.0, 5.0)
	var mouth := talking and sin(_t * 22.0 + id.length()) > 0.0
	if face_mat:
		var tex := _face(expr, mouth, blink)
		if tex and face_mat.albedo_texture != tex:
			face_mat.albedo_texture = tex
	if look_target != null:
		look_at_point(look_target, minf(1.0, dt * 3.5))

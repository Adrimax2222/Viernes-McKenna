@tool
class_name EnteModel
extends Node3D
## El Ente (scenes/props/ente.tscn). El modelo es assets/models/ente.glb; este
## script le pone la piel de obsidiana, los ojos de luz, las plumas y el oro, y
## añade los brillos, el rayo del tercer ojo y el halo. Funciona también en el
## editor, así que al abrir la escena se ve tal cual sale en el juego.

var mats := {}
var ente: Node3D
var head_rig: Node3D
var head_pivot: Node3D
var torso: Node3D
var crown: Node3D
var third: Node3D
var main_eyes: Array[Node3D] = []
var wings: Array[Node3D] = []
var hands: Array[Node3D] = []
var fingers := []   # por mano: [[{n, x}...] por dedo]
var glows: Array[MeshInstance3D] = []
var halo: MeshInstance3D
var beam: MeshInstance3D


func _ready() -> void:
	setup()


func setup() -> void:
	if ente != null:
		return
	var model := get_node_or_null("Model")
	if model == null:
		model = load("res://assets/models/ente.glb").instantiate()
		model.name = "Model"
		add_child(model)
	mats = {
		"ente_skin": _shader_mat("res://shaders/obsidian.gdshader", {"scale": 0.5, "rim": 0.35}),
		"ente_face": _shader_mat("res://shaders/obsidian.gdshader", {"scale": 4.5}),
		"ente_eye": _shader_mat("res://shaders/ente_eye.gdshader"),
		"ente_feather": _shader_mat("res://shaders/feather.gdshader"),
		"ente_gold": _gold(),
	}
	ente = model.find_child("ente", true, false)
	if ente == null:
		ente = model
	for n in model.find_children("*", "Node3D", true, false):
		(n as Node3D).rotation_order = EULER_ORDER_XYZ
		if n is MeshInstance3D:
			var mi := n as MeshInstance3D
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			for s in mi.mesh.get_surface_count():
				var m := mi.mesh.surface_get_material(s)
				if m and mats.has(m.resource_name):
					mi.set_surface_override_material(s, mats[m.resource_name])
			mi.extra_cull_margin = 200.0
	head_rig = ente.find_child("headRig", true, false)
	head_pivot = ente.find_child("headPivot", true, false)
	torso = ente.find_child("torso", true, false)
	crown = ente.find_child("crown", true, false)
	third = ente.find_child("third_eye", true, false)
	for i in 2:
		main_eyes.append(ente.find_child("eye_%d" % i, true, false))
	for i in 6:
		wings.append(ente.find_child("wing_%d" % i, true, false))
	for i in 2:
		var h: Node3D = ente.find_child("hand_%d" % i, true, false)
		hands.append(h)
		var fl := []
		for f in 4:
			var ch := []
			for k in 4:
				var j: Node3D = ente.find_child("h%d_f%d_%d" % [i, f, k], true, false)
				if j:
					ch.append({"n": j, "x": j.rotation.x})
			fl.append(ch)
		fingers.append(fl)
		# resplandor violeta detrás de cada mano
		if h:
			var wg := _plane("HandGlow", Vector2(30, 30), _shader_mat("res://shaders/glow_sprite.gdshader", {"color": Color("#c9a2ff"), "power": 1.0}))
			wg.position = Vector3(0, 2, -2)
			h.add_child(wg)
	if head_pivot:
		# Brillos de los ojos y del tercer ojo
		for s in [-1.0, 1.0]:
			var g := _plane("EyeGlow", Vector2(22, 10), _shader_mat("res://shaders/glow_sprite.gdshader", {"color": Color("#ffd9a0")}))
			g.position = Vector3(s * 4.6, 1.4, 10.6)
			head_pivot.add_child(g)
			glows.append(g)
		var g3 := _plane("ThirdEyeGlow", Vector2(14, 18), _shader_mat("res://shaders/glow_sprite.gdshader", {"color": Color("#ffe9b0")}))
		g3.position = Vector3(0, 7.6, 11.5)
		head_pivot.add_child(g3)
		glows.append(g3)
		# Rayo del tercer ojo
		beam = MeshInstance3D.new()
		beam.name = "Beam"
		var cy := CylinderMesh.new()
		cy.top_radius = 0.6; cy.bottom_radius = 9.0; cy.height = 120; cy.cap_top = false; cy.cap_bottom = false; cy.radial_segments = 24
		beam.mesh = cy
		beam.material_override = _shader_mat("res://shaders/light_column.gdshader", {"color": Color("#ffe3a3"), "opacity": 0.12})
		beam.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		beam.position = Vector3(0, 7.4, 70)
		beam.rotation.x = PI / 2
		head_pivot.add_child(beam)
	# Halo de geometría sagrada
	halo = _plane("Halo", Vector2(200, 200), _shader_mat("res://shaders/halo.gdshader"))
	halo.position = Vector3(0, 4, -18)
	ente.add_child(halo)


## Abre (1) o cierra (0) los ojos principales
func set_open(k: float) -> void:
	for e in main_eyes:
		if e:
			e.scale = Vector3(2.7, 1.75 * maxf(0.03, k), 1.4)
	for g in glows:
		g.visible = k > 0.05


func _shader_mat(path: String, params := {}) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = load(path)
	for k in params:
		m.set_shader_parameter(k, params[k])
	return m


func _gold() -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_color = Color("#ffcf6b") * 2.2
	return m


func _plane(n: String, size: Vector2, mat: Material) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.name = n
	var q := QuadMesh.new()
	q.size = size
	mi.mesh = q
	mi.material_override = mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.extra_cull_margin = 200.0
	return mi

extends BaseScene
## ESCENA 1: el viaje. Túnel de ojos y fractales -> hiperespacio -> el Ente.
## El Ente es colosal: emerge de un mar de nubes de luz, abre los ojos,
## despliega seis alas y levanta las manos antes de hablar.

const TUNNEL_SECONDS := 30.0
const SCALE := 3.0
const HOME := Vector3(0, 60, -140)
const WING_S := [1.0, -1.0, 1.0, -1.0, 1.0, -1.0]

var phase := "tunnel"
var hue := 0.0
var collapse := 0.0
var talk_glow := 0.0
var open_k := 0.0
var unfold := 0.0
var hands_up := 0.0
var pitch := 0.38
var nod := 0.0
var gest := [0.0, 0.0]
var sacc := Vector2.ZERO
var sacc_t := 2.0
var shake := 0.0
var rumble := 0.0
var look := Vector2.ZERO

var bg: ShaderMaterial
var streak: MeshInstance3D
var dust: MeshInstance3D
var wires: Array[MeshInstance3D] = []
var gates: Array[MeshInstance3D] = []
var crystals: MultiMeshInstance3D
var clouds: MeshInstance3D
var pillars: Array[MeshInstance3D] = []
var ente: Node3D
var head_rig: Node3D
var head_pivot: Node3D
var torso: Node3D
var crown: Node3D
var third: Node3D
var main_eyes: Array[Node3D] = []
var glows: Array[MeshInstance3D] = []
var halo: MeshInstance3D
var beam: MeshInstance3D
var wings: Array[Node3D] = []
var hands: Array[Node3D] = []
var fingers := []   # por mano: [[{n, x}...] por dedo]
var mats := {}
var _flow := 0.0


func uses_ssao() -> bool: return false


func build() -> void:
	# Fondo: shader a pantalla completa en una capa de lienzo bajo el 3D
	var layer := CanvasLayer.new()
	layer.layer = -1
	add_child(layer)
	var rect := ColorRect.new()
	rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg = ShaderMaterial.new()
	bg.shader = load("res://shaders/trip_bg.gdshader")
	rect.material = bg
	layer.add_child(rect)
	env.background_mode = Environment.BG_CANVAS
	env.fog_enabled = false
	env.glow_intensity = 1.1
	env.glow_bloom = 0.15
	cam.fov = 68.0
	cam.far = 3000.0
	cam.position = Vector3(0, 1.6, 0)
	cam.rotation_order = EULER_ORDER_YXZ
	set_post(0.004, 0.5, 0.05, 0.0)

	_build_tunnel()
	_build_hyperspace()
	_build_ente()

	ui.flash_set(Color.BLACK, 1.0)
	ui.fade_to(Color.BLACK, 0.0, 3.0)
	Sound.play("trip")
	Sound.sfx("riser")
	ui.set_hud("VIE", "NOCHE", "Casa de Aleix")
	runner.load_file("res://data/dialogue/escena1_ente.json")
	get_tree().create_timer(2.5).timeout.connect(func():
		if phase == "tunnel" and is_instance_valid(self): ui.skip_label.visible = true)
	get_tree().create_timer(4.0).timeout.connect(func():
		if phase == "tunnel" and is_instance_valid(self): ui.set_hud("¿?", "··:··", "Cayendo"))


# ---------------------------------------------------------------------------
# Construcción
# ---------------------------------------------------------------------------
func _shader_mat(path: String, params := {}) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = load(path)
	for k in params:
		m.set_shader_parameter(k, params[k])
	return m


func _points(count: int, spread: Vector3, size: float, colors: Array) -> MeshInstance3D:
	var pos := PackedVector3Array()
	var col := PackedColorArray()
	var uv := PackedVector2Array()
	for i in count:
		pos.append(Vector3(randf_range(-1, 1) * spread.x, randf_range(-1, 1) * spread.y, randf_range(-1, 1) * spread.z))
		col.append(Color(colors[i % colors.size()]))
		uv.append(Vector2(randf(), 0))
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = pos
	arr[Mesh.ARRAY_COLOR] = col
	arr[Mesh.ARRAY_TEX_UV] = uv
	var am := ArrayMesh.new()
	am.add_surface_from_arrays(Mesh.PRIMITIVE_POINTS, arr)
	var mi := MeshInstance3D.new()
	mi.mesh = am
	mi.material_override = _shader_mat("res://shaders/particles.gdshader", {"size": size, "span": spread.z})
	mi.extra_cull_margin = 16384.0
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)
	return mi


## Poliedro de alambre (aristas de una esfera de pocos segmentos)
func _wire(radius: float, radial: int, rings: int, color: Color) -> MeshInstance3D:
	var s := SphereMesh.new()
	s.radius = radius; s.height = radius * 2.0; s.radial_segments = radial; s.rings = rings
	var mdt := MeshDataTool.new()
	var am := ArrayMesh.new()
	am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, s.get_mesh_arrays())
	mdt.create_from_surface(am, 0)
	var lines := PackedVector3Array()
	for e in mdt.get_edge_count():
		lines.append(mdt.get_vertex(mdt.get_edge_vertex(e, 0)))
		lines.append(mdt.get_vertex(mdt.get_edge_vertex(e, 1)))
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = lines
	var out := ArrayMesh.new()
	out.add_surface_from_arrays(Mesh.PRIMITIVE_LINES, arr)
	var mi := MeshInstance3D.new()
	mi.mesh = out
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	m.albedo_color = color * 3.0
	mi.material_override = m
	add_child(mi)
	return mi


func _build_tunnel() -> void:
	streak = _points(2500, Vector3(30, 30, 200), 1.4, ["#ffd36b", "#8fd3ff", "#ff7ad9", "#b38cff", "#ffffff"])
	var shapes := [[1.6, 5, 2], [1.8, 4, 2], [1.5, 6, 3], [1.3, 8, 4]]
	for i in 26:
		var sh: Array = shapes[i % 4]
		var w := _wire(sh[0], sh[1], sh[2], Color.from_hsv(randf(), 0.8, 1.0))
		w.position = Vector3(randf_range(-9, 9), 1.6 + randf_range(-6, 6), -randf_range(10, 220))
		w.set_meta("spin", Vector3(randf_range(-2, 2), randf_range(-2, 2), randf_range(-2, 2)))
		wires.append(w)
	for i in 6:
		var g := MeshInstance3D.new()
		var tm := TorusMesh.new()
		tm.inner_radius = 8.92; tm.outer_radius = 9.08; tm.rings = 120; tm.ring_segments = 6
		g.mesh = tm
		g.material_override = Shadows.additive(Color.from_hsv(i / 6.0, 0.9, 1.0) * 4.0, null)
		(g.material_override as StandardMaterial3D).albedo_texture = null
		g.rotation.x = PI / 2
		g.position = Vector3(0, 1.6, -40 - i * 40)
		add_child(g)
		gates.append(g)


func _build_hyperspace() -> void:
	# Cristales flotantes de obsidiana, muy lejos
	crystals = MultiMeshInstance3D.new()
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	var oct := SphereMesh.new()
	oct.radius = 1.0; oct.height = 2.0; oct.radial_segments = 4; oct.rings = 1
	mm.mesh = oct
	mm.instance_count = 160
	for i in 160:
		var d := Vector3(randf_range(-1, 1), randf_range(-0.4, 1), randf_range(-1, -0.15)).normalized() * randf_range(260, 620)
		var s := randf_range(3, 14)
		var b := Basis.from_euler(Vector3(randf_range(0, 6), randf_range(0, 6), 0)).scaled(Vector3(s, s * randf_range(1.5, 3), s))
		mm.set_instance_transform(i, Transform3D(b, d))
	crystals.multimesh = mm
	crystals.material_override = _shader_mat("res://shaders/obsidian.gdshader", {"scale": 3.0})
	crystals.visible = false
	add_child(crystals)
	# Polvo de luz
	dust = _points(5000, Vector3(160, 90, 160), 2.2, ["#ffd36b", "#9ef0ff", "#ff9ae6", "#c3a6ff"])
	dust.position = Vector3(0, 20, -60)
	(dust.material_override as ShaderMaterial).set_shader_parameter("center", Vector3(0, 0, -40))
	dust.visible = false
	# Mar de nubes
	clouds = MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(5000, 5000)
	clouds.mesh = pm
	var cm := _shader_mat("res://shaders/clouds.gdshader")
	cm.render_priority = -1
	clouds.material_override = cm
	clouds.position.y = -70
	clouds.visible = false
	add_child(clouds)
	# Columnas de luz lejanas
	for i in 9:
		var a := (i / 9.0 - 0.5) * 2.6
		var r := randf_range(380, 700)
		var pl := MeshInstance3D.new()
		var cy := CylinderMesh.new()
		cy.top_radius = randf_range(6, 14); cy.bottom_radius = randf_range(18, 30); cy.height = 900
		cy.cap_top = false; cy.cap_bottom = false; cy.radial_segments = 16
		pl.mesh = cy
		pl.material_override = _shader_mat("res://shaders/light_column.gdshader", {"color": Color("#ffd9a0") if i % 2 else Color("#c9a2ff"), "opacity": 0.05})
		pl.position = Vector3(sin(a) * r, 380, -cos(a) * r - 60)
		pl.visible = false
		add_child(pl)
		pillars.append(pl)


func _build_ente() -> void:
	mats = {
		"ente_skin": _shader_mat("res://shaders/obsidian.gdshader", {"scale": 0.5, "rim": 0.35}),
		"ente_face": _shader_mat("res://shaders/obsidian.gdshader", {"scale": 4.5}),
		"ente_eye": _shader_mat("res://shaders/ente_eye.gdshader"),
		"ente_feather": _shader_mat("res://shaders/feather.gdshader"),
		"ente_gold": _gold(),
	}
	var packed: PackedScene = load("res://assets/models/ente.glb")
	var model := packed.instantiate()
	add_child(model)
	ente = model.find_child("ente", true, false)
	if ente == null:
		ente = model
	for n in model.find_children("*", "Node3D", true, false):
		(n as Node3D).rotation_order = EULER_ORDER_XYZ
		if n is MeshInstance3D:
			var mi := n as MeshInstance3D
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			for s in mi.mesh.get_surface_count():
				var m := mi.get_active_material(s)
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
		var wg := _plane(Vector2(30, 30), _shader_mat("res://shaders/glow_sprite.gdshader", {"color": Color("#c9a2ff"), "power": 1.0}))
		wg.position = Vector3(0, 2, -2)
		h.add_child(wg)
	# Brillos de los ojos y del tercer ojo
	for s in [-1.0, 1.0]:
		var g := _plane(Vector2(22, 10), _shader_mat("res://shaders/glow_sprite.gdshader", {"color": Color("#ffd9a0")}))
		g.position = Vector3(s * 4.6, 1.4, 10.6)
		head_pivot.add_child(g)
		glows.append(g)
	var g3 := _plane(Vector2(14, 18), _shader_mat("res://shaders/glow_sprite.gdshader", {"color": Color("#ffe9b0")}))
	g3.position = Vector3(0, 7.6, 11.5)
	head_pivot.add_child(g3)
	glows.append(g3)
	# Rayo del tercer ojo
	beam = MeshInstance3D.new()
	var cy := CylinderMesh.new()
	cy.top_radius = 0.6; cy.bottom_radius = 9.0; cy.height = 120; cy.cap_top = false; cy.cap_bottom = false; cy.radial_segments = 24
	beam.mesh = cy
	beam.material_override = _shader_mat("res://shaders/light_column.gdshader", {"color": Color("#ffe3a3"), "opacity": 0.12})
	beam.position = Vector3(0, 7.4, 70)
	beam.rotation.x = PI / 2
	head_pivot.add_child(beam)
	# Halo de geometría sagrada
	halo = _plane(Vector2(200, 200), _shader_mat("res://shaders/halo.gdshader"))
	halo.position = Vector3(0, 4, -18)
	ente.add_child(halo)
	ente.scale = Vector3.ONE * SCALE
	ente.position = HOME
	ente.visible = false
	_set_open()


func _gold() -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_color = Color("#ffcf6b") * 2.2
	return m


func _plane(size: Vector2, mat: Material) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var q := QuadMesh.new()
	q.size = size
	mi.mesh = q
	mi.material_override = mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.extra_cull_margin = 200.0
	return mi


func _set_open() -> void:
	for e in main_eyes:
		e.scale = Vector3(2.7, 1.75 * maxf(0.03, open_k), 1.4)
	for g in glows:
		g.visible = open_k > 0.05


# ---------------------------------------------------------------------------
# Llegada del Ente
# ---------------------------------------------------------------------------
func arrive() -> void:
	if phase != "tunnel":
		return
	phase = "arrive"
	ui.skip_label.visible = false
	ui.flash_set(Color.WHITE, 1.0)
	ui.fade_to(Color.WHITE, 0.0, 2.5)
	Sound.sfx("boom")
	streak.visible = false
	for w in wires: w.visible = false
	for g in gates: g.visible = false
	bg.set_shader_parameter("mode", 1.0)
	bg.set_shader_parameter("intensity", 0.2)
	bg.set_shader_parameter("zoom", 0.6)
	bg.set_shader_parameter("speed", 0.0)
	crystals.visible = true
	dust.visible = true
	clouds.visible = true
	for p in pillars: p.visible = true
	cam.rotation = Vector3.ZERO
	var from := HOME + Vector3(0, -270, -60)
	ente.visible = true
	ente.position = from
	open_k = 0.0; unfold = 0.0; hands_up = 0.0; pitch = -0.04; rumble = 0.25
	_set_open()
	ui.set_hud("¿?", "∞", "Hiperespacio")
	# 1) Emerge del mar de nubes mientras la cámara sube la mirada
	animate(7.5, func(k):
		ente.position = from.lerp(HOME, k)
		bg.set_shader_parameter("zoom", 0.6 + 0.4 * k), Tween.TRANS_CUBIC, Tween.EASE_OUT)
	animate(8.5, func(k): pitch = -0.04 + 0.42 * k)
	animate(3.0, func(k): bg.set_shader_parameter("intensity", 0.2 + 0.1 * k))
	Sound.sfx("riser")
	await wait(8.2)
	if not is_inside_tree(): return
	# 2) Abre los ojos: golpe de luz y temblor
	rumble = 0.0
	Sound.sfx("boom"); Sound.sfx("shimmer")
	shake = 1.1; talk_glow = 1.5
	animate(1.8, func(k): post.set_shader_parameter("warp", 0.8 * (1.0 - k)))
	await animate(1.1, func(k):
		open_k = k
		_set_open(), Tween.TRANS_CUBIC, Tween.EASE_OUT).finished
	# 3) Despliega las seis alas y levanta las manos
	Sound.sfx("whoosh")
	await animate(3.0, func(k):
		unfold = k
		hands_up = k).finished
	Sound.sfx("boom")
	shake = 0.5
	await wait(0.8)
	if not is_inside_tree(): return
	phase = "talk"
	runner.start()


# ---------------------------------------------------------------------------
# Diálogo y efectos
# ---------------------------------------------------------------------------
func _on_line(node: Dictionary) -> void:
	talk_glow = 1.0
	if node.get("speaker", "") == "ente":
		var i := randi() % 2
		animate(1.4, func(k): gest[i] = maxf(gest[i], sin(k * PI * 0.5)), Tween.TRANS_CUBIC, Tween.EASE_OUT)


func _on_fx(fx: String) -> void:
	match fx:
		"palette_shift":
			var from := hue
			animate(1.6, func(k): hue = from + 0.33 * k)
			Sound.sfx("whoosh"); Sound.sfx("shimmer")
		"ente_pulse":
			var tw := create_tween()
			tw.tween_property(ente, "scale", Vector3.ONE * SCALE * 1.08, 0.4)
			tw.tween_property(ente, "scale", Vector3.ONE * SCALE, 1.6).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
			gest = [1.0, 1.0]; talk_glow = 1.6; shake = 0.6
			Sound.sfx("boom")
			animate(2.0, func(k): post.set_shader_parameter("warp", 1.0 - k))
		"geometry_collapse_slow":
			var c0 := collapse
			animate(7.0, func(k): collapse = c0 + (0.75 - c0) * k)
			Sound.sfx("riser")
		"silence":
			Sound.stop(1.2)
		"white_flash":
			phase = "exit"
			shake = 1.2
			Sound.sfx("boom"); Sound.sfx("whoosh")
			var c1 := collapse
			animate(1.4, func(k): collapse = c1 + (1.0 - c1) * k)
			ui.fade_to(Color.WHITE, 1.0, 1.6)


func _on_finished(scene: String) -> void:
	if scene != "":
		await wait(1.6)
		if is_inside_tree():
			main.go_to(scene)


func _unhandled_input(e: InputEvent) -> void:
	if phase == "tunnel" and t > 2.0 and (e.is_action_pressed("advance") or (e is InputEventMouseButton and e.pressed)):
		arrive()
		get_viewport().set_input_as_handled()


# ---------------------------------------------------------------------------
# Animación
# ---------------------------------------------------------------------------
func _process(dt: float) -> void:
	t += dt
	bg.set_shader_parameter("hue", hue + (t * 0.02 if phase == "tunnel" else 0.0))
	for m in [mats.ente_skin, mats.ente_face, mats.ente_eye, mats.ente_feather, crystals.material_override, halo.material_override, clouds.material_override]:
		m.set_shader_parameter("hue", hue)
	if phase == "tunnel":
		var k := minf(1.0, t / TUNNEL_SECONDS)
		bg.set_shader_parameter("speed", 0.5 + k * 2.2)
		bg.set_shader_parameter("intensity", 0.8 + k * 0.4)
		_flow += dt * (40.0 + k * 160.0)
		(streak.material_override as ShaderMaterial).set_shader_parameter("flow", _flow)
		cam.rotation.z = sin(t * 0.4) * 0.3 * k
		post.set_shader_parameter("aberr", 0.003 + k * 0.01)
		var sp := 25.0 + k * 120.0
		for w in wires:
			w.position.z += sp * dt
			var spin: Vector3 = w.get_meta("spin")
			w.rotation.x += spin.x * dt
			w.rotation.y += spin.y * dt
			if w.position.z > 6.0:
				w.position = Vector3(randf_range(-9, 9), 1.6 + randf_range(-6, 6), -220)
		for g in gates:
			g.position.z += sp * dt
			g.rotate_object_local(Vector3.UP, dt * 0.5)
			if g.position.z > 4.0:
				g.position.z -= 240.0
		if t > TUNNEL_SECONDS:
			arrive()
	else:
		_update_ente(dt)
	# Mirada: se puede mirar alrededor con el ratón
	var vp := get_viewport()
	var mp := vp.get_mouse_position() / vp.get_visible_rect().size
	var tx := clampf(mp.x, 0.0, 1.0) - 0.5
	var ty := clampf(mp.y, 0.0, 1.0) - 0.5
	var base_pitch := 0.0 if phase == "tunnel" else pitch
	cam.rotation.y += ((-tx * 0.7) - cam.rotation.y) * minf(1.0, dt * 2.0)
	cam.rotation.x += ((-ty * 0.4 + base_pitch) - cam.rotation.x) * minf(1.0, dt * 2.0)
	bg.set_shader_parameter("look", Vector2(cam.rotation.y * -0.25, cam.rotation.x * 0.25))
	shake = maxf(0.0, shake - dt * 0.8)
	cam.position = Vector3(randf_range(-1, 1) * shake * 0.6, 1.6 + randf_range(-1, 1) * shake * 0.6, 0)


func _update_ente(dt: float) -> void:
	post.set_shader_parameter("aberr", 0.003 + collapse * 0.01)
	bg.set_shader_parameter("warp", collapse * 2.0)
	var dm := dust.material_override as ShaderMaterial
	dm.set_shader_parameter("swirl", t * 0.03 + collapse * 4.0)
	crystals.rotation.y = t * 0.01
	crystals.scale = Vector3.ONE * (1.0 - collapse * 0.5)
	talk_glow = maxf(0.0, talk_glow - dt * 0.8)
	if ui.is_talking() and ui._typing and ui._speaker == "ente":
		nod = minf(1.0, nod + dt * 1.2)
	var glow := 0.6 + talk_glow * 1.5 + collapse
	mats.ente_eye.set_shader_parameter("glow", glow)
	mats.ente_skin.set_shader_parameter("glow", 0.8 + talk_glow + collapse * 1.5)
	mats.ente_face.set_shader_parameter("glow", 0.9 + talk_glow * 1.4 + collapse * 1.5)
	mats.ente_feather.set_shader_parameter("glow", glow + 0.9)
	for g in glows:
		(g.material_override as ShaderMaterial).set_shader_parameter("power", 0.35 + talk_glow * 0.9 + collapse)
	(halo.material_override as ShaderMaterial).set_shader_parameter("power", 0.7 + talk_glow * 0.5 + collapse)
	(beam.material_override as ShaderMaterial).set_shader_parameter("opacity", 0.08 + talk_glow * 0.12 + collapse * 0.2)
	(clouds.material_override as ShaderMaterial).set_shader_parameter("glow", 0.8 + talk_glow * 0.6 + collapse)
	for i in pillars.size():
		(pillars[i].material_override as ShaderMaterial).set_shader_parameter("opacity", (0.04 + 0.03 * sin(t * 0.4 + i)) * (1.0 + talk_glow))
	# Respiración lenta, cabeza que te mira desde arriba
	var breath := sin(t * 0.42)
	if phase != "arrive":
		ente.position.y = HOME.y + breath * 4.0
	ente.rotation.y = sin(t * 0.11) * 0.04
	ente.rotation.z = sin(t * 0.15) * 0.015
	torso.scale = Vector3(1.0 + breath * 0.02, 1.0, 0.42 * (1.0 + breath * 0.03))
	nod = maxf(0.0, nod - dt * 1.5)
	head_rig.rotation = Vector3(
		0.1 + sin(t * 0.23) * 0.03 + nod * 0.035 - talk_glow * 0.03 + (1.0 - open_k) * 0.15,
		sin(t * 0.09) * 0.05 + cam.rotation.y * 0.12,
		sin(t * 0.17) * 0.035)
	# Ojos: sácadas y siguen tu mirada
	sacc_t -= dt
	if sacc_t < 0.0:
		sacc_t = randf_range(0.6, 2.8)
		sacc = Vector2(randf_range(-0.12, 0.12), randf_range(-0.08, 0.08))
	for e in main_eyes:
		e.rotation.y += (sacc.x - cam.rotation.y * 0.35 - e.rotation.y) * minf(1.0, dt * 14.0)
		e.rotation.x += (sacc.y + 0.12 - e.rotation.x) * minf(1.0, dt * 14.0)
	if open_k >= 1.0 and phase != "arrive":
		var bl := fmod(t * 0.5, 9.0)
		var kk := absf(cos(bl / 0.25 * PI)) if bl < 0.25 else 1.0
		for e in main_eyes:
			e.scale.y = 1.75 * maxf(0.05, kk)
	crown.rotation.z = sin(t * 0.2) * 0.05
	halo.rotation.z = t * 0.03
	for i in wings.size():
		var w := wings[i]
		var s: float = WING_S[i]
		var folded := 1.0 - unfold
		var beat := sin(t * 0.55 + i * 0.7)
		w.rotation.z = s * (beat * 0.07 - folded * 0.5)
		w.rotation.y = s * (0.25 + beat * 0.1 + folded * 1.35)
		w.scale = Vector3.ONE * (0.35 + 0.65 * minf(1.0, unfold * 1.4 - (i >> 1) * 0.2 + 0.2))
	for i in hands.size():
		var h := hands[i]
		var s := -1.0 if i == 0 else 1.0
		gest[i] = maxf(0.0, gest[i] - dt * 0.35)
		var g: float = gest[i]
		h.position = Vector3(s * 24.0 - s * g * 6.0, -12.0 - (1.0 - hands_up) * 45.0 + sin(t * 0.5 + i * 2) * 2.0 + g * 10.0, 14.0 + g * 10.0)
		h.rotation = Vector3(-g * 0.35, sin(t * 0.3 + i) * 0.12 + s * g * 0.3, -s * 0.22 + s * g * 0.25)
		var curl := 0.18 * (1.0 - g) + sin(t * 0.7 + i) * 0.05 + (1.0 - hands_up) * 0.5
		for f in fingers[i].size():
			var ch: Array = fingers[i][f]
			for k in ch.size():
				if k > 0:
					ch[k].n.rotation.x = ch[k].x + curl * (0.6 + k * 0.3) + sin(t * 1.1 + f * 0.7) * 0.03
	third.scale.y = 2.1 * open_k * (0.1 if fmod(t * 0.7, 7.0) < 0.15 else 1.0)
	if rumble > 0.0:
		shake = maxf(shake, rumble)

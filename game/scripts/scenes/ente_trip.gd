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


func ps2_halo() -> float: return 0.2
func dust_color() -> Color: return Color(0, 0, 0, 0)


func uses_ssao() -> bool: return false


func setup_environment(e: Environment, c: Camera3D) -> void:
	e.background_mode = Environment.BG_CANVAS
	e.fog_enabled = false
	e.glow_intensity = 1.1
	e.glow_bloom = 0.15
	c.fov = 68.0
	c.far = 3000.0
	c.position = Vector3(0, 1.6, 0)
	c.rotation_order = EULER_ORDER_YXZ


func build() -> void:
	# Fondo: shader a pantalla completa en una capa de lienzo bajo el 3D
	var rect: ColorRect = get_node_or_null("Background/Rect")
	if rect == null:
		var layer := CanvasLayer.new()
		layer.name = "Background"
		layer.layer = -1
		add_child(layer)
		rect = ColorRect.new()
		rect.name = "Rect"
		rect.set_anchors_preset(Control.PRESET_FULL_RECT)
		rect.material = _shader_mat("res://shaders/trip_bg.gdshader")
		layer.add_child(rect)
	bg = rect.material
	set_post(0.004, 0.5, 0.05, 0.0)

	# Túnel, hiperespacio y el Ente están en ente_trip.tscn; si faltan se crean
	if not has_node("Tunnel"):
		_build_tunnel()
	if not has_node("Hyperspace"):
		_build_hyperspace()
	_collect()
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


func _points(parent: Node, n: String, count: int, spread: Vector3, size: float, colors: Array) -> MeshInstance3D:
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
	mi.name = n
	parent.add_child(mi)
	return mi


## Poliedro de alambre (aristas de una esfera de pocos segmentos)
func _wire(parent: Node, radius: float, radial: int, rings: int, color: Color) -> MeshInstance3D:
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
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)
	return mi


func _group(n: String, parent: Node = self) -> Node3D:
	var g := Node3D.new()
	g.name = n
	parent.add_child(g)
	return g


## Túnel: estelas de colores, poliedros de alambre y anillos (nodo Tunnel)
func _build_tunnel() -> void:
	var root := _group("Tunnel")
	_points(root, "Streak", 2500, Vector3(30, 30, 200), 1.4, ["#ffd36b", "#8fd3ff", "#ff7ad9", "#b38cff", "#ffffff"])
	var wire_root := _group("Wires", root)
	var shapes := [[1.6, 5, 2], [1.8, 4, 2], [1.5, 6, 3], [1.3, 8, 4]]
	for i in 26:
		var sh: Array = shapes[i % 4]
		var w := _wire(wire_root, sh[0], sh[1], sh[2], Color.from_hsv(randf(), 0.8, 1.0))
		w.name = "Wire%d" % i
		w.position = Vector3(randf_range(-9, 9), 1.6 + randf_range(-6, 6), -randf_range(10, 220))
		w.set_meta("spin", Vector3(randf_range(-2, 2), randf_range(-2, 2), randf_range(-2, 2)))
	var gate_root := _group("Gates", root)
	for i in 6:
		var g := MeshInstance3D.new()
		g.name = "Gate%d" % i
		var tm := TorusMesh.new()
		tm.inner_radius = 8.92; tm.outer_radius = 9.08; tm.rings = 120; tm.ring_segments = 6
		g.mesh = tm
		g.material_override = Shadows.additive(Color.from_hsv(i / 6.0, 0.9, 1.0) * 4.0, null)
		(g.material_override as StandardMaterial3D).albedo_texture = null
		g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		g.rotation.x = PI / 2
		g.position = Vector3(0, 1.6, -40 - i * 40)
		gate_root.add_child(g)


## Hiperespacio: cristales, polvo de luz, mar de nubes y columnas (nodo Hyperspace)
func _build_hyperspace() -> void:
	var root := _group("Hyperspace")
	# Cristales flotantes de obsidiana, muy lejos
	var cr := MultiMeshInstance3D.new()
	cr.name = "Crystals"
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
	cr.multimesh = mm
	cr.material_override = _shader_mat("res://shaders/obsidian.gdshader", {"scale": 3.0})
	cr.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(cr)
	# Polvo de luz
	var du := _points(root, "Dust", 5000, Vector3(160, 90, 160), 2.2, ["#ffd36b", "#9ef0ff", "#ff9ae6", "#c3a6ff"])
	du.position = Vector3(0, 20, -60)
	(du.material_override as ShaderMaterial).set_shader_parameter("center", Vector3(0, 0, -40))
	# Mar de nubes
	var cl := MeshInstance3D.new()
	cl.name = "Clouds"
	var pm := PlaneMesh.new()
	pm.size = Vector2(5000, 5000)
	cl.mesh = pm
	var cm := _shader_mat("res://shaders/clouds.gdshader")
	cm.render_priority = -1
	cl.material_override = cm
	cl.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	cl.position.y = -70
	root.add_child(cl)
	# Columnas de luz lejanas
	var pil := _group("Pillars", root)
	for i in 9:
		var a := (i / 9.0 - 0.5) * 2.6
		var r := randf_range(380, 700)
		var pl := MeshInstance3D.new()
		pl.name = "Pillar%d" % i
		var cy := CylinderMesh.new()
		cy.top_radius = randf_range(6, 14); cy.bottom_radius = randf_range(18, 30); cy.height = 900
		cy.cap_top = false; cy.cap_bottom = false; cy.radial_segments = 16
		pl.mesh = cy
		pl.material_override = _shader_mat("res://shaders/light_column.gdshader", {"color": Color("#ffd9a0") if i % 2 else Color("#c9a2ff"), "opacity": 0.05})
		pl.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		pl.position = Vector3(sin(a) * r, 380, -cos(a) * r - 60)
		pil.add_child(pl)


## Referencias a los nodos del túnel y del hiperespacio
func _collect() -> void:
	streak = $Tunnel/Streak
	for w in $Tunnel/Wires.get_children(): wires.append(w)
	for g in $Tunnel/Gates.get_children(): gates.append(g)
	crystals = $Hyperspace/Crystals
	dust = $Hyperspace/Dust
	clouds = $Hyperspace/Clouds
	for p in $Hyperspace/Pillars.get_children(): pillars.append(p)
	# El hiperespacio no se ve hasta que llega el Ente
	$Tunnel.visible = true
	$Hyperspace.visible = true
	crystals.visible = false
	dust.visible = false
	clouds.visible = false
	for p in pillars: p.visible = false


## El Ente (scenes/props/ente.tscn, colocado en el nivel como "Ente")
func _build_ente() -> void:
	var em: EnteModel = get_node_or_null("Ente")
	if em == null:
		em = load("res://scenes/props/ente.tscn").instantiate()
		em.name = "Ente"
		add_child(em)
	em.setup()
	ente = em
	mats = em.mats
	head_rig = em.head_rig
	head_pivot = em.head_pivot
	torso = em.torso
	crown = em.crown
	third = em.third
	main_eyes = em.main_eyes
	wings = em.wings
	hands = em.hands
	fingers = em.fingers
	glows = em.glows
	halo = em.halo
	beam = em.beam
	ente.scale = Vector3.ONE * SCALE
	ente.position = HOME
	ente.visible = false
	_set_open()


func _set_open() -> void:
	(ente as EnteModel).set_open(open_k)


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

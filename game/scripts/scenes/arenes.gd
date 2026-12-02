extends ExploreScene
## MISIÓN 2 (3/3): la plaza de Les Arenes al atardecer.
## Zona jugable con planos fijos desde las esquinas: la fuente (punto de
## guardado), Aleix haciendo fotos, palomas, el quiosco y los bloques de pisos.
## Quimet espera en un banco junto a la fuente. Al darle el panecillo, el sol
## se abre como un ojo y el Ente cierra la misión 2.

var aleix: Person
var quimet: Person
var sun_mesh: MeshInstance3D
var sun_mat: ShaderMaterial
var sun_light: DirectionalLight3D
var water_mat: ShaderMaterial
var lamps: Array[OmniLight3D] = []
var pigeons: Array[Dictionary] = []
var bun_node: Node3D
var sky_mat: StandardMaterial3D
const BENCH := Vector3(0.0, 0, 4.3)


func ps2_lighting_params() -> Dictionary:
	return {"ambient": 0.65, "lamps": 1.1, "fill": 0.5, "shadows": 2, "exposure": 1.0}


func dust_color() -> Color: return Color(1.0, 0.75, 0.45, 0.45)


func setup_environment(e: Environment, c: Camera3D) -> void:
	fog(e, Color("#f09a5c"), 25.0, 95.0)
	e.ambient_light_color = Color("#a07060")
	e.ambient_light_energy = 0.7
	e.glow_intensity = 1.0
	c.fov = 50.0


func build() -> void:
	make_set_root()
	_plaza()
	_fountain()
	_blocks()
	_sky_and_sun()
	_furniture()
	_pigeons()

	adri = place("adri", Vector3(0.6, 0, 13.0), PI)
	aleix = place("aleix", Vector3(-4.6, 0, -1.2), PI * 0.85)
	aleix.set_arm(1, -1.25, 0.25, -1.0); aleix.set_arm(0, -1.1, -0.35, -1.0); aleix.holding = true
	quimet = _make_quimet()
	people = {"adri": adri, "aleix": aleix, "quimet": quimet}
	char_light(adri, 0.6)

	add_spot("Hablar con el hombre del banco", "quimet", BENCH + Vector3(0, 0, -0.9), "talk", 1.5, "quimet", "quimet_again", "quimet_met")
	add_spot("Hablar con Aleix", "aleix", Vector3(-4.6, 0, -0.4), "talk", 1.3, "aleix", "aleix_again", "al_arenes")
	add_spot("Mirar el agua de la fuente", "fuente", Vector3(2.6, 0, 1.2), "examine", 1.3)
	add_spot("Mirar el quiosco", "x_quiosco", Vector3(8.0, 0, -5.0), "examine", 1.6)
	add_spot("Mirar las palomas", "x_palomas", Vector3(-3.0, 0, 6.0), "examine", 1.6)
	add_spot("Mirar los bloques", "x_bloques", Vector3(-9.0, 0, 9.0), "examine", 2.0)
	add_spot("Leer la placa", "x_placa", Vector3(0.0, 0, -2.75), "examine", 1.0)
	add_spot("Mirar el sol", "x_sol", Vector3(4.0, 0, -9.0), "examine", 1.8)
	setup_explorer({"x0": -12.5, "x1": 12.5, "z0": -12.5, "z1": 14.0}, [
		{"x0": 6.8, "x1": 9.2, "z0": -7.4, "z1": -5.6},   # quiosco
		{"x0": -0.95, "x1": 0.95, "z0": 4.05, "z1": 4.7}, # banco de Quimet
	], [{"x": 0.0, "z": 0.0, "r": 2.55}])                 # fuente
	explorer.marker = func(): return {} if GameState.flags.get("entregado", false) else {"pos": BENCH + Vector3(0, 1.8, 0), "label": "Fuente"}

	zones = [
		{"x0": -13.0, "x1": 13.0, "z0": 6.5, "z1": 15.0,
			"shot": {"pos": Vector3(-6.5, 3.0, 15.5), "look": Vector3(1.0, 1.0, 5.0), "fov": 52.0}},
		{"x0": -13.0, "x1": 0.0, "z0": -13.0, "z1": 6.5,
			"shot": {"pos": Vector3(5.0, 4.2, 12.5), "look": Vector3(-4.5, 0.5, -3.0), "fov": 54.0}},
		{"x0": 0.0, "x1": 13.0, "z0": -13.0, "z1": 6.5,
			"shot": {"pos": Vector3(-5.0, 4.0, 12.5), "look": Vector3(4.5, 0.5, -3.5), "fov": 54.0}},
	]
	CAMTEST = [Vector3(0.6, 0, 12), Vector3(-6, 0, 3), Vector3(-6, 0, -8), Vector3(6, 0, 3), Vector3(6, 0, -9), Vector3(0, 0, 5.4)]
	talk_shots = {
		"quimet": func(): return _face(quimet, Vector3(-0.9, 0.15, -1.3)),
		"aleix": func(): return _face(aleix, Vector3(0.6, 0.1, 1.2)),
		"adri": func(): return _face(adri, Vector3(0.75, 0.1, -1.1)) if meet == "quimet" else ({"pos": Vector3(-6.5, 3.0, 15.5), "look": adri.head_pos(), "fov": 34.0} if meet == "" else _face(adri, Vector3(-0.8, 0.1, 1.0))),
		"ente": {"pos": Vector3(0.0, 1.0, 9.0), "look": Vector3(0.0, 7.0, -60.0), "fov": 42.0},
		"narrador": func(): return {},
	}
	var intro := {"pos": Vector3(4.0, 1.4, 16.5), "look": Vector3(-1.0, 2.5, -10.0), "fov": 48.0}
	K.cut(intro)
	shot = intro

	set_post(0.0012, 0.42, 0.04, 0.0)
	ui.flash_set(Color.BLACK, 1.0)
	ui.fade_to(Color.BLACK, 0.0, 1.4)
	Sound.play("street")
	GameState.flags["min"] = 18 * 60 + 41
	ui.set_hud("VIE 8", "18:41", "Les Arenes")
	ui.objective("Busca a quien espera junto a la fuente")
	runner.load_file("res://data/dialogue/escena8_arenes.json")
	await wait(1.4)
	if is_inside_tree():
		runner.start()


func _face(p: Person, off: Vector3) -> Dictionary:
	var h := p.head_pos()
	return {"pos": h + off, "look": h + Vector3(0, -0.05, 0), "fov": 34.0}


# ---------------------------------------------------------------------------
# Quimet: el modelo de Valero, con abrigo, barba y gorro de lana
# ---------------------------------------------------------------------------
func _make_quimet() -> Person:
	var hd := ResourceLoader.exists(Person.HD_PATH % "quimet")
	var q := Person.create("quimet" if hd else "valero")
	q.name = "Quimet"
	add_child(q)
	q.position = BENCH + Vector3(0.25, 0, -0.05)
	q.rotation.y = PI
	q.set_pose("bench")
	if hd:
		Kit.box(set_root, "Bag", Vector3(0.25, 0.3, 0.15), BENCH + Vector3(-0.55, 0.62, 0.05), Kit.flat(Color("#d9d2c4"), 0.7), Vector3(0, 0.4, 0.1))
		return q
	var coat := Kit.flat(Color("#4b4a36"), 0.95)
	var pants := Kit.flat(Color("#3a3028"), 0.95)
	for mi in q.find_children("*", "MeshInstance3D", true, false):
		var m := mi as MeshInstance3D
		if m.name == "Shadow" or m.mesh == null:
			continue
		var parent := String(m.get_parent().name)
		var mat := m.get_active_material(0)
		var rn := String(mat.resource_name) if mat else ""
		match rn:
			"material_0", "material_1":
				m.material_override = pants
			"material_2", "material_7":
				m.material_override = coat
			"material_10", "material_11":
				m.visible = false   # delantal de panadero, fuera
			"material_6":
				m.visible = false   # gorro de cocinero, fuera
	# gorro de lana con borla, barba blanca y bufanda
	var hm := Kit.flat(Color("#8a2f24"), 0.95)
	Kit.sphere(q.head, "Beanie", 0.135, Vector3(0, 0.12, 0.0), hm, Vector3(1.05, 0.75, 1.05))
	Kit.cyl(q.head, "BeanieRim", 0.14, 0.05, Vector3(0, 0.06, 0), hm)
	Kit.sphere(q.head, "Pompom", 0.04, Vector3(0, 0.23, 0), Kit.flat(Color("#e6dccb"), 1.0))
	Kit.sphere(q.head, "Beard", 0.075, Vector3(0, -0.1, 0.045), Kit.flat(Color("#b8b2a6"), 1.0), Vector3(1.0, 0.85, 0.6))
	Kit.cyl(q.torso, "Scarf", 0.12, 0.08, Vector3(0, 0.5, 0), Kit.flat(Color("#2f4a6a"), 0.95))
	# bolsa de plástico a su lado en el banco
	Kit.box(set_root, "Bag", Vector3(0.25, 0.3, 0.15), BENCH + Vector3(-0.55, 0.62, 0.05), Kit.flat(Color("#d9d2c4"), 0.7), Vector3(0, 0.4, 0.1))
	for i in 2:
		q.set_arm(i, -0.6, q.side(i) * -0.05, -0.6)
	return q


# ---------------------------------------------------------------------------
# Decorado
# ---------------------------------------------------------------------------
func _plaza() -> void:
	var r := set_root
	Kit.box(r, "Paving", Vector3(28, 0.1, 30), Vector3(0, -0.05, 0.5), Kit.m("paving"))
	Kit.box(r, "Road", Vector3(60, 0.1, 8), Vector3(0, -0.1, 19.0), Kit.m("asphalt"))
	Kit.box(r, "Curb", Vector3(28, 0.15, 0.3), Vector3(0, 0.02, 15.3), Kit.m("concrete"))
	# parterres de césped con borde
	for c in [Vector3(-8.5, 0, -8.0), Vector3(8.5, 0, 6.5), Vector3(-8.5, 0, 6.5)]:
		Kit.box(r, "Grass", Vector3(6, 0.12, 5), c + Vector3(0, 0.0, 0), Kit.m("grass"))
		Kit.box(r, "Border", Vector3(6.3, 0.18, 5.3), c + Vector3(0, -0.02, 0), Kit.m("concrete"))
		for i in 2:
			_tree(c + Vector3(-1.4 + i * 2.8, 0, randf_range(-1, 1)))
	# marquesina del autobús (por donde llega Adri)
	var st := Node3D.new(); st.name = "BusStop"; st.position = Vector3(3.5, 0, 15.0); r.add_child(st)
	Kit.box(st, "Roof", Vector3(3.2, 0.06, 1.3), Vector3(0, 2.45, 0), Kit.m("metal_dark"))
	Kit.box(st, "Back", Vector3(3.2, 2.0, 0.03), Vector3(0, 1.3, -0.6), Kit.glass(Color(0.8, 0.9, 0.9, 0.2)))
	for sx in [-1.5, 1.5]:
		Kit.box(st, "Post", Vector3(0.07, 2.45, 0.07), Vector3(sx, 1.22, -0.55), Kit.m("metal_dark"))
	var pl := Kit.box(st, "Sign", Vector3(0.6, 0.6, 0.06), Vector3(1.9, 2.4, 0.3), Kit.flat(Color("#c8202a"), 0.5))
	Kit.sign(pl, "L2", Vector3(0, 0, 0.035), 60, Color.WHITE)
	Kit.cyl(st, "SignPole", 0.04, 2.4, Vector3(1.9, 1.2, 0.3), Kit.m("metal"))
	Kit.sign(st, "ESTACIÓ EST · LES ARENES", Vector3(0, 2.25, 0.66), 22, Color("#f2f2f2"))


func _tree(p: Vector3) -> void:
	var t0 := Node3D.new(); t0.name = "Tree"; t0.position = p; set_root.add_child(t0)
	Kit.cyl(t0, "Trunk", 0.16, 3.0, Vector3(0, 1.5, 0), Kit.flat(Color("#5d4a38"), 0.95), Vector3(0, 0, randf_range(-0.08, 0.08)), 0.11)
	var leaf := Kit.m("grass")
	for i in 6:
		var a := TAU * i / 6.0
		Kit.sphere(t0, "Crown", randf_range(0.9, 1.25), Vector3(cos(a) * 0.9, 3.6 + randf() * 0.6, sin(a) * 0.9), leaf, Vector3(1, 0.8, 1))
	Kit.sphere(t0, "Top", 1.2, Vector3(0, 4.4, 0), leaf, Vector3(1, 0.8, 1))


func _fountain() -> void:
	var f := Node3D.new(); f.name = "Fountain"; set_root.add_child(f)
	Kit.cyl(f, "Rim", 2.5, 0.55, Vector3(0, 0.275, 0), Kit.m("stone"), Vector3.ZERO, -1.0, 40)
	Kit.cyl(f, "RimTop", 2.6, 0.08, Vector3(0, 0.58, 0), Kit.m("terrazo"), Vector3.ZERO, -1.0, 40)
	water_mat = ShaderMaterial.new()
	water_mat.shader = preload("res://shaders/water.gdshader")
	var water := Kit.cyl(f, "Water", 2.35, 0.02, Vector3(0, 0.45, 0), water_mat, Vector3.ZERO, -1.0, 40)
	water.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	Kit.cyl(f, "Column", 0.3, 1.6, Vector3(0, 1.1, 0), Kit.m("stone"), Vector3.ZERO, 0.18)
	Kit.cyl(f, "Bowl", 0.9, 0.18, Vector3(0, 1.75, 0), Kit.m("stone"), Vector3.ZERO, 1.05, 32)
	var w2 := Kit.cyl(f, "BowlWater", 0.95, 0.02, Vector3(0, 1.84, 0), water_mat, Vector3.ZERO, -1.0, 32)
	w2.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	Kit.sphere(f, "Finial", 0.16, Vector3(0, 2.05, 0), Kit.m("stone"))
	# chorros de agua: partículas que caen del cuenco
	var jet := CPUParticles3D.new()
	jet.name = "Spill"
	jet.amount = 180
	jet.lifetime = 0.9
	jet.emission_shape = CPUParticles3D.EMISSION_SHAPE_RING
	jet.emission_ring_radius = 1.0
	jet.emission_ring_inner_radius = 0.95
	jet.emission_ring_height = 0.0
	jet.emission_ring_axis = Vector3.UP
	jet.position = Vector3(0, 1.8, 0)
	jet.direction = Vector3(0, -1, 0)
	jet.spread = 8.0
	jet.gravity = Vector3(0, -6, 0)
	jet.initial_velocity_min = 0.2
	jet.initial_velocity_max = 0.5
	var q := QuadMesh.new(); q.size = Vector2(0.025, 0.12)
	jet.mesh = q
	var wm := Shadows.additive(Color(1.0, 0.85, 0.6, 0.55), null, true)
	jet.material_override = wm
	f.add_child(jet)
	Kit.omni(f, "Glow", Vector3(0, 0.9, 0), Color("#ffd27a"), 0.6, 4.0)
	var plaque := Kit.box(f, "Plaque", Vector3(0.6, 0.25, 0.03), Vector3(0, 0.32, -2.52), Kit.m("metal"))
	Kit.sign(plaque, "FONT DE LES ARENES · 1999", Vector3(0, 0, -0.02), 14, Color("#2a2418"), Vector3(0, PI, 0))


func _blocks() -> void:
	var r := set_root
	var rng := RandomNumberGenerator.new()
	rng.seed = 4
	# bloques de los 70 alrededor de la plaza (con hueco al fondo para el sol)
	var spots := [
		[Vector3(-19, 0, -6), 10.0, 26.0, 0.0], [Vector3(19, 0, -4), 10.0, 22.0, 0.0],
		[Vector3(-19, 0, 14), 10.0, 14.0, 0.0], [Vector3(19, 0, 14), 10.0, 14.0, 0.0],
		[Vector3(-12, 0, -22), 14.0, 8.0, 0.0], [Vector3(13, 0, -22), 12.0, 8.0, 0.0],
		[Vector3(0, 0, 27), 40.0, 8.0, 0.0],
	]
	for s in spots:
		var pos: Vector3 = s[0]
		var w: float = s[1]
		var d: float = s[2]
		var floors := rng.randi_range(5, 9)
		var h := floors * 2.9 + 1.0
		var b := Node3D.new(); b.name = "Block"; b.position = pos; r.add_child(b)
		var col := Color.from_hsv(rng.randf_range(0.04, 0.09), rng.randf_range(0.25, 0.45), rng.randf_range(0.6, 0.8))
		Kit.box(b, "Mass", Vector3(w, h, d), Vector3(0, h * 0.5, 0), Kit.m("brick") if rng.randf() > 0.5 else Kit.flat(col, 0.9))
		Kit.box(b, "Cornice", Vector3(w + 0.3, 0.3, d + 0.3), Vector3(0, h, 0), Kit.flat(col.darkened(0.25), 0.9))
		# fachada hacia la plaza: ventanas, persianas y balcones
		var face_dir := -signf(pos.x) if absf(pos.x) > absf(pos.z) else -signf(pos.z)
		var along_x := absf(pos.x) <= absf(pos.z)
		var span := w if along_x else d
		var n := int(span / 3.0)
		for f in floors:
			for i in n:
				var off := -span * 0.5 + 1.5 + i * 3.0
				var y := 1.8 + f * 2.9
				var lit := rng.randf() < 0.22
				var wc := Color("#ffcf88") if lit else Color("#2a2c36")
				var wpos: Vector3
				if along_x:
					wpos = Vector3(off, y, face_dir * (d * 0.5 + 0.02))
				else:
					wpos = Vector3(face_dir * (w * 0.5 + 0.02), y, off)
				var win := Kit.box(b, "Win", Vector3(1.2 if along_x else 0.04, 1.3, 0.04 if along_x else 1.2), wpos, Kit.flat(wc, 0.2, 1.6 if lit else 0.0))
				win.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				# persiana a medio bajar
				var blind := rng.randf_range(0.1, 0.8)
				Kit.box(b, "Blind", Vector3(1.24 if along_x else 0.05, 1.3 * blind, 0.05 if along_x else 1.24), wpos + Vector3(0, 0.65 - 0.65 * blind, 0) + (Vector3(0, 0, face_dir * 0.01) if along_x else Vector3(face_dir * 0.01, 0, 0)), Kit.flat(Color("#b9a88e"), 0.8))
				if f > 0 and rng.randf() < 0.45:
					var bp := wpos + (Vector3(0, -0.75, face_dir * 0.45) if along_x else Vector3(face_dir * 0.45, -0.75, 0))
					Kit.box(b, "Balcony", Vector3(1.6 if along_x else 0.9, 0.1, 0.9 if along_x else 1.6), bp, Kit.flat(col.darkened(0.2), 0.9))
					Kit.box(b, "Rail", Vector3(1.6 if along_x else 0.04, 0.9, 0.04 if along_x else 1.6), bp + (Vector3(0, 0.45, face_dir * 0.44) if along_x else Vector3(face_dir * 0.44, 0.45, 0)), Kit.m("metal_dark"))
					if rng.randf() < 0.4:
						Kit.box(b, "Pot", Vector3(0.3, 0.25, 0.25), bp + Vector3(0.4, 0.17, 0), Kit.flat(Color("#b4552e"), 0.9))
						Kit.sphere(b, "Geranium", 0.18, bp + Vector3(0.4, 0.4, 0), Kit.flat(Color("#c8283a"), 0.9))
		# antenas en el tejado
		for i in 3:
			Kit.cyl(b, "Antenna", 0.02, 1.5, Vector3(rng.randf_range(-w * 0.4, w * 0.4), h + 0.75, rng.randf_range(-d * 0.4, d * 0.4)), Kit.m("metal"))


func _sky_and_sun() -> void:
	sky_mat = StandardMaterial3D.new()
	sky_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	sky_mat.disable_fog = true
	var g := Gradient.new()
	g.set_color(0, Color("#3a4a9a")); g.add_point(0.45, Color("#d8704a")); g.add_point(0.7, Color("#ffb060")); g.set_color(g.get_point_count() - 1, Color("#ffe0a0"))
	var gt := GradientTexture2D.new(); gt.gradient = g; gt.fill_from = Vector2(0, 0); gt.fill_to = Vector2(0, 1)
	sky_mat.albedo_texture = gt
	var dome := MeshInstance3D.new()
	dome.name = "Sky"
	var sm := SphereMesh.new(); sm.radius = 160; sm.height = 320; sm.is_hemisphere = false
	sm.flip_faces = true
	dome.mesh = sm
	dome.material_override = sky_mat
	dome.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(dome)
	# el sol, bajo, entre los bloques del fondo
	sun_mesh = MeshInstance3D.new()
	sun_mesh.name = "Sun"
	var q := QuadMesh.new()
	sun_mesh.mesh = q
	sun_mat = ShaderMaterial.new()
	sun_mat.shader = preload("res://shaders/sun.gdshader")
	sun_mesh.material_override = sun_mat
	sun_mesh.position = Vector3(0, 9, -120)
	sun_mesh.scale = Vector3(34, 34, 1)
	sun_mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(sun_mesh)
	var holder := Node3D.new(); holder.name = "Lights"; add_child(holder)
	sun_light = DirectionalLight3D.new()
	sun_light.name = "SunLight"
	sun_light.light_color = Color("#ffa060")
	sun_light.light_energy = 2.0
	sun_light.shadow_enabled = true
	sun_light.directional_shadow_max_distance = 60.0
	sun_light.light_volumetric_fog_energy = 1.2
	holder.add_child(sun_light)
	sun_light.look_at_from_position(Vector3(0, 9, -120), Vector3(0, 0, 0))
	env.volumetric_fog_enabled = GameState.high_quality
	env.volumetric_fog_density = 0.008
	env.volumetric_fog_albedo = Color("#ffcf9a")
	env.volumetric_fog_anisotropy = 0.7
	env.volumetric_fog_length = 60.0


func _furniture() -> void:
	var r := set_root
	Kit.bench(r, "QuimetBench", BENCH + Vector3(0, 0, 0.1), PI)
	for b in [[Vector3(-4.3, 0, 3.0), PI * 0.75], [Vector3(4.3, 0, 3.0), -PI * 0.75], [Vector3(-4.3, 0, -3.8), PI * 0.25], [Vector3(4.6, 0, -3.8), -PI * 0.25]]:
		if Kit.ph(r, "painted_wooden_bench", b[0], b[1] + PI) == null:
			Kit.bench(r, "Bench", b[0], b[1])
	# jardineras, papeleras y una boca de riego (Poly Haven, CC0)
	for p in [[Vector3(-2.2, 0, -9.5), 0.0], [Vector3(2.4, 0, -9.5), 0.0], [Vector3(10.5, 0, 1.5), PI / 2]]:
		Kit.ph(r, "planter_box_01", p[0], p[1])
	for p in [Vector3(-6.8, 0, 2.2), Vector3(6.9, 0, -1.8)]:
		Kit.ph(r, "metal_trash_can", p, randf() * TAU)
	Kit.ph(r, "fire_hydrant", Vector3(5.6, 0, 14.4), 0.0)
	Kit.ph(r, "utility_box_01", Vector3(-11.6, 0, 12.5), PI / 2)
	# farolas de parque (se encienden al ponerse el sol)
	for p in [Vector3(-6, 0, 0), Vector3(6, 0, 0), Vector3(0, 0, -7), Vector3(-6, 0, 11), Vector3(6, 0, 11)]:
		lamps.append(Kit.park_lamp(r, "ParkLamp", p, 0.15))
	# quiosco cerrado con grafiti
	var k := Node3D.new(); k.name = "Kiosk"; k.position = Vector3(8.0, 0, -6.5); r.add_child(k)
	Kit.box(k, "Body", Vector3(2.2, 2.3, 1.6), Vector3(0, 1.15, 0), Kit.flat(Color("#2e6a4a"), 0.7))
	Kit.box(k, "Roof", Vector3(2.8, 0.15, 2.2), Vector3(0, 2.4, 0), Kit.flat(Color("#1e4a32"), 0.6))
	Kit.box(k, "Shutter", Vector3(1.8, 1.4, 0.03), Vector3(0, 1.2, 0.82), Kit.m("metal"))
	var gr := Kit.sign(k, "◉", Vector3(0, 1.25, 0.84), 220, Color("#e8d23a"))
	gr.modulate = Color("#e8d23a")
	Kit.sign(k, "PREMSA", Vector3(0, 2.15, 0.82), 40, Color("#f2efe0"))
	# papeleras y una bici atada
	for p in [Vector3(-2.8, 0, 6.5), Vector3(3.2, 0, -5.5)]:
		Kit.cyl(r, "Bin", 0.22, 0.75, p + Vector3(0, 0.375, 0), Kit.m("metal_dark"), Vector3.ZERO, 0.25)
	var bike := Node3D.new(); bike.name = "Bike"; bike.position = Vector3(-6.4, 0, 0.8); bike.rotation.y = 0.3; r.add_child(bike)
	for z in [-0.5, 0.5]:
		var wh := Kit.cyl(bike, "Wheel", 0.33, 0.04, Vector3(0, 0.34, z), Kit.m("rubber"), Vector3(0, 0, PI / 2), -1.0, 24)
		Kit.cyl(wh, "Hub", 0.05, 0.06, Vector3.ZERO, Kit.m("metal"))
	Kit.box(bike, "Frame", Vector3(0.04, 0.04, 1.0), Vector3(0, 0.6, 0), Kit.flat(Color("#c83a2a"), 0.4), Vector3(0.3, 0, 0))
	Kit.box(bike, "Seat", Vector3(0.1, 0.05, 0.22), Vector3(0, 0.85, 0.25), Kit.m("rubber"))


func _pigeons() -> void:
	var grey := Kit.flat(Color("#7c8088"), 0.8)
	var neck := Kit.flat(Color("#4a6a6a"), 0.4)
	for i in 9:
		var p := Node3D.new(); p.name = "Pigeon"
		p.position = Vector3(-3.0 + randf_range(-1.6, 1.6), 0, 6.0 + randf_range(-1.2, 1.2))
		p.rotation.y = randf() * TAU
		set_root.add_child(p)
		Kit.sphere(p, "Body", 0.09, Vector3(0, 0.1, 0), grey, Vector3(0.8, 0.75, 1.3))
		var hd := Kit.sphere(p, "Head", 0.045, Vector3(0, 0.18, 0.1), neck)
		Kit.box(hd, "Beak", Vector3(0.015, 0.012, 0.03), Vector3(0, -0.005, 0.045), Kit.flat(Color("#d8b070")))
		pigeons.append({"n": p, "head": hd, "ph": randf() * 10.0, "fly": 0.0, "v": Vector3.ZERO})


# ---------------------------------------------------------------------------
# Guion
# ---------------------------------------------------------------------------
func on_cue(cue: String, _node: Dictionary) -> void:
	match cue:
		"objective":
			shot = {}
		"talk_quimet":
			auto_to(BENCH.x - 0.2, BENCH.z - 1.05, 1.2)
			shot = {"pos": Vector3(-3.2, 1.6, 6.8), "look": BENCH + Vector3(0, 0.9, 0), "fov": 40.0}
		"ask_bun":
			Sound.sfx("shimmer", 0.6)
		"give_bun":
			Sound.sfx("item")
			bun_node = Props.spawn("bun")
			quimet.hands[1].add_child(bun_node)
			bun_node.position = Vector3(0, -0.1, 0.06)
			quimet.tween_arm(1, -1.2, 0.1, -1.0, 0.8)
			GameState.items.erase("panecillo")
		"eat":
			Sound.sfx("page")
			quimet.tween_arm(1, -1.6, 0.05, -1.6, 0.6)
			get_tree().create_timer(1.2).timeout.connect(func(): if is_instance_valid(bun_node): bun_node.visible = false)
		"note":
			ui.item_popup("Billete de bus: VIERNES 15", _ticket_tex())
			GameState.items.append("billete_viernes15")
		"sun_eye":
			_sun_eye(true)
		"eye_close":
			_sun_eye(false)
		"quimet_gone":
			_quimet_gone()
		"save":
			GameState.flags["save_scene"] = "arenes"
			GameState.save_game("user://partida_fuente.json")
			Sound.sfx("shimmer")
			animate(1.5, func(k): water_mat.set_shader_parameter("glow", 0.4 + 1.4 * sin(k * PI)))
		"pigeons":
			for pg in pigeons:
				if pg.n.position.distance_to(Vector3(-3, 0, 6)) < 4.0 and pg != pigeons[0]:
					pg.fly = 0.01
					pg.v = Vector3(randf_range(-2, 2), 4.5, randf_range(-2, 2))
			Sound.sfx("whoosh", 0.7)


## El sol se abre como un ojo dorado (el Ente cambia de forma cada vez)
func _sun_eye(open: bool) -> void:
	if open:
		Sound.play("eerie")
		Sound.sfx("glitch")
		ui.flash_set(Color("#ffd080"), 0.7)
		ui.fade_to(Color("#ffd080"), 0.0, 0.9)
		sun_mat.set_shader_parameter("eye", 1.0)
		shot = {"pos": Vector3(0.0, 1.0, 9.0), "look": Vector3(0.0, 7.0, -60.0), "fov": 42.0}
		animate(2.5, func(k):
			sun_mat.set_shader_parameter("open", k)
			sun_mesh.scale = Vector3(34 + 30 * k, 34 + 30 * k, 1)
			post.set_shader_parameter("aberr", 0.0012 + 0.005 * k)
			post.set_shader_parameter("warp", 0.45 * k)
			post.set_shader_parameter("tint", Vector3(1 + 0.2 * k, 1 - 0.05 * k, 1 - 0.15 * k))
			sun_light.light_energy = 2.0 + 1.5 * k)
		for pg in pigeons:
			pg.n.process_mode = Node.PROCESS_MODE_DISABLED
	else:
		await wait(1.2)
		if not is_inside_tree():
			return
		await animate(1.6, func(k):
			sun_mat.set_shader_parameter("open", 1.0 - k)
			post.set_shader_parameter("warp", 0.45 * (1.0 - k))
			post.set_shader_parameter("aberr", 0.0062 - 0.005 * k)
			post.set_shader_parameter("tint", Vector3(1.2 - 0.2 * k, 0.95 + 0.05 * k, 0.85 + 0.15 * k))).finished
		sun_mat.set_shader_parameter("eye", 0.0)


## Quimet desaparece; el sol se pone y las farolas se encienden
func _quimet_gone() -> void:
	ui.flash_set(Color.WHITE, 0.6)
	ui.fade_to(Color.WHITE, 0.0, 1.0)
	quimet.visible = false
	shot = {"pos": Vector3(-2.6, 1.5, 7.6), "look": BENCH + Vector3(0, 0.6, 0), "fov": 44.0}
	Sound.play("street")
	animate(4.0, func(k):
		sun_mesh.position.y = 9.0 - 14.0 * k
		sun_light.light_energy = 3.5 * (1.0 - k) + 0.25
		sun_light.light_color = Color("#ffa060").lerp(Color("#6a70c0"), k)
		env.ambient_light_color = Color("#a07060").lerp(Color("#404a80"), k)
		sky_mat.albedo_color = Color.WHITE.lerp(Color(0.45, 0.45, 0.75), k)
		for l in lamps:
			l.light_energy = 2.2 * lerpf(0.15, 1.0, k)
			var globe := l.get_parent().get_node("Globe") as MeshInstance3D
			(globe.material_override as StandardMaterial3D).emission_energy_multiplier = 4.0 * lerpf(0.15, 1.0, k))
	GameState.flags["min"] = 18 * 60 + 58
	ui.set_clock("18:58")
	ui.objective("Lleva el panecillo marcado a Les Arenes", true)


## Dibujo del billete de cartón para el aviso de objeto
func _ticket_tex() -> Texture2D:
	var img := Image.create(160, 96, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	img.fill_rect(Rect2i(8, 16, 144, 64), Color("#e8d8b0"))
	img.fill_rect(Rect2i(8, 16, 144, 10), Color("#c8202a"))
	for i in 5:
		var r := Rect2i(18 + i * 26, 40, 20, 26)
		img.fill_rect(r, Color("#9a8a6a") if i < 4 else Color("#e8d8b0"))
		if i == 4:
			img.fill_rect(Rect2i(r.position.x, r.position.y, r.size.x, 2), Color("#3a2a1a"))
			img.fill_rect(Rect2i(r.position.x, r.end.y - 2, r.size.x, 2), Color("#3a2a1a"))
			img.fill_rect(Rect2i(r.position.x, r.position.y, 2, r.size.y), Color("#3a2a1a"))
			img.fill_rect(Rect2i(r.end.x - 2, r.position.y, 2, r.size.y), Color("#3a2a1a"))
	return ImageTexture.create_from_image(img)


func tick(dt: float) -> void:
	# palomas: picotean, y si te acercas, salen volando
	var p := adri.position
	for pg in pigeons:
		var n: Node3D = pg.n
		if pg.fly > 0.0:
			pg.fly += dt
			n.position += pg.v * dt
			pg.v.y -= 1.5 * dt
			n.rotation.z = sin(pg.fly * 30.0) * 0.4
			if pg.fly > 4.0:
				n.visible = false
			continue
		pg.ph += dt
		(pg.head as Node3D).position.y = 0.18 - absf(sin(pg.ph * 3.0)) * 0.06 * float(sin(pg.ph * 0.7) > 0.0)
		if Vector2(n.position.x - p.x, n.position.z - p.z).length() < 1.4:
			pg.fly = 0.01
			pg.v = Vector3(randf_range(-2, 2), 4.0, randf_range(-2, 2))
			Sound.sfx("whoosh", 0.4)
	# Quimet respira y mira a la fuente cuando no habla
	if quimet.visible and meet != "quimet":
		quimet.look_at_point(Vector3(0, 0.8, 0), minf(1.0, dt * 2.0))
	aleix.look_at_point(sun_mesh.global_position, minf(1.0, dt * 2.0))

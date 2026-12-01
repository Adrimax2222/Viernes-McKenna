extends BaseScene
## ESCENA 3 (calle, jugable) y ESCENA 5 (epílogo) en el Carrer Major.
## Calle: Adri sale del portal de Aleix y va andando hasta la panadería
## Valero. Puede hablar con Dalmau (banco) y Joan Botella (parada del L9),
## mirar escaparates, espantar a un gato y esquivar un coche. El reloj corre:
## a las 21:00 la panadería cierra (pero Valero espera...).
## Epílogo: sale con el pan, mira el móvil y la luna se convierte en un ojo.

var epilogue := false
var lvl := {}
var portal_z := 6.1
var bakery_z := -37.5
var door_z := -35.4
var adri: Person
var dalmau: Person
var joan: Person
var people := {}
var explorer: Explorer
var meet: Person
var talker := ""
var seen := {}
var leaving := false
var auto := {}
var shot := {}
var clk := 0.0
var nine := false
var eye_on := false
var look_down := false
var step_acc := 0.0
var page_t := 4.0
var phone: MeshInstance3D
var phone_light: OmniLight3D
var bag: Node3D
var moon: MeshInstance3D
var moon_mat: ShaderMaterial
var shutter: Node3D
var car: Node3D
var traffic := {"z": -90.0, "v": 0.0, "wait": 6.0, "honked": false}
var car_box := {"x0": 0.0, "x1": 0.0, "z0": 999.0, "z1": 999.0}
var cat: Node3D
var cat_state := "sit"
var cat_t := 0.0
var cat_parts := {}
var trees := []   # [{x, z, meshes, o}]
var fog_col := Color("#0b0c18")


func build() -> void:
	lvl = load_level("street")
	portal_z = lvl.get("portalZ", 6.1)
	bakery_z = lvl.get("bakeryZ", -37.5)
	door_z = lvl.get("bakeryDoorZ", bakery_z + 2.0)
	set_fog(fog_col, 14.0, 70.0)
	env.ambient_light_color = Color("#2a3460")
	env.ambient_light_energy = 0.9
	env.glow_intensity = 0.9
	cam.fov = 48.0
	var st := add_model("res://assets/models/street.glb")
	shutter = st.find_child("shutter", true, false)
	Shadows.add_lights(self, lvl.get("lights", []))
	var moon_l := DirectionalLight3D.new()
	moon_l.light_color = Color("#8a9ad0"); moon_l.light_energy = 0.35
	add_child(moon_l)
	moon_l.look_at_from_position(Vector3(-10, 30, -40), Vector3.ZERO)
	var fill := OmniLight3D.new()
	fill.light_color = Color("#ffe0c0"); fill.light_energy = 1.1; fill.omni_range = 9.0
	cam.add_child(fill)
	_build_moon()
	_collect_trees(st)

	# Reparto
	if epilogue:
		adri = place("adri", Vector3(5.75, 0.15, door_z), -PI / 2)
	else:
		adri = place("adri", Vector3(5.75, 0.15, portal_z), -PI / 2)
		dalmau = place("dalmau", Vector3(5.6, 0.15, -10), -PI / 2, "bench")
		dalmau.set_arm(0, -0.95, -0.12, -0.75); dalmau.set_arm(1, -0.95, 0.12, -0.75); dalmau.holding = true
		var book := Node3D.new()
		book.add_child(_box(Vector3(0.17, 0.012, 0.23), Color("#5a1e22"), Vector3.ZERO))
		book.add_child(_box(Vector3(0.16, 0.02, 0.22), Color("#efe8d8"), Vector3(0, 0.012, 0)))
		book.position = Vector3(-0.05, -0.1, 0.06); book.rotation = Vector3(1.2, 0, 0.2)
		dalmau.hands[1].add_child(book)
		dalmau.head.rotation.x = 0.35
		joan = place("joan", Vector3(5.05, 0.15, -20.6), -PI / 2 - 0.35)
		joan.set_arm(0, -0.55, -0.45, -1.75); joan.set_arm(1, -0.5, 0.42, -1.8); joan.holding = true
		var folder := _box(Vector3(0.25, 0.32, 0.035), Color("#2a6ab0"), Vector3(0.02, 0.34, 0.16))
		folder.rotation = Vector3(-0.12, 0, 0.18)
		joan.torso.add_child(folder)
		people = {"dalmau": dalmau, "joan": joan}
	people["adri"] = adri
	_build_bag()
	_build_phone()
	if epilogue:
		adri.set_arm(1, 0.06, 0.12, -0.12)
		adri.holding = true
	else:
		_build_car()
		_build_cat()
		_build_explorer()

	# Cámara inicial
	if epilogue:
		K.cut({"pos": Vector3(2.0, 1.45, bakery_z + 4.2), "look": Vector3(4.9, 1.3, bakery_z + 1.6), "fov": 42.0})
		shot = K.target
	else:
		shot = {"pos": Vector3(2.0, 1.55, portal_z + 3.2), "look": Vector3(5.4, 1.25, portal_z - 0.4), "fov": 44.0, "speed": 1.2}
		K.cut(shot)

	set_post(0.0012, 0.5, 0.045, 0.0)
	if not epilogue:
		set_post(0.0012, 0.5, 0.045, 0.35)
		animate(14.0, func(k): post.set_shader_parameter("warp", 0.35 * (1.0 - k)))
	ui.flash_set(Color.BLACK, 1.0)
	ui.fade_to(Color.BLACK, 0.0, 1.4)
	Sound.play("street")
	if not GameState.flags.has("min"):
		GameState.flags["min"] = 1241
	ui.set_hud("VIE", GameState.clock() if epilogue else "20:41", "Carrer Major")
	if epilogue:
		ui.objective("Compra pan en la panadería Valero", true)
	else:
		ui.objective("")
	runner.load_file("res://data/dialogue/%s.json" % ("escena5_epilogo" if epilogue else "escena3_calle"))
	runner.time_changed.connect(func(c): ui.set_clock(c))
	if epilogue:
		Sound.sfx("bell")
		get_tree().create_timer(0.3).timeout.connect(func():
			if is_instance_valid(self):
				_auto_to(4.75, bakery_z + 2.2, 1.0, func(): adri.rotation.y = -PI / 2))
	await wait(1.4)
	if is_inside_tree():
		runner.start()


# ---------------------------------------------------------------------------
# Construcción de detalles
# ---------------------------------------------------------------------------
func _mat(c: Color, emissive := Color.BLACK) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.roughness = 0.8
	if emissive != Color.BLACK:
		m.emission_enabled = true
		m.emission = emissive
	return m


func _box(size: Vector3, c: Color, pos: Vector3) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var b := BoxMesh.new(); b.size = size
	mi.mesh = b
	mi.material_override = _mat(c)
	mi.position = pos
	return mi


func _sphere(r: float, c: Color, pos: Vector3, mat: Material = null) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var s := SphereMesh.new(); s.radius = r; s.height = r * 2.0; s.radial_segments = 12; s.rings = 8
	mi.mesh = s
	mi.material_override = mat if mat else _mat(c)
	mi.position = pos
	return mi


func _capsule(r: float, h: float, c: Color) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var cm := CapsuleMesh.new(); cm.radius = r; cm.height = h + r * 2.0; cm.radial_segments = 10; cm.rings = 4
	mi.mesh = cm
	mi.material_override = _mat(c)
	return mi


func _build_moon() -> void:
	moon = MeshInstance3D.new()
	var q := QuadMesh.new(); q.size = Vector2(1, 1)
	moon.mesh = q
	moon_mat = ShaderMaterial.new()
	moon_mat.shader = load("res://shaders/moon.gdshader")
	moon.material_override = moon_mat
	moon.position = Vector3(-8, 75, -115)
	moon.scale = Vector3(30, 30, 1)
	moon.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(moon)


## Copas de los árboles: se vuelven translúcidas si tapan a Adri
func _collect_trees(root: Node) -> void:
	var list: Array = lvl.get("trees", [])
	for tr in list:
		trees.append({"x": float(tr[0]), "z": float(tr[1]), "meshes": [], "o": 1.0})
	if trees.is_empty():
		return
	for n in root.find_children("*", "MeshInstance3D", true, false):
		var mi := n as MeshInstance3D
		var c := mi.global_transform * mi.get_aabb().get_center()
		if c.y < 1.6:
			continue
		for tr in trees:
			if Vector2(c.x - tr.x, c.z - tr.z).length() < 1.4:
				for s in mi.mesh.get_surface_count():
					var m := mi.get_active_material(s)
					if m is StandardMaterial3D:
						var m2: StandardMaterial3D = m.duplicate()
						mi.set_surface_override_material(s, m2)
						tr.meshes.append(m2)
				break


func _build_bag() -> void:
	bag = Node3D.new()
	var paper := Color("#c9a774")
	bag.add_child(_box(Vector3(0.2, 0.26, 0.11), paper, Vector3(0, -0.17, 0)))
	var fold := _box(Vector3(0.2, 0.03, 0.11), paper, Vector3(0, -0.03, 0)); fold.rotation.x = 0.25
	bag.add_child(fold)
	var crust := Color("#c07a30")
	match GameState.flags.get("pan", ""):
		"payes":
			var l := _sphere(0.085, crust, Vector3(0, -0.03, 0)); l.scale.y = 0.6; bag.add_child(l)
		"ensaimadas":
			var tor := MeshInstance3D.new(); var tm := TorusMesh.new(); tm.inner_radius = 0.02; tm.outer_radius = 0.08
			tor.mesh = tm; tor.material_override = _mat(Color("#e8c48a")); tor.position.y = -0.02; tor.rotation.x = 1.4
			bag.add_child(tor)
		_:
			for s in [-1.0, 1.0]:
				var b := _capsule(0.028, 0.42, crust)
				b.position = Vector3(s * 0.035, -0.02, 0.06 * s); b.rotation = Vector3(0.15 * s, 0, s * 0.08)
				bag.add_child(b)
	bag.position = Vector3(0, -0.07, 0.02)
	bag.rotation = Vector3(0, PI / 2, 0)
	bag.visible = epilogue
	adri.hands[1].add_child(bag)


func _build_phone() -> void:
	phone = MeshInstance3D.new()
	var b := BoxMesh.new(); b.size = Vector3(0.075, 0.15, 0.01)
	phone.mesh = b
	phone.material_override = _mat(Color("#111111"), Color("#5a7ad0"))
	phone.position = Vector3(0, -0.1, 0.035)
	phone.rotation = Vector3(-0.5, 0, 0)
	phone.visible = false
	adri.hands[0].add_child(phone)
	phone_light = OmniLight3D.new()
	phone_light.light_color = Color("#7a9aff"); phone_light.light_energy = 0.0; phone_light.omni_range = 1.2
	phone_light.position.z = 0.1
	phone.add_child(phone_light)


func _build_car() -> void:
	car = Node3D.new()
	var body := Color("#d8d2c0")
	car.add_child(_box(Vector3(4.1, 0.6, 1.75), body, Vector3(0, 0.55, 0)))
	car.add_child(_box(Vector3(2.2, 0.5, 1.6), body.darkened(0.1), Vector3(-0.3, 1.1, 0)))
	var glass := _box(Vector3(2.24, 0.36, 1.5), Color("#1a2230"), Vector3(-0.3, 1.1, 0))
	car.add_child(glass)
	for x in [-1.3, 1.3]:
		for z in [-0.85, 0.85]:
			var w := MeshInstance3D.new(); var c := CylinderMesh.new(); c.top_radius = 0.33; c.bottom_radius = 0.33; c.height = 0.22
			w.mesh = c; w.material_override = _mat(Color("#151515")); w.rotation.x = PI / 2; w.position = Vector3(x, 0.33, z)
			car.add_child(w)
	for z in [-0.6, 0.6]:
		var h := MeshInstance3D.new(); var q := QuadMesh.new(); q.size = Vector2(0.9, 0.9)
		h.mesh = q; h.material_override = Shadows.additive(Color("#fff6e0"), null, true); h.position = Vector3(2.1, 0.75, z)
		car.add_child(h)
		var tl := _sphere(0.06, Color.RED, Vector3(-2.06, 0.7, z), _mat(Color("#550000"), Color("#ff2010")))
		car.add_child(tl)
	var beam := MeshInstance3D.new(); var bq := PlaneMesh.new(); bq.size = Vector2(9, 3.2)
	beam.mesh = bq; beam.material_override = Shadows.additive(Color(1, 0.95, 0.85, 0.45)); beam.position = Vector3(6.4, 0.03, 0)
	car.add_child(beam)
	var hl := SpotLight3D.new()
	hl.light_color = Color("#fff2d8"); hl.light_energy = 3.0; hl.spot_range = 14.0; hl.spot_angle = 35.0
	hl.position = Vector3(2.2, 0.8, 0); hl.rotation.y = -PI / 2; hl.rotation.x = -0.1
	car.add_child(hl)
	car.rotation.y = -PI / 2   # el morro (+x) mira hacia +z
	car.position = Vector3(1.7, 0, -90)
	car.visible = false
	add_child(car)


func _build_cat() -> void:
	cat = Node3D.new()
	var fur := Color("#2a2420")
	var body := _capsule(0.09, 0.26, fur); body.rotation.x = PI / 2; body.position.y = 0.2
	cat.add_child(body)
	var head := Node3D.new(); head.position = Vector3(0, 0.3, 0.2)
	cat.add_child(head)
	head.add_child(_sphere(0.075, fur, Vector3.ZERO))
	var eye_m := StandardMaterial3D.new(); eye_m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; eye_m.albedo_color = Color("#d8ff6a")
	for s in [-1.0, 1.0]:
		var ear := MeshInstance3D.new(); var cn := CylinderMesh.new(); cn.top_radius = 0.0; cn.bottom_radius = 0.03; cn.height = 0.06; cn.radial_segments = 4
		ear.mesh = cn; ear.material_override = _mat(fur); ear.position = Vector3(s * 0.045, 0.07, -0.01)
		head.add_child(ear)
		head.add_child(_sphere(0.012, Color.WHITE, Vector3(s * 0.03, 0.01, 0.065), eye_m))
	var tail := _capsule(0.02, 0.28, fur); tail.position = Vector3(0, 0.3, -0.22); tail.rotation.x = -0.6
	cat.add_child(tail)
	var legs := []
	for xz in [[-0.05, 0.12], [0.05, 0.12], [-0.05, -0.12], [0.05, -0.12]]:
		var l := MeshInstance3D.new(); var c := CylinderMesh.new(); c.top_radius = 0.018; c.bottom_radius = 0.016; c.height = 0.16; c.radial_segments = 5
		l.mesh = c; l.material_override = _mat(fur); l.position = Vector3(xz[0], 0.08, xz[1])
		cat.add_child(l); legs.append(l)
	var sh := MeshInstance3D.new(); var q := QuadMesh.new(); q.size = Vector2(0.5, 0.5); q.orientation = PlaneMesh.FACE_Y
	sh.mesh = q; sh.material_override = Shadows.blob_material(); sh.position.y = 0.01
	cat.add_child(sh)
	cat_parts = {"head": head, "tail": tail, "legs": legs}
	cat.position = Vector3(4.5, 0.15, -27.5)
	cat.rotation.y = 2.4
	add_child(cat)


func _build_explorer() -> void:
	var shop: Dictionary = lvl.get("shopZ", {})
	explorer = Explorer.new(adri, ui)
	explorer.walk_speed = 1.75
	explorer.run_speed = 3.9
	explorer.items = [
		{"label": "Hablar con Dalmau", "pos": Vector3(5.6, 0, -10), "r": 2.0, "use": func():
			_talk("dalmau_again" if GameState.flags.get("dalmau", false) else "dalmau", dalmau)},
		{"label": "Hablar con Joan Botella", "pos": Vector3(5.05, 0, -20.6), "r": 1.9, "use": func():
			_talk("joan_again" if GameState.flags.get("joan", false) else "joan", joan)},
		{"label": "Entrar en la panadería Valero", "pos": Vector3(5.75, 0, door_z), "r": 1.7, "use": func():
			leaving = true
			_talk("puerta", null)},
		_examine("x_portal", "Mirar el portal de Aleix", Vector3(5.95, 0, portal_z), 1.4),
		_examine("x_farmacia", "Mirar la cruz de la farmacia", Vector3(-5.6, 0, lvl.get("pharmacyZ", -15)), 2.4),
		_examine("x_bar", "Mirar dentro del Bar Lluís", Vector3(5.8, 0, shop.get("BAR LLUÍS", -12.5)), 2.2),
		_examine("x_pixel", "Mirar el escaparate", Vector3(5.8, 0, shop.get("PÍXEL", -5.5)), 2.2),
		_examine("x_parada", "Mirar el panel del L9", Vector3(4.7, 0, -22.2), 1.3),
		_examine("x_contenedor", "Leer el contenedor", Vector3(-2.4, 0, -24), 1.5),
		_examine("x_coche", "Mirar el coche aparcado", Vector3(-1.45, 0, -9), 1.5),
		_examine("x_luna", "Mirar la luna", Vector3(0.2, 0, -31.5), 2.2),
		_examine("x_pizarra", "Leer la pizarra", Vector3(5.1, 0, door_z - 2.2), 1.3),
	]
	var col: Dictionary = lvl.get("col", {})
	explorer.circles = col.get("circles", []).duplicate()
	explorer.circles.append_array([{"x": 5.6, "z": -10.0, "r": 0.45}, {"x": 5.05, "z": -20.6, "r": 0.35}])
	explorer.boxes = col.get("boxes", []).duplicate()
	explorer.boxes.append(car_box)
	explorer.bounds = {"x0": -5.75, "x1": 5.85, "z0": -60.0, "z1": portal_z + 1.5}
	explorer.marker = func(): return {"pos": Vector3(5.9, 3.0, door_z), "label": "Panadería"}


func _examine(key: String, label: String, pos: Vector3, r: float) -> Dictionary:
	return {"label": label, "pos": pos, "r": r, "cond": func(): return not seen.has(key), "use": func():
		seen[key] = true
		_talk(key, null)}


func _talk(key: String, other) -> void:
	meet = other
	runner.start_entry(key)


func is_exploring() -> bool:
	return explorer != null and explorer.on


func _auto_to(x: float, z: float, speed := 1.4, done := Callable()) -> void:
	auto = {"x": x, "z": z, "speed": speed, "done": done}


func _lerp_arm(p: Person, i: int, to: Array, d := 0.5) -> Tween:
	return p.tween_arm(i, to[0], to[1], to[2], d)


# ---------------------------------------------------------------------------
# Cámaras
# ---------------------------------------------------------------------------
func _follow() -> Dictionary:
	var a := adri.position
	var run := adri.run_k
	return {"pos": Vector3(clampf(a.x - 1.35, -4.4, 4.4), 2.15 + run * 0.1, a.z + 3.9 + run * 0.7),
		"look": Vector3(a.x - 0.2, 1.2, a.z - 3.6), "fov": 52.0 + run * 5.0, "speed": 3.4}


## Plano/contraplano por encima del hombro del que escucha
func _two_shot(other: Person, speaker: String) -> Dictionary:
	var npc_talks := speaker != "adri"
	var sp: Person = other if npc_talks else adri
	var ls: Person = adri if npc_talks else other
	var hs := sp.head_pos()
	var hl := ls.head_pos()
	var d := Vector3(hs.x - hl.x, 0, hs.z - hl.z).normalized()
	var side := Vector3(-d.z, 0, d.x)
	if side.x >= 0.0:
		side = -side
	var pos := hl - d * 0.95 + side * 0.5 + Vector3(0, 0.14, 0)
	if pos.x > 5.75:
		var mid := (hs + hl) * 0.5
		return {"pos": Vector3(mid.x - 2.6, 1.45, mid.z + 0.9), "look": mid + Vector3(0, -0.1, 0), "fov": 36.0, "speed": 1.6}
	return {"pos": pos, "look": hs + Vector3(0, -0.06, 0), "fov": 34.0, "speed": 1.8}


# ---------------------------------------------------------------------------
# Diálogo
# ---------------------------------------------------------------------------
func _on_line(node: Dictionary) -> void:
	var sp: String = node.get("speaker", "")
	talker = sp
	if people.has(sp):
		people[sp].expr = node.get("expression", "neutral")
		if sp != "adri" and sp != "dalmau" and sp != "joan":
			people[sp].gesture()
	var a := adri.position
	match node.get("cue", ""):
		"intro":
			Sound.sfx("door")
			_auto_to(4.85, portal_z - 0.7, 1.1)
		"mission":
			ui.mission_banner()
		"talk_dalmau":
			_auto_to(4.95, -8.75, 1.4)
			_lerp_arm(dalmau, 0, [-0.55, 0.05, -1.0], 0.8)
			_lerp_arm(dalmau, 1, [-0.55, -0.05, -1.0], 0.8)
		"talk_joan":
			_auto_to(4.3, -19.2, 1.4)
		"nine":
			Sound.sfx("glitch")
			ui.objective("Llega a la panadería Valero (¿seguirá abierta?)")
		"bakery":
			_auto_to(5.0, door_z + 0.6, 1.2, func(): adri.rotation.y = PI / 2)
			shot = {"pos": Vector3(1.0, 1.4, door_z + 5.5), "look": Vector3(5.8, 2.0, door_z - 0.5), "fov": 44.0, "speed": 1.0}
		"late":
			if shutter:
				var y0 := shutter.position.y
				animate(4.0, func(k): shutter.position.y = y0 + 2.3 * k)
			Sound.sfx("glitch")
		"enter_door":
			Sound.sfx("bell")
			_auto_to(5.75, door_z, 1.0)
			shot = {"pos": Vector3(3.2, 1.5, door_z + 2.6), "look": Vector3(6.2, 1.4, door_z), "fov": 40.0, "speed": 1.4}
		"phone":
			if not phone.visible:
				phone.visible = true
				adri.busy = true
				animate(0.7, func(k):
					phone_light.light_energy = 0.8 * k
					adri.set_arm(0, -0.5 * k, 0.55 * k, -1.55 * k)
					adri.head.rotation.x = 0.6 * k, Tween.TRANS_CUBIC, Tween.EASE_OUT)
				shot = {"pos": a + Vector3(-1.55, 1.4, 0.95), "look": a + Vector3(0, 1.3, 0.05), "fov": 34.0, "speed": 1.0}
				look_down = true
			ui.phone(node.get("phone", []), GameState.clock() if GameState.clock() != "" else "21:04")
		"phone_off":
			ui.phone_off()
			look_down = false
			var tw := animate(0.5, func(k):
				adri.set_arm(0, -0.5 * (1.0 - k), 0.55 * (1.0 - k), -1.55 * (1.0 - k))
				phone_light.light_energy = 0.8 * (1.0 - k))
			tw.finished.connect(func():
				phone.visible = false
				adri.busy = false)
			shot = {"pos": Vector3(a.x - 1.4, 0.55, a.z + 2.4), "look": Vector3(-8, 75, -115), "fov": 58.0, "speed": 0.6}
			animate(1.2, func(k): adri.head.rotation.x = 0.5 - 0.9 * k)
		"eye":
			_eye_open()
		"eye_close":
			_eye_close()
	if meet and sp != "narrador":
		shot = _two_shot(meet, sp)
	elif meet and sp == "narrador":
		shot = {"pos": Vector3(2.4, 1.7, meet.position.z + 4.2), "look": meet.position + Vector3(0, 1.0, 0), "fov": 40.0, "speed": 1.4}


func _on_finished(scene: String) -> void:
	for id in people:
		people[id].talking = false
	if scene != "":
		finish_to(scene)
	elif not epilogue:
		meet = null
		shot = {}
		if dalmau:
			_lerp_arm(dalmau, 0, [-0.95, -0.12, -0.75])
			_lerp_arm(dalmau, 1, [-0.95, 0.12, -0.75])
		if not leaving:
			explorer.start()


## La luna se convierte en el ojo del Ente
func _eye_open() -> void:
	Sound.play("eerie")
	Sound.sfx("glitch")
	ui.flash_set(Color.WHITE, 0.7)
	ui.fade_to(Color.WHITE, 0.0, 0.8)
	moon_mat.set_shader_parameter("eye", 1.0)
	eye_on = true
	animate(2.5, func(k):
		var e := 1.0 - pow(1.0 - k, 3.0)
		moon.scale = Vector3(30 + 26 * k, (30 + 26 * k) * (0.15 + 0.85 * e), 1)
		post.set_shader_parameter("aberr", 0.0012 + 0.006 * k)
		post.set_shader_parameter("warp", 0.6 * k)
		post.set_shader_parameter("tint", Vector3(1 + 0.15 * k, 1 - 0.12 * k, 1 + 0.25 * k))
		var c := fog_col.lerp(Color("#2a0f3a"), k)
		env.background_color = c
		env.fog_light_color = c)


func _eye_close() -> void:
	await wait(1.4)
	if not is_inside_tree(): return
	await animate(1.5, func(k):
		moon.scale.y = 56.0 * (1.0 - k) + 1.0
		post.set_shader_parameter("warp", 0.6 * (1.0 - k))
		post.set_shader_parameter("aberr", 0.0072 - 0.006 * k)
		post.set_shader_parameter("tint", Vector3(1.15 - 0.15 * k, 0.88 + 0.12 * k, 1.25 - 0.25 * k))
		var c := Color("#2a0f3a").lerp(fog_col, k)
		env.background_color = c
		env.fog_light_color = c).finished
	moon_mat.set_shader_parameter("eye", 0.0)
	animate(1.2, func(k): moon.scale = Vector3(30, 30 * k, 1), Tween.TRANS_CUBIC, Tween.EASE_OUT)
	eye_on = false


# ---------------------------------------------------------------------------
# Bucle
# ---------------------------------------------------------------------------
func _process(dt: float) -> void:
	t += dt
	if adri == null:
		return
	var p := adri.position
	var speed := 0.0
	if not auto.is_empty():
		var d := Vector2(auto.x - p.x, auto.z - p.z)
		if d.length() < 0.05:
			var done: Callable = auto.done
			auto = {}
			if done.is_valid():
				done.call()
		else:
			var v := minf(auto.speed, d.length() * 2.5)
			var yaw := atan2(d.x, d.y)
			var dy := yaw - adri.rotation.y
			adri.rotation.y += atan2(sin(dy), cos(dy)) * minf(1.0, dt * 7.0)
			var stp := d.normalized() * v * dt
			adri.position += Vector3(stp.x, 0, stp.y)
			speed = v
			step_acc += v * dt
			if step_acc > 0.68:
				step_acc = 0.0
				Sound.sfx("step", 0.55)
	elif explorer:
		speed = explorer.update(dt, cam)
	p = adri.position
	if auto.is_empty() and not is_exploring() and meet and speed < 0.05:
		var o := meet.position
		var dy2 := atan2(o.x - p.x, o.z - p.z) - adri.rotation.y
		adri.rotation.y += atan2(sin(dy2), cos(dy2)) * minf(1.0, dt * 4.0)
	adri.stride(dt, speed)
	for id in people:
		people[id].talking = id == talker and ui._typing
	# Reloj en tiempo real: 1 minuto cada 4 segundos mientras juegas
	if is_exploring():
		clk += dt
		if clk > 4.0:
			clk = 0.0
			GameState.flags["min"] = int(GameState.flags.get("min", 1241)) + 1
			ui.set_clock(GameState.clock())
		if int(GameState.flags.get("min", 0)) >= 1260 and not nine:
			nine = true
			explorer.stop()
			_talk("nueve", null)
	if car:
		_update_traffic(dt, p)
	if cat:
		_update_cat(dt, p)
	# Idle de Dalmau: pasa páginas
	if dalmau and meet == null:
		page_t -= dt
		if page_t < 0.0:
			page_t = randf_range(5, 9)
			var tw := _lerp_arm(dalmau, 0, [-1.15, 0.06, -1.05], 0.35)
			tw.finished.connect(func():
				if not is_instance_valid(dalmau): return
				if Vector2(adri.position.x - 5.6, adri.position.z + 10).length() < 8.0:
					Sound.sfx("page")
				_lerp_arm(dalmau, 0, [-0.95, -0.12, -0.75], 0.45))
	# Miradas
	var k := minf(1.0, dt * 3.5)
	if eye_on and speed < 0.1:
		adri.look_at_point(Vector3(-8, 75, -115), k)
	elif meet and speed < 0.1:
		adri.look_at_point(meet.head_pos(), k)
	if dalmau:
		if meet == dalmau or Vector2(p.x - 5.6, p.z + 10).length() < 3.2:
			dalmau.look_at_point(adri.head_pos(), k)
		else:
			dalmau.look_at_point(dalmau.hands[1].global_position + Vector3(0, -0.1, 0), k)
	if joan:
		if meet == joan or Vector2(p.x - 5.05, p.z + 20.6).length() < 3.0:
			joan.look_at_point(adri.head_pos(), k)
		else:
			joan.look_at_point(Vector3(0, 1.4, -60) if sin(t * 0.35) > 0.2 else Vector3(4.6, 2.4, -20.6), k)
		joan.rotation.y = -PI / 2 - 0.35 + sin(t * 0.3) * 0.12
	if look_down:
		adri.head.rotation.x += (0.6 - adri.head.rotation.x) * minf(1.0, dt * 4.0)
	# Árboles que tapan a Adri
	var cx := cam.position.x
	var cz := cam.position.z
	var ax := p.x - cx
	var az := p.z - cz
	var l2 := maxf(ax * ax + az * az, 0.0001)
	for tr in trees:
		var u := clampf(((tr.x - cx) * ax + (tr.z - cz) * az) / l2, 0.0, 1.0)
		var dd := Vector2(cx + ax * u - tr.x, cz + az * u - tr.z).length()
		var want := 0.22 if (dd < 0.9 and u > 0.05 and u < 0.97) else 1.0
		tr.o += (want - tr.o) * minf(1.0, dt * 6.0)
		for m in tr.meshes:
			m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA if tr.o < 0.97 else BaseMaterial3D.TRANSPARENCY_DISABLED
			m.albedo_color.a = tr.o
	# Cámara
	K.target = shot if not shot.is_empty() else _follow()
	var vp := get_viewport()
	var mp := vp.get_mouse_position() / vp.get_visible_rect().size
	K.update(dt, Vector3((clampf(mp.x, 0, 1) - 0.5) * 0.25, sin(t * 0.5) * 0.02, 0))


func _update_traffic(dt: float, p: Vector3) -> void:
	if traffic.wait > 0.0:
		traffic.wait -= dt
		car.visible = false
		car_box.z0 = 999.0; car_box.z1 = 999.0
		return
	car.visible = true
	var ahead: float = p.z - traffic.z
	var in_lane := absf(p.x - 1.7) < 1.35
	var block := in_lane and ahead > 2.2 and ahead < 10.0
	var want := 0.0 if block else 8.5
	traffic.v += (want - traffic.v) * minf(1.0, dt * (3.5 if block else 1.2))
	if block and traffic.v < 1.0 and not traffic.honked:
		traffic.honked = true
		Sound.sfx("horn")
	if not block:
		traffic.honked = false
	var was: float = traffic.z
	traffic.z += traffic.v * dt
	if was < p.z - 14.0 and traffic.z >= p.z - 14.0 and traffic.v > 4.0:
		Sound.sfx("car_pass")
	car.position = Vector3(1.7, 0, traffic.z)
	car_box.x0 = 0.75; car_box.x1 = 2.65; car_box.z0 = traffic.z - 2.15; car_box.z1 = traffic.z + 2.15
	if traffic.z > 30.0:
		traffic.z = -95.0
		traffic.v = 8.5
		traffic.wait = randf_range(14, 26)


func _update_cat(dt: float, p: Vector3) -> void:
	cat_t += dt
	if cat_state == "sit":
		cat_parts.tail.rotation.z = sin(cat_t * 2.0) * 0.4
		cat_parts.head.rotation.y = sin(cat_t * 0.7) * 0.5
		if Vector2(p.x - cat.position.x, p.z - cat.position.z).length() < 3.2:
			cat_state = "run"
			cat_t = 0.0
			Sound.sfx("cat")
	elif cat_state == "run":
		var dir := atan2(-6.0 - cat.position.x, -1.5)
		cat.rotation.y += (dir - cat.rotation.y) * minf(1.0, dt * 8.0)
		cat.position += Vector3(sin(cat.rotation.y), 0, cos(cat.rotation.y)) * 6.5 * dt
		for i in 4:
			cat_parts.legs[i].rotation.x = sin(cat_t * 26.0 + (0.0 if i < 2 else PI)) * 0.9
		cat_parts.tail.rotation.x = -1.2
		if cat.position.x < -6.5:
			cat_state = "gone"
			cat.visible = false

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
var _last_cut := ""
var neon: Array = []      # carteles de neón (estilo PS2): uno parpadea de vez en cuando
var _neon_e := {}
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
var phone: Node3D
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
var fx: StreetFX   # árboles 3D, farolas reales y lo que se disuelve si tapa a Adri
var fog_col := Color("#0b0c18")


func setup_environment(e: Environment, c: Camera3D) -> void:
	fog(e, fog_col, 14.0, 70.0)
	e.ambient_light_color = Color("#2a3460")
	e.ambient_light_energy = 0.9
	e.glow_intensity = 0.9
	c.fov = 48.0


func make_lights(holder: Node3D, level: String) -> void:
	super(holder, level)
	var moon_l := DirectionalLight3D.new()
	moon_l.name = "MoonLight"
	moon_l.light_color = Color("#8a9ad0"); moon_l.light_energy = 0.35
	# sombras suaves de la luna (las farolas y el coche ponen las suyas)
	moon_l.shadow_enabled = true
	moon_l.light_angular_distance = 1.5
	moon_l.shadow_opacity = 0.7
	moon_l.directional_shadow_max_distance = 40.0
	holder.add_child(moon_l)
	moon_l.look_at_from_position(Vector3(-10, 30, -40), Vector3.ZERO)


func detail_floor() -> String: return "asphalt_02"
func detail_wet() -> float: return 0.35 if GameState.high_quality else 0.2


func build() -> void:
	lvl = load_level("street")
	portal_z = lvl.get("portalZ", 6.1)
	bakery_z = lvl.get("bakeryZ", -37.5)
	door_z = lvl.get("bakeryDoorZ", bakery_z + 2.0)
	var st := add_model("res://assets/models/street.glb")
	shutter = st.find_child("shutter", true, false)
	level_lights("street")
	if not cam.has_node("Fill"):
		var fill := OmniLight3D.new()
		fill.name = "Fill"
		fill.light_color = Color("#ffe0c0"); fill.light_energy = 1.1; fill.omni_range = 9.0
		cam.add_child(fill)
	moon = _prop("Moon", "moon") as MeshInstance3D
	if not has_node("Props/Moon"):
		moon.position = Vector3(-8, 75, -115)
	moon_mat = moon.material_override as ShaderMaterial
	if GameState.ps2_style:
		neon = SetDetail.boost_emissive(st)
	fx = StreetFX.new()
	add_child(fx)
	fx.setup(st, env, lvl.get("trees", []))

	# Reparto (los personajes están en el nodo Characters de street.tscn)
	if epilogue:
		for n in ["Dalmau", "Joan"]:
			if has_node("Characters/" + n):
				get_node("Characters/" + n).free()
		for n in ["Car", "Cat"]:
			if has_node("Props/" + n):
				get_node("Props/" + n).free()
		adri = place("adri", Vector3(5.75, 0.15, door_z), -PI / 2)
		adri.position = Vector3(5.75, 0.15, door_z)
	else:
		adri = place("adri", Vector3(5.75, 0.15, portal_z), -PI / 2)
		dalmau = place("dalmau", Vector3(5.6, 0.15, -10), -PI / 2, "bench")
		dalmau.set_arm(0, -0.95, -0.12, -0.75); dalmau.set_arm(1, -0.95, 0.12, -0.75); dalmau.holding = true
		var book := Props.spawn("book")
		book.position = Vector3(-0.05, -0.1, 0.06); book.rotation = Vector3(1.2, 0, 0.2)
		dalmau.hands[1].add_child(book)
		dalmau.head.rotation.x = 0.35
		joan = place("joan", Vector3(5.05, 0.15, -20.6), -PI / 2 - 0.35)
		joan.set_arm(0, -0.55, -0.45, -1.75); joan.set_arm(1, -0.5, 0.42, -1.8); joan.holding = true
		var folder := Props.spawn("folder")
		if joan.hd:
			# modelo HD: la carpeta va bajo el brazo (pegada al pecho tapaba la cara)
			folder.position = Vector3(0.0, -0.06, 0.05)
			folder.rotation = Vector3(1.4, 0, 0.2)
			joan.hands[1].add_child(folder)
		else:
			folder.position = Vector3(0.02, 0.34, 0.16)
			folder.rotation = Vector3(-0.12, 0, 0.18)
			joan.torso.add_child(folder)
		people = {"dalmau": dalmau, "joan": joan}
	people["adri"] = adri
	# Luz de personaje (truco de PS2): con la cámara fija y lejos, Adri no se
	# pierde en la oscuridad de la calle
	var rim := OmniLight3D.new()
	rim.name = "CharLight"
	rim.light_color = Color("#ffd9b0"); rim.light_energy = 0.9; rim.omni_range = 2.6
	rim.position = Vector3(0.3, 2.1, 0.6)
	rim.light_volumetric_fog_energy = 0.0
	adri.add_child(rim)
	_build_bag()
	_build_phone()
	if epilogue:
		adri.set_arm(1, 0.06, 0.12, -0.12)
		adri.holding = true
	else:
		car = _prop("Car", "car")
		if not has_node("Props/Car"):
			car.rotation.y = -PI / 2   # el morro (+x) mira hacia +z
			car.position = Vector3(1.7, 0, -90)
		car.visible = false
		cat = _prop("Cat", "cat")
		if not has_node("Props/Cat"):
			cat.position = Vector3(4.5, 0.15, -27.5)
			cat.rotation.y = 2.4
		var legs: Array = cat.get_node("Legs").get_children()
		cat_parts = {"head": cat.get_node("Head"), "tail": cat.get_node("Tail"), "legs": legs}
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
# Objetos (escenas de scenes/props, colocadas en el nodo Props del nivel)
# ---------------------------------------------------------------------------
func _prop(node_name: String, prop: String) -> Node3D:
	var n: Node3D = get_node_or_null("Props/" + node_name)
	if n == null:
		n = Props.spawn(prop)
		n.name = node_name
		add_child(n)
	return n


func _build_bag() -> void:
	bag = Props.spawn("bread_bag")
	Props.show_bread(bag, GameState.flags.get("pan", ""))
	bag.position = Vector3(0, -0.07, 0.02)
	bag.rotation = Vector3(0, PI / 2, 0)
	bag.visible = epilogue
	adri.hands[1].add_child(bag)


func _build_phone() -> void:
	phone = Props.spawn("phone")
	phone.position = Vector3(0, -0.1, 0.035)
	phone.rotation = Vector3(-0.5, 0, 0)
	phone.visible = false
	adri.hands[0].add_child(phone)
	phone_light = phone.get_node("ScreenLight")


func _build_explorer() -> void:
	explorer = Explorer.new(adri, ui)
	explorer.walk_speed = 1.75
	explorer.run_speed = 3.9
	explorer.items = explorer_items(_use)
	# Las paredes y obstáculos son los StaticBody3D del nodo Colliders
	if not has_node("Colliders"):
		var col: Dictionary = lvl.get("col", {})
		explorer.circles = col.get("circles", []).duplicate()
		explorer.boxes = col.get("boxes", []).duplicate()
	explorer.boxes.append(car_box)
	explorer.bounds = {"x0": -5.75, "x1": 5.85, "z0": -60.0, "z1": portal_z + 1.5}
	explorer.marker = func(): return {"pos": Vector3(5.9, 3.0, door_z), "label": "Panadería"}


func _use(it: Interactable) -> void:
	match it.kind:
		"talk":
			_talk(it.current_entry(), it.get_node_or_null(it.npc) as Person)
		"exit":
			leaving = true
			_talk(it.current_entry(), null)
		_:
			_talk(it.current_entry(), null)


func _talk(key: String, other) -> void:
	meet = other
	_last_cut = ""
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
## Planos fijos de la calle (uno por tramo). La cámara no sigue a Adri: corta
## al plano del tramo en el que entra. Se alternan planos hacia delante y
## contraplanos desde el final del tramo, como en los juegos de PS2.
var ZONES := [
	_Z(-1.0, 8.0, Vector3(-2.5, 2.4, -2.0), Vector3(4.8, 1.0, 5.0), 44.0),
	_Z(-8.0, -1.0, Vector3(-2.0, 2.6, 2.5), Vector3(4.5, 0.9, -6.0), 44.0),
	_Z(-16.0, -8.0, Vector3(-2.5, 2.3, -18.0), Vector3(5.0, 1.0, -10.0), 42.0),
	_Z(-24.0, -16.0, Vector3(-2.5, 2.5, -13.5), Vector3(4.5, 1.0, -21.5), 42.0),
	_Z(-32.0, -24.0, Vector3(-2.5, 2.6, -34.0), Vector3(4.5, 0.9, -26.0), 44.0),
	_Z(-40.0, -32.0, Vector3(-3.5, 4.5, -29.5), Vector3(5.0, 0.8, -38.5), 46.0),
	_Z(-48.0, -40.0, Vector3(-2.0, 2.6, -50.0), Vector3(4.5, 1.0, -42.0), 44.0),
	_Z(-61.0, -48.0, Vector3(-2.0, 2.8, -45.0), Vector3(4.0, 0.8, -56.0), 46.0),
]


static func _Z(z0: float, z1: float, pos: Vector3, look: Vector3, fov: float) -> Dictionary:
	return {"x0": -6.0, "x1": 6.0, "z0": z0, "z1": z1, "shot": {"pos": pos, "look": look, "fov": fov}}

var zone := -1


func _follow() -> Dictionary:
	zone = SmoothCam.pick_zone(ZONES, adri.position, zone)
	return ZONES[maxi(zone, 0)].shot


## Plano/contraplano por encima del hombro del que escucha
func _two_shot(other: Person, speaker: String) -> Dictionary:
	var npc_talks := speaker != "adri"
	var sp: Person = other if npc_talks else adri
	var ls: Person = adri if npc_talks else other
	var hs := sp.head_pos()
	var hl := ls.head_pos()
	# si Adri aún va andando hacia el otro, el plano se calcula desde donde se va a parar
	if not auto.is_empty():
		var dest := Vector3(auto.x, adri.head_pos().y, auto.z)
		if sp == adri: hs = dest
		else: hl = dest
	var d := Vector3(hs.x - hl.x, 0, hs.z - hl.z).normalized()
	var side := Vector3(-d.z, 0, d.x)
	if side.x >= 0.0:
		side = -side
	var pos := hl - d * 0.95 + side * 0.5 + Vector3(0, 0.14, 0)
	if pos.x > 5.75:
		var mid := (hs + hl) * 0.5
		return {"pos": Vector3(mid.x - 2.6, 1.45, mid.z + 0.9), "look": mid + Vector3(0, -0.1, 0), "fov": 36.0, "speed": 1.6}
	# el retrato sale a la derecha: se encuadra al que habla en el tercio izquierdo
	var look := hs + Vector3(0, -0.06, 0)
	var right := (look - pos).cross(Vector3.UP).normalized()
	return {"pos": pos, "look": look + right * 0.32, "fov": 36.0, "speed": 1.8}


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
		# corte seco de plano/contraplano (como en los juegos de PS2) cuando cambia quien habla
		if sp != _last_cut:
			K.cut(shot)
		_last_cut = sp
	elif meet and sp == "narrador":
		_last_cut = ""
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
## Neón viejo: el primer cartel parpadea a ratos, los demás zumban un poco
func _flicker() -> void:
	for i in neon.size():
		var m: StandardMaterial3D = neon[i]
		if not _neon_e.has(m):
			_neon_e[m] = m.emission_energy_multiplier
		var k := 1.0 + sin(t * 31.0 + i) * 0.03
		if i == 0 and fmod(t, 7.0) > 6.2:
			k = 0.15 if sin(t * 47.0) > 0.0 else 1.0
		m.emission_energy_multiplier = _neon_e[m] * k


func _process(dt: float) -> void:
	t += dt
	_flicker()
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
		# cuando hablas con él se gira hacia Adri (antes se le veía de espaldas)
		var want_ry := -PI / 2 - 0.35 + sin(t * 0.3) * 0.12
		if meet == joan:
			want_ry = atan2(adri.position.x - joan.position.x, adri.position.z - joan.position.z)
		joan.rotation.y += atan2(sin(want_ry - joan.rotation.y), cos(want_ry - joan.rotation.y)) * minf(1.0, dt * 3.0)
	if look_down:
		adri.head.rotation.x += (0.6 - adri.head.rotation.x) * minf(1.0, dt * 4.0)
	# Árboles, farolas y postes que tapan a Adri
	fx.update(dt, cam.position, p)
	# Cámara: plano fijo del tramo (o el del diálogo). Solo corta, nunca se desliza.
	K.target = shot if not shot.is_empty() else _follow()
	K.update(dt)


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

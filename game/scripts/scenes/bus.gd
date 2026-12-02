extends ExploreScene
## MISIÓN 2 (2/3): dentro del L2 (Volvo 7900 Hybrid rojo de TMESA), de la Estació Nord a Les Arenes (Estació Est).
## El trayecto es jugable con cuenta atrás (como pide el documento: los viajes
## en bus son el tiempo de carga del siguiente mapa). Fuera pasa la ciudad al
## atardecer y sus edificios proyectan sombras de verdad que barren el pasillo.
## Joan Botella por fin ha cogido el bus; Aleix va a hacer fotos.

const HW := 1.25    # medio ancho
const L0 := -6.0    # frente (cabina)
const L1 := 6.0     # fondo
const HH := 2.4     # altura
const RIDE := 150.0 # segundos de trayecto

var joan: Person
var aleix: Person
var outside: Node3D
var movers: Array[Node3D] = []
var ride_t := RIDE
var arrived := false
var led: Label3D
var stop_sign: Label3D
var sun: DirectionalLight3D
var speed := 9.0


func ps2_lighting_params() -> Dictionary:
	return {"ambient": 0.6, "lamps": 1.1, "fill": 0.5, "shadows": 2, "exposure": 1.0}


func dust_color() -> Color: return Color(1.0, 0.8, 0.55, 0.4)


func setup_environment(e: Environment, c: Camera3D) -> void:
	fog(e, Color("#e8955a"), 30.0, 90.0)
	e.ambient_light_color = Color("#b08868")
	e.ambient_light_energy = 0.6
	e.glow_intensity = 0.9
	c.fov = 55.0


func build() -> void:
	make_set_root()
	_bus()
	_outside()
	_lights()
	adri = place("adri", Vector3(0.0, 0, -4.4), PI)
	joan = place("joan", Vector3(0.85, 0, 5.2), PI, "bench")
	aleix = place("aleix", Vector3(-0.55, 0, 0.3), PI / 2)
	people = {"adri": adri, "joan": joan, "aleix": aleix}
	joan.set_arm(0, -0.75, -0.2, -1.2); joan.set_arm(1, -0.7, 0.2, -1.25); joan.holding = true
	var folder := Props.spawn("folder")
	folder.position = Vector3(0.0, 0.1, 0.32); folder.rotation = Vector3(-1.2, 0, 0)
	joan.torso.add_child(folder)
	aleix.set_arm(1, -1.25, 0.25, -1.0); aleix.set_arm(0, -1.1, -0.35, -1.0); aleix.holding = true
	char_light(adri, 0.5)

	add_spot("Hablar con Joan Botella", "joan", Vector3(0.3, 0, 5.0), "talk", 1.2, "joan", "joan_again", "j_bus")
	add_spot("Hablar con Aleix", "aleix", Vector3(0.25, 0, 0.3), "talk", 1.2, "aleix", "aleix_again", "al_bus")
	add_spot("Mirar por la ventana", "x_ventana", Vector3(-0.3, 0, -2.6), "examine", 1.0)
	add_spot("Pulsar el botón de parada", "x_boton", Vector3(0.3, 0, 1.6), "examine", 0.9)
	add_spot("Mirar el panel", "x_panel", Vector3(0.0, 0, -3.6), "examine", 1.0)
	add_spot("Leer el anuncio", "x_anuncio", Vector3(-0.3, 0, 3.0), "examine", 1.0)
	add_spot("Mirar al conductor", "x_conductor", Vector3(0.0, 0, -4.9), "examine", 0.9)
	add_spot("Mirar debajo del asiento", "x_chicle", Vector3(0.3, 0, 2.6), "examine", 0.9)
	var boxes := []
	for z in [-3.2, -2.2, 2.2, 3.2, 4.2, 5.2]:
		boxes.append({"x0": -HW, "x1": -0.42, "z0": z - 0.35, "z1": z + 0.35})
		boxes.append({"x0": 0.42, "x1": HW, "z0": z - 0.35, "z1": z + 0.35})
	boxes.append({"x0": 0.4, "x1": HW, "z0": L0, "z1": L0 + 1.3})   # cabina
	setup_explorer({"x0": -HW + 0.3, "x1": HW - 0.3, "z0": L0 + 1.15, "z1": L1 - 0.4}, boxes)
	explorer.walk_speed = 1.3
	explorer.run_speed = 2.2
	zones = [
		{"x0": -2.0, "x1": 2.0, "z0": -7.0, "z1": -0.6,
			"shot": {"pos": Vector3(0.0, 2.2, 2.4), "look": Vector3(0.0, 0.85, -5.0), "fov": 56.0}},
		{"x0": -2.0, "x1": 2.0, "z0": -0.6, "z1": 7.0,
			"shot": {"pos": Vector3(0.0, 2.2, -4.6), "look": Vector3(0.0, 0.85, 5.4), "fov": 56.0}},
	]
	CAMTEST = [Vector3(0, 0, -4), Vector3(0, 0, -1.5), Vector3(0, 0, 0.8), Vector3(0, 0, 3.5), Vector3(0, 0, 5.4)]
	talk_shots = {
		"joan": func(): return _face(joan, Vector3(-0.75, 0.3, -0.6)),
		"aleix": func(): return _face(aleix, Vector3(0.95, 0.05, 0.35)),
		"adri": func(): return _face(adri, Vector3(-0.55, 0.05, -1.0)) if meet == "" else _face(adri, (people[meet].position - adri.position).normalized() * 0.9 + Vector3(0.2, 0.05, 0)),
		"narrador": func(): return {},
	}
	K.cut(zones[0].shot)
	if main.autoplay:
		ride_t = 40.0   # pruebas: trayecto corto

	set_post(0.0012, 0.42, 0.04, 0.0)
	ui.flash_set(Color.BLACK, 1.0)
	ui.fade_to(Color.BLACK, 0.0, 1.2)
	Sound.play("street")
	GameState.flags["min"] = 18 * 60 + 12
	ui.set_hud("VIE 8", "18:12", "L2 · Direcció Les Arenes")
	ui.objective("Llega a Les Arenes antes del atardecer")
	runner.load_file("res://data/dialogue/escena7_bus.json")
	# cinemática: el L2 llega a la parada de Estació Nord y Adri sube
	await _cine_arrive()
	if is_inside_tree():
		runner.start()


## Decorado de parada montado lejos del interior; se borra al terminar
func _cine(stop: String) -> BusStopCine:
	var c := BusStopCine.new()
	add_child(c)
	c.position = Vector3(300, 0, 0)
	c.build(stop)
	return c


func _cine_arrive() -> void:
	cine_lock = true
	ui.hud.visible = false
	var keep := adri.transform
	var c := _cine("Estació Nord")
	await c.arrive(K, adri)
	ui.fade_to(Color.BLACK, 1.0, 0.5)
	await wait(0.55)
	c.queue_free()
	adri.transform = keep
	adri.set_pose("stand")
	K.cut(zones[0].shot)
	cine_lock = false
	ui.hud.visible = true
	ui.fade_to(Color.BLACK, 0.0, 0.8)
	await wait(0.6)


## Al llegar a Les Arenes: Adri baja y el bus se va (antes cortaba a negro)
func _on_finished(scene: String) -> void:
	if scene == "arenes" and not cine_lock:
		for id in people:
			people[id].talking = false
		talker = ""
		cine_lock = true
		if explorer:
			explorer.stop()
		ui.fade_to(Color.BLACK, 1.0, 0.4)
		await wait(0.45)
		ui.hud.visible = false
		var c := _cine("Estació Est · Les Arenes")
		ui.fade_to(Color.BLACK, 0.0, 0.6)
		await c.depart(K, adri)
		finish_to(scene)
		return
	super(scene)


func _face(p: Person, off: Vector3) -> Dictionary:
	var h := p.head_pos()
	return {"pos": h + off, "look": h + Vector3(0, -0.04, 0), "fov": 36.0}


# ---------------------------------------------------------------------------
# Decorado: el autobús
# ---------------------------------------------------------------------------
func _bus() -> void:
	var r := set_root
	var len := L1 - L0
	var cz := (L0 + L1) * 0.5
	Kit.box(r, "Floor", Vector3(HW * 2, 0.1, len), Vector3(0, -0.05, cz), Kit.m("bus_floor"))
	Kit.box(r, "Roof", Vector3(HW * 2, 0.08, len), Vector3(0, HH + 0.04, cz), Kit.m("bus_wall"))
	# franja de luz del techo
	for z in range(int(L0) + 1, int(L1), 2):
		var lp := Kit.box(r, "CeilLight", Vector3(0.18, 0.03, 1.4), Vector3(-0.75, HH - 0.02, z), Kit.flat(Color("#fff3dc"), 0.3, 1.4))
		lp.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var lp2 := Kit.box(r, "CeilLight", Vector3(0.18, 0.03, 1.4), Vector3(0.75, HH - 0.02, z), Kit.flat(Color("#fff3dc"), 0.3, 1.4))
		lp2.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# laterales: faldón rojo abajo, ventanas, y franja superior con anuncios
	for s in [-1.0, 1.0]:
		var x: float = s * HW
		Kit.box(r, "SideLow", Vector3(0.08, 0.95, len), Vector3(x, 0.475, cz), Kit.m("bus_wall"))
		Kit.box(r, "SideTop", Vector3(0.08, 0.4, len), Vector3(x, HH - 0.2, cz), Kit.m("bus_wall"))
		Kit.box(r, "Kick", Vector3(0.09, 0.2, len), Vector3(x, 0.1, cz), Kit.m("bus_red"))
		var z := L0 + 1.4
		while z < L1 - 0.3:
			# puerta central a la derecha: sin ventana baja
			Kit.box(r, "Mullion", Vector3(0.1, HH - 1.35, 0.08), Vector3(x, 0.95 + (HH - 1.35) * 0.5, z), Kit.m("metal_dark"))
			Kit.box(r, "WinGlass", Vector3(0.02, HH - 1.35, 1.25), Vector3(x + s * 0.01, 0.95 + (HH - 1.35) * 0.5, z + 0.66), Kit.glass(Color(0.75, 0.85, 0.8, 0.1)))
			Kit.box(r, "WinRubber", Vector3(0.09, 0.04, 1.25), Vector3(x, 0.97, z + 0.66), Kit.m("rubber"))
			z += 1.35
		# anuncios sobre las ventanas
		for i in 4:
			var ad := Kit.box(r, "Ad", Vector3(0.02, 0.3, 0.9), Vector3(x - s * 0.05, HH - 0.2, -3.5 + i * 2.6),
				Kit.flat([Color("#f2d16b"), Color("#3a7bd5"), Color("#e8e3d3"), Color("#d84a3a")][i], 0.6))
			var txt: String = ["FORN VALERO\ndes de 1979", "TMESA · T-10", "ABONAMENT\nJOVE", "FESTA MAJOR\nTERRASSA"][i]
			var lb := Kit.sign(ad, txt, Vector3(-s * 0.012, 0, 0), 18, Color("#1a1a1a"), Vector3(0, -s * PI / 2, 0))
			lb.width = 200.0
	# cabina del conductor: mampara, salpicadero, volante y parabrisas
	Kit.box(r, "Front", Vector3(HW * 2, 0.95, 0.1), Vector3(0, 0.475, L0), Kit.m("bus_wall"))
	Kit.box(r, "Windshield", Vector3(HW * 2, HH - 1.0, 0.03), Vector3(0, 1.0 + (HH - 1.0) * 0.5, L0 - 0.02), Kit.glass(Color(0.8, 0.85, 0.85, 0.08)))
	Kit.box(r, "Dash", Vector3(1.2, 0.18, 0.5), Vector3(0.65, 1.0, L0 + 0.3), Kit.m("plastic_dark"))
	var wheel := Kit.cyl(r, "Wheel", 0.24, 0.04, Vector3(0.62, 1.15, L0 + 0.7), Kit.m("rubber"), Vector3(-1.0, 0, 0), -1.0, 20)
	Kit.cyl(wheel, "Hub", 0.06, 0.06, Vector3.ZERO, Kit.m("metal_dark"))
	Kit.box(r, "Partition", Vector3(0.04, 1.5, 1.2), Vector3(0.38, 0.75, L0 + 0.75), Kit.glass(Color(0.9, 0.9, 0.85, 0.35)))
	Kit.box(r, "PartitionLow", Vector3(0.05, 0.9, 1.2), Vector3(0.38, 0.45, L0 + 0.75), Kit.m("bus_red"))
	var seatd := Kit.box(r, "DriverSeat", Vector3(0.5, 0.12, 0.5), Vector3(0.75, 0.5, L0 + 1.0), Kit.m("seat_fabric"))
	Kit.box(seatd, "Back", Vector3(0.5, 0.7, 0.1), Vector3(0, 0.4, 0.25), Kit.m("seat_fabric"))
	# el conductor: una silueta tras la mampara, gorra y bigote
	var drv := Node3D.new(); drv.name = "Driver"; drv.position = Vector3(0.75, 0, L0 + 0.95); r.add_child(drv)
	Kit.box(drv, "Body", Vector3(0.45, 0.55, 0.28), Vector3(0, 0.85, 0), Kit.flat(Color("#2c3a52"), 0.8))
	Kit.sphere(drv, "Head", 0.12, Vector3(0, 1.28, -0.02), Kit.flat(Color("#c99a78"), 0.7))
	Kit.cyl(drv, "Cap", 0.13, 0.06, Vector3(0, 1.38, -0.02), Kit.flat(Color("#1b2333"), 0.6))
	Kit.box(drv, "Visor", Vector3(0.2, 0.015, 0.1), Vector3(0, 1.36, -0.13), Kit.flat(Color("#111111")))
	Kit.box(r, "Mirror", Vector3(0.28, 0.1, 0.02), Vector3(0.1, 2.05, L0 + 0.15), Kit.flat(Color("#9aa4aa"), 0.05), Vector3(0.3, 0.3, 0))
	# panel LED de la próxima parada
	Kit.box(r, "LEDBox", Vector3(1.4, 0.22, 0.12), Vector3(0, HH - 0.16, L0 + 1.4), Kit.flat(Color("#111111"), 0.4))
	led = Kit.sign(r, "L2 · Pròxima parada: Estació Nord-2", Vector3(0, HH - 0.16, L0 + 1.47), 26, Color("#ff3a1e"), Vector3.ZERO, true)
	led.modulate = Color(2.5, 0.5, 0.3)
	led.rotation.y = PI
	stop_sign = Kit.sign(r, "PARADA SOL·LICITADA", Vector3(0, HH - 0.42, L0 + 1.47), 18, Color(2.5, 0.3, 0.2), Vector3(0, PI, 0), true)
	stop_sign.visible = false
	# asientos dobles con su moqueta
	for z in [-3.2, -2.2, 2.2, 3.2, 4.2, 5.2]:
		for s in [-1.0, 1.0]:
			_seat(Vector3(s * 0.84, 0, z))
	# barras: verticales amarillas con pulsador, horizontales en el techo
	for s in [-1.0, 1.0]:
		Kit.cyl(r, "Rail", 0.018, len - 1.5, Vector3(s * 0.45, HH - 0.25, cz + 0.6), Kit.m("metal_yellow"), Vector3(PI / 2, 0, 0), -1.0, 8)
	for p in [Vector3(0.42, 0, -1.2), Vector3(-0.42, 0, -0.2), Vector3(0.42, 0, 1.05), Vector3(-0.42, 0, 3.1), Vector3(0.42, 0, -4.2)]:
		Kit.cyl(r, "Pole", 0.02, HH, p + Vector3(0, HH * 0.5, 0), Kit.m("metal_yellow"), Vector3.ZERO, -1.0, 8)
		var btn := Kit.box(r, "StopButton", Vector3(0.07, 0.11, 0.05), p + Vector3(0, 1.3, 0), Kit.flat(Color("#d02020"), 0.4))
		Kit.box(btn, "Press", Vector3(0.04, 0.04, 0.02), Vector3(0, 0, -0.03), Kit.flat(Color("#ff4a3a"), 0.4, 1.2))
	# zona de la puerta central: suelo con pista amarilla y validadora
	Kit.box(r, "DoorStrip", Vector3(0.9, 0.012, 0.08), Vector3(0.75, 0.006, -0.9), Kit.m("metal_yellow"))
	Kit.box(r, "DoorStrip2", Vector3(0.9, 0.012, 0.08), Vector3(0.75, 0.006, 0.7), Kit.m("metal_yellow"))
	var val := Kit.box(r, "Validator", Vector3(0.22, 0.32, 0.14), Vector3(0.0, 1.15, L0 + 1.25), Kit.m("plastic_dark"))
	Kit.box(val, "Screen", Vector3(0.12, 0.08, 0.01), Vector3(0, 0.05, -0.075), Kit.flat(Color("#3cff8a"), 0.2, 1.5))
	Kit.cyl(r, "ValPole", 0.02, 1.0, Vector3(0, 0.5, L0 + 1.25), Kit.m("metal"))


func _seat(pos: Vector3) -> void:
	var s := Node3D.new()
	s.name = "Seat"
	s.position = pos
	set_root.add_child(s)
	Kit.box(s, "Cushion", Vector3(0.8, 0.12, 0.45), Vector3(0, 0.46, 0), Kit.m("seat_fabric"))
	Kit.box(s, "Back", Vector3(0.8, 0.62, 0.1), Vector3(0, 0.8, 0.24), Kit.m("seat_fabric"), Vector3(0.12, 0, 0))
	Kit.box(s, "Shell", Vector3(0.82, 0.64, 0.04), Vector3(0, 0.79, 0.3), Kit.m("plastic_dark"), Vector3(0.12, 0, 0))
	Kit.box(s, "Grip", Vector3(0.7, 0.03, 0.03), Vector3(0, 1.13, 0.33), Kit.m("metal"))
	Kit.box(s, "Base", Vector3(0.6, 0.4, 0.35), Vector3(0, 0.2, 0.03), Kit.m("metal_dark"))


# ---------------------------------------------------------------------------
# Fuera: la ciudad pasando al atardecer
# ---------------------------------------------------------------------------
func _outside() -> void:
	outside = Node3D.new()
	outside.name = "Outside"
	add_child(outside)
	var sky := StandardMaterial3D.new()
	sky.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	var g := Gradient.new()
	g.set_color(0, Color("#5a6ab8")); g.add_point(0.55, Color("#f2a25a")); g.set_color(g.get_point_count() - 1, Color("#ffd89a"))
	var gt := GradientTexture2D.new(); gt.gradient = g; gt.fill_from = Vector2(0, 0); gt.fill_to = Vector2(0, 1)
	sky.albedo_texture = gt
	sky.disable_fog = true
	for s in [-1.0, 1.0]:
		Kit.box(outside, "Sky", Vector3(0.1, 40, 200), Vector3(s * 60, 12, 0), sky)
	Kit.box(outside, "SkyEnd", Vector3(200, 40, 0.1), Vector3(0, 12, -80), sky)
	Kit.box(outside, "Road", Vector3(14, 0.1, 200), Vector3(0, -0.12, 0), Kit.m("asphalt"))
	for s in [-1.0, 1.0]:
		Kit.box(outside, "Sidewalk", Vector3(4, 0.2, 200), Vector3(s * 9, -0.05, 0), Kit.m("paving"))
	# edificios, farolas y árboles que pasan (se reciclan al salir por detrás)
	var rng := RandomNumberGenerator.new()
	rng.seed = 9
	for s in [-1.0, 1.0]:
		var z := -70.0
		while z < 70.0:
			var w := rng.randf_range(6, 14)
			var h := rng.randf_range(6, 20) if rng.randf() > 0.25 else rng.randf_range(3, 5)
			var b := Node3D.new()
			b.name = "Block"
			b.position = Vector3(s * (12 + rng.randf() * 3), 0, z)
			outside.add_child(b)
			var col := Color.from_hsv(rng.randf_range(0.03, 0.1), rng.randf_range(0.15, 0.4), rng.randf_range(0.55, 0.85))
			Kit.box(b, "Mass", Vector3(6, h, w), Vector3(0, h * 0.5, 0), Kit.flat(col, 0.9))
			# filas de ventanas y balcones
			var fl := int(h / 2.8)
			for f in fl:
				Kit.box(b, "WinRow", Vector3(0.05, 1.1, w - 1.0), Vector3(-s * 3.02, 1.8 + f * 2.8, 0), Kit.flat(Color("#2a2a34"), 0.2))
				if rng.randf() > 0.5:
					Kit.box(b, "Balcony", Vector3(0.5, 0.08, w * 0.6), Vector3(-s * 3.25, 1.3 + f * 2.8, 0), Kit.flat(col.darkened(0.3), 0.8))
			movers.append(b)
			z += w + rng.randf_range(1, 6)
		var zl := -70.0
		while zl < 70.0:
			var lamp := Node3D.new(); lamp.name = "Lamp"; lamp.position = Vector3(s * 7.4, 0, zl); outside.add_child(lamp)
			Kit.cyl(lamp, "Pole", 0.08, 6, Vector3(0, 3, 0), Kit.m("metal_dark"))
			Kit.box(lamp, "Arm", Vector3(1.4, 0.08, 0.08), Vector3(-s * 0.7, 5.9, 0), Kit.m("metal_dark"))
			movers.append(lamp)
			var tree := Node3D.new(); tree.name = "Tree"; tree.position = Vector3(s * 8.2, 0, zl + 6); outside.add_child(tree)
			Kit.cyl(tree, "Trunk", 0.15, 3.2, Vector3(0, 1.6, 0), Kit.flat(Color("#6a5a48"), 0.9))
			Kit.sphere(tree, "Crown", 1.6, Vector3(0, 4.0, 0), Kit.flat(Color("#4a6a2a"), 0.9), Vector3(1, 0.8, 1))
			movers.append(tree)
			zl += 12.0


func _lights() -> void:
	var holder := Node3D.new()
	holder.name = "Lights"
	add_child(holder)
	sun = DirectionalLight3D.new()
	sun.name = "Sun"
	sun.light_color = Color("#ffb070")
	sun.light_energy = 2.4
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 40.0
	sun.light_volumetric_fog_energy = 1.5
	holder.add_child(sun)
	sun.look_at_from_position(Vector3(20, 6, -8), Vector3(0, 0, 0))
	Kit.omni(holder, "Ceil", Vector3(0, HH - 0.3, -2.5), Color("#fff0d8"), 0.5, 5.0)
	Kit.omni(holder, "Ceil2", Vector3(0, HH - 0.3, 3.0), Color("#fff0d8"), 0.5, 5.0)
	env.volumetric_fog_enabled = GameState.high_quality
	env.volumetric_fog_density = 0.015
	env.volumetric_fog_albedo = Color("#ffd8b0")
	env.volumetric_fog_anisotropy = 0.6
	env.volumetric_fog_length = 16.0


# ---------------------------------------------------------------------------
# Guion y trayecto
# ---------------------------------------------------------------------------
func on_cue(cue: String, _node: Dictionary) -> void:
	match cue:
		"intro":
			Sound.sfx("door")
		"timer":
			pass
		"flash":
			ui.flash_set(Color.WHITE, 0.85)
			ui.fade_to(Color.WHITE, 0.0, 0.5)
			Sound.sfx("click"); Sound.sfx("shimmer")
		"stop_button":
			Sound.sfx("buzz", 0.6)
			stop_sign.visible = true
		"arrive":
			Sound.sfx("door")
			speed = 0.0
			shot = {"pos": Vector3(-0.9, 1.7, -2.5), "look": Vector3(1.2, 1.1, 0.0), "fov": 50.0}


func after_dialogue() -> void:
	super()
	if ride_t <= 0.0 and not arrived:
		_arrive()


func _arrive() -> void:
	arrived = true
	if explorer:
		explorer.stop()
	leaving = true
	meet = ""
	runner.start_entry("llegada")


func tick(dt: float) -> void:
	# la ciudad pasa por la ventana
	var sp := speed * (0.6 + 0.4 * absf(sin(t * 0.13)))   # acelera y frena
	if ride_t < 6.0:
		sp *= ride_t / 6.0
	for m in movers:
		m.position.z += sp * dt
		if m.position.z > 75.0:
			m.position.z -= 145.0
	# cuenta atrás del trayecto (sigue corriendo mientras hablas)
	if not arrived:
		ride_t -= dt
		var mm := int(ceil(maxf(ride_t, 0.0)))
		ui.objective("Les Arenes en %d:%02d" % [mm / 60, mm % 60])
		var minute := 18 * 60 + 12 + int((RIDE - ride_t) / RIDE * 28.0)
		if minute != int(GameState.flags.get("min", 0)):
			GameState.flags["min"] = minute
			ui.set_clock(GameState.clock())
		if ride_t <= 0.0 and not ui.is_talking():
			_arrive()
	# el bus se mece: los pasajeros acompañan (la cámara NO se mueve)
	var sway := sin(t * 1.7) * 0.02 + sin(t * 0.6) * 0.015
	for p in [joan, aleix]:
		p.rotation.z = sway
	led.modulate = Color(2.5, 0.5, 0.3) * (0.92 + 0.08 * sin(t * 40.0))
	# paradas reales del L2 (TMESA) de la Estació Nord en dirección Les Arenes
	const STOPS := ["Estació Nord-2", "Seu d'Egara", "Facultat d'Òptica", "Pl. de la Dona", "Institut Blanxart", "CAP Nord", "Pl. la Pola", "Camprodon", "Borges Blanques", "Millars", "Bidasoa", "Estació Est · Les Arenes"]
	var si := clampi(int((1.0 - ride_t / RIDE) * STOPS.size()), 0, STOPS.size() - 1)
	var txt: String = "L2 · Pròxima parada: " + String(STOPS[si])
	if led.text != txt and not led.text.contains("viernes"):
		led.text = txt

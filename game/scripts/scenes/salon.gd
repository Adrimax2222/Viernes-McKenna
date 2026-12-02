extends BaseScene
## ESCENA 2: el salón de Aleix. Adri despierta en el suelo (plano subjetivo),
## se incorpora, habla con los colegas y luego es libre: puede andar por el
## salón, mirar cosas y salir por la puerta hacia la calle.

var people := {}
var adri: Person
var victor: Person
var gabriel: Person
var aleix: Person
var door: Node3D
var explorer: Explorer
var sat_up := false
var pov := true
var free_on := false
var leaving := false
var focus := ""
var talker := ""
var talk_with := ""
var auto = null          # Vector3 o null
var seen := {}
var cam_pos := Vector3.ZERO
var cam_look := Vector3.ZERO
var cam_fov := 70.0
var cam_up := Vector3.UP
var cam_shake := 0.8
var wide := {"pos": Vector3(2.5, 2.15, 3.2), "look": Vector3(-0.45, 0.78, -0.85), "fov": 42.0}


func setup_environment(e: Environment, _c: Camera3D) -> void:
	fog(e, Color("#1a1210"), 9.0, 18.0)
	e.ambient_light_color = Color("#6a5040")
	e.ambient_light_energy = 0.7


func make_lights(holder: Node3D, level: String) -> void:
	super(holder, level)
	# con el salón nuevo (materiales reales) las luces de colores se suavizan
	if ResourceLoader.exists("res://assets/models/salon_hd.glb"):
		for l in holder.get_children():
			if l is OmniLight3D:
				l.light_energy *= 0.7
				l.light_color = l.light_color.lerp(Color("#ffd7a8"), 0.35)
	for l in holder.get_children():
		if l is DirectionalLight3D:
			l.shadow_enabled = true


func build() -> void:
	# Salón nuevo montado en Blender (modelos y texturas CC0 de Poly Haven), si está
	var room: Node3D
	if ResourceLoader.exists("res://assets/models/salon_hd.glb"):
		if has_node("Set"):
			get_node("Set").free()
		room = add_model("res://assets/models/salon_hd.glb")
	else:
		room = add_model("res://assets/models/salon.glb")
	door = room.find_child("door_pivot", true, false)
	level_lights("salon")
	if cam.get_node_or_null("Fill") == null:
		var fill := OmniLight3D.new()
		fill.name = "Fill"
		fill.light_color = Color("#ffe6cc"); fill.light_energy = 0.5; fill.omni_range = 6.0
		cam.add_child(fill)

	adri = place("adri", Vector3(0.05, 0, 0.15), PI * 0.25, "lying")
	victor = place("victor", Vector3(-1.2, 0, -2.75), 0.35, "sofa")
	gabriel = place("gabriel", Vector3(0.62, 0, -0.28), -1.74, "lean")
	aleix = place("aleix", Vector3(-0.38, 0, 0.68), -3.1, "lean")
	people = {"adri": adri, "victor": victor, "gabriel": gabriel, "aleix": aleix}
	# Aleix sujeta la cámara a la altura de la cara
	aleix.set_arm(1, -1.25, 0.25, -1.0); aleix.set_arm(0, -1.1, -0.35, -1.0); aleix.holding = true
	# Víctor con el brazo en el respaldo
	victor.set_arm(1, 0.35, 1.05, 0.0); victor.elbows[1].rotation.z = 0.35
	victor.set_arm(0, -0.5, -0.15, -1.2)
	# Gabriel con las manos en las rodillas
	for i in 2:
		gabriel.set_arm(i, -0.7, gabriel.side(i) * -0.05, -0.5)
	# Adri tumbado con los brazos abiertos
	for i in 2:
		adri.set_arm(i, 0.0, adri.side(i) * 1.1, 0.0)
		adri.elbows[i].rotation.z = adri.side(i) * 0.3
	adri.head.visible = false

	explorer = Explorer.new(adri, ui)
	explorer.walk_speed = 1.5
	explorer.run_speed = 3.0
	explorer.items = explorer_items(_use)
	explorer.bounds = {"x0": -4.2, "x1": 4.15, "z0": -3.3, "z1": 4.05}
	explorer.marker = func(): return {"pos": Vector3(-4.4, 2.3, 2.6), "label": "Salida"}

	var c := _pov_cam()
	cam_pos = c.pos; cam_look = c.look; cam_fov = c.fov; cam_up = c.up
	set_post(0.02, 0.55, 0.035, 1.2)
	animate(4.0, func(k):
		post.set_shader_parameter("aberr", 0.02 * (1.0 - k) + 0.0012 * k)
		post.set_shader_parameter("warp", 1.2 * (1.0 - k))
		post.set_shader_parameter("vignette", 0.55 - 0.15 * k))
	ui.flash_set(Color.WHITE, 1.0)
	ui.fade_to(Color.WHITE, 0.0, 1.2)
	Sound.play("salon")
	Sound.sfx("impact")
	ui.set_hud("VIE", "NOCHE", "Casa de Aleix")
	runner.load_file("res://data/dialogue/escena2_salon.json")
	await wait(1.6)
	if is_inside_tree():
		runner.start()


## Qué pasa al usar un punto de interacción del nivel
func _use(it: Interactable) -> void:
	match it.kind:
		"talk":
			var who := String(it.get_node(it.npc).name).to_lower() if not it.npc.is_empty() else ""
			_talk(it.current_entry(), who)
		"exit":
			leaving = true
			_talk(it.current_entry(), "")
		_:
			_talk(it.current_entry(), "")


func _talk(key: String, who: String) -> void:
	focus = who
	talk_with = who
	runner.start_entry(key)


func is_exploring() -> bool:
	return explorer.on


func _pov_cam() -> Dictionary:
	var hp := adri.head_pos()
	var lk := (gabriel.head_pos() + aleix.head_pos()) * 0.5
	return {"pos": hp + Vector3(0.02, 0.06, 0.02), "look": lk, "fov": 72.0, "up": Vector3(-0.7, 0, -0.7).normalized()}


func _free_cam() -> Dictionary:
	var a := adri.position
	return {"pos": Vector3(a.x * 0.6 + 1.3, 2.25, minf(a.z + 3.1, 4.3)), "look": Vector3(a.x * 0.9, 0.85, a.z - 0.9), "fov": 52.0}


func sit_up() -> void:
	if sat_up:
		return
	sat_up = true
	pov = false
	get_tree().create_timer(1.9).timeout.connect(func(): _focus_shots.clear())
	Sound.sfx("whoosh", 0.8)
	get_tree().create_timer(0.25).timeout.connect(func(): if is_instance_valid(adri): adri.head.visible = true)
	var A := adri.pose.duplicate()
	var B: Dictionary = Person.POSES.floorSit
	animate(1.4, func(k):
		adri.apply_pose(Person.lerp_pose(A, B, k))
		for i in 2:
			adri.set_arm(i, -0.35 * k, adri.side(i) * (1.1 - 0.95 * k), -0.4 * k)
			adri.elbows[i].rotation.z = adri.side(i) * 0.3 * (1.0 - k)
		if k >= 1.0: adri.pose = B)
	var G0 := gabriel.pose.duplicate()
	var G1: Dictionary = Person.POSES.stand
	animate(1.6, func(k):
		gabriel.apply_pose(Person.lerp_pose(G0, G1, k))
		gabriel.position = Vector3(0.62 + 0.43 * k, 0, -0.28 - 0.47 * k)
		gabriel.rotation.y = -1.74 + 0.9 * k
		for i in 2:
			gabriel.set_arm(i, -0.7 + 0.6 * k, gabriel.side(i) * (-0.05 + 0.12 * k), -0.5 + 0.2 * k)
		if k >= 1.0: gabriel.pose = G1)
	var A0 := aleix.pose.duplicate()
	animate(1.8, func(k):
		aleix.apply_pose(Person.lerp_pose(A0, G1, k))
		aleix.position = Vector3(-0.38 - 0.87 * k, 0, 0.68 + 0.12 * k)
		aleix.rotation.y = -3.1 + (2.2 + 3.1 - TAU) * k
		if k >= 1.0: aleix.pose = G1)


func start_free() -> void:
	if not sat_up:
		sit_up()
	free_on = true
	var A0 := adri.pose.duplicate()
	var B: Dictionary = Person.POSES.stand
	Sound.sfx("whoosh", 0.6)
	await animate(1.1, func(k): adri.apply_pose(Person.lerp_pose(A0, B, k))).finished
	adri.pose = B
	ui.objective("Sal de casa de Aleix y ve a la panadería Valero")
	explorer.start()


func _on_line(node: Dictionary) -> void:
	var sp: String = node.get("speaker", "")
	talker = sp
	if people.has(sp):
		people[sp].expr = node.get("expression", "neutral")
	for id in people:
		people[id].talking = id == sp
	var id: String = runner.current_id
	if id == "s04":   # Aleix hace una foto
		await wait(0.3)
		ui.flash_set(Color.WHITE, 0.85)
		ui.fade_to(Color.WHITE, 0.0, 0.5)
		Sound.sfx("click"); Sound.sfx("shimmer")
	if id == "s05":
		sit_up()
	if sp != "narrador" and sp != "adri" and sp != "aleix" and people.has(sp):
		people[sp].gesture()
	focus = sp
	if node.get("cue", "") == "exit":
		Sound.sfx("door")
		animate(1.2, func(k): door.rotation.y = -1.3 * k, Tween.TRANS_CUBIC, Tween.EASE_OUT)
		auto = Vector3(-4.3, 0, 2.6)


func _on_finished(scene: String) -> void:
	_focus_shots.clear()
	for id in people:
		people[id].talking = false
	if scene != "":
		finish_to(scene, Color.BLACK, 1.4)
	elif not free_on:
		start_free()
	else:
		focus = ""
		talk_with = ""
		if not leaving:
			explorer.start()


func _process(dt: float) -> void:
	t += dt
	if people.is_empty():
		return
	# Que hable la boca solo mientras se escribe el texto
	for id in people:
		people[id].talking = id == talker and ui._typing
	# Miradas
	var adri_head := adri.head_pos() + Vector3(0, 0 if sat_up else 0.05, 0)
	for id in ["victor", "aleix", "gabriel"]:
		var tgt := adri_head
		if talker != "" and talker != id and talker != "adri" and talker != "narrador" and people.has(talker) and sat_up and sin(t * 0.7 + id.length()) > 0.3:
			tgt = people[talker].head_pos()
		people[id].look_at_point(tgt, minf(1.0, dt * 4.0))
	if sat_up and not free_on:
		var tg: Vector3 = people[talker].head_pos() if people.has(talker) and talker != "adri" else Vector3(2, 1, 2)
		adri.look_at_point(tg, minf(1.0, dt * 3.0))
	var spd := 0.0
	if free_on:
		if auto != null:
			var p := adri.position
			var d := Vector2(auto.x - p.x, auto.z - p.z)
			if d.length() > 0.05:
				spd = 1.2
				adri.rotation.y = atan2(d.x, d.y)
				var stp := d.normalized() * minf(spd * dt, d.length())
				adri.position += Vector3(stp.x, 0, stp.y)
		else:
			spd = explorer.update(dt, cam)
		adri.stride(dt, spd)
		if talk_with != "":
			adri.look_at_point(people[talk_with].head_pos(), minf(1.0, dt * 4.0))
			var o: Vector3 = people[talk_with].position
			var dy := atan2(o.x - adri.position.x, o.z - adri.position.z) - adri.rotation.y
			adri.rotation.y += atan2(sin(dy), cos(dy)) * minf(1.0, dt * 4.0)
		elif explorer.near != null:
			adri.look_at_point(explorer.near.pos + Vector3(0, 1.0, 0), minf(1.0, dt * 3.0))
		else:
			adri.look_at_point(adri.to_global(Vector3(0, 1.5, 2)), minf(1.0, dt * 3.0))
	# Cámara. Subjetiva al despertar (va con la cabeza de Adri); después, planos
	# fijos que cortan en seco: el general, uno por cada personaje que habla y
	# uno por zona del salón cuando paseas. Nunca sigue a Adri.
	if pov:
		var target: Dictionary = _pov_cam()
		var k := minf(1.0, dt * 6.0)
		cam_pos = cam_pos.lerp(target.pos, k)
		cam_look = cam_look.lerp(target.look, k)
		cam_fov += (float(target.fov) - cam_fov) * k
		cam_up = cam_up.lerp(target.get("up", Vector3.UP), k).normalized()
	else:
		var s := _fixed_shot()
		if not SmoothCam.same(s, _cur_shot):
			_cur_shot = s
			cam_pos = s.pos; cam_look = s.look; cam_fov = s.fov
		cam_up = Vector3.UP
	cam_shake = maxf(0.0, cam_shake - dt * 0.6)
	var p2 := cam_pos + Vector3(sin(t * 13.0), cos(t * 11.0), 0) * cam_shake * 0.02
	if pov:
		p2 += Vector3(sin(t * 0.8) * 0.02, sin(t * 0.6) * 0.015, 0)
	cam.position = p2
	if not p2.is_equal_approx(cam_look):
		cam.look_at(cam_look, cam_up)
	cam.fov = cam_fov


## Planos fijos del salón para pasear (por zonas)
const ZONES := [
	{"x0": -1.2, "x1": 4.4, "z0": -3.5, "z1": 4.3,
		"shot": {"pos": Vector3(3.7, 2.55, 3.85), "look": Vector3(-0.8, 0.5, -0.9), "fov": 58.0}},
	{"x0": -4.5, "x1": -1.2, "z0": -3.5, "z1": 4.3,
		"shot": {"pos": Vector3(2.0, 2.6, -3.0), "look": Vector3(-3.0, 0.6, 2.2), "fov": 58.0}},
]
var zone := -1
var _cur_shot := {}
var _focus_shots := {}


func _fixed_shot() -> Dictionary:
	if free_on and talk_with == "":
		zone = SmoothCam.pick_zone(ZONES, adri.position, zone)
		return ZONES[maxi(zone, 0)].shot
	if people.has(focus) and focus != "adri":
		# plano hacia quien habla: se calcula una vez y se queda quieto
		if not _focus_shots.has(focus):
			var hp: Vector3 = people[focus].head_pos()
			var base: Dictionary = wide if not free_on else ZONES[maxi(zone, 0)].shot
			_focus_shots[focus] = {"pos": (base.pos as Vector3).lerp(hp, 0.3), "look": (base.look as Vector3).lerp(hp, 0.6), "fov": 36.0}
		return _focus_shots[focus]
	if free_on:
		return ZONES[maxi(zone, 0)].shot
	return wide
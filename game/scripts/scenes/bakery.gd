extends BaseScene
## ESCENA 4: la panadería Valero. Adri entra, pide el pan y... algo raro pasa:
## las luces bajan, Valero se queda mirando fijo y te da un panecillo marcado.

var adri: Person
var valero: Person
var people := {}
var bell: Node3D
var counter: Node3D
var package: Node3D
var bun: Node3D
var eye_cut: MeshInstance3D
var warm: OmniLight3D
var oven: OmniLight3D
var oven_base := 1.1
var weird := false
var walk_target := 1.25
var speed := 0.0
var talker := ""
var shot := {}
var wide := {"pos": Vector3(2.75, 1.85, 2.75), "look": Vector3(-0.55, 1.15, -0.6), "fov": 50.0, "speed": 1.4}
var door_shot := {"pos": Vector3(-1.6, 1.6, 0.9), "look": Vector3(1.5, 1.4, 3.2), "fov": 48.0, "speed": 1.6}
var counter_shot := {"pos": Vector3(0.9, 1.6, 1.3), "look": Vector3(-0.2, 1.05, -0.05), "fov": 40.0, "speed": 1.4}


func build() -> void:
	set_fog(Color("#120c08"), 9.0, 20.0)
	env.ambient_light_color = Color("#7a6050")
	env.ambient_light_energy = 0.8
	var shop := add_model("res://assets/models/bakery.glb")
	bell = shop.find_child("bell", true, false)
	counter = shop.find_child("counter", true, false)
	var lights := Shadows.add_lights(self, load_level("bakery").get("lights", []))
	for l in lights:
		if l is OmniLight3D and l.light_color.r > 0.9 and l.light_color.b < 0.4:
			if l.light_color.g > 0.5: warm = l
			else: oven = l
	var fill := OmniLight3D.new()
	fill.light_color = Color("#ffe6cc"); fill.light_energy = 0.4; fill.omni_range = 5.0
	cam.add_child(fill)
	_build_props()

	adri = place("adri", Vector3(0.6, 0, 3.0), PI)
	valero = place("valero", Vector3(-0.35, 0, -0.85), 0.05)
	for i in 2:
		valero.set_arm(i, -0.45, valero.side(i) * -0.2, -1.0)   # manos en el mostrador
	people = {"adri": adri, "valero": valero}

	K.cut({"pos": Vector3(2.75, 1.85, 3.1), "look": Vector3(-0.55, 1.15, -0.6), "fov": 52.0})
	shot = wide
	set_post(0.0012, 0.45, 0.04, 0.0)
	ui.flash_set(Color.BLACK, 1.0)
	ui.fade_to(Color.BLACK, 0.0, 1.0)
	Sound.play("bakery")
	var clock := GameState.clock() if GameState.clock() != "" else "20:58"
	ui.set_hud("VIE", clock, "Panadería Valero")
	ui.set_clock(clock)
	ui.objective("Compra pan en la panadería Valero antes de las 21:00")
	runner.load_file("res://data/dialogue/escena4_panaderia.json")
	await wait(0.9)
	if is_inside_tree():
		runner.start()


func _mat(c: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.roughness = 0.85
	return m


func _build_props() -> void:
	var parent: Node3D = counter if counter else self
	# Paquete de papel con el pan (aparece al envolver)
	package = Node3D.new()
	package.position = Vector3(0.15, 1.04, 0.1) if counter else Vector3(-0.25, 1.04, -0.05)
	var pb := MeshInstance3D.new(); var b := BoxMesh.new(); b.size = Vector3(0.5, 0.12, 0.16)
	pb.mesh = b; pb.material_override = _mat(Color("#c9a774")); pb.position.y = 0.06; pb.rotation.y = 0.3
	package.add_child(pb)
	var str := MeshInstance3D.new(); var sb := BoxMesh.new(); sb.size = Vector3(0.012, 0.125, 0.165)
	str.mesh = sb; str.material_override = _mat(Color("#7a1e22")); str.position.y = 0.06; str.rotation.y = 0.3
	package.add_child(str)
	package.visible = false
	parent.add_child(package)
	# Panecillo con un ojo marcado en la corteza
	bun = Node3D.new()
	bun.position = Vector3(-0.05, 1.04, 0.3) if counter else Vector3(-0.45, 1.04, 0.15)
	var bm := MeshInstance3D.new(); var s := SphereMesh.new(); s.radius = 0.09; s.height = 0.18
	bm.mesh = s; bm.material_override = _mat(Color("#c07a30")); bm.scale = Vector3(1.2, 0.75, 1.0); bm.position.y = 0.07
	bun.add_child(bm)
	eye_cut = MeshInstance3D.new(); var tm := TorusMesh.new(); tm.inner_radius = 0.02; tm.outer_radius = 0.03
	eye_cut.mesh = tm
	var em := StandardMaterial3D.new(); em.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; em.albedo_color = Color("#5a2e0c")
	eye_cut.material_override = em
	eye_cut.position = Vector3(0, 0.13, 0.03); eye_cut.rotation.x = 0.7; eye_cut.scale.x = 1.8
	bun.add_child(eye_cut)
	bun.visible = false
	parent.add_child(bun)


func _shot_valero(tight := false) -> Dictionary:
	var h := valero.head_pos()
	if tight:
		return {"pos": h + Vector3(0.25, 0.02, 0.95), "look": h + Vector3(0, -0.02, 0), "fov": 30.0, "speed": 0.9}
	return {"pos": h + Vector3(0.6, 0.05, 1.45), "look": h + Vector3(0, -0.06, 0), "fov": 34.0, "speed": 1.6}


func _shot_adri() -> Dictionary:
	var h := adri.head_pos()
	return {"pos": h + Vector3(-0.7, -0.02, -1.25), "look": h + Vector3(0, -0.05, 0), "fov": 34.0, "speed": 1.6}


func _shot_over() -> Dictionary:
	var h := adri.head_pos()
	return {"pos": h + Vector3(0.45, 0.12, 0.75), "look": valero.head_pos() + Vector3(0, -0.1, 0), "fov": 40.0, "speed": 1.4}


func _ring_bell(d: float, freq: float, amp: float) -> void:
	if bell:
		animate(d, func(k): bell.rotation.z = sin(k * freq) * amp * (1.0 - k))


func _on_line(node: Dictionary) -> void:
	var sp: String = node.get("speaker", "")
	talker = sp
	if people.has(sp):
		people[sp].expr = node.get("expression", "neutral")
		if sp == "valero" and not weird:
			valero.gesture()
	var id: String = runner.current_id
	if weird:
		if sp == "adri": shot = _shot_adri()
		elif sp == "valero": shot = _shot_valero(id in ["b17", "b19", "b25"])
	else:
		if sp == "valero": shot = _shot_over() if randf() < 0.5 else _shot_valero()
		elif sp == "adri": shot = wide
	match node.get("cue", ""):
		"enter":
			Sound.sfx("bell")
			_ring_bell(0.6, 20.0, 0.4)
			shot = wide
		"wrap":
			shot = counter_shot
			valero.busy = true
			var tw := animate(2.4, func(k):
				var w := sin(k * PI * 6.0) * 0.25
				valero.set_arm(1, -0.8 + w, -0.2, -0.7)
				valero.set_arm(0, -0.8 - w, 0.2, -0.7), Tween.TRANS_LINEAR)
			tw.finished.connect(func():
				valero.busy = false
				package.visible = true
				Sound.sfx("click"))
		"glitch":
			_go_weird()
		"door":
			shot = door_shot
			Sound.sfx("bell")
			_ring_bell(1.2, 30.0, 0.5)
			adri.rotation.y = 0.0
			get_tree().create_timer(1.4).timeout.connect(func(): if is_instance_valid(adri): adri.rotation.y = PI)
		"item":
			shot = counter_shot
			bun.visible = true
			animate(0.8, func(k): valero.set_arm(1, -0.45 - 0.6 * k, 0.2, -1.0 + 0.4 * k), Tween.TRANS_CUBIC, Tween.EASE_OUT)
			animate(1.5, func(k): (eye_cut.material_override as StandardMaterial3D).albedo_color = Color(0.35 + 0.65 * k, 0.18 + 0.7 * k, 0.05 + 0.4 * k))
		"got_item":
			ui.item_popup()
			GameState.items.append("panecillo")
		"normal":
			_go_normal()


func _go_weird() -> void:
	weird = true
	Sound.stop(0.3)
	Sound.sfx("glitch")
	get_tree().create_timer(0.6).timeout.connect(func(): Sound.play("eerie"))
	shot = _shot_valero(true)
	ui.flash_set(Color.BLACK, 0.85)
	ui.fade_to(Color.BLACK, 0.0, 0.5)
	animate(2.0, func(k): _mood(k))


func _go_normal() -> void:
	weird = false
	Sound.sfx("buzz", 0.4)
	Sound.play("bakery")
	shot = wide
	animate(0.5, func(k): _mood(1.0 - k))
	valero.expr = "contento"


## 0 = panadería normal, 1 = momento raro (luces bajas, tinte violeta)
func _mood(k: float) -> void:
	env.ambient_light_color = Color("#7a6050").lerp(Color("#2a1840"), k)
	env.ambient_light_energy = 0.8 * (1.0 - k * 0.5)
	if warm: warm.light_energy = 0.7 * 1.6 * (1.0 - k * 0.8)
	oven_base = 1.1 + 1.2 * k
	post.set_shader_parameter("aberr", 0.0012 + 0.004 * k)
	post.set_shader_parameter("tint", Vector3(1, 1 - 0.1 * k, 1 + 0.18 * k))
	post.set_shader_parameter("vignette", 0.45 + 0.3 * k)
	var c := Color("#120c08").lerp(Color("#0a0612"), k)
	env.background_color = c
	env.fog_light_color = c


func _on_finished(scene: String) -> void:
	for id in people:
		people[id].talking = false
	if scene != "":
		finish_to(scene)


func _process(dt: float) -> void:
	t += dt
	if adri == null:
		return
	if oven:
		oven.light_energy = oven_base * 1.6 * (0.85 + sin(t * 7.0) * 0.05 + sin(t * 13.3) * 0.05)
	var p := adri.position
	var dz := walk_target - p.z
	var want := signf(dz) * 1.1 if absf(dz) > 0.03 else 0.0
	speed += (want - speed) * minf(1.0, dt * 4.0)
	if absf(dz) < absf(speed * dt):
		adri.position.z = walk_target
		speed *= 0.5
	else:
		adri.position.z += speed * dt
	adri.stride(dt, absf(speed))
	for id in people:
		people[id].talking = id == talker and ui._typing
	var k := minf(1.0, dt * 3.5)
	adri.look_at_point(valero.head_pos(), k)
	valero.look_at_point(adri.head_pos(), k)
	K.target = shot
	var off := Vector3(0, sin(t * 0.6) * 0.01, 0)
	if weird:
		off.x += sin(t * 7.0) * 0.003
	K.update(dt, off)

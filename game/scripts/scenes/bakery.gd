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
var counter_shot := {"pos": Vector3(2.05, 1.6, 0.75), "look": Vector3(-0.3, 1.05, -0.45), "fov": 42.0, "speed": 1.4}   # de lado: Adri no tapa el mostrador


## Panadería de noche con fluorescentes: rincones más oscuros y luz cálida del horno
func ps2_lighting_params() -> Dictionary:
	return {"ambient": 0.38, "lamps": 1.15, "fill": 0.4, "shadows": 2, "exposure": 0.92}


func setup_environment(e: Environment, _c: Camera3D) -> void:
	fog(e, Color("#120c08"), 9.0, 20.0)
	e.ambient_light_color = Color("#7a6050")
	e.ambient_light_energy = 0.8


## La lámpara principal del techo proyecta sombras (mostrador, panes, Valero)
func make_lights(holder: Node3D, level: String) -> void:
	super(holder, level)
	var key: OmniLight3D = null
	for l in holder.get_children():
		if l is OmniLight3D and (key == null or l.light_energy > key.light_energy):
			key = l
	if key:
		key.shadow_enabled = true
		key.shadow_blur = 1.5


func build() -> void:
	var shop := add_model("res://assets/models/bakery.glb")
	bell = shop.find_child("bell", true, false)
	counter = shop.find_child("counter", true, false)
	for l in level_lights("bakery"):
		if l is OmniLight3D and l.light_color.r > 0.9 and l.light_color.b < 0.4:
			if l.light_color.g > 0.5: warm = l
			else: oven = l
	if not cam.has_node("Fill"):
		var fill := OmniLight3D.new()
		fill.name = "Fill"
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


## El paquete de pan y el panecillo están en el nodo Props de bakery.tscn
func _build_props() -> void:
	package = get_node_or_null("Props/Package")
	bun = get_node_or_null("Props/Bun")
	if package == null or bun == null:
		var parent: Node3D = counter if counter else self
		package = Props.spawn("package")
		package.position = Vector3(0.15, 1.04, 0.1) if counter else Vector3(-0.25, 1.04, -0.05)
		parent.add_child(package)
		bun = Props.spawn("bun")
		bun.position = Vector3(-0.05, 1.04, 0.3) if counter else Vector3(-0.45, 1.04, 0.15)
		parent.add_child(bun)
	package.visible = false
	bun.visible = false
	eye_cut = bun.get_node("EyeCut")
	# el color del ojo se anima: material propio para no tocar el de la escena
	eye_cut.material_override = eye_cut.material_override.duplicate()


## Planos de diálogo calculados con el eje entre las dos cabezas (así sirven
## para cualquier altura de personaje). Siempre un poco de lado para que el que
## escucha no tape al que habla, y siempre dentro de la tienda.
func _axis() -> Array:
	var ha := adri.head_pos()
	var hv := valero.head_pos()
	var d := Vector3(hv.x - ha.x, 0, hv.z - ha.z).normalized()
	var side := Vector3(-d.z, 0, d.x)
	if side.x < 0.0:
		side = -side   # siempre hacia el lado del escaparate grande (x positivo), donde hay sitio
	return [ha, hv, d, side]


func _inside(p: Vector3) -> Vector3:
	return Vector3(clampf(p.x, -2.2, 2.6), clampf(p.y, 0.9, 2.2), clampf(p.z, -0.2, 3.3))


func _shot_valero(tight := false) -> Dictionary:
	var A := _axis()
	var ha: Vector3 = A[0]; var hv: Vector3 = A[1]; var side: Vector3 = A[3]
	var pos: Vector3 = ha.lerp(hv, 0.42 if tight else 0.12) + side * (0.42 if tight else 0.7) + Vector3(0, 0.04, 0)
	return {"pos": _inside(pos), "look": hv + Vector3(0, -0.08, 0), "fov": 30.0 if tight else 36.0, "speed": 0.9 if tight else 1.6}


func _shot_adri() -> Dictionary:
	var A := _axis()
	var ha: Vector3 = A[0]; var hv: Vector3 = A[1]; var side: Vector3 = A[3]
	var pos: Vector3 = hv.lerp(ha, 0.22) + side * 0.75 + Vector3(0, 0.02, 0)
	return {"pos": _inside(pos), "look": ha + Vector3(0, -0.08, 0), "fov": 38.0, "speed": 1.6}


## Por encima del hombro de Adri, pero bien abierto hacia un lado
func _shot_over() -> Dictionary:
	var A := _axis()
	var ha: Vector3 = A[0]; var hv: Vector3 = A[1]; var d: Vector3 = A[2]; var side: Vector3 = A[3]
	var pos: Vector3 = ha - d * 0.55 + side * 0.95 + Vector3(0, 0.12, 0)
	return {"pos": _inside(pos), "look": hv.lerp(ha, 0.3) + Vector3(0, -0.12, 0), "fov": 42.0, "speed": 1.4}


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
			# Adri se gira (sin saltos), va hasta la puerta, empuja... y vuelve
			_turn_adri(0.0, 0.45)
			walk_target = 2.75
			get_tree().create_timer(2.3).timeout.connect(func():
				if is_instance_valid(adri):
					_turn_adri(PI, 0.6)
					walk_target = 1.6)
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
	if scene == "":
		return
	# salir de la tienda andando: se gira, va a la puerta, suena la campanilla
	# y entonces funde (antes cortaba a negro con Adri quieto mirando a Valero)
	_turn_adri(0.0, 0.5)
	walk_target = 3.2
	shot = {"pos": Vector3(-1.5, 1.55, 1.2), "look": Vector3(1.0, 1.25, 3.3), "fov": 46.0, "speed": 1.2}
	valero.expr = "contento"
	await wait(1.6)
	Sound.sfx("bell")
	_ring_bell(1.0, 25.0, 0.4)
	await wait(0.4)
	if is_inside_tree():
		finish_to(scene)


func _turn_adri(to: float, d: float) -> void:
	var from := adri.rotation.y
	var diff := atan2(sin(to - from), cos(to - from))
	animate(d, func(k): adri.rotation.y = from + diff * k)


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
	var off := Vector3.ZERO   # plano fijo; solo tiembla un pelo en el momento raro
	if weird:
		off.x += sin(t * 7.0) * 0.003
	K.update(dt, off)

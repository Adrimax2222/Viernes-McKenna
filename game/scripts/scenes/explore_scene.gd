class_name ExploreScene
extends BaseScene
## Base de las zonas jugables de la misión 2 (aula, bus, Les Arenes).
## Decorado montado por código con Kit, Adri controlable con el Explorer,
## planos FIJOS por zonas (la cámara corta, nunca sigue a nadie), puntos de
## interacción y planos de diálogo por personaje.
##
## Cada escena rellena: zones (planos por zona), talk_shots (plano por quien
## habla), y llama a add_spot() para los puntos de interacción.

var adri: Person
var people := {}
var explorer: Explorer
var zones: Array = []          # [{x0,x1,z0,z1, shot}]
var zone := -1
var shot := {}                 # plano forzado (diálogo o cinemática)
var talk_shots := {}           # id -> plano fijo cuando habla ese personaje
var meet := ""                 # con quién se habla ahora ("" = nadie)
var talker := ""
var leaving := false
var auto := {}
var step_acc := 0.0
var set_root: Node3D
var spots: Node3D
var CAMTEST: Array = []        # puntos para tools/camtest.gd


func make_set_root() -> Node3D:
	set_root = Node3D.new()
	set_root.name = "Set"
	add_child(set_root)
	spots = Node3D.new()
	spots.name = "Interactables"
	add_child(spots)
	return set_root


## Punto de interacción (como los Interactable de las escenas .tscn)
func add_spot(label: String, entry: String, pos: Vector3, kind := "examine", radius := 1.4, npc := "", again := "", flag := "") -> Interactable:
	var it := Interactable.new()
	it.name = "Spot_" + entry
	it.label = label
	it.entry = entry
	it.kind = kind
	it.radius = radius
	it.entry_again = again
	it.done_flag = flag
	if npc != "":
		it.set_meta("npc_id", npc)
	spots.add_child(it)
	it.global_position = pos
	return it


func setup_explorer(bounds: Dictionary, boxes: Array, circles := []) -> void:
	explorer = Explorer.new(adri, ui)
	explorer.walk_speed = 1.6
	explorer.run_speed = 3.4
	explorer.bounds = bounds
	explorer.boxes = boxes
	explorer.circles = circles
	explorer.items = explorer_items(_use)


func char_light(p: Person, energy := 0.8) -> void:
	var rim := OmniLight3D.new()
	rim.name = "CharLight"
	rim.light_color = Color("#ffe2c0")
	rim.light_energy = energy
	rim.omni_range = 2.4
	rim.position = Vector3(0.3, 2.0, 0.7)
	rim.light_volumetric_fog_energy = 0.0
	p.add_child(rim)


func _use(it: Interactable) -> void:
	var npc: String = it.get_meta("npc_id", "")
	match it.kind:
		"talk":
			talk(it.current_entry(), npc)
		"exit":
			leaving = true
			talk(it.current_entry(), "")
		_:
			talk(it.current_entry(), "")


func talk(key: String, who: String) -> void:
	meet = who
	if explorer:
		explorer.stop()
	runner.start_entry(key)


func is_exploring() -> bool:
	return explorer != null and explorer.on


func auto_to(x: float, z: float, speed := 1.3, done := Callable()) -> void:
	auto = {"x": x, "z": z, "speed": speed, "done": done}


## Plano fijo de la zona donde está Adri
func zone_shot() -> Dictionary:
	if zones.is_empty():
		return {}
	zone = SmoothCam.pick_zone(zones, adri.position, zone)
	return zones[maxi(zone, 0)].shot


## Plano para la frase: el del personaje que habla, si lo hay
func line_shot(sp: String) -> Dictionary:
	if talk_shots.has(sp):
		var s = talk_shots[sp]
		var sh: Dictionary = s.call() if s is Callable else s
		return unblock(sh, sp)
	return {}


## Si alguien (casi siempre Adri) queda entre la cámara y quien habla, la cámara
## se aparta hacia un lado y sube un poco hasta que lo ve limpio
func unblock(sh: Dictionary, sp: String) -> Dictionary:
	if sh.is_empty() or not sh.has("pos") or not sh.has("look"):
		return sh
	var pos: Vector3 = sh.pos
	var look: Vector3 = sh.look
	for _i in 6:
		var blocker: Person = null
		var bd := 0.0
		for id in people:
			if id == sp:
				continue
			var p: Person = people[id]
			if not is_instance_valid(p) or not p.visible:
				continue
			var h := p.head_pos() + Vector3(0, -0.15, 0)   # cabeza y hombros
			var seg := look - pos
			var k := clampf((h - pos).dot(seg) / seg.length_squared(), 0.0, 1.0)
			if k <= 0.02 or k >= 0.9:
				continue
			var d := h.distance_to(pos + seg * k)
			if d < 0.42 and (blocker == null or d < bd):
				blocker = p
				bd = d
		if blocker == null:
			break
		var right := (look - pos).cross(Vector3.UP).normalized()
		var side := signf(right.dot(pos - blocker.head_pos()))
		if side == 0.0:
			side = 1.0
		pos += right * side * 0.35 + Vector3(0, 0.06, 0)
	var out := sh.duplicate()
	out.pos = pos
	return out


func _on_line(node: Dictionary) -> void:
	var sp: String = node.get("speaker", "")
	talker = sp
	if people.has(sp):
		people[sp].expr = node.get("expression", "neutral")
		if sp != "adri" and not people[sp].busy:
			people[sp].gesture()
	var s := line_shot(sp)
	if not s.is_empty():
		shot = s
	on_cue(node.get("cue", ""), node)


func on_cue(_cue: String, _node: Dictionary) -> void: pass


func _on_finished(scene: String) -> void:
	for id in people:
		people[id].talking = false
	talker = ""
	if scene != "":
		finish_to(scene)
		return
	after_dialogue()


## Al acabar una conversación: vuelve el control al jugador
func after_dialogue() -> void:
	meet = ""
	shot = {}
	if explorer and not leaving:
		explorer.start()


## Mientras dura una cinemática (bus llegando...), la escena no mueve a Adri ni la cámara
var cine_lock := false


func _process(dt: float) -> void:
	t += dt
	if adri == null:
		return
	if cine_lock:
		tick(dt)
		K.update(dt)
		return
	var speed := 0.0
	var p := adri.position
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
	adri.stride(dt, speed)
	for id in people:
		people[id].talking = id == talker and ui._typing
	# Adri mira a quien le habla
	var k := minf(1.0, dt * 3.5)
	if meet != "" and people.has(meet) and speed < 0.1:
		adri.look_at_point(people[meet].head_pos(), k)
		people[meet].look_at_point(adri.head_pos(), k)
		var o: Vector3 = people[meet].position
		var dy2 := atan2(o.x - adri.position.x, o.z - adri.position.z) - adri.rotation.y
		adri.rotation.y += atan2(sin(dy2), cos(dy2)) * minf(1.0, dt * 4.0)
	tick(dt)
	K.target = shot if not shot.is_empty() else zone_shot()
	K.update(dt)


## Animación propia de cada escena (por fotograma)
func tick(_dt: float) -> void: pass

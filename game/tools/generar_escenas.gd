extends Node
## Genera (o regenera) las escenas .tscn del juego a partir de los datos:
##   scenes/characters/*.tscn   los 7 personajes
##   scenes/props/*.tscn        coche, gato, libro, carpeta, bolsa, móvil, luna, el Ente...
##   scenes/levels/*.tscn       viaje, salón, calle (y epílogo) y panadería
##   scenes/ui/*.tscn           interfaz, título y «Misión cumplida»
##   scenes/main.tscn           escena principal
##
## Uso (desde la carpeta game/):
##   godot --headless --path . res://tools/generar_escenas.tscn
## (o abre tools/generar_escenas.tscn en el editor y pulsa F6)
##
## OJO: sobrescribe las escenas. Si ya las has retocado en el editor, haz copia
## antes o genera solo lo que necesites: -- --solo=props,characters

const CHARACTERS := ["adri", "victor", "aleix", "gabriel", "dalmau", "joan", "valero"]
const PROPS := ["car", "cat", "book", "folder", "bread_bag", "phone", "moon", "package", "bun"]

var only: Array = []


func _ready() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--solo="):
			only = Array(a.substr(7).split(","))
	await get_tree().process_frame
	_run()
	get_tree().quit()


func _want(part: String) -> bool:
	return only.is_empty() or part in only


func _run() -> void:
	for d in ["characters", "props", "levels", "ui"]:
		DirAccess.make_dir_recursive_absolute("res://scenes/" + d)
	if _want("characters"):
		for id in CHARACTERS:
			_save(_character(id), "res://scenes/characters/%s.tscn" % id)
	if _want("props"):
		for p in PROPS:
			_save(Props.build(p), "res://scenes/props/%s.tscn" % p)
		_save(_ente(), "res://scenes/props/ente.tscn")
	if _want("levels"):
		_save(_salon(), "res://scenes/levels/salon.tscn")
		_save(_street(), "res://scenes/levels/street.tscn")
		_save(_bakery(), "res://scenes/levels/bakery.tscn")
		_save(_ente_trip(), "res://scenes/levels/ente_trip.tscn")
	if _want("ui"):
		var ui := GameUI.new()
		ui.name = "UI"
		ui.layer = 10
		ui.process_mode = Node.PROCESS_MODE_ALWAYS
		ui.build_for_scene()
		_save(ui, "res://scenes/ui/game_ui.tscn")
		_save(TitleScreen.build(), "res://scenes/ui/title.tscn")
		_save(MissionScreen.build(), "res://scenes/ui/mission_clear.tscn")
	if _want("main"):
		_save(_main(), "res://scenes/main.tscn")
	print("Escenas generadas.")


# ---------------------------------------------------------------------------
# Guardado
# ---------------------------------------------------------------------------
## Asigna como dueño a la raíz todo lo que no pertenece a otra escena
## (sin entrar dentro de las escenas instanciadas)
func _own(n: Node, root: Node) -> void:
	for c in n.get_children():
		if c.owner == null:
			c.owner = root
		if String(c.name).begins_with("@"):
			c.name = c.get_class()
		if c.scene_file_path == "":
			_own(c, root)


func _save(root: Node, path: String) -> void:
	if root.is_inside_tree():
		root.get_parent().remove_child(root)
	root.process_mode = Node.PROCESS_MODE_INHERIT if not root is GameUI else Node.PROCESS_MODE_ALWAYS
	_own(root, root)
	var ps := PackedScene.new()
	var err := ps.pack(root)
	if err == OK:
		err = ResourceSaver.save(ps, path)
	print("%s %s" % ["OK   " if err == OK else "ERROR", path])
	root.free()


func _inst(path: String, n: String) -> Node:
	var node: Node = load(path).instantiate(PackedScene.GEN_EDIT_STATE_INSTANCE)
	node.name = n
	return node


func _group(parent: Node, n: String) -> Node3D:
	var g := Node3D.new()
	g.name = n
	parent.add_child(g)
	return g


# ---------------------------------------------------------------------------
# Personajes y objetos
# ---------------------------------------------------------------------------
func _character(id: String) -> Person:
	var p := Person.new()
	p.name = id.capitalize()
	p.id = id
	p.motion_mode = CharacterBody3D.MOTION_MODE_FLOATING
	p.add_child(_inst("res://assets/models/characters/%s.glb" % id, "Model"))
	var shape := CollisionShape3D.new()
	shape.name = "Shape"
	var cap := CapsuleShape3D.new()
	cap.radius = 0.26
	cap.height = 1.7 * float(Person.LOOKS.get(id, {}).get("height", 1.0))
	shape.shape = cap
	shape.position.y = cap.height * 0.5
	p.add_child(shape)
	var sh := Props.blob_shadow(0.9)
	sh.position.y = 0.012
	p.add_child(sh)
	return p


func _ente() -> Node3D:
	var e := EnteModel.new()
	e.name = "Ente"
	e.add_child(_inst("res://assets/models/ente.glb", "Model"))
	return e


# ---------------------------------------------------------------------------
# Niveles
# ---------------------------------------------------------------------------
## Raíz del nivel con su script, entorno, cámara (con luz de relleno) y luces
func _level(n: String, script: String, level_json: String, cam_pos: Vector3, cam_look: Vector3, fill := {}) -> Node3D:
	var root = Node3D.new()
	root.set_script(load(script))
	root.name = n
	root.process_mode = Node.PROCESS_MODE_DISABLED
	get_tree().root.add_child(root)
	var we := WorldEnvironment.new()
	we.name = "WorldEnvironment"
	we.environment = BaseScene.make_environment()
	root.add_child(we)
	var cam := Camera3D.new()
	cam.name = "Camera3D"
	cam.near = 0.03
	cam.far = 400.0
	root.add_child(cam)
	root.setup_environment(we.environment, cam)
	if cam_look != cam_pos:
		cam.look_at_from_position(cam_pos, cam_look)
	if not fill.is_empty():
		var f := OmniLight3D.new()
		f.name = "Fill"
		f.light_color = fill.color; f.light_energy = fill.energy; f.omni_range = fill.range
		cam.add_child(f)
	if level_json != "":
		var lights := _group(root, "Lights")
		root.make_lights(lights, level_json)
	return root


func _add_set(root: Node, glb: String) -> Node3D:
	var s: Node3D = _inst(glb, "Set")
	root.add_child(s)
	return s


func _people(root: Node, list: Array) -> void:
	var holder := _group(root, "Characters")
	for c in list:
		var p: Person = _inst("res://scenes/characters/%s.tscn" % c[0], String(c[0]).capitalize())
		p.position = c[1]
		p.rotation.y = c[2]
		p.start_pose = c[3] if c.size() > 3 else "stand"
		holder.add_child(p)


## [nombre, texto, entrada, posición, radio, tipo, npc, entrada_otra_vez, flag, una_vez]
func _items(root: Node, list: Array) -> void:
	var holder := _group(root, "Interactables")
	for d in list:
		var it := Interactable.new()
		it.name = d[0]
		it.label = d[1]
		it.entry = d[2]
		it.position = d[3]
		it.radius = d[4]
		it.kind = d[5] if d.size() > 5 else "examine"
		if d.size() > 6 and d[6] != "":
			it.npc = NodePath("../../Characters/" + d[6])
		if d.size() > 7:
			it.entry_again = d[7]
			it.done_flag = d[8]
		it.once = it.kind == "examine"
		holder.add_child(it)


## Obstáculos: cilindros {x, z, r}, cajas {x0, x1, z0, z1} y los límites
func _colliders(root: Node, circles: Array, boxes: Array, bounds: Dictionary) -> void:
	var body := StaticBody3D.new()
	body.name = "Colliders"
	root.add_child(body)
	var i := 0
	for c in circles:
		var cs := CollisionShape3D.new()
		cs.name = "Post%d" % i
		var cy := CylinderShape3D.new()
		cy.radius = float(c.r); cy.height = 2.0
		cs.shape = cy
		cs.position = Vector3(float(c.x), 1.0, float(c.z))
		body.add_child(cs)
		i += 1
	i = 0
	for b in boxes:
		_box_shape(body, "Block%d" % i, float(b.x0), float(b.x1), float(b.z0), float(b.z1))
		i += 1
	var t := 0.5
	_box_shape(body, "BoundLeft", bounds.x0 - t, bounds.x0, bounds.z0 - t, bounds.z1 + t)
	_box_shape(body, "BoundRight", bounds.x1, bounds.x1 + t, bounds.z0 - t, bounds.z1 + t)
	_box_shape(body, "BoundBack", bounds.x0, bounds.x1, bounds.z0 - t, bounds.z0)
	_box_shape(body, "BoundFront", bounds.x0, bounds.x1, bounds.z1, bounds.z1 + t)


func _box_shape(body: Node, n: String, x0: float, x1: float, z0: float, z1: float) -> void:
	var cs := CollisionShape3D.new()
	cs.name = n
	var bx := BoxShape3D.new()
	bx.size = Vector3(absf(x1 - x0), 2.0, absf(z1 - z0))
	cs.shape = bx
	cs.position = Vector3((x0 + x1) * 0.5, 1.0, (z0 + z1) * 0.5)
	body.add_child(cs)


func _prop(parent: Node, prop: String, n: String, pos: Vector3, ry := 0.0) -> Node3D:
	var p: Node3D = _inst("res://scenes/props/%s.tscn" % prop, n)
	p.position = pos
	p.rotation.y = ry
	parent.add_child(p)
	return p


func _salon() -> Node3D:
	var root = _level("Salon", "res://scripts/scenes/salon.gd", "salon",
		Vector3(2.5, 2.15, 3.2), Vector3(-0.45, 0.78, -0.85),
		{"color": Color("#ffe6cc"), "energy": 0.5, "range": 6.0})
	_add_set(root, "res://assets/models/salon.glb")
	_people(root, [
		["adri", Vector3(0.05, 0, 0.15), PI * 0.25, "lying"],
		["victor", Vector3(-1.2, 0, -2.75), 0.35, "sofa"],
		["gabriel", Vector3(0.62, 0, -0.28), -1.74, "lean"],
		["aleix", Vector3(-0.38, 0, 0.68), -3.1, "lean"],
	])
	_items(root, [
		["Victor", "Hablar con Víctor", "victor", Vector3(-1.2, 0, -2.75), 1.7, "talk", "Victor"],
		["Gabriel", "Hablar con Gabriel", "gabriel", Vector3(1.05, 0, -0.75), 1.3, "talk", "Gabriel"],
		["Aleix", "Hablar con Aleix", "aleix", Vector3(-1.25, 0, 0.8), 1.3, "talk", "Aleix"],
		["Tele", "Mirar la tele", "tele", Vector3(-3.6, 0, 0), 1.3],
		["Ventana", "Mirar por la ventana", "ventana", Vector3(2.4, 0, -3.0), 1.4],
		["Pizza", "Mirar la pizza", "pizza", Vector3(1.65, 0, -1.25), 1.3],
		["Guitarra", "Mirar la guitarra", "guitarra", Vector3(-3.4, 0, -2.9), 1.3],
		["Puerta", "Salir a la calle", "puerta", Vector3(-4.25, 0, 2.6), 1.3, "exit"],
	])
	var circles := []
	for c in [[1.65, -1.25, 0.78], [-2.55, -3.0, 0.3], [-3.3, -3.15, 0.55], [0.95, -2.45, 0.25]]:
		circles.append({"x": c[0], "z": c[1], "r": c[2]})
	var boxes := []
	for b in [[-2.05, 0.65, -3.7, -2.3], [-4.6, -3.7, -1.05, 1.05], [-4.6, -3.9, -3.5, -1.4], [1.8, 3.0, -3.7, -3.25]]:
		boxes.append({"x0": b[0], "x1": b[1], "z0": b[2], "z1": b[3]})
	_colliders(root, circles, boxes, {"x0": -4.2, "x1": 4.15, "z0": -3.3, "z1": 4.05})
	return root


func _street() -> Node3D:
	var lvl: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/levels/street.json"))
	var portal_z: float = lvl.get("portalZ", 6.1)
	var bakery_z: float = lvl.get("bakeryZ", -37.5)
	var door_z: float = lvl.get("bakeryDoorZ", bakery_z + 2.0)
	var shop: Dictionary = lvl.get("shopZ", {})
	var root = _level("Street", "res://scripts/scenes/street.gd", "street",
		Vector3(2.0, 1.55, portal_z + 3.2), Vector3(5.4, 1.25, portal_z - 0.4),
		{"color": Color("#ffe0c0"), "energy": 1.1, "range": 9.0})
	_add_set(root, "res://assets/models/street.glb")
	_people(root, [
		["adri", Vector3(5.75, 0.15, portal_z), -PI / 2],
		["dalmau", Vector3(5.6, 0.15, -10), -PI / 2, "bench"],
		["joan", Vector3(5.05, 0.15, -20.6), -PI / 2 - 0.35],
	])
	var props := _group(root, "Props")
	_prop(props, "car", "Car", Vector3(1.7, 0, -90), -PI / 2)
	_prop(props, "cat", "Cat", Vector3(4.5, 0.15, -27.5), 2.4)
	_prop(props, "moon", "Moon", Vector3(-8, 75, -115))
	_items(root, [
		["Dalmau", "Hablar con Dalmau", "dalmau", Vector3(5.6, 0, -10), 2.0, "talk", "Dalmau", "dalmau_again", "dalmau"],
		["Joan", "Hablar con Joan Botella", "joan", Vector3(5.05, 0, -20.6), 1.9, "talk", "Joan", "joan_again", "joan"],
		["Puerta", "Entrar en la panadería Valero", "puerta", Vector3(5.75, 0, door_z), 1.7, "exit"],
		["Portal", "Mirar el portal de Aleix", "x_portal", Vector3(5.95, 0, portal_z), 1.4],
		["Farmacia", "Mirar la cruz de la farmacia", "x_farmacia", Vector3(-5.6, 0, lvl.get("pharmacyZ", -15)), 2.4],
		["Bar", "Mirar dentro del Bar Lluís", "x_bar", Vector3(5.8, 0, shop.get("BAR LLUÍS", -12.5)), 2.2],
		["Pixel", "Mirar el escaparate", "x_pixel", Vector3(5.8, 0, shop.get("PÍXEL", -5.5)), 2.2],
		["Parada", "Mirar el panel del L9", "x_parada", Vector3(4.7, 0, -22.2), 1.3],
		["Contenedor", "Leer el contenedor", "x_contenedor", Vector3(-2.4, 0, -24), 1.5],
		["Coche", "Mirar el coche aparcado", "x_coche", Vector3(-1.45, 0, -9), 1.5],
		["Luna", "Mirar la luna", "x_luna", Vector3(0.2, 0, -31.5), 2.2],
		["Pizarra", "Leer la pizarra", "x_pizarra", Vector3(5.1, 0, door_z - 2.2), 1.3],
	])
	var col: Dictionary = lvl.get("col", {})
	_colliders(root, col.get("circles", []), col.get("boxes", []),
		{"x0": -5.75, "x1": 5.85, "z0": -60.0, "z1": portal_z + 1.5})
	return root


func _bakery() -> Node3D:
	var root = _level("Bakery", "res://scripts/scenes/bakery.gd", "bakery",
		Vector3(2.75, 1.85, 2.75), Vector3(-0.55, 1.15, -0.6),
		{"color": Color("#ffe6cc"), "energy": 0.4, "range": 5.0})
	var shop := _add_set(root, "res://assets/models/bakery.glb")
	_people(root, [
		["adri", Vector3(0.6, 0, 3.0), PI],
		["valero", Vector3(-0.35, 0, -0.85), 0.05],
	])
	# Paquete y panecillo sobre el mostrador (se ven cuando toca)
	var props := _group(root, "Props")
	var counter: Node3D = shop.find_child("counter", true, false)
	for pair in [["package", "Package", Vector3(0.15, 1.04, 0.1), Vector3(-0.25, 1.04, -0.05)],
			["bun", "Bun", Vector3(-0.05, 1.04, 0.3), Vector3(-0.45, 1.04, 0.15)]]:
		var p: Node3D = _inst("res://scenes/props/%s.tscn" % pair[0], pair[1])
		props.add_child(p)
		if counter:
			p.global_transform = counter.global_transform * Transform3D(Basis(), pair[2])
		else:
			p.position = pair[3]
	return root


func _ente_trip() -> Node3D:
	var root = _level("EnteTrip", "res://scripts/scenes/ente_trip.gd", "", Vector3(0, 1.6, 0), Vector3(0, 1.6, 0))
	# Fondo animado detrás del 3D
	var layer := CanvasLayer.new()
	layer.name = "Background"
	layer.layer = -1
	root.add_child(layer)
	var rect := ColorRect.new()
	rect.name = "Rect"
	rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var bg := ShaderMaterial.new()
	bg.shader = load("res://shaders/trip_bg.gdshader")
	rect.material = bg
	layer.add_child(rect)
	# Túnel e hiperespacio: los mismos constructores que usa el juego
	seed(1984)
	root.call("_build_tunnel")
	root.call("_build_hyperspace")
	var ente: Node3D = _inst("res://scenes/props/ente.tscn", "Ente")
	ente.position = ente_trip_home()
	ente.scale = Vector3.ONE * 3.0
	root.add_child(ente)
	return root


func ente_trip_home() -> Vector3:
	return Vector3(0, 60, -140)


# ---------------------------------------------------------------------------
# Escena principal
# ---------------------------------------------------------------------------
func _main() -> Node:
	var m := Node.new()
	m.name = "Main"
	m.set_script(load("res://scripts/main.gd"))
	var lvl := Node.new()
	lvl.name = "Level"
	m.add_child(lvl)
	var screens := CanvasLayer.new()
	screens.name = "Screens"
	screens.layer = 1
	m.add_child(screens)
	var pl := CanvasLayer.new()
	pl.name = "PostFX"
	pl.layer = 5
	m.add_child(pl)
	var pr := ColorRect.new()
	pr.name = "Rect"
	pr.set_anchors_preset(Control.PRESET_FULL_RECT)
	pr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var post := ShaderMaterial.new()
	post.shader = load("res://shaders/post.gdshader")
	pr.material = post
	pl.add_child(pr)
	m.add_child(_inst("res://scenes/ui/game_ui.tscn", "UI"))
	return m

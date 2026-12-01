class_name Props
extends RefCounted
## Fábrica de los objetos pequeños del juego (coche, gato, libro, carpeta,
## bolsa del pan, móvil, luna). Cada uno está guardado como escena editable en
## scenes/props/<nombre>.tscn: ábrela en el editor para cambiar colores,
## tamaños o posiciones. Este archivo solo se usa para regenerar esas escenas
## (tools/generar_escenas.gd) y como respaldo si faltara alguna.

const DIR := "res://scenes/props/%s.tscn"


## Instancia la escena del objeto (o lo construye si no existe la escena)
static func spawn(prop: String) -> Node3D:
	var path := DIR % prop
	if ResourceLoader.exists(path):
		return load(path).instantiate()
	return build(prop)


static func build(prop: String) -> Node3D:
	match prop:
		"car": return car()
		"cat": return cat()
		"book": return book()
		"folder": return folder()
		"bread_bag": return bread_bag()
		"phone": return phone()
		"moon": return moon()
		"package": return package()
		"bun": return bun()
	push_error("Objeto desconocido: " + prop)
	return Node3D.new()


static func mat(c: Color, emissive := Color.BLACK, rough := 0.8) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.roughness = rough
	if emissive != Color.BLACK:
		m.emission_enabled = true
		m.emission = emissive
	return m


static func box(n: String, size: Vector3, c: Color, pos: Vector3, m: Material = null) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.name = n
	var b := BoxMesh.new(); b.size = size
	mi.mesh = b
	mi.material_override = m if m else mat(c)
	mi.position = pos
	return mi


static func sphere(n: String, r: float, c: Color, pos: Vector3, m: Material = null) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.name = n
	var s := SphereMesh.new(); s.radius = r; s.height = r * 2.0; s.radial_segments = 16; s.rings = 10
	mi.mesh = s
	mi.material_override = m if m else mat(c)
	mi.position = pos
	return mi


static func capsule(n: String, r: float, h: float, c: Color, m: Material = null) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.name = n
	var cm := CapsuleMesh.new(); cm.radius = r; cm.height = h + r * 2.0; cm.radial_segments = 12; cm.rings = 4
	mi.mesh = cm
	mi.material_override = m if m else mat(c)
	return mi


static func cylinder(n: String, r_top: float, r_bot: float, h: float, c: Color, pos: Vector3, segs := 12, m: Material = null) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.name = n
	var cm := CylinderMesh.new(); cm.top_radius = r_top; cm.bottom_radius = r_bot; cm.height = h; cm.radial_segments = segs
	mi.mesh = cm
	mi.material_override = m if m else mat(c)
	mi.position = pos
	return mi


static func blob_shadow(size: float) -> MeshInstance3D:
	var sh := MeshInstance3D.new()
	sh.name = "Shadow"
	var q := QuadMesh.new(); q.size = Vector2(size, size); q.orientation = PlaneMesh.FACE_Y
	sh.mesh = q
	sh.material_override = Shadows.blob_material()
	sh.position.y = 0.01
	sh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return sh


## El coche que pasa por la calle. El morro (+x) mira hacia delante.
static func car() -> Node3D:
	var car := AnimatableBody3D.new()
	car.name = "Car"
	car.sync_to_physics = false
	var body := Color("#d8d2c0")
	var paint := mat(body, Color.BLACK, 0.35)
	paint.metallic = 0.4
	car.add_child(box("Body", Vector3(4.1, 0.6, 1.75), body, Vector3(0, 0.55, 0), paint))
	var cabin_m := paint.duplicate() as StandardMaterial3D
	cabin_m.albedo_color = body.darkened(0.1)
	car.add_child(box("Cabin", Vector3(2.2, 0.5, 1.6), body, Vector3(-0.3, 1.1, 0), cabin_m))
	var glass_m := mat(Color("#1a2230"), Color.BLACK, 0.08)
	glass_m.metallic = 0.6
	car.add_child(box("Glass", Vector3(2.24, 0.36, 1.5), Color.BLACK, Vector3(-0.3, 1.1, 0), glass_m))
	var wheels := Node3D.new(); wheels.name = "Wheels"
	car.add_child(wheels)
	var tyre := mat(Color("#151515"), Color.BLACK, 0.9)
	var i := 0
	for x in [-1.3, 1.3]:
		for z in [-0.85, 0.85]:
			var w := cylinder("Wheel%d" % i, 0.33, 0.33, 0.22, Color.BLACK, Vector3(x, 0.33, z), 16, tyre)
			w.rotation.x = PI / 2
			wheels.add_child(w)
			i += 1
	var lamp := Shadows.additive(Color("#fff6e0"), null, true)
	var tail := mat(Color("#550000"), Color("#ff2010"))
	for z in [-0.6, 0.6]:
		var side := "L" if z < 0 else "R"
		var h := MeshInstance3D.new(); h.name = "Headlight" + side
		var q := QuadMesh.new(); q.size = Vector2(0.9, 0.9)
		h.mesh = q; h.material_override = lamp; h.position = Vector3(2.1, 0.75, z)
		h.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		car.add_child(h)
		car.add_child(sphere("Taillight" + side, 0.06, Color.RED, Vector3(-2.06, 0.7, z), tail))
	var beam := MeshInstance3D.new(); beam.name = "Beam"
	var bq := PlaneMesh.new(); bq.size = Vector2(9, 3.2)
	beam.mesh = bq; beam.material_override = Shadows.additive(Color(1, 0.95, 0.85, 0.45)); beam.position = Vector3(6.4, 0.03, 0)
	beam.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	car.add_child(beam)
	var hl := SpotLight3D.new(); hl.name = "HeadlightBeam"
	hl.light_color = Color("#fff2d8"); hl.light_energy = 3.0; hl.spot_range = 14.0; hl.spot_angle = 35.0
	hl.shadow_enabled = true
	hl.position = Vector3(2.2, 0.8, 0); hl.rotation = Vector3(-0.1, -PI / 2, 0)
	car.add_child(hl)
	var shape := CollisionShape3D.new(); shape.name = "Shape"
	var bs := BoxShape3D.new(); bs.size = Vector3(4.2, 1.4, 1.9)
	shape.shape = bs; shape.position.y = 0.7
	car.add_child(shape)
	return car


## El gato negro de la calle. El script de la calle mueve Head, Tail y Legs.
static func cat() -> Node3D:
	var cat := Node3D.new()
	cat.name = "Cat"
	var fur := Color("#2a2420")
	var fur_m := mat(fur, Color.BLACK, 0.95)
	var body := capsule("Body", 0.09, 0.26, fur, fur_m); body.rotation.x = PI / 2; body.position.y = 0.2
	cat.add_child(body)
	var head := Node3D.new(); head.name = "Head"; head.position = Vector3(0, 0.3, 0.2)
	cat.add_child(head)
	head.add_child(sphere("Skull", 0.075, fur, Vector3.ZERO, fur_m))
	var eye_m := StandardMaterial3D.new(); eye_m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; eye_m.albedo_color = Color("#d8ff6a")
	for s in [-1.0, 1.0]:
		var side := "L" if s < 0 else "R"
		var ear := cylinder("Ear" + side, 0.0, 0.03, 0.06, fur, Vector3(s * 0.045, 0.07, -0.01), 4, fur_m)
		head.add_child(ear)
		head.add_child(sphere("Eye" + side, 0.012, Color.WHITE, Vector3(s * 0.03, 0.01, 0.065), eye_m))
	var tail := capsule("Tail", 0.02, 0.28, fur, fur_m); tail.position = Vector3(0, 0.3, -0.22); tail.rotation.x = -0.6
	cat.add_child(tail)
	var legs := Node3D.new(); legs.name = "Legs"
	cat.add_child(legs)
	var i := 0
	for xz in [[-0.05, 0.12], [0.05, 0.12], [-0.05, -0.12], [0.05, -0.12]]:
		legs.add_child(cylinder("Leg%d" % i, 0.018, 0.016, 0.16, fur, Vector3(xz[0], 0.08, xz[1]), 6, fur_m))
		i += 1
	cat.add_child(blob_shadow(0.5))
	return cat


## El libro que lee Dalmau en el banco
static func book() -> Node3D:
	var b := Node3D.new(); b.name = "Book"
	b.add_child(box("Cover", Vector3(0.17, 0.012, 0.23), Color("#5a1e22"), Vector3.ZERO))
	b.add_child(box("Pages", Vector3(0.16, 0.02, 0.22), Color("#efe8d8"), Vector3(0, 0.012, 0)))
	return b


## La carpeta azul de Joan Botella
static func folder() -> Node3D:
	var f := Node3D.new(); f.name = "Folder"
	f.add_child(box("Cover", Vector3(0.25, 0.32, 0.035), Color("#2a6ab0"), Vector3.ZERO))
	return f


## Bolsa de la panadería con los tres panes posibles (se muestra el comprado)
static func bread_bag() -> Node3D:
	var bag := Node3D.new(); bag.name = "BreadBag"
	var paper := Color("#c9a774")
	var paper_m := mat(paper, Color.BLACK, 0.95)
	bag.add_child(box("Paper", Vector3(0.2, 0.26, 0.11), paper, Vector3(0, -0.17, 0), paper_m))
	var fold := box("Fold", Vector3(0.2, 0.03, 0.11), paper, Vector3(0, -0.03, 0), paper_m); fold.rotation.x = 0.25
	bag.add_child(fold)
	var crust := mat(Color("#c07a30"), Color.BLACK, 0.85)
	var barras := Node3D.new(); barras.name = "Barras"
	bag.add_child(barras)
	for s in [-1.0, 1.0]:
		var b := capsule("Barra" + ("L" if s < 0 else "R"), 0.028, 0.42, Color.BLACK, crust)
		b.position = Vector3(s * 0.035, -0.02, 0.06 * s); b.rotation = Vector3(0.15 * s, 0, s * 0.08)
		barras.add_child(b)
	var payes := sphere("Payes", 0.085, Color.BLACK, Vector3(0, -0.03, 0), crust)
	payes.scale.y = 0.6
	payes.visible = false
	bag.add_child(payes)
	var tor := MeshInstance3D.new(); tor.name = "Ensaimadas"
	var tm := TorusMesh.new(); tm.inner_radius = 0.02; tm.outer_radius = 0.08
	tor.mesh = tm; tor.material_override = mat(Color("#e8c48a")); tor.position.y = -0.02; tor.rotation.x = 1.4
	tor.visible = false
	bag.add_child(tor)
	return bag


## Muestra en la bolsa el pan que se ha comprado ("" = barras)
static func show_bread(bag: Node, kind: String) -> void:
	for n in ["Barras", "Payes", "Ensaimadas"]:
		var c := bag.get_node_or_null(n) as Node3D
		if c:
			c.visible = (n.to_lower() == kind) or (n == "Barras" and kind not in ["payes", "ensaimadas"])


## El móvil de Adri (con la luz de la pantalla)
static func phone() -> Node3D:
	var ph := MeshInstance3D.new(); ph.name = "Phone"
	var b := BoxMesh.new(); b.size = Vector3(0.075, 0.15, 0.01)
	ph.mesh = b
	ph.material_override = mat(Color("#111111"), Color("#5a7ad0"), 0.2)
	var l := OmniLight3D.new(); l.name = "ScreenLight"
	l.light_color = Color("#7a9aff"); l.light_energy = 0.0; l.omni_range = 1.2
	l.position.z = 0.1
	ph.add_child(l)
	return ph


## La luna (un cartel con shader que en el epílogo se convierte en ojo)
static func moon() -> Node3D:
	var m := MeshInstance3D.new(); m.name = "Moon"
	var q := QuadMesh.new(); q.size = Vector2(1, 1)
	m.mesh = q
	var sm := ShaderMaterial.new()
	sm.shader = load("res://shaders/moon.gdshader")
	m.material_override = sm
	m.scale = Vector3(30, 30, 1)
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return m


## Paquete de papel con el pan (aparece en el mostrador al envolver)
static func package() -> Node3D:
	var p := Node3D.new(); p.name = "Package"
	var paper := box("Paper", Vector3(0.5, 0.12, 0.16), Color("#c9a774"), Vector3(0, 0.06, 0), mat(Color("#c9a774"), Color.BLACK, 0.95))
	paper.rotation.y = 0.3
	p.add_child(paper)
	var string := box("String", Vector3(0.012, 0.125, 0.165), Color("#7a1e22"), Vector3(0, 0.06, 0))
	string.rotation.y = 0.3
	p.add_child(string)
	return p


## Panecillo con un ojo marcado en la corteza
static func bun() -> Node3D:
	var b := Node3D.new(); b.name = "Bun"
	var bread := sphere("Bread", 0.09, Color("#c07a30"), Vector3(0, 0.07, 0), mat(Color("#c07a30"), Color.BLACK, 0.85))
	bread.scale = Vector3(1.2, 0.75, 1.0)
	b.add_child(bread)
	var eye := MeshInstance3D.new(); eye.name = "EyeCut"
	var tm := TorusMesh.new(); tm.inner_radius = 0.02; tm.outer_radius = 0.03
	eye.mesh = tm
	var em := StandardMaterial3D.new(); em.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; em.albedo_color = Color("#5a2e0c")
	eye.material_override = em
	eye.position = Vector3(0, 0.13, 0.03); eye.rotation.x = 0.7; eye.scale.x = 1.8
	b.add_child(eye)
	return b

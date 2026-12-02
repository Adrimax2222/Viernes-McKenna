class_name Kit
extends RefCounted
## Piezas para montar los decorados nuevos por código (misión 2): materiales
## con dibujo procedural (shaders/surface.gdshader), cajas, cilindros, carteles
## y muebles típicos (pupitre, silla, monitor CRT, banco, farola...).
## Todo se crea dentro de un nodo padre y queda ordenado por nombre.

const SURF := preload("res://shaders/surface.gdshader")

static var _mats := {}


## Materiales con nombre (se reutilizan)
static func m(kind: String) -> Material:
	if _mats.has(kind):
		return _mats[kind]
	var s := ShaderMaterial.new()
	s.shader = SURF
	var P := {}
	match kind:
		"linoleum": P = {"pattern": 2, "color_a": Color("#8d8f7c"), "color_b": Color("#5b5d52"), "scale": 1.0, "rough": 0.45, "grime": 0.4}
		"tiles_wall": P = {"pattern": 1, "color_a": Color("#d9d6c6"), "color_b": Color("#9c998a"), "scale": 0.6, "rough": 0.3, "grime": 0.25}
		"plaster_school": P = {"pattern": 0, "color_a": Color("#c9c3a2"), "rough": 0.9, "grime": 0.3}
		"plaster_green": P = {"pattern": 0, "color_a": Color("#6f8a6a"), "rough": 0.85, "grime": 0.35}
		"wood_desk": P = {"pattern": 3, "color_a": Color("#b08a5a"), "color_b": Color("#80603a"), "scale": 2.2, "rough": 0.55, "grime": 0.15}
		"wood_dark": P = {"pattern": 3, "color_a": Color("#5a3a22"), "color_b": Color("#3a2414"), "scale": 1.5, "rough": 0.6, "grime": 0.2}
		"metal": P = {"pattern": 6, "color_a": Color("#8c9096"), "rough": 0.35, "metal": 0.8, "grime": 0.2}
		"metal_dark": P = {"pattern": 6, "color_a": Color("#3a3d42"), "rough": 0.45, "metal": 0.6, "grime": 0.25}
		"metal_yellow": P = {"pattern": 6, "color_a": Color("#e0b326"), "rough": 0.35, "metal": 0.5, "grime": 0.2}
		"plastic_beige": P = {"pattern": 0, "color_a": Color("#d8cfb4"), "rough": 0.5, "grime": 0.25}
		"plastic_dark": P = {"pattern": 0, "color_a": Color("#2c2c30"), "rough": 0.5, "grime": 0.1}
		"chalkboard": P = {"pattern": 5, "color_a": Color("#24392c"), "color_b": Color("#8fa695"), "scale": 1.3, "rough": 0.8, "grime": 0.1}
		"whiteboard": P = {"pattern": 0, "color_a": Color("#eef0ec"), "rough": 0.15, "grime": 0.08}
		"seat_fabric": P = {"pattern": 4, "color_a": Color("#2c3e8a"), "color_b": Color("#1b244f"), "color_c": Color("#e04a6a"), "scale": 1.0, "rough": 0.95, "grime": 0.15, "bump": 1.0}
		"bus_floor": P = {"pattern": 2, "color_a": Color("#55585a"), "color_b": Color("#2e3032"), "scale": 1.2, "rough": 0.55, "grime": 0.4}
		"bus_wall": P = {"pattern": 0, "color_a": Color("#d6d9d4"), "rough": 0.4, "grime": 0.2}
		"bus_red": P = {"pattern": 0, "color_a": Color("#c8202a"), "rough": 0.35, "grime": 0.15}
		"terrazo": P = {"pattern": 7, "color_a": Color("#c7b9a0"), "color_b": Color("#8c8070"), "color_c": Color("#5a4c40"), "scale": 0.55, "rough": 0.5, "grime": 0.35}
		"paving": P = {"pattern": 1, "color_a": Color("#b39a86"), "color_b": Color("#6d5a4c"), "scale": 0.35, "rough": 0.7, "grime": 0.4}
		"brick": P = {"pattern": 8, "color_a": Color("#a5553a"), "color_b": Color("#c2b29a"), "scale": 1.0, "rough": 0.9, "grime": 0.4}
		"grass": P = {"pattern": 9, "color_a": Color("#5d7a2c"), "color_b": Color("#3c4f1c"), "color_c": Color("#7a5c3a"), "scale": 0.5, "rough": 0.95, "grime": 0.0}
		"stone": P = {"pattern": 0, "color_a": Color("#b8ad9a"), "rough": 0.8, "grime": 0.45}
		"concrete": P = {"pattern": 0, "color_a": Color("#9a958c"), "rough": 0.85, "grime": 0.5}
		"asphalt": P = {"pattern": 2, "color_a": Color("#3a3a3c"), "color_b": Color("#555557"), "scale": 2.0, "rough": 0.8, "grime": 0.3}
		"rubber": P = {"pattern": 0, "color_a": Color("#1c1c1e"), "rough": 0.9, "grime": 0.1}
		_: P = {"pattern": 0, "color_a": Color("#999999")}
	for k in P:
		s.set_shader_parameter(k, P[k])
	_mats[kind] = s
	return s


static func flat(c: Color, rough := 0.7, emit := 0.0) -> StandardMaterial3D:
	var mt := StandardMaterial3D.new()
	mt.albedo_color = c
	mt.roughness = rough
	if emit > 0.0:
		mt.emission_enabled = true
		mt.emission = c
		mt.emission_energy_multiplier = emit
	return mt


static func glass(tint := Color(0.7, 0.85, 0.9, 0.18)) -> StandardMaterial3D:
	var mt := StandardMaterial3D.new()
	mt.albedo_color = tint
	mt.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mt.roughness = 0.05
	mt.metallic_specular = 1.0
	mt.cull_mode = BaseMaterial3D.CULL_DISABLED
	return mt


static func box(parent: Node, n: String, size: Vector3, pos: Vector3, mat: Material, rot := Vector3.ZERO) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.name = n
	var b := BoxMesh.new()
	b.size = size
	mi.mesh = b
	mi.material_override = mat
	mi.position = pos
	mi.rotation = rot
	parent.add_child(mi)
	return mi


static func cyl(parent: Node, n: String, r: float, h: float, pos: Vector3, mat: Material, rot := Vector3.ZERO, r_top := -1.0, seg := 16) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.name = n
	var c := CylinderMesh.new()
	c.bottom_radius = r
	c.top_radius = r if r_top < 0.0 else r_top
	c.height = h
	c.radial_segments = seg
	c.rings = 1
	mi.mesh = c
	mi.material_override = mat
	mi.position = pos
	mi.rotation = rot
	parent.add_child(mi)
	return mi


static func sphere(parent: Node, n: String, r: float, pos: Vector3, mat: Material, scl := Vector3.ONE) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.name = n
	var s := SphereMesh.new()
	s.radius = r; s.height = r * 2.0; s.radial_segments = 18; s.rings = 10
	mi.mesh = s
	mi.material_override = mat
	mi.position = pos
	mi.scale = scl
	parent.add_child(mi)
	return mi


## Cartel con texto (Label3D). emit > 0: luminoso
static func sign(parent: Node, text: String, pos: Vector3, size := 48, col := Color.WHITE, rot := Vector3.ZERO, emit := false, font_size_px := 0.004) -> Label3D:
	var l := Label3D.new()
	l.name = "Sign_" + text.left(12).replace(" ", "_")
	l.text = text
	l.font_size = size
	l.pixel_size = font_size_px
	l.modulate = col
	l.outline_size = 0
	l.position = pos
	l.rotation = rot
	l.shaded = not emit
	l.double_sided = false
	l.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	var f := SystemFont.new()
	f.font_names = PackedStringArray(["Arial Black", "Impact", "Arial", "Sans-Serif"])
	l.font = f
	parent.add_child(l)
	return l


static func omni(parent: Node, n: String, pos: Vector3, col: Color, energy: float, rng: float, shadow := false) -> OmniLight3D:
	var o := OmniLight3D.new()
	o.name = n
	o.position = pos
	o.light_color = col
	o.light_energy = energy
	o.omni_range = rng
	o.omni_attenuation = 1.4
	o.shadow_enabled = shadow
	o.light_volumetric_fog_energy = 0.4
	parent.add_child(o)
	return o


static func spot(parent: Node, n: String, pos: Vector3, look: Vector3, col: Color, energy: float, rng: float, angle: float, shadow := true) -> SpotLight3D:
	var s := SpotLight3D.new()
	s.name = n
	s.light_color = col
	s.light_energy = energy
	s.spot_range = rng
	s.spot_angle = angle
	s.spot_angle_attenuation = 0.8
	s.shadow_enabled = shadow
	s.shadow_blur = 1.5
	parent.add_child(s)
	s.look_at_from_position(pos, look, Vector3.UP if absf((look - pos).normalized().y) < 0.99 else Vector3.FORWARD)
	return s


## Modelo CC0 de Poly Haven (assets/ph/<nombre>). fit_h: altura final en metros
## (0 = tamaño real). Se apoya en el suelo y gira en Y. Devuelve null si no está.
static func ph(parent: Node, n: String, pos: Vector3, ry := 0.0, fit_h := 0.0) -> Node3D:
	var path := "res://assets/ph/%s/%s_1k.gltf" % [n, n]
	if not ResourceLoader.exists(path):
		return null
	var root := Node3D.new()
	root.name = n
	parent.add_child(root)
	var inst: Node3D = load(path).instantiate()
	root.add_child(inst)
	var aabb := AABB()
	var first := true
	for mi in inst.find_children("*", "MeshInstance3D", true, false):
		var b: AABB = (mi as MeshInstance3D).get_aabb()
		b = (mi as Node3D).transform * b if mi.get_parent() == inst else b
		aabb = b if first else aabb.merge(b)
		first = false
	var k := 1.0
	if fit_h > 0.0 and aabb.size.y > 0.001:
		k = fit_h / aabb.size.y
	inst.scale = Vector3.ONE * k
	inst.position = Vector3(-aabb.get_center().x * k, -aabb.position.y * k, -aabb.get_center().z * k)
	root.position = pos
	root.rotation.y = ry
	return root


# ---------------------------------------------------------------------------
# Muebles y objetos
# ---------------------------------------------------------------------------
## Pupitre de instituto: tablero de madera con canto, patas de tubo y cajonera
static func desk(parent: Node, n: String, pos: Vector3, ry := 0.0, w := 1.2) -> Node3D:
	var d := Node3D.new()
	d.name = n
	d.position = pos
	d.rotation.y = ry
	parent.add_child(d)
	box(d, "Top", Vector3(w, 0.035, 0.62), Vector3(0, 0.74, 0), m("wood_desk"))
	box(d, "Edge", Vector3(w + 0.01, 0.02, 0.63), Vector3(0, 0.72, 0), flat(Color("#2e2a26"), 0.6))
	for sx in [-1.0, 1.0]:
		for sz in [-1.0, 1.0]:
			cyl(d, "Leg", 0.016, 0.72, Vector3(sx * (w * 0.5 - 0.05), 0.36, sz * 0.26), m("metal_dark"), Vector3.ZERO, -1.0, 8)
		box(d, "Bar", Vector3(0.03, 0.03, 0.55), Vector3(sx * (w * 0.5 - 0.05), 0.12, 0), m("metal_dark"))
	box(d, "Shelf", Vector3(w - 0.12, 0.02, 0.45), Vector3(0, 0.6, 0.02), m("metal_dark"))
	return d


static func chair(parent: Node, n: String, pos: Vector3, ry := 0.0, col := Color("#2f5d8a")) -> Node3D:
	var c := Node3D.new()
	c.name = n
	c.position = pos
	c.rotation.y = ry
	parent.add_child(c)
	var plastic := flat(col, 0.45)
	box(c, "Seat", Vector3(0.42, 0.03, 0.4), Vector3(0, 0.45, 0), plastic, Vector3(-0.04, 0, 0))
	box(c, "Back", Vector3(0.42, 0.3, 0.025), Vector3(0, 0.72, 0.2), plastic, Vector3(0.12, 0, 0))
	for sx in [-1.0, 1.0]:
		for sz in [-1.0, 1.0]:
			cyl(c, "Leg", 0.012, 0.45, Vector3(sx * 0.18, 0.225, sz * 0.17), m("metal"), Vector3.ZERO, -1.0, 6)
		cyl(c, "BackPost", 0.012, 0.32, Vector3(sx * 0.18, 0.6, 0.19), m("metal"), Vector3(0.12, 0, 0), -1.0, 6)
	return c


## Monitor CRT beige con teclado. Devuelve el nodo; la pantalla se llama "Screen"
static func crt(parent: Node, n: String, pos: Vector3, ry: float, screen_mat: Material) -> Node3D:
	var c := Node3D.new()
	c.name = n
	c.position = pos
	c.rotation.y = ry
	parent.add_child(c)
	var beige := m("plastic_beige")
	box(c, "Case", Vector3(0.4, 0.36, 0.36), Vector3(0, 0.2, 0.02), beige)
	box(c, "Back", Vector3(0.3, 0.26, 0.2), Vector3(0, 0.19, 0.27), beige)
	box(c, "Bezel", Vector3(0.36, 0.3, 0.02), Vector3(0, 0.21, -0.165), beige)
	var scr := MeshInstance3D.new()
	scr.name = "Screen"
	var q := QuadMesh.new()
	q.size = Vector2(0.3, 0.23)
	scr.mesh = q
	scr.material_override = screen_mat
	scr.position = Vector3(0, 0.215, -0.177)
	scr.rotation.y = PI
	c.add_child(scr)
	box(c, "Foot", Vector3(0.24, 0.03, 0.22), Vector3(0, 0.015, 0.05), beige)
	box(c, "Keyboard", Vector3(0.44, 0.025, 0.15), Vector3(0, 0.0125, -0.32), beige, Vector3(0.05, 0, 0))
	box(c, "Keys", Vector3(0.4, 0.008, 0.11), Vector3(0, 0.03, -0.32), flat(Color("#bdb59c"), 0.6), Vector3(0.05, 0, 0))
	box(c, "Mouse", Vector3(0.06, 0.025, 0.1), Vector3(0.32, 0.0125, -0.3), beige)
	box(c, "Led", Vector3(0.012, 0.012, 0.005), Vector3(0.14, 0.08, -0.177), flat(Color("#4dff6a"), 0.3, 3.0))
	return c


static func bench(parent: Node, n: String, pos: Vector3, ry := 0.0, l := 1.8) -> Node3D:
	var b := Node3D.new()
	b.name = n
	b.position = pos
	b.rotation.y = ry
	parent.add_child(b)
	for i in 4:
		box(b, "Slat", Vector3(l, 0.035, 0.09), Vector3(0, 0.45, -0.16 + i * 0.105), m("wood_dark"))
	for i in 3:
		box(b, "BackSlat", Vector3(l, 0.09, 0.03), Vector3(0, 0.62 + i * 0.12, 0.24), m("wood_dark"), Vector3(-0.15, 0, 0))
	for sx in [-1.0, 1.0]:
		box(b, "Iron", Vector3(0.05, 0.45, 0.5), Vector3(sx * (l * 0.5 - 0.15), 0.225, 0.02), m("metal_dark"))
		box(b, "IronBack", Vector3(0.05, 0.45, 0.05), Vector3(sx * (l * 0.5 - 0.15), 0.72, 0.26), m("metal_dark"), Vector3(-0.15, 0, 0))
	return b


## Farola de parque con cabeza de globo (encendible)
static func park_lamp(parent: Node, n: String, pos: Vector3, lit: float, col := Color("#ffc983")) -> OmniLight3D:
	var l := Node3D.new()
	l.name = n
	l.position = pos
	parent.add_child(l)
	cyl(l, "Base", 0.14, 0.4, Vector3(0, 0.2, 0), m("metal_dark"), Vector3.ZERO, 0.08)
	cyl(l, "Pole", 0.055, 3.4, Vector3(0, 1.9, 0), m("metal_dark"), Vector3.ZERO, 0.045, 10)
	cyl(l, "Ring", 0.12, 0.06, Vector3(0, 3.62, 0), m("metal_dark"))
	var globe := sphere(l, "Globe", 0.22, Vector3(0, 3.85, 0), flat(col, 0.3, 4.0 * lit))
	globe.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	cyl(l, "Cap", 0.16, 0.05, Vector3(0, 4.08, 0), m("metal_dark"), Vector3.ZERO, 0.05)
	var o := omni(l, "Light", Vector3(0, 3.7, 0), col, 2.2 * lit, 9.0)
	return o

extends ExploreScene
## MISIÓN 2 (1/3): aula 2.14 de informática, viernes 8 a mediodía.
## Clase de Dalmau con pregunta (estilo Persona), los monitores CRT se cuelgan,
## el tiempo se para y el Ente habla por las pantallas en modo terminal.
## Después el aula es jugable: Víctor, Gabriel, Dalmau, objetos y la puerta.
## Decorado montado por código (Kit): linóleo, zócalo verde, ventanas con
## persianas por las que entra el sol (con niebla volumétrica), fluorescentes,
## pupitres con monitores CRT beige, pizarra blanca, radiadores y pósters.

const W := 4.6     # medio ancho del aula (x)
const D := 4.2     # medio fondo (z)
const H := 3.1     # altura

var victor: Person
var gabriel: Person
var dalmau: Person
var screens: Array[ShaderMaterial] = []
var term_vp: SubViewport
var term_label: Label
var sun: DirectionalLight3D
var dust: CPUParticles3D
var tubes: Array[OmniLight3D] = []
var frozen := false
var marker_tex := ""
var seat := Vector3(1.075, 0, 1.6)     # sitio de Adri


func ps2_lighting_params() -> Dictionary:
	return {"ambient": 0.6, "lamps": 1.1, "fill": 0.5, "shadows": 2, "exposure": 1.0}


func dust_color() -> Color: return Color(1.0, 0.92, 0.75, 0.55)


func setup_environment(e: Environment, c: Camera3D) -> void:
	fog(e, Color("#3a3328"), 12.0, 30.0)
	e.ambient_light_color = Color("#a09078")
	e.ambient_light_energy = 0.55
	e.glow_intensity = 0.8
	c.fov = 50.0


func build() -> void:
	make_set_root()
	_room()
	_windows()
	_furniture()
	_terminal()
	_lights()

	adri = place("adri", seat, PI, "bench")
	victor = place("victor", Vector3(-2.475, 0, 1.6), PI, "bench")
	gabriel = place("gabriel", Vector3(2.025, 0, -0.2), PI, "bench")
	dalmau = place("dalmau", Vector3(-0.6, 0, -3.25), 0.15)
	people = {"adri": adri, "victor": victor, "gabriel": gabriel, "dalmau": dalmau}
	for p in [adri, victor, gabriel]:
		for i in 2:
			p.set_arm(i, -0.75, p.side(i) * -0.1, -0.9)   # brazos sobre la mesa
	dalmau.set_arm(1, -0.4, 0.15, -0.6)
	char_light(adri, 0.5)

	# Puntos de interacción (después de la clase)
	add_spot("Hablar con Víctor", "victor", Vector3(-2.475, 0, 2.25), "talk", 1.3, "victor", "victor_again", "v_aula")
	add_spot("Hablar con Gabriel", "gabriel", Vector3(2.025, 0, 0.45), "talk", 1.3, "gabriel", "gabriel_again", "g_aula")
	add_spot("Hablar con Dalmau", "dalmau", Vector3(-0.6, 0, -2.5), "talk", 1.4, "dalmau", "dalmau_again", "dz_aula")
	add_spot("Mirar la pizarra", "x_pizarra", Vector3(1.6, 0, -3.4), "examine", 1.3)
	add_spot("Mirar por la ventana", "x_ventana", Vector3(3.9, 0, 0.3), "examine", 1.2)
	add_spot("Mirar el monitor", "x_crt", Vector3(-1.4, 0, -0.3), "examine", 1.0)
	add_spot("Tocar el bolsillo de la chaqueta", "x_panecillo", seat + Vector3(0.3, 0, 0.6), "examine", 0.9)
	add_spot("Mirar el póster", "x_cartel", Vector3(-4.1, 0, -1.0), "examine", 1.2)
	add_spot("Mirar el radiador", "x_radiador", Vector3(3.9, 0, 2.6), "examine", 1.0)
	add_spot("Salir del aula", "puerta", Vector3(-3.9, 0, 3.35), "exit", 1.2)
	var boxes := [
		{"x0": -3.0, "x1": -0.95, "z0": -1.15, "z1": -0.45}, {"x0": 0.55, "x1": 2.6, "z0": -1.15, "z1": -0.45},
		{"x0": -3.0, "x1": -0.95, "z0": 0.65, "z1": 1.35}, {"x0": 0.55, "x1": 2.6, "z0": 0.65, "z1": 1.35},
		{"x0": -3.0, "x1": -0.95, "z0": 2.45, "z1": 3.15}, {"x0": 0.55, "x1": 2.6, "z0": 2.45, "z1": 3.15},
		{"x0": 0.2, "x1": 2.2, "z0": -3.4, "z1": -2.6},   # mesa del profe
	]
	setup_explorer({"x0": -W + 0.35, "x1": W - 0.35, "z0": -D + 0.6, "z1": D - 0.35}, boxes)
	explorer.marker = func(): return {"pos": Vector3(-4.3, 2.3, 3.35), "label": "Salida"}

	zones = [
		{"x0": -5.0, "x1": 0.0, "z0": -5.0, "z1": 5.0,
			"shot": {"pos": Vector3(3.9, 2.75, 3.7), "look": Vector3(-1.6, 0.6, -0.6), "fov": 56.0}},
		{"x0": 0.0, "x1": 5.0, "z0": -5.0, "z1": 5.0,
			"shot": {"pos": Vector3(-4.0, 2.7, -3.6), "look": Vector3(2.2, 0.6, 1.4), "fov": 56.0}},
	]
	CAMTEST = [Vector3(-2, 0, 2), Vector3(-3.5, 0, 3.4), Vector3(2, 0, 2.1), Vector3(3.8, 0, -1), Vector3(0, 0, -2.2)]
	var wide := {"pos": Vector3(3.6, 2.4, 3.8), "look": Vector3(-0.8, 1.0, -1.6), "fov": 50.0}
	talk_shots = {
		"dalmau": func(): return _over(adri, dalmau, 0.3) if meet == "dalmau" else {"pos": Vector3(0.9, 1.25, 0.2), "look": dalmau.head_pos() + Vector3(0, -0.05, 0), "fov": 34.0},
		"victor": func(): return _over(adri, victor, -0.35) if meet == "victor" else {"pos": Vector3(0.2, 1.3, -0.2), "look": victor.head_pos(), "fov": 34.0},
		"gabriel": func(): return _over(adri, gabriel, 0.35) if meet == "gabriel" else {"pos": Vector3(2.3, 1.6, -2.0), "look": gabriel.head_pos(), "fov": 36.0},
		"adri": func(): return _over(people[meet], adri, -0.3) if people.has(meet) and meet != "adri" else {"pos": Vector3(2.95, 1.45, 1.35), "look": adri.head_pos() + Vector3(0, -0.05, 0), "fov": 36.0},
		"narrador": func(): return wide if not GameState.flags.get("aula_free", false) and not frozen else {},
		"ente": {"pos": Vector3(1.075, 0.99, 1.42), "look": Vector3(1.075, 0.97, 1.0), "fov": 40.0},
	}
	K.cut(wide)
	shot = wide

	set_post(0.0012, 0.4, 0.035, 0.0)
	ui.flash_set(Color.BLACK, 1.0)
	ui.fade_to(Color.BLACK, 0.0, 1.4)
	Sound.play("salon")
	GameState.flags["min"] = 12 * 60 + 40
	ui.set_hud("VIE 8", "12:40", "Institut · Aula 2.14")
	ui.objective("")
	runner.load_file("res://data/dialogue/escena6_aula.json")
	await wait(1.6)
	if is_inside_tree():
		runner.start()


## Plano por encima del hombro de "from" mirando a "to"
func _over(from: Person, to: Person, side: float) -> Dictionary:
	var a := from.head_pos()
	var b := to.head_pos()
	var d := Vector3(b.x - a.x, 0, b.z - a.z).normalized()
	var s := Vector3(-d.z, 0, d.x) * side
	return {"pos": a - d * 0.85 + s + Vector3(0, 0.12, 0), "look": b + Vector3(0, -0.06, 0), "fov": 34.0}


# ---------------------------------------------------------------------------
# Decorado
# ---------------------------------------------------------------------------
func _room() -> void:
	var r := set_root
	Kit.box(r, "Floor", Vector3(W * 2, 0.1, D * 2), Vector3(0, -0.05, 0), Kit.m("linoleum"))
	Kit.box(r, "Ceiling", Vector3(W * 2, 0.1, D * 2), Vector3(0, H + 0.05, 0), Kit.m("tiles_wall"))
	# paredes: zócalo verde abajo y crema arriba, con franja de separación
	for side in [-1.0, 1.0]:
		# fondo (z) completas
		Kit.box(r, "WallZ_low", Vector3(W * 2, 1.1, 0.12), Vector3(0, 0.55, side * D), Kit.m("plaster_green"))
		Kit.box(r, "WallZ_up", Vector3(W * 2, H - 1.1, 0.12), Vector3(0, 1.1 + (H - 1.1) * 0.5, side * D), Kit.m("plaster_school"))
		Kit.box(r, "StripeZ", Vector3(W * 2, 0.05, 0.14), Vector3(0, 1.12, side * D), Kit.flat(Color("#3e4a3a"), 0.5))
	# pared izquierda (x = -W) con puerta al fondo
	var dz0 := 2.85; var dz1 := 3.85
	for seg in [[-D, dz0], [dz1, D]]:
		var len: float = seg[1] - seg[0]
		var cz: float = (seg[0] + seg[1]) * 0.5
		Kit.box(r, "WallL_low", Vector3(0.12, 1.1, len), Vector3(-W, 0.55, cz), Kit.m("plaster_green"))
		Kit.box(r, "WallL_up", Vector3(0.12, H - 1.1, len), Vector3(-W, 1.1 + (H - 1.1) * 0.5, cz), Kit.m("plaster_school"))
		Kit.box(r, "StripeL", Vector3(0.14, 0.05, len), Vector3(-W, 1.12, cz), Kit.flat(Color("#3e4a3a"), 0.5))
	Kit.box(r, "WallL_lintel", Vector3(0.12, H - 2.15, dz1 - dz0), Vector3(-W, 2.15 + (H - 2.15) * 0.5, (dz0 + dz1) * 0.5), Kit.m("plaster_school"))
	var door := Kit.box(r, "Door", Vector3(0.06, 2.1, 0.95), Vector3(-W - 0.02, 1.05, (dz0 + dz1) * 0.5), Kit.m("wood_dark"))
	Kit.box(door, "Window", Vector3(0.07, 0.5, 0.35), Vector3(0, 0.45, 0), Kit.glass())
	Kit.box(door, "Handle", Vector3(0.12, 0.03, 0.14), Vector3(0.06, -0.05, -0.33), Kit.m("metal"))
	Kit.box(r, "DoorFrame", Vector3(0.16, 2.2, 0.06), Vector3(-W, 1.1, dz0 - 0.03), Kit.m("metal_dark"))
	Kit.box(r, "DoorFrame2", Vector3(0.16, 2.2, 0.06), Vector3(-W, 1.1, dz1 + 0.03), Kit.m("metal_dark"))
	Kit.sign(r, "2.14", Vector3(-W + 0.08, 2.35, (dz0 + dz1) * 0.5), 64, Color("#20242a"), Vector3(0, PI / 2, 0))
	# rodapiés
	Kit.box(r, "Skirt", Vector3(W * 2, 0.1, 0.02), Vector3(0, 0.05, -D + 0.07), Kit.flat(Color("#2a2a2a")))
	# pizarra blanca + marco + rotuladores
	Kit.box(r, "Board", Vector3(3.6, 1.25, 0.04), Vector3(0.4, 1.75, -D + 0.08), Kit.m("whiteboard"))
	Kit.box(r, "BoardFrame", Vector3(3.7, 1.35, 0.03), Vector3(0.4, 1.75, -D + 0.065), Kit.m("metal"))
	Kit.box(r, "BoardTray", Vector3(3.6, 0.03, 0.08), Vector3(0.4, 1.1, -D + 0.12), Kit.m("metal"))
	for i in 3:
		Kit.box(r, "Marker", Vector3(0.12, 0.02, 0.02), Vector3(-0.6 + i * 0.18, 1.125, -D + 0.12), Kit.flat([Color("#1a3a9a"), Color("#b0201a"), Color("#111111")][i]))
	var code := Kit.sign(r, "while (viernes) {\n    repetir();\n}", Vector3(0.1, 1.85, -D + 0.105), 46, Color("#1d3d8c"), Vector3.ZERO, false)
	code.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	code.font = _hand_font()
	var note := Kit.sign(r, "¿y el break qué?", Vector3(1.45, 1.35, -D + 0.105), 34, Color("#a8241c"), Vector3(0, 0, -0.06))
	note.font = _hand_font()
	Kit.sign(r, "BUCLES · TEMA 4", Vector3(0.4, 2.3, -D + 0.105), 40, Color("#1a1a1a"))
	# reloj de pared
	var clock := Kit.cyl(r, "Clock", 0.2, 0.05, Vector3(-2.5, 2.55, -D + 0.1), Kit.flat(Color("#f2efe6"), 0.4), Vector3(PI / 2, 0, 0))
	Kit.cyl(clock, "Rim", 0.215, 0.04, Vector3(0, -0.005, 0), Kit.flat(Color("#1a1a1a"), 0.4))
	Kit.box(clock, "HandH", Vector3(0.015, 0.03, 0.1), Vector3(0, 0.03, -0.04), Kit.flat(Color.BLACK))
	Kit.box(clock, "HandM", Vector3(0.012, 0.03, 0.16), Vector3(0.05, 0.03, 0.03), Kit.flat(Color.BLACK), Vector3(0, 1.0, 0))
	# pósters y corcho
	_poster(Vector3(-W + 0.08, 1.85, -1.0), Vector3(0, PI / 2, 0), Color("#2b6cb0"), "L'ÚS RESPONSABLE\nDE LES TIC")
	_poster(Vector3(-W + 0.08, 1.85, 0.6), Vector3(0, PI / 2, 0), Color("#d14b2a"), "CODELEARN\nROBÒTICA")
	_poster(Vector3(-2.6, 1.9, D - 0.08), Vector3(0, PI, 0), Color("#e2b21f"), "ALAN TURING\n1912-1954")
	Kit.box(r, "Cork", Vector3(2.2, 1.0, 0.03), Vector3(0.9, 1.75, D - 0.08), Kit.flat(Color("#a87a4a"), 0.95))
	for i in 9:
		var pc := Color(0.95, 0.95, 0.9) if i % 3 else Color("#f7e48a")
		Kit.box(r, "Paper", Vector3(0.21, 0.29, 0.005), Vector3(0.05 + (i % 5) * 0.4, 1.5 + (i / 5) * 0.45 + randf() * 0.05, D - 0.1), Kit.flat(pc, 0.9), Vector3(0, 0, randf_range(-0.1, 0.1)))
	# estantería con carpetas al fondo derecha
	Kit.box(r, "Shelf", Vector3(1.4, 1.8, 0.4), Vector3(3.3, 0.9, D - 0.3), Kit.m("wood_desk"))
	for i in 12:
		Kit.box(r, "Binder", Vector3(0.07, 0.32, 0.28), Vector3(2.75 + i * 0.1, 1.48 if i < 7 else 0.96, D - 0.32),
			Kit.flat(Color.from_hsv(randf(), 0.5, 0.6), 0.6))
	# proyector en el techo
	Kit.box(r, "ProjMount", Vector3(0.05, 0.4, 0.05), Vector3(0.4, H - 0.2, 0.0), Kit.m("metal"))
	Kit.box(r, "Projector", Vector3(0.35, 0.12, 0.3), Vector3(0.4, H - 0.45, 0.0), Kit.m("plastic_beige"))
	Kit.cyl(r, "Lens", 0.04, 0.04, Vector3(0.4, H - 0.45, -0.17), Kit.flat(Color("#111111"), 0.1), Vector3(PI / 2, 0, 0))


func _hand_font() -> Font:
	var f := SystemFont.new()
	f.font_names = PackedStringArray(["Comic Sans MS", "Segoe Print", "Segoe Script", "Sans-Serif"])
	return f


func _poster(pos: Vector3, rot: Vector3, col: Color, text: String) -> void:
	var p := Kit.box(set_root, "Poster", Vector3(0.62, 0.86, 0.01), pos, Kit.flat(col, 0.8), rot)
	var l := Kit.sign(p, text, Vector3(0, 0.16, 0.008), 20, Color("#fffaf0"))
	l.width = 140.0
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	Kit.box(p, "Pic", Vector3(0.45, 0.3, 0.004), Vector3(0, -0.2, 0.007), Kit.flat(col.lightened(0.35), 0.8))


func _windows() -> void:
	var r := set_root
	# pared de ventanas (x = +W): antepecho, pilares entre ventanas y dintel
	var wins := [[-3.2, -1.3], [-0.7, 1.2], [1.8, 3.6]]
	Kit.box(r, "Sill_wall", Vector3(0.12, 1.0, D * 2), Vector3(W, 0.5, 0), Kit.m("plaster_green"))
	Kit.box(r, "Lintel", Vector3(0.12, H - 2.65, D * 2), Vector3(W, 2.65 + (H - 2.65) * 0.5, 0), Kit.m("plaster_school"))
	var edges := [-D]
	for w in wins:
		edges.append(w[0]); edges.append(w[1])
	edges.append(D)
	for i in range(0, edges.size(), 2):
		var a: float = edges[i]; var b: float = edges[i + 1]
		Kit.box(r, "Pillar", Vector3(0.12, 1.65, b - a), Vector3(W, 1.0 + 0.825, (a + b) * 0.5), Kit.m("plaster_school"))
	for w in wins:
		var cz: float = (w[0] + w[1]) * 0.5
		var lz: float = w[1] - w[0]
		Kit.box(r, "Glass", Vector3(0.02, 1.65, lz), Vector3(W + 0.03, 1.825, cz), Kit.glass(Color(0.85, 0.92, 1.0, 0.08)))
		Kit.box(r, "FrameH", Vector3(0.08, 0.05, lz), Vector3(W, 1.83, cz), Kit.m("metal"))
		Kit.box(r, "FrameV", Vector3(0.08, 1.65, 0.05), Vector3(W, 1.825, cz), Kit.m("metal"))
		Kit.box(r, "SillTop", Vector3(0.28, 0.04, lz + 0.1), Vector3(W - 0.1, 1.0, cz), Kit.m("stone"))
		# persiana veneciana bajada hasta la mitad (sus láminas dibujan la luz)
		for j in 14:
			Kit.box(r, "Slat", Vector3(0.06, 0.008, lz - 0.05), Vector3(W - 0.09, 2.6 - j * 0.055, cz), Kit.flat(Color("#e8e2cf"), 0.5), Vector3(0, 0, 0.6))
		Kit.box(r, "BlindTop", Vector3(0.1, 0.06, lz), Vector3(W - 0.09, 2.64, cz), Kit.m("metal"))
		# radiador bajo la ventana
		var rad := Kit.box(r, "Radiator", Vector3(0.1, 0.55, lz * 0.6), Vector3(W - 0.15, 0.45, cz), Kit.flat(Color("#e9e4d6"), 0.4))
		for j in 10:
			Kit.box(rad, "Fin", Vector3(0.12, 0.5, 0.02), Vector3(0, 0, -lz * 0.3 + 0.05 + j * lz * 0.06), Kit.flat(Color("#ddd7c6"), 0.4))
	# exterior: cielo, tejados y La Mola a lo lejos (planos detrás de los cristales)
	var sky := StandardMaterial3D.new()
	sky.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	var g := Gradient.new()
	g.set_color(0, Color("#7fb2e8")); g.set_color(1, Color("#f2e2c0"))
	var gt := GradientTexture2D.new(); gt.gradient = g; gt.fill_from = Vector2(0, 0); gt.fill_to = Vector2(0, 1)
	sky.albedo_texture = gt
	Kit.box(r, "Sky", Vector3(0.1, 14, 40), Vector3(W + 14, 4, 0), sky)
	for i in 14:
		var hgt := randf_range(1.5, 5.0)
		Kit.box(r, "Roof", Vector3(3.0, hgt, 2.8), Vector3(W + 6 + randf() * 4, -1.0 + hgt * 0.5, -12 + i * 1.9), Kit.flat(Color.from_hsv(0.07, randf_range(0.2, 0.4), randf_range(0.55, 0.8)), 0.9))
	var mola := Kit.sphere(r, "LaMola", 6.0, Vector3(W + 13, 0.5, -3), Kit.flat(Color("#7a8aa0"), 1.0), Vector3(1, 0.42, 2.2))
	mola.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


func _furniture() -> void:
	var r := set_root
	var cols := [-1.95, 1.6]
	var rows := [-0.8, 1.0, 2.8]
	var n := 0
	for z in rows:
		for x in cols:
			var hd_desk := ResourceLoader.exists("res://assets/ph/SchoolDesk_01/SchoolDesk_01_1k.gltf")
			if not hd_desk:
				Kit.desk(r, "Desk", Vector3(x, 0, z), 0.0, 2.0)
			for s in [-0.5, 0.5]:
				var mat := _screen_mat(n)
				var dx: float = x + s * 0.95 - 0.05
				if hd_desk:
					# pupitre y silla de instituto reales (Poly Haven, CC0)
					Kit.ph(r, "SchoolDesk_01", Vector3(dx, 0, z), PI, 0.75)
					Kit.ph(r, "SchoolChair_01", Vector3(dx, 0, z + 0.55), PI, 0.85)
				else:
					Kit.chair(r, "Chair", Vector3(dx, 0, z + 0.55), PI, Color("#2f5d8a") if n % 3 else Color("#8a3a2f"))
				Kit.crt(r, "CRT", Vector3(dx, 0.755, z - 0.1), PI, mat)
				n += 1
			# regleta y cables
			Kit.box(r, "Cable", Vector3(1.6, 0.02, 0.02), Vector3(x, 0.02, z - 0.2), Kit.m("rubber"))
	# mesa del profesor con su CRT, papeles y taza
	Kit.desk(r, "TeacherDesk", Vector3(1.2, 0, -3.0), 0.0, 1.8)
	Kit.crt(r, "TeacherCRT", Vector3(1.6, 0.755, -3.05), 0.0, _screen_mat(99))
	for i in 5:
		Kit.box(r, "Exam", Vector3(0.21, 0.004, 0.297), Vector3(0.6 + i * 0.03, 0.76 + i * 0.004, -2.85), Kit.flat(Color("#f4f1e8"), 0.9), Vector3(0, randf_range(-0.2, 0.2), 0))
	var mug := Kit.cyl(r, "Mug", 0.045, 0.1, Vector3(0.95, 0.81, -3.15), Kit.flat(Color("#b8312f"), 0.3))
	Kit.cyl(mug, "Coffee", 0.04, 0.005, Vector3(0, 0.045, 0), Kit.flat(Color("#3a2414"), 0.1))
	Kit.chair(r, "TeacherChair", Vector3(1.2, 0, -3.6), 0.0, Color("#222222"))
	# papelera y mochilas
	Kit.cyl(r, "Bin", 0.16, 0.38, Vector3(-W + 0.4, 0.19, -3.6), Kit.m("metal_dark"), Vector3.ZERO, 0.19)
	for b in [[-2.6, 1.6, Color("#1f3550")], [2.3, -0.2, Color("#6a1f2a")], [0.7, 2.2, Color("#2a4a2a")]]:
		var bag := Kit.box(r, "Backpack", Vector3(0.32, 0.4, 0.2), Vector3(b[0], 0.2, b[1]), Kit.flat(b[2], 0.9), Vector3(0.2, randf(), 0))
		Kit.box(bag, "Pocket", Vector3(0.24, 0.16, 0.06), Vector3(0, -0.06, 0.12), Kit.flat((b[2] as Color).darkened(0.2), 0.9))


func _screen_mat(i: int) -> ShaderMaterial:
	var s := ShaderMaterial.new()
	s.shader = preload("res://shaders/crt.gdshader")
	s.set_shader_parameter("seed", float(i) * 0.37)
	s.set_shader_parameter("mode", 0)
	screens.append(s)
	return s


## Terminal verde del Ente: una SubViewport con texto que se pinta en los CRT
func _terminal() -> void:
	term_vp = SubViewport.new()
	term_vp.name = "Terminal"
	term_vp.size = Vector2i(320, 240)
	term_vp.transparent_bg = false
	term_vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(term_vp)
	var bg := ColorRect.new()
	bg.color = Color.BLACK
	bg.size = Vector2(320, 240)
	term_vp.add_child(bg)
	term_label = Label.new()
	term_label.position = Vector2(14, 12)
	term_label.size = Vector2(292, 216)
	term_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var f := SystemFont.new()
	f.font_names = PackedStringArray(["Consolas", "Lucida Console", "Courier New", "Monospace"])
	term_label.add_theme_font_override("font", f)
	term_label.add_theme_font_size_override("font_size", 22)
	term_label.add_theme_color_override("font_color", Color.WHITE)
	term_vp.add_child(term_label)
	for s in screens:
		s.set_shader_parameter("term", term_vp.get_texture())


func _lights() -> void:
	var holder := Node3D.new()
	holder.name = "Lights"
	add_child(holder)
	# sol de mediodía entrando de lado por las ventanas
	sun = DirectionalLight3D.new()
	sun.name = "Sun"
	sun.light_color = Color("#ffe2b0")
	sun.light_energy = 2.2
	sun.shadow_enabled = true
	sun.light_volumetric_fog_energy = 2.5
	sun.directional_shadow_max_distance = 25.0
	holder.add_child(sun)
	sun.look_at_from_position(Vector3(10, 7, 2), Vector3(0, 0, -1))
	# fluorescentes del techo (cajas emisivas + luz)
	for x in [-2.0, 1.8]:
		for z in [-2.0, 1.2]:
			var tube := Kit.box(set_root, "Fluo", Vector3(1.2, 0.06, 0.3), Vector3(x, H - 0.04, z), Kit.flat(Color("#eef6ff"), 0.3, 2.2))
			tube.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			Kit.box(tube, "Housing", Vector3(1.26, 0.04, 0.36), Vector3(0, 0.03, 0), Kit.m("metal"))
			var o := Kit.omni(holder, "Tube", Vector3(x, H - 0.3, z), Color("#e8f0ff"), 0.55, 4.5)
			tubes.append(o)
	# niebla volumétrica suave para los haces de sol (calidad alta)
	env.volumetric_fog_enabled = GameState.high_quality
	env.volumetric_fog_density = 0.03
	env.volumetric_fog_albedo = Color("#fff2dc")
	env.volumetric_fog_anisotropy = 0.6
	env.volumetric_fog_length = 20.0
	env.volumetric_fog_ambient_inject = 0.05


# ---------------------------------------------------------------------------
# Guion
# ---------------------------------------------------------------------------
func on_cue(cue: String, node: Dictionary) -> void:
	var sp: String = node.get("speaker", "")
	if sp == "ente":
		_term_type(GameState.format_text(node.get("text", "")))
	match cue:
		"dalmau_talk":
			dalmau.tween_arm(0, -1.3, -0.2, -0.6, 0.6)
		"question":
			Sound.sfx("shimmer", 0.6)
			shot = {"pos": Vector3(0.6, 1.4, 0.4), "look": dalmau.head_pos() + Vector3(0, -0.1, 0), "fov": 30.0}
		"right":
			Sound.sfx("item", 0.7)
		"wrong":
			Sound.sfx("buzz", 0.5)
		"crt_glitch":
			Sound.sfx("glitch")
			for s in screens:
				s.set_shader_parameter("mode", 2)
				s.set_shader_parameter("glitch", 1.0)
			ui.flash_set(Color(0.3, 1.0, 0.4), 0.35)
			ui.fade_to(Color(0.3, 1.0, 0.4), 0.0, 0.4)
			shot = {"pos": Vector3(3.8, 2.6, 3.9), "look": Vector3(-0.4, 0.8, -0.5), "fov": 58.0}
		"freeze":
			_freeze(true)
		"ente_crt":
			for s in screens:
				s.set_shader_parameter("mode", 1)
				s.set_shader_parameter("glitch", 0.12)
			Sound.play("eerie")
		"mission":
			ui.mission_banner_text("MISIÓN 2", "EL HAMBRE", "Lleva el panecillo marcado a Les Arenes antes del atardecer")
			Sound.sfx("mission")
		"unfreeze":
			for s in screens:
				s.set_shader_parameter("mode", 0)
				s.set_shader_parameter("glitch", 0.0)
			_freeze(false)
			Sound.sfx("bell")
			Sound.play("salon")
			shot = {"pos": Vector3(3.6, 2.4, 3.8), "look": Vector3(-0.8, 1.0, -1.6), "fov": 50.0}
		"talk":
			pass
		"exit":
			auto_to(-3.9, 3.35, 1.4)
			shot = {"pos": Vector3(-1.5, 1.8, 0.8), "look": Vector3(-4.3, 1.2, 3.35), "fov": 44.0}
			Sound.sfx("door")


## Texto del Ente en la terminal: se escribe letra a letra con cursor
func _term_type(text: String) -> void:
	var full := text + " _"
	var tw := create_tween()
	tw.tween_method(func(k: float): term_label.text = full.left(int(k * full.length())), 0.0, 1.0, maxf(0.6, full.length() * 0.035))


## El tiempo se para: todos quietos, el polvo congelado, el color se va
func _freeze(on: bool) -> void:
	frozen = on
	for id in ["victor", "gabriel", "dalmau"]:
		people[id].process_mode = Node.PROCESS_MODE_DISABLED if on else Node.PROCESS_MODE_INHERIT
	var d: Node = cam.get_node_or_null("Dust")
	if d:
		d.speed_scale = 0.0 if on else 1.0
	animate(0.8, func(k):
		var kk: float = k if on else 1.0 - k
		post.set_shader_parameter("tint", Vector3(1.0 - 0.25 * kk, 1.0 + 0.08 * kk, 1.0 - 0.2 * kk))
		post.set_shader_parameter("aberr", 0.0012 + 0.004 * kk)
		post.set_shader_parameter("vignette", 0.4 + 0.3 * kk)
		for o in tubes:
			o.light_energy = 0.55 * (1.0 - 0.7 * kk))


func after_dialogue() -> void:
	# la primera vez, Adri se levanta del sitio y empieza la parte jugable
	if not GameState.flags.get("aula_free", false):
		GameState.flags["aula_free"] = true
		adri.set_pose("stand")
		adri.position = seat + Vector3(0, 0, 0.75)
		for i in 2:
			adri.set_arm(i, 0.0, 0.0, 0.0)
		victor.set_pose("stand"); victor.position += Vector3(0, 0, 0.7)
		gabriel.set_pose("stand"); gabriel.position += Vector3(0, 0, 0.7)
		for p in [victor, gabriel]:
			for i in 2:
				p.set_arm(i, 0.0, 0.0, 0.0)
		ui.set_clock("12:45")
	super()


func tick(_dt: float) -> void:
	if frozen:
		return
	for o in tubes:
		o.light_energy = 0.55 * (0.97 + sin(t * 90.0 + o.position.x) * 0.03)

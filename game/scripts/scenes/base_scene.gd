class_name BaseScene
extends Node3D
## Base de las escenas 3D: cámara, entorno (niebla, brillo), diálogo y ayudas
## comunes (esperas, tweens con función, gestos).

var main: Node
var ui: GameUI
var runner := DialogueRunner.new()
var cam: Camera3D
var K: SmoothCam
var env: Environment
var t := 0.0
var post: ShaderMaterial
var env_from_scene := false   # true si el entorno viene configurado en la escena


func setup(p_main: Node) -> void:
	main = p_main
	ui = main.ui
	post = main.post
	# La cámara y el entorno vienen en la escena (.tscn); si faltan se crean
	cam = get_node_or_null("Camera3D")
	if cam == null:
		cam = Camera3D.new()
		cam.name = "Camera3D"
		cam.near = 0.03
		cam.far = 400.0
		add_child(cam)
	cam.current = true
	K = SmoothCam.new(cam)
	var we: WorldEnvironment = get_node_or_null("WorldEnvironment")
	env_from_scene = we != null
	if we == null:
		we = WorldEnvironment.new()
		we.name = "WorldEnvironment"
		we.environment = make_environment()
		add_child(we)
		setup_environment(we.environment, cam)
	env = we.environment
	GameState.quality_changed.connect(_apply_env_quality)
	_apply_env_quality()
	if GameState.ps2_style and dust_color().a > 0.0:
		_add_dust(dust_color())
	ui.attach(runner)
	runner.fx_requested.connect(_on_fx)
	ui.line_shown.connect(_on_line)
	ui.dialogue_finished.connect(_on_finished)
	build()


## Entorno base: tonemap filmic, brillo (glow) y niebla
static func make_environment() -> Environment:
	var e := Environment.new()
	e.background_mode = Environment.BG_COLOR
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	e.glow_enabled = true
	e.glow_intensity = 0.7
	e.glow_bloom = 0.08
	e.glow_hdr_threshold = 0.9
	e.glow_blend_mode = Environment.GLOW_BLEND_MODE_SCREEN
	e.fog_enabled = true
	return e


## Niebla, luz ambiente y cámara de cada nivel. Lo usa el generador de escenas
## para rellenar el WorldEnvironment y la Camera3D del .tscn; después se
## retocan en el editor.
func setup_environment(_e: Environment, _c: Camera3D) -> void: pass


## Fondo y niebla lineal (como THREE.Fog)
static func fog(e: Environment, col: Color, near: float, far: float) -> void:
	e.background_mode = Environment.BG_COLOR
	e.background_color = col
	e.fog_light_color = col
	e.fog_density = 0.0
	e.fog_mode = Environment.FOG_MODE_DEPTH
	e.fog_depth_begin = near
	e.fog_depth_end = far
	e.fog_depth_curve = 1.0
	e.fog_enabled = true


## Oclusión ambiental en pantalla y antialiasing (solo en calidad alta)
func _apply_env_quality() -> void:
	var hq := GameState.high_quality
	env.ssao_enabled = hq and uses_ssao()
	env.ssao_radius = 0.8
	env.ssao_intensity = 1.6
	env.ssao_power = 1.4
	get_viewport().msaa_3d = Viewport.MSAA_2X if hq else Viewport.MSAA_DISABLED
	get_viewport().screen_space_aa = Viewport.SCREEN_SPACE_AA_FXAA if not hq else Viewport.SCREEN_SPACE_AA_DISABLED
	# Estilo PS2: más halo (glow) y sangrado de luz que el ajuste de la escena
	if not env.has_meta("glow0"):
		env.set_meta("glow0", [env.glow_enabled, env.glow_intensity, env.glow_bloom, env.glow_hdr_threshold])
	var g0: Array = env.get_meta("glow0")
	if GameState.ps2_style:
		env.glow_enabled = true
		env.glow_intensity = maxf(g0[1], 0.85)
		env.glow_bloom = maxf(g0[2], 0.12)
		env.glow_hdr_threshold = minf(g0[3], 0.8)
	else:
		env.glow_enabled = g0[0]; env.glow_intensity = g0[1]; env.glow_bloom = g0[2]; env.glow_hdr_threshold = g0[3]
	if RenderingServer.get_current_rendering_method() == "gl_compatibility":
		# web: el glow de compatibilidad es mucho más fuerte
		env.glow_intensity *= 0.45
		env.glow_bloom *= 0.3
	_apply_ps2_lighting(GameState.ps2_style)
	var web := RenderingServer.get_current_rendering_method() == "gl_compatibility"
	post.set_shader_parameter("soft_glow", (0.15 if web else 0.4) * ps2_halo())
	# reflejos en el suelo mojado (solo calidad alta)
	env.ssr_enabled = hq and GameState.ps2_style and detail_wet() > 0.0
	env.ssr_max_steps = 40
	env.ssr_fade_in = 0.2
	env.ssr_fade_out = 1.5


## Iluminación "de PS2": menos luz ambiente plana y más contraste entre las
## lámparas y los rincones (como la luz precalculada de aquellos juegos).
## Guarda los valores originales para poder volver atrás desde el menú.
func ps2_lighting_params() -> Dictionary:
	return {"ambient": 0.55, "lamps": 1.3, "fill": 0.55, "shadows": 2, "exposure": 1.0}


func _apply_ps2_lighting(on: bool) -> void:
	var P := ps2_lighting_params()
	if not env.has_meta("amb0"):
		env.set_meta("amb0", [env.ambient_light_energy, env.tonemap_mode, env.tonemap_exposure])
	var a0: Array = env.get_meta("amb0")
	env.ambient_light_energy = a0[0] * (P.ambient if on else 1.0)
	env.tonemap_mode = Environment.TONE_MAPPER_ACES if on else a0[1]
	env.tonemap_exposure = a0[2] * (P.exposure if on else 1.0)
	var lamps: Array[Light3D] = []
	for holder in [get_node_or_null("Lights"), cam]:
		if holder == null:
			continue
		for l in holder.get_children():
			if l is Light3D and not l is DirectionalLight3D:
				if not l.has_meta("e0"):
					l.set_meta("e0", [l.light_energy, l.shadow_enabled])
				var e0: Array = l.get_meta("e0")
				var k: float = (P.fill if holder == cam else P.lamps) if on else 1.0
				l.light_energy = e0[0] * k
				l.shadow_enabled = e0[1]
				if holder != cam:
					lamps.append(l)
	if on and GameState.high_quality:
		lamps.sort_custom(func(x, y): return x.light_energy > y.light_energy)
		for i in mini(P.shadows, lamps.size()):
			lamps[i].shadow_enabled = true
			lamps[i].shadow_blur = 2.0


## Motas de polvo flotando delante de la cámara (muy de PS2). Alfa 0 = sin polvo
func dust_color() -> Color: return Color(1.0, 0.85, 0.65, 0.5)


func _add_dust(col: Color) -> void:
	var p := CPUParticles3D.new()
	p.name = "Dust"
	p.amount = 70
	p.lifetime = 9.0
	p.preprocess = 9.0
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	p.emission_box_extents = Vector3(3.0, 1.6, 2.5)
	p.position = Vector3(0, 0, -3.2)
	p.local_coords = false
	p.direction = Vector3(0.3, 1, 0)
	p.spread = 180.0
	p.gravity = Vector3(0, -0.01, 0)
	p.initial_velocity_min = 0.02
	p.initial_velocity_max = 0.08
	p.scale_amount_min = 0.5
	p.scale_amount_max = 1.4
	var q := QuadMesh.new()
	q.size = Vector2(0.018, 0.018)
	p.mesh = q
	var g := Gradient.new()
	g.set_color(0, Color(1, 1, 1, 0))
	g.add_point(0.3, Color(1, 1, 1, 1))
	g.add_point(0.75, Color(1, 1, 1, 1))
	g.set_color(g.get_point_count() - 1, Color(1, 1, 1, 0))
	p.color_ramp = g
	var m := Shadows.additive(col, null, true)
	m.vertex_color_use_as_albedo = true
	p.material_override = m
	p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	cam.add_child(p)


## Cuánto halo PS2 lleva la escena (el viaje ya es muy luminoso)
func ps2_halo() -> float: return 1.0


## Las escenas abstractas (el viaje) no quieren SSAO
func uses_ssao() -> bool: return true


func set_fog(col: Color, near: float, far: float) -> void:
	fog(env, col, near, far)


func set_post(aberr: float, vignette: float, grain: float, warp: float, tint := Vector3.ONE) -> void:
	post.set_shader_parameter("aberr", aberr)
	post.set_shader_parameter("vignette", vignette)
	post.set_shader_parameter("grain", grain)
	post.set_shader_parameter("warp", warp)
	post.set_shader_parameter("tint", tint)


func post_get(name: String):
	return post.get_shader_parameter(name)


## Tween que llama a f(k) con k de 0 a 1
func animate(d: float, f: Callable, trans := Tween.TRANS_SINE, ease := Tween.EASE_IN_OUT) -> Tween:
	var tw := create_tween()
	tw.tween_method(f, 0.0, 1.0, d).set_trans(trans).set_ease(ease)
	return tw


func wait(sec: float) -> Signal:
	return get_tree().create_timer(sec).timeout


## Personaje del nivel: el que está en "Characters/<Id>" en la escena, o uno nuevo
func place(id: String, pos: Vector3, ry: float, pose := "stand") -> Person:
	var p: Person = get_node_or_null("Characters/" + id.capitalize())
	if p == null:
		p = Person.create(id)
		add_child(p)
		p.position = pos
		p.rotation.y = ry
	p.set_pose(pose)
	return p


func load_level(file: String) -> Dictionary:
	var d = JSON.parse_string(FileAccess.get_file_as_string("res://data/levels/%s.json" % file))
	return d if d is Dictionary else {}


## Escenario: el nodo "Set" de la escena (un .glb instanciado)
func add_model(path: String) -> Node3D:
	var n: Node3D = get_node_or_null("Set")
	if n == null:
		n = load(path).instantiate()
		n.name = "Set"
		add_child(n)
	Shadows.fix_imported(n)
	if GameState.ps2_style:
		SetDetail.apply(n, detail_floor(), detail_wet())
	return n


## Detalle fotográfico del suelo (estilo PS2) y cuánto brilla mojado
func detail_floor() -> String: return "concrete_floor_worn_001"
func detail_wet() -> float: return 0.0


## Luces: las del nodo "Lights" de la escena (o, si no hay, las del JSON del nivel)
func level_lights(level: String) -> Array:
	var holder: Node3D = get_node_or_null("Lights")
	if holder == null:
		holder = Node3D.new()
		holder.name = "Lights"
		add_child(holder)
		make_lights(holder, level)
	return holder.get_children()


## Crea las luces del nivel (data/levels/<nivel>.json) dentro de holder
func make_lights(holder: Node3D, level: String) -> void:
	var i := 0
	for l in Shadows.add_lights(holder, load_level(level).get("lights", [])):
		l.name = ("Sun" if l is DirectionalLight3D else "Lamp") + str(i)
		i += 1


## Puntos de interacción (nodos Interactable dentro de "Interactables")
func interactables() -> Array[Interactable]:
	var out: Array[Interactable] = []
	var holder := get_node_or_null("Interactables")
	if holder:
		for n in holder.get_children():
			if n is Interactable:
				out.append(n)
	return out


## Convierte los Interactable en objetos para el Explorer; use(node) decide qué pasa
func explorer_items(use: Callable) -> Array:
	var items := []
	for it in interactables():
		var node := it
		items.append({"label": it.label, "pos": it.global_position, "r": it.radius, "kind": it.kind,
			"cond": func(): return node.available(),
			"use": func():
				node.used = true
				use.call(node)})
	return items


func finish_to(scene: String, color := Color.BLACK, d := 1.2) -> void:
	ui.fade_to(color, 1.0, d)
	await wait(d + 0.1)
	main.go_to(scene)


# Para sobrescribir
func build() -> void: pass
func _on_line(_node: Dictionary) -> void: pass
func _on_fx(_fx: String) -> void: pass
func _on_finished(scene: String) -> void:
	if scene != "":
		finish_to(scene)
func is_exploring() -> bool: return false
func press_skip() -> bool: return false

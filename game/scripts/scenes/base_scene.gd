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


func setup(p_main: Node) -> void:
	main = p_main
	ui = main.ui
	post = main.post
	cam = Camera3D.new()
	cam.near = 0.03
	cam.far = 400.0
	add_child(cam)
	cam.current = true
	K = SmoothCam.new(cam)
	var we := WorldEnvironment.new()
	env = Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.glow_enabled = true
	env.glow_intensity = 0.7
	env.glow_bloom = 0.08
	env.glow_hdr_threshold = 0.9
	env.glow_blend_mode = Environment.GLOW_BLEND_MODE_SCREEN
	env.fog_enabled = true
	we.environment = env
	add_child(we)
	GameState.quality_changed.connect(_apply_env_quality)
	_apply_env_quality()
	ui.attach(runner)
	runner.fx_requested.connect(_on_fx)
	ui.line_shown.connect(_on_line)
	ui.dialogue_finished.connect(_on_finished)
	build()


## Oclusión ambiental en pantalla y antialiasing (solo en calidad alta)
func _apply_env_quality() -> void:
	var hq := GameState.high_quality
	env.ssao_enabled = hq and uses_ssao()
	env.ssao_radius = 0.8
	env.ssao_intensity = 1.6
	env.ssao_power = 1.4
	get_viewport().msaa_3d = Viewport.MSAA_2X if hq else Viewport.MSAA_DISABLED
	get_viewport().screen_space_aa = Viewport.SCREEN_SPACE_AA_FXAA if not hq else Viewport.SCREEN_SPACE_AA_DISABLED


## Las escenas abstractas (el viaje) no quieren SSAO
func uses_ssao() -> bool: return true


## Fondo y niebla lineal (como THREE.Fog)
func set_fog(col: Color, near: float, far: float) -> void:
	env.background_color = col
	env.fog_light_color = col
	env.fog_density = 0.0
	env.fog_mode = Environment.FOG_MODE_DEPTH
	env.fog_depth_begin = near
	env.fog_depth_end = far
	env.fog_depth_curve = 1.0
	env.fog_enabled = true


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


func place(id: String, pos: Vector3, ry: float, pose := "stand") -> Person:
	var p := Person.create(id)
	add_child(p)
	p.position = pos
	p.rotation.y = ry
	p.set_pose(pose)
	return p


func load_level(file: String) -> Dictionary:
	var d = JSON.parse_string(FileAccess.get_file_as_string("res://data/levels/%s.json" % file))
	return d if d is Dictionary else {}


func add_model(path: String) -> Node3D:
	var n: Node3D = load(path).instantiate()
	add_child(n)
	Shadows.fix_imported(n)
	return n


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

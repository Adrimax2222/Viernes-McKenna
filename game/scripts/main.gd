extends Node
## Gestor de escenas de la demo (scenes/main.tscn). Mantiene la interfaz (UI),
## el post-proceso de pantalla (PostFX) y la escena actual (dentro de Level):
##   title -> viaje (Ente) -> salon -> calle -> panaderia -> epilogo -> mision
## Cada zona es una escena de scenes/levels/ que se puede abrir y editar.

const SCENES := {
	"viaje": "res://scenes/levels/ente_trip.tscn",
	"ente_trip": "res://scenes/levels/ente_trip.tscn",
	"salon": "res://scenes/levels/salon.tscn",
	"calle": "res://scenes/levels/street.tscn",
	"epilogo": "res://scenes/levels/street.tscn",
	"panaderia": "res://scenes/levels/bakery.tscn",
	"aula": "res://scenes/levels/aula.tscn",
	"bus": "res://scenes/levels/bus.tscn",
	"arenes": "res://scenes/levels/arenes.tscn",
}
const TITLE := "res://scenes/ui/title.tscn"
const MISSION := "res://scenes/ui/mission_clear.tscn"

var ui: GameUI
var post: ShaderMaterial
var level_holder: Node
var screens: CanvasLayer
var current: Node
var current_name := ""
var screen: Control      # título / misión cumplida (2D)
var _started := false
var autoplay := false      # pruebas: avanza solo los diálogos y va a la siguiente zona
var shots_dir := ""        # pruebas: guarda capturas de pantalla en esta carpeta
var shot_every := 2.5     # pruebas: segundos entre capturas (--shot-every=0.5)
var _auto_t := 0.0
var _shot_t := 0.0
var _shot_n := 0
var _talk_shots := {}    # pruebas: capturas de la primera frase de cada personaje


func _ready() -> void:
	# Post-proceso por encima del 3D y por debajo de la interfaz (nodo PostFX)
	var pr: ColorRect = get_node_or_null("PostFX/Rect")
	if pr == null:
		var pl := CanvasLayer.new()
		pl.name = "PostFX"
		pl.layer = 5
		add_child(pl)
		pr = ColorRect.new()
		pr.name = "Rect"
		pr.set_anchors_preset(Control.PRESET_FULL_RECT)
		pr.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var m := ShaderMaterial.new()
		m.shader = load("res://shaders/post.gdshader")
		pr.material = m
		pl.add_child(pr)
	post = pr.material
	GameState.quality_changed.connect(_apply_style)
	_apply_style()
	ui = get_node_or_null("UI")
	if ui == null:
		ui = GameUI.new()
		ui.name = "UI"
		add_child(ui)
	screens = get_node_or_null("Screens")
	if screens == null:
		screens = CanvasLayer.new()
		screens.name = "Screens"
		screens.layer = 1
		add_child(screens)
	level_holder = get_node_or_null("Level")
	if level_holder == null:
		level_holder = Node.new()
		level_holder.name = "Level"
		add_child(level_holder)
	# Opciones de prueba (después de "--"): --scene=calle  --autoplay  --shots=carpeta
	var args := OS.get_cmdline_user_args()
	var start := "title"
	for a in args:
		if a.begins_with("--scene="):
			start = a.substr(8)
		elif a == "--autoplay":
			autoplay = true
		elif a.begins_with("--shots="):
			shots_dir = a.substr(8)
		elif a.begins_with("--shot-every="):
			shot_every = float(a.substr(13))
		elif a.begins_with("--quit-after="):
			get_tree().create_timer(float(a.substr(13))).timeout.connect(get_tree().quit)
	if start != "title":
		GameState.reset()
	go_to(start)


func new_game() -> void:
	GameState.reset()
	ui.history.clear()
	ui.flash_set(Color.BLACK, 1.0)
	ui.fade_to(Color.BLACK, 0.0, 1.5)
	go_to("viaje")


func go_to(scene_name: String) -> void:
	get_tree().paused = false
	if current:
		current.queue_free()
		current = null
	if screen:
		screen.queue_free()
		screen = null
	ui.reset_scene_ui()
	if scene_name != "panaderia" and scene_name != "epilogo":
		ui.objective("")
	current_name = scene_name
	_set_post(0.0012, 0.45, 0.04, 0.0)
	if SCENES.has(scene_name):
		# autoguardado al entrar en cada zona (para «Continuar»)
		if scene_name != "viaje" and scene_name != "ente_trip":
			GameState.flags["save_scene"] = scene_name
			GameState.save_game()
		var sc: BaseScene = load(SCENES[scene_name]).instantiate()
		if scene_name == "epilogo":
			sc.set("epilogue", true)
		level_holder.add_child(sc)
		current = sc
		sc.setup(self)
	elif scene_name == "mision" or scene_name == "fin":
		_mission_clear()
	else:
		_title()


## Estilo PS2: post-proceso y render 3D a algo menos de resolución (imagen
## blanda como en la consola; de paso, más fps en gráficas integradas)
func _apply_style() -> void:
	var on := GameState.ps2_style
	post.set_shader_parameter("ps2", 1.0 if on else 0.0)
	# En la web (renderizador de compatibilidad) el brillo ya sale más fuerte
	if RenderingServer.get_current_rendering_method() == "gl_compatibility":
		post.set_shader_parameter("soft_glow", 0.15)
		post.set_shader_parameter("softness", 0.12)
	var vp := get_viewport()
	vp.scaling_3d_mode = Viewport.SCALING_3D_MODE_BILINEAR
	vp.scaling_3d_scale = 0.8 if on else 1.0


func _set_post(aberr: float, vignette: float, grain: float, warp: float) -> void:
	post.set_shader_parameter("aberr", aberr)
	post.set_shader_parameter("vignette", vignette)
	post.set_shader_parameter("grain", grain)
	post.set_shader_parameter("warp", warp)
	post.set_shader_parameter("tint", Vector3.ONE)


# ---------------------------------------------------------------------------
# Pantallas 2D (scenes/ui)
# ---------------------------------------------------------------------------
func _title() -> void:
	ui.hud.visible = false
	# Menús nuevos (scripts/ui/menu_system.gd, según «Menús del juego»)
	var t := MenuSystem.build()
	t.new_game_pressed.connect(new_game)
	t.continue_pressed.connect(continue_game)
	t.quit_pressed.connect(func(): get_tree().quit())
	screens.add_child(t)
	screen = t
	_started = true


## Continuar: carga el autoguardado (o la partida elegida) y vuelve a su zona
func continue_game(slot: String) -> void:
	var path := GameState.SAVE_PATH if slot == "auto" else slot
	if not GameState.load_game(path):
		new_game()
		return
	ui.history.clear()
	ui.flash_set(Color.BLACK, 1.0)
	ui.fade_to(Color.BLACK, 0.0, 1.5)
	var scene: String = GameState.flags.get("save_scene", "salon")
	go_to(scene if SCENES.has(scene) else "salon")


func _mission_clear() -> void:
	ui.hud.visible = false
	ui.objective("")
	ui.phone_off()
	Sound.play("finale")
	Sound.sfx("mission")
	ui.flash_set(Color.BLACK, 1.0)
	ui.fade_to(Color.BLACK, 0.0, 1.2)
	var m: MissionScreen = load(MISSION).instantiate() if ResourceLoader.exists(MISSION) else MissionScreen.build()
	m.replay_pressed.connect(new_game)
	m.menu_pressed.connect(func(): go_to("title"))
	m.next_pressed.connect(func():
		ui.flash_set(Color.BLACK, 1.0)
		go_to("aula"))
	screens.add_child(m)
	m.fill(ui)
	screen = m


func _process(dt: float) -> void:
	if shots_dir != "":
		_shot_t += dt
		if _shot_t > shot_every:
			_shot_t = 0.0
			_shot_n += 1
			var img := get_viewport().get_texture().get_image()
			img.save_png("%s/%03d_%s.png" % [shots_dir, _shot_n, current_name])
	if not autoplay:
		return
	_auto_t += dt
	if _auto_t < 0.5:
		return
	_auto_t = 0.0
	if current_name == "title" and screen:
		new_game()
	elif current_name == "viaje" and current and current.get("phase") == "tunnel" and current.t > 3.0:
		current.arrive()
	elif ui.is_talking():
		if ui._waiting == "choice":
			ui._choose(0)
		elif ui._waiting == "input":
			ui.name_edit.text = "Kairos"
			ui._submit_name()
		else:
			if shots_dir != "" and ui._speaker in ["adri", "victor", "aleix", "gabriel", "dalmau", "joan", "valero"]:
				var k := "%s_%s" % [current_name, ui._speaker]
				if _talk_shots.get(k, 0) < 2:
					_talk_shots[k] = _talk_shots.get(k, 0) + 1
					get_viewport().get_texture().get_image().save_png("%s/habla_%s_%d.png" % [shots_dir, k, _talk_shots[k]])
			ui._line_t = 1.0
			ui.press()
			ui.press()
	elif current and current.has_method("is_exploring") and current.is_exploring():
		if not current.has_meta("explore_wait"):
			current.set_meta("explore_wait", true)
			_auto_t = -4.0   # deja ver un rato la zona jugable
			return
		var ex: Explorer = current.explorer
		if shots_dir != "":
			# con capturas: habla antes con todos los personajes de la zona
			var done: Array = current.get_meta("auto_talked", [])
			for it in ex.items:
				if it.get("kind", "") == "talk" and not it.label in done and (not it.has("cond") or it.cond.call()):
					done.append(it.label)
					current.set_meta("auto_talked", done)
					ex.stop()
					it.use.call()
					return
		for it in ex.items:
			if it.get("kind", "") == "exit":
				ex.stop()
				it.use.call()
				break
	elif current_name == "mision" and screen and not screen.get("teaser_started"):
		_auto_t = -14.0
		screen.call("play_teaser")
	elif current_name == "mision" and shots_dir != "" and screen:
		var acts: Node = screen.find_child("Actions", true, false)
		if acts == null or not acts.visible:
			return
		if not GameState.flags.get("mision2", false) and screen.find_child("Next", true, false):
			go_to("aula")
		else:
			get_tree().quit()

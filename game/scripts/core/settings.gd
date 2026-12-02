extends Node
## Ajustes del juego (autoload "Settings"): gráficos, audio, juego y controles.
## Se guardan en user://ajustes.cfg y se aplican al arrancar.
## Las opciones del menú (scripts/ui/menu_system.gd) leen y escriben aquí.

const PATH := "user://ajustes.cfg"

## Valores por defecto
var data := {
	# gráficos
	"quality": 1,          # 0 baja, 1 alta
	"ps2": true,
	"aspect": 0,           # 0 automática, 1 16:9, 2 4:3, 3 21:9
	"fullscreen": false,
	"vsync": true,
	"fps": 0,              # 0 sin límite, 1 30, 2 60, 3 120
	"render_scale": 80,    # % de resolución 3D
	"brightness": 100,     # %
	"grain": true,
	"motion_fx": true,     # distorsiones psicodélicas
	# audio
	"vol_master": 80, "vol_music": 70, "vol_sfx": 80, "vol_voice": 80, "vol_amb": 70,
	"audio_device": "Default",
	"mute_unfocused": false,
	# juego
	"text_size": 1,        # 0 pequeño, 1 normal, 2 grande, 3 enorme
	"text_speed": 1,       # 0 lenta, 1 normal, 2 rápida, 3 instantánea
	"auto_advance": false,
	"colorblind": 0,       # 0 no, 1 protanopia, 2 deuteranopia, 3 tritanopia
	"shake": true,
	"subtitles": true,
	"hud": true,
	# controles: acción -> keycode físico
	"keys": {},
}

## Acciones que se pueden reasignar (nombre visible)
const ACTIONS := [
	["move_forward", "Andar hacia delante"], ["move_back", "Andar hacia atrás"],
	["move_left", "Andar a la izquierda"], ["move_right", "Andar a la derecha"],
	["run", "Correr"], ["interact", "Interactuar"], ["advance", "Avanzar el texto"],
	["menu", "Pausa"], ["log", "Historial"],
]

var _fx_layer: CanvasLayer
var _fx_mat: ShaderMaterial
var _default_keys := {}
var _focused := true


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for a in ACTIONS:
		_default_keys[a[0]] = _first_key(a[0])
	load_cfg()
	_make_fx_layer()
	apply_all()


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		_focused = false
		apply_audio()
	elif what == NOTIFICATION_APPLICATION_FOCUS_IN:
		_focused = true
		apply_audio()


func load_cfg() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(PATH) != OK:
		return
	for k in data:
		data[k] = cfg.get_value("ajustes", k, data[k])
	# compatibilidad con los ajustes de antes (menú de pausa)
	if cfg.has_section_key("graficos", "alta"):
		data.quality = 1 if cfg.get_value("graficos", "alta", true) else 0


func save_cfg() -> void:
	var cfg := ConfigFile.new()
	cfg.load(PATH)
	for k in data:
		cfg.set_value("ajustes", k, data[k])
	cfg.set_value("graficos", "alta", data.quality == 1)
	cfg.set_value("graficos", "ps2", data.ps2)
	cfg.save(PATH)


func get_v(k: String):
	return data.get(k)


func set_v(k: String, v) -> void:
	data[k] = v
	match k:
		"quality", "ps2":
			GameState.high_quality = data.quality == 1
			GameState.ps2_style = data.ps2
			GameState.quality_changed.emit()
		"aspect", "fullscreen", "vsync", "fps", "render_scale":
			apply_display()
		"brightness", "colorblind":
			apply_fx()
		"text_size", "text_speed", "auto_advance", "hud", "motion_fx":
			apply_game()
		_:
			if k.begins_with("vol_") or k == "audio_device" or k == "mute_unfocused":
				apply_audio()


func apply_all() -> void:
	GameState.high_quality = data.quality == 1
	GameState.ps2_style = data.ps2
	apply_display()
	apply_audio()
	apply_fx()
	apply_game()
	apply_keys()


# ---------------------------------------------------------------------------
func apply_display() -> void:
	var win := get_tree().root
	if not OS.has_feature("web"):
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if data.fullscreen else DisplayServer.WINDOW_MODE_WINDOWED)
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ENABLED if data.vsync else DisplayServer.VSYNC_DISABLED)
	Engine.max_fps = [0, 30, 60, 120][clampi(int(data.fps), 0, 3)]
	match int(data.aspect):
		1:
			win.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_KEEP
			win.content_scale_size = Vector2i(1280, 720)
		2:
			win.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_KEEP
			win.content_scale_size = Vector2i(960, 720)
		3:
			win.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_KEEP
			win.content_scale_size = Vector2i(1680, 720)
		_:
			win.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_EXPAND
			win.content_scale_size = Vector2i(1280, 720)
	win.scaling_3d_scale = clampf(float(data.render_scale) / 100.0, 0.5, 1.0)


func apply_audio() -> void:
	Sound.ensure_buses()
	var m := float(data.vol_master) / 100.0
	if data.mute_unfocused and not _focused:
		m = 0.0
	AudioServer.set_bus_volume_db(0, linear_to_db(maxf(m, 0.0001)))
	for pair in [["Music", "vol_music"], ["SFX", "vol_sfx"], ["Voice", "vol_voice"], ["Ambience", "vol_amb"]]:
		var i := AudioServer.get_bus_index(pair[0])
		if i >= 0:
			AudioServer.set_bus_volume_db(i, linear_to_db(maxf(float(data[pair[1]]) / 100.0, 0.0001)))
	var devs := AudioServer.get_output_device_list()
	if data.audio_device in devs:
		AudioServer.output_device = data.audio_device


func audio_devices() -> PackedStringArray:
	return AudioServer.get_output_device_list()


func apply_fx() -> void:
	if _fx_mat:
		_fx_mat.set_shader_parameter("cb_mode", int(data.colorblind))
		_fx_mat.set_shader_parameter("brightness", float(data.brightness) / 100.0)
		_fx_layer.visible = int(data.colorblind) != 0 or int(data.brightness) != 100


func apply_game() -> void:
	# tamaño del texto: escala de toda la interfaz 2D
	get_tree().root.content_scale_factor = [0.85, 1.0, 1.15, 1.3][clampi(int(data.text_size), 0, 3)]
	GameState.distort_enabled = data.motion_fx
	var ui = get_tree().root.find_child("UI", true, false)
	if ui and "text_speed" in ui:
		ui.text_speed = [22.0, 45.0, 90.0, 999.0][clampi(int(data.text_speed), 0, 3)]
		ui.auto_mode = data.auto_advance


func _make_fx_layer() -> void:
	_fx_layer = CanvasLayer.new()
	_fx_layer.layer = 120
	add_child(_fx_layer)
	var r := ColorRect.new()
	r.set_anchors_preset(Control.PRESET_FULL_RECT)
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fx_mat = ShaderMaterial.new()
	_fx_mat.shader = load("res://shaders/menu/screen_fx.gdshader")
	r.material = _fx_mat
	_fx_layer.add_child(r)


# ---------------------------------------------------------------------------
# Controles
# ---------------------------------------------------------------------------
func _first_key(action: String) -> int:
	if not InputMap.has_action(action):
		return 0
	for e in InputMap.action_get_events(action):
		if e is InputEventKey:
			return e.physical_keycode if e.physical_keycode != 0 else e.keycode
	return 0


func key_of(action: String) -> int:
	return int(data.keys.get(action, _first_key(action)))


func key_name(action: String) -> String:
	var k := key_of(action)
	return OS.get_keycode_string(k) if k != 0 else "—"


func rebind(action: String, keycode: int) -> void:
	var prev := key_of(action)
	var keys: Dictionary = data.keys
	keys[action] = keycode
	data.keys = keys
	_apply_key(action, keycode, prev)


func reset_keys() -> void:
	var cur := {}
	for a in _default_keys:
		cur[a] = key_of(a)
	data.keys = {}
	for a in _default_keys:
		_apply_key(a, _default_keys[a], cur[a])


func apply_keys() -> void:
	for a in data.keys:
		_apply_key(a, int(data.keys[a]), int(_default_keys.get(a, 0)))


func _apply_key(action: String, keycode: int, prev: int) -> void:
	if not InputMap.has_action(action) or keycode == 0:
		return
	# se sustituye la tecla anterior y se dejan el resto (flechas, mando)
	for e in InputMap.action_get_events(action):
		if e is InputEventKey and (e.physical_keycode == prev or e.keycode == prev):
			InputMap.action_erase_event(action, e)
			break
	var ne := InputEventKey.new()
	ne.physical_keycode = keycode
	InputMap.action_add_event(action, ne)

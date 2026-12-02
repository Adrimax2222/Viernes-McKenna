extends SceneTree
## Comprueba los menús pulsando teclas como un jugador: espera a que el menú no
## esté ocupado antes de cada tecla y escribe el estado tras cada paso.
##   godot --path game -s res://tools/menu_check.gd -- [--out=carpeta] [--plan=nombre]
var out := ""
var main: Node
var menu: Node
var step := 0
var wait := 0.0
var shots := 0
var log_lines: PackedStringArray = []
var plan: Array = []

const PLANS := {
	# lo mismo, pero solo con el ratón
	"raton": [
		"any", "click:main:1", "check:cont", "click:hand:1", "check:load", "rclick", "check:cont", "rclick", "check:main",
		"click:main:2", "check:opts", "click:cat:1", "check:opts cat=1", "click:row:0", "check:rows row=0", "shot:raton_audio",
		"click:cat:3", "check:opts cat=3", "click:cat:4", "check:main",
		"click:main:4", "check:quit", "click:star:0", "check:main",
		"click:main:0", "wait:3", "check:sin_menu", "end",
	],
	# recorrido completo de todos los botones
	"todo": [
		"any", "shot:main",
		KEY_W, KEY_W, KEY_W, KEY_W, KEY_W, "check:main sel=0", KEY_S, "check:main sel=1",
		KEY_ENTER, "shot:continuar", "check:cont",
		KEY_A, "shot:cont_izq", KEY_D, "shot:cont_der", KEY_ENTER, "check:load", "shot:cargar",
		KEY_C, "check:cont", KEY_C, "check:main",
		KEY_S, KEY_ENTER, "check:opts", "shot:opciones",
		KEY_S, "shot:op_graficos", KEY_ENTER, "check:rows", "shot:graficos_filas", KEY_S, KEY_D, KEY_C, "check:opts",
		KEY_S, "shot:op_audio", KEY_ENTER, "check:rows", "shot:audio_filas", KEY_D, KEY_C,
		KEY_S, "shot:op_juego", KEY_ENTER, "shot:juego_filas", KEY_C,
		KEY_S, "shot:op_controles", KEY_ENTER, "shot:controles_filas", KEY_C,
		KEY_S, "shot:op_guardar", KEY_ENTER, "check:main", "shot:vuelta_main",
		KEY_S, KEY_ENTER, KEY_ENTER, KEY_ENTER, KEY_ENTER, KEY_ENTER, "shot:info_voz", "check:main",
		KEY_S, KEY_ENTER, "check:quit", "shot:salir", KEY_W, "shot:salir_volver", KEY_ENTER, "check:main",
		KEY_W, KEY_W, KEY_W, KEY_W, "check:main sel=0", KEY_ENTER, "wait:3", "shot:nueva_partida", "end",
	],
}


func _initialize() -> void:
	var pname := "todo"
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--out="): out = a.substr(6)
		if a.begins_with("--plan="): pname = a.substr(7)
	plan = PLANS[pname]
	main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)


func _log(s: String) -> void:
	log_lines.append(s)
	print(s)


func _state() -> String:
	if menu == null or not is_instance_valid(menu):
		return "sin_menu (escena: %s)" % main.get("current_name")
	return "%s sel=%d cat=%d row=%d busy=%s" % [menu.state, menu.sel, menu.cat, menu.row, menu.busy]


func _process(dt: float) -> bool:
	if menu == null:
		var sc = main.get("screen")
		menu = sc if sc != null and is_instance_valid(sc) and sc.get("state") != null and sc.get("busy") != null else null
		if menu == null:
			return false
	if step >= plan.size():
		return true
	wait -= dt
	if wait > 0.0:
		return false
	if is_instance_valid(menu) and menu.busy and step > 0:
		return false
	var a = plan[step]
	step += 1
	wait = 0.45
	if a is String and a == "any":
		_key(KEY_SPACE)
		wait = 3.5
	elif a is String and a.begins_with("shot:"):
		shots += 1
		if out != "":
			root.get_texture().get_image().save_png("%s/%02d_%s.png" % [out, shots, a.substr(5)])
		wait = 0.1
	elif a is String and a.begins_with("check:"):
		var want: String = a.substr(6)
		var st := _state()
		var ok := true
		for part in want.split(" "):
			if not (st.begins_with(part) or (" " + part) in st):
				ok = false
		_log(("OK   " if ok else "FALLO") + "  esperaba [%s]  hay [%s]" % [want, st])
		wait = 0.0
	elif a is String and a == "rclick":
		_mouse(Vector2(640, 360), MOUSE_BUTTON_RIGHT)
		_log("  clic derecho -> %s" % _state())
	elif a is String and a.begins_with("click:"):
		var parts: PackedStringArray = a.split(":")
		var i := int(parts[2])
		var p := Vector2.ZERO
		match parts[1]:
			"main": p = menu.main_labels[i].get_global_rect().get_center()
			"cat": p = menu.cat_labels[i].get_global_rect().get_center()
			"row": p = (menu.row_labels[i][0] as Control).get_global_rect().get_center()
			"hand": p = Vector2(320 if i == 0 else 960, 560)
			"star": p = (menu.star_top if i == 0 else menu.star_bot).get_global_transform().origin
		_mouse(p, MOUSE_BUTTON_LEFT)
		_log("  clic %s en %s -> %s" % [a, p, _state()])
		wait = 1.2
	elif a is String and a.begins_with("wait:"):
		wait = float(a.substr(5))
	elif a is String and a == "end":
		_log("FIN")
		quit()
	else:
		_key(a)
		_log("  tecla %s -> %s" % [OS.get_keycode_string(a), _state()])
	return false


func _key(k: int) -> void:
	for pressed in [true, false]:
		var e := InputEventKey.new()
		e.physical_keycode = k
		e.keycode = k
		e.pressed = pressed
		Input.parse_input_event(e)


func _mouse(p: Vector2, b: int) -> void:
	var m := InputEventMouseMotion.new()
	m.position = p
	m.global_position = p
	Input.parse_input_event(m)
	for pressed in [true, false]:
		var e := InputEventMouseButton.new()
		e.position = p
		e.global_position = p
		e.button_index = b
		e.pressed = pressed
		Input.parse_input_event(e)

extends SceneTree
## Recorre los menús pulsando teclas y guarda capturas de cada paso.
##   godot --path game -s res://tools/menutest.gd -- --out=C:/carpeta
var out := ""
var main: Node
var t := 0.0
var step := 0
var n := 0
# [espera en segundos, acción]   acción: tecla (KEY_*), "shot:nombre"
var plan := [
	[3.0, "shot:intro_a"], [10.5, "shot:intro_press"], [0.2, KEY_SPACE], [0.25, "shot:intro_blink"],
	[3.2, "shot:main"], [0.3, KEY_S], [1.2, "shot:main_continuar"], [0.3, KEY_S], [1.2, "shot:main_opciones"],
	[0.3, KEY_W], [0.4, KEY_ENTER], [1.5, "shot:continuar"], [0.3, KEY_A], [0.9, "shot:continuar_izq"],
	[0.3, KEY_D], [0.9, "shot:continuar_der"], [0.3, KEY_ENTER], [0.6, "shot:cargar"], [0.3, KEY_C], [0.3, KEY_C],
	[1.2, KEY_S], [0.4, KEY_ENTER], [1.8, "shot:opciones"], [0.3, KEY_S], [1.2, "shot:op_graficos"],
	[0.3, KEY_S], [1.2, "shot:op_audio"], [0.3, KEY_ENTER], [0.5, "shot:op_audio_filas"], [0.3, KEY_C],
	[0.3, KEY_S], [1.2, "shot:op_juego"], [0.3, KEY_S], [1.2, "shot:op_controles"], [0.3, KEY_S], [1.2, "shot:op_guardar"],
	[0.3, KEY_C], [1.5, "shot:vuelta_main"], [0.3, KEY_S], [0.3, KEY_ENTER], [0.2, KEY_ENTER], [0.2, KEY_ENTER], [0.2, KEY_ENTER],
	[0.2, KEY_ENTER], [0.6, "shot:info_voz"], [0.3, KEY_S], [0.6, KEY_ENTER], [2.2, "shot:salir"], [0.3, KEY_S], [1.0, "shot:salir_abajo"],
	[0.3, KEY_W], [1.0, "shot:salir_arriba"], [0.5, "end"],
]


func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--out="): out = a.substr(6)
	main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)


func _process(dt: float) -> bool:
	if step >= plan.size():
		return true
	t += dt
	var p: Array = plan[step]
	if t < p[0]:
		return false
	t = 0.0
	step += 1
	var a = p[1]
	if a is String and a.begins_with("shot:"):
		n += 1
		root.get_texture().get_image().save_png("%s/%02d_%s.png" % [out, n, a.substr(5)])
	elif a is String and a == "end":
		quit()
	else:
		for pressed in [true, false]:
			var e := InputEventKey.new()
			e.physical_keycode = a
			e.keycode = a
			e.pressed = pressed
			Input.parse_input_event(e)
	return false

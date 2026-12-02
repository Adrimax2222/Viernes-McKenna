extends SceneTree
## Visor de prueba: carga un .glb en tiempo de ejecución (sin importarlo), lo
## ilumina como una escena del juego y guarda capturas (cuerpo y cara).
##   godot --path game -s res://tools/viewer.gd -- --model=C:/ruta/x.glb --out=C:/ruta/prev
var out := ""
var cam: Camera3D
var f := 0
var shots := []
var model: Node3D


func _initialize() -> void:
	var path := ""
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--model="): path = a.substr(8)
		if a.begins_with("--out="): out = a.substr(6)
	var doc := GLTFDocument.new()
	var st := GLTFState.new()
	var err := doc.append_from_file(path, st)
	if err != OK:
		push_error("no se pudo cargar " + path)
		quit(1)
		return
	model = doc.generate_scene(st)
	var root3 := Node3D.new()
	root.add_child(root3)
	root3.add_child(model)
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("#2a2630")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("#8a8090")
	env.ambient_light_energy = 0.5
	env.tonemap_mode = Environment.TONE_MAPPER_ACES
	env.ssao_enabled = true
	var we := WorldEnvironment.new(); we.environment = env; root3.add_child(we)
	var key := DirectionalLight3D.new(); key.light_energy = 1.6; key.shadow_enabled = true; key.light_color = Color("#ffe6cc")
	root3.add_child(key); key.look_at_from_position(Vector3(2, 3, 3), Vector3(0, 1, 0))
	var rim := DirectionalLight3D.new(); rim.light_energy = 1.0; rim.light_color = Color("#9ab0ff")
	root3.add_child(rim); rim.look_at_from_position(Vector3(-2, 2, -3), Vector3(0, 1, 0))
	cam = Camera3D.new(); root3.add_child(cam); cam.current = true
	# el personaje mira hacia +z (glTF): cámaras delante
	shots = [[Vector3(0.0, 1.0, 3.2), Vector3(0, 0.92, 0), 40.0, "full"], [Vector3(1.4, 1.3, 2.4), Vector3(0, 1.0, 0), 40.0, "q"],
		[Vector3(0.15, 1.58, 0.62), Vector3(0, 1.53, 0), 35.0, "face"]]
	root.size = Vector2i(720, 960)


func _process(_d: float) -> bool:
	f += 1
	var i := f / 8
	if i >= shots.size():
		quit()
		return true
	var s: Array = shots[i]
	cam.position = s[0]
	cam.look_at(s[1])
	cam.fov = s[2]
	if f % 8 == 7:
		root.get_texture().get_image().save_png("%s_%s.png" % [out, s[3]])
	return false

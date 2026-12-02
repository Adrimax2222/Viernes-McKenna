extends SceneTree
## Foto de grupo de los personajes (para comparar modelos antiguos y nuevos).
##   godot --path game -s res://tools/lineup.gd -- --out=C:/x/lineup.png [--legacy]
var out := ""
var f := 0
var cam: Camera3D
const IDS := ["adri", "victor", "aleix", "gabriel", "dalmau", "joan", "valero", "quimet"]


func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--out="): out = a.substr(6)
		if a == "--legacy": Person.force_legacy = true
	var w := Node3D.new()
	root.add_child(w)
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("#1e1a24")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("#8a8090"); env.ambient_light_energy = 0.6
	env.tonemap_mode = Environment.TONE_MAPPER_ACES
	env.ssao_enabled = true
	var we := WorldEnvironment.new(); we.environment = env; w.add_child(we)
	var key := DirectionalLight3D.new(); key.light_energy = 1.5; key.shadow_enabled = true; key.light_color = Color("#ffe6cc")
	w.add_child(key); key.look_at_from_position(Vector3(2, 4, 5), Vector3(0, 1, 0))
	var rim := DirectionalLight3D.new(); rim.light_energy = 0.8; rim.light_color = Color("#9ab0ff")
	w.add_child(rim); rim.look_at_from_position(Vector3(-3, 3, -4), Vector3(0, 1, 0))
	var fl := MeshInstance3D.new(); var pm := PlaneMesh.new(); pm.size = Vector2(20, 8); fl.mesh = pm
	var fm := StandardMaterial3D.new(); fm.albedo_color = Color("#3a3640"); fl.material_override = fm; w.add_child(fl)
	for i in IDS.size():
		var id: String = IDS[i]
		if not ResourceLoader.exists("res://scenes/characters/%s.tscn" % id):
			continue
		var p := Person.create(id)
		w.add_child(p)
		p.position = Vector3(-3.85 + i * 1.1, 0, 0)
		p.rotation.y = 0.0
	cam = Camera3D.new(); w.add_child(cam); cam.current = true
	root.size = Vector2i(1600, 700)


func _process(_d: float) -> bool:
	f += 1
	cam.position = Vector3(0, 1.2, 7.6); cam.look_at(Vector3(0, 0.95, 0)); cam.fov = 42.0
	if f == 40:
		root.get_texture().get_image().save_png(out)
		quit()
	return false

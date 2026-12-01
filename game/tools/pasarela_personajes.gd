extends Node3D
## Pasarela de personajes: coloca a los 7 personajes en un plató iluminado y
## guarda capturas (grupo de cuerpo entero y primer plano de cada cara).
## Sirve para comparar el antes y el después cuando se tocan los modelos.
##   godot --path . res://tools/pasarela_personajes.tscn -- --out=C:/carpeta

const IDS := ["adri", "victor", "aleix", "gabriel", "dalmau", "joan", "valero"]
var out_dir := "user://pasarela"
var cam: Camera3D
var people := {}


func _ready() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--out="):
			out_dir = a.substr(6)
	DirAccess.make_dir_recursive_absolute(out_dir)
	get_window().size = Vector2i(1600, 900)
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.16, 0.15, 0.19)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.55, 0.55, 0.62)
	env.ambient_light_energy = 0.6
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.ssao_enabled = true
	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)
	var key := DirectionalLight3D.new()
	key.rotation_degrees = Vector3(-35, 30, 0)
	key.light_energy = 1.4
	key.light_color = Color(1.0, 0.95, 0.88)
	key.shadow_enabled = true
	add_child(key)
	var rim := DirectionalLight3D.new()
	rim.rotation_degrees = Vector3(-20, 200, 0)
	rim.light_energy = 0.7
	rim.light_color = Color(0.7, 0.8, 1.0)
	add_child(rim)
	var floor_mi := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(20, 20)
	floor_mi.mesh = pm
	var fm := StandardMaterial3D.new()
	fm.albedo_color = Color(0.3, 0.29, 0.32)
	fm.roughness = 0.9
	floor_mi.material_override = fm
	add_child(floor_mi)
	for i in IDS.size():
		var p := Person.create(IDS[i])
		p.position = Vector3((i - 3) * 0.85, 0, 0)
		add_child(p)
		people[IDS[i]] = p
	cam = Camera3D.new()
	cam.fov = 38
	add_child(cam)
	_shoot.call_deferred()


func _snap(file: String) -> void:
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/%s.png" % [out_dir, file])


func _shoot() -> void:
	for i in 20:
		await get_tree().process_frame
	cam.position = Vector3(0, 1.05, 7.4)
	cam.look_at(Vector3(0, 0.88, 0))
	await _snap("00_grupo")
	for id in IDS:
		var p: Person = people[id]
		var h := p.head_pos()
		cam.fov = 30
		cam.position = h + Vector3(0.25, 0.02, 0.85)
		cam.look_at(h + Vector3(0, -0.02, 0))
		await _snap("cara_" + id)
		cam.fov = 34
		cam.position = p.global_position + Vector3(0.9, 1.15, 3.3)
		cam.look_at(p.global_position + Vector3(0, 0.88, 0))
		await _snap("cuerpo_" + id)
	get_tree().quit()

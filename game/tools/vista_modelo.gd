extends Node3D
## Fotos de un modelo suelto para revisarlo (3/4 delante, lado, detrás).
##   godot --path . res://tools/vista_modelo.tscn -- --glb=res://assets/models/vehicles/volvo7900_l2.glb --out=C:/carpeta
var out := "user://vista"
var glb := ""


func _ready() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--out="): out = a.substr(6)
		if a.begins_with("--glb="): glb = a.substr(6)
	get_window().size = Vector2i(1280, 720)
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.55, 0.6, 0.68)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.7, 0.72, 0.78)
	env.ambient_light_energy = 0.7
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	var we := WorldEnvironment.new(); we.environment = env; add_child(we)
	var sun := DirectionalLight3D.new(); sun.rotation_degrees = Vector3(-40, 35, 0); sun.shadow_enabled = true; add_child(sun)
	var fl := MeshInstance3D.new(); var pm := PlaneMesh.new(); pm.size = Vector2(60, 60); fl.mesh = pm; add_child(fl)
	var m: Node3D = load(glb).instantiate()
	add_child(m)
	var cam := Camera3D.new(); add_child(cam); cam.fov = 40
	await get_tree().process_frame
	for v in [["34", Vector3(11, 3.0, 9), Vector3(1.5, 1.4, 0)], ["lado", Vector3(0, 2.0, 15), Vector3(0, 1.5, 0)], ["frente", Vector3(12, 1.8, 0.01), Vector3(0, 1.6, 0)], ["detras", Vector3(-11, 3.0, -8), Vector3(0, 1.4, 0)]]:
		cam.position = v[1]
		cam.look_at(v[2])
		for i in 3:
			await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/%s.png" % [out, v[0]])
	get_tree().quit()

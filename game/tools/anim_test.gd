extends SceneTree
## Prueba de animaciones reasignadas: carga un personaje importado, le pone la
## Universal Animation Library y guarda capturas de varias animaciones.
##   godot --path game -s res://tools/anim_test.gd -- --char=adri --out=C:/x/anim
var out := ""
var cam: Camera3D
var ap: AnimationPlayer
var f := 0
var plan := [["idle", 0.6], ["walk", 0.3], ["walk", 0.75], ["run", 0.3], ["sit", 0.5], ["talk", 1.2], ["interact", 0.6], ["drive", 0.5]]


func _initialize() -> void:
	var cid := "adri"
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--char="): cid = a.substr(7)
		if a.begins_with("--out="): out = a.substr(6)
	var w := Node3D.new()
	root.add_child(w)
	var ch: Node3D = load("res://assets/characters/%s.glb" % cid).instantiate()
	w.add_child(ch)
	ap = ch.find_children("*", "AnimationPlayer", true, false)[0]
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("#2a2630")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("#8a8090"); env.ambient_light_energy = 0.5
	env.tonemap_mode = Environment.TONE_MAPPER_ACES
	var we := WorldEnvironment.new(); we.environment = env; w.add_child(we)
	var key := DirectionalLight3D.new(); key.light_energy = 1.6; key.shadow_enabled = true
	w.add_child(key); key.look_at_from_position(Vector3(2, 3, 3), Vector3(0, 1, 0))
	var floor_m := MeshInstance3D.new(); var pm := PlaneMesh.new(); pm.size = Vector2(6, 6); floor_m.mesh = pm; w.add_child(floor_m)
	cam = Camera3D.new(); w.add_child(cam); cam.current = true
	cam.position = Vector3(2.4, 1.2, 2.4); cam.look_at(Vector3(0, 0.85, 0)); cam.fov = 45.0
	print("ANIMS ", ap.get_animation_list().size())


func _process(_d: float) -> bool:
	cam.position = Vector3(2.4, 1.2, 2.4); cam.look_at(Vector3(0, 0.85, 0))
	var i := f / 6
	if i >= plan.size():
		quit()
		return true
	var p: Array = plan[i]
	if f % 6 == 0:
		ap.play(p[0])
		ap.seek(p[1], true)
		ap.pause()
	if f % 6 == 5:
		root.get_texture().get_image().save_png("%s_%02d_%s.png" % [out, i, p[0]])
	f += 1
	return false

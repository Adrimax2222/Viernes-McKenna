extends SceneTree
## Prueba de planos fijos: pone a Adri en varios puntos de un nivel jugable y
## guarda una captura de lo que ve la cámara en cada uno.
##   godot --path game -s res://tools/camtest.gd -- --scene=calle --out=carpeta
var main: Node
var pts := []
var i := -40
var out := ""
var lvl := ""


func _initialize() -> void:
	create_timer(90.0).timeout.connect(quit)
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--out="): out = a.substr(6)
		if a.begins_with("--scene="): lvl = a.substr(8)
	main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	match lvl:
		"calle": pts = [Vector3(5.2, 0.15, 5), Vector3(5, 0.15, -4), Vector3(4.8, 0.15, -12), Vector3(4.6, 0.15, -20), Vector3(5, 0.15, -28), Vector3(5, 0.15, -36), Vector3(4.8, 0.15, -44), Vector3(5, 0.15, -54), Vector3(-4.5, 0.15, -20)]
		"salon": pts = [Vector3(2, 0, 2), Vector3(0, 0, -1), Vector3(3.5, 0, -2.5), Vector3(-2.5, 0, 0), Vector3(-3.8, 0, 2.6), Vector3(-3.5, 0, -2.8)]
		_:
			var custom = main.current.get("CAMTEST") if main.current else null
			pts = custom if custom else []


func _process(_d: float) -> bool:
	i += 1
	if i < 0:
		return false
	var sc = main.current
	if sc == null:
		return false
	if pts.is_empty() and sc.get("CAMTEST"):
		pts = sc.CAMTEST
	var k := i / 10
	if i % 10 != 0:
		_force(sc, k)
		return false
	if k > 0:
		root.get_texture().get_image().save_png("%s/%s_%02d.png" % [out, lvl, k])
	if k >= pts.size():
		quit()
		return true
	_force(sc, k)
	return false


func _force(sc, k: int) -> void:
	if k >= pts.size():
		return
	main.ui.hide_dialogue()
	if "free_on" in sc:
		sc.free_on = true; sc.pov = false; sc.sat_up = true; sc.talk_with = ""; sc.focus = ""
	if "meet" in sc: sc.meet = "" if sc.meet is String else null
	if "shot" in sc: sc.shot = {}
	sc.adri.position = pts[k]
	sc.adri.head.visible = true
	sc.adri.set_pose("stand")


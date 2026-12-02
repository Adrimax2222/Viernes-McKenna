class_name BusStopCine
extends Node3D
## Mini cinemática de la parada: el L2 (Volvo 7900 Hybrid rojo de TMESA,
## assets/models/vehicles/volvo7900_l2.glb) llega a la parada, abre las puertas
## y Adri sube; o, al revés, Adri baja y el bus se va.
## Es un decorado pequeño montado lejos del interior del bus (en "origin").
## La escena le pasa su SmoothCam (K) y su Adri, y espera a que acabe:
##     await cine.arrive(K, adri)      /     await cine.depart(K, adri)

const BUS := "res://assets/models/vehicles/volvo7900_l2.glb"
const DOOR_X := 4.85            # puerta delantera respecto al centro del bus
const STOP_X := 0.0             # donde espera Adri (x del decorado)

var bus: Node3D
var doors: Array[Node3D] = []
var wheels: Array[Node3D] = []
var stop_name := ""
var _bus_x := 0.0
var _wheel_speed := 0.0


func build(stop: String) -> void:
	stop_name = stop
	name = "BusStop"
	# calzada, bordillo y acera
	Kit.box(self, "Road", Vector3(140, 0.1, 9), Vector3(0, -0.06, -1.2), Kit.m("asphalt"))
	Kit.box(self, "Kerb", Vector3(140, 0.18, 0.25), Vector3(0, 0.03, 1.65), Kit.flat(Color("#9a968e"), 0.8))
	Kit.box(self, "Sidewalk", Vector3(140, 0.14, 6), Vector3(0, 0.02, 4.75), Kit.m("paving"))
	Kit.box(self, "RoadFar", Vector3(140, 0.14, 4), Vector3(0, 0.02, -7.5), Kit.m("paving"))
	# líneas de la calzada y carril bus
	for i in 28:
		Kit.box(self, "Dash", Vector3(2.0, 0.02, 0.12), Vector3(-66 + i * 5.0, 0.0, -1.6), Kit.flat(Color("#e8e4d8"), 0.6))
	Kit.box(self, "BusLane", Vector3(140, 0.02, 0.2), Vector3(0, 0.0, 1.25), Kit.flat(Color("#e8e4d8"), 0.6))
	Kit.sign(self, "BUS", Vector3(-3, 0.02, 0.2), 140, Color("#f0ece0"), Vector3(-PI / 2, PI / 2, 0))
	# marquesina de TMESA: techo, cristales, banco, poste con el nombre y la L2
	var sh := Node3D.new(); sh.name = "Shelter"; sh.position = Vector3(STOP_X - 1.5, 0, 4.6); add_child(sh)
	Kit.box(sh, "Roof", Vector3(4.2, 0.12, 1.7), Vector3(0, 2.55, 0), Kit.flat(Color("#2a2c30"), 0.5))
	Kit.box(sh, "RoofRed", Vector3(4.24, 0.06, 1.74), Vector3(0, 2.63, 0), Kit.flat(Color("#c8141e"), 0.4))
	Kit.box(sh, "Back", Vector3(4.0, 2.2, 0.04), Vector3(0, 1.3, 0.8), Kit.glass())
	Kit.box(sh, "Side", Vector3(0.04, 2.2, 1.5), Vector3(-2.0, 1.3, 0.05), Kit.glass())
	for x in [-2.0, 2.0]:
		Kit.box(sh, "Post", Vector3(0.08, 2.5, 0.08), Vector3(x, 1.25, 0.78), Kit.m("metal_dark"))
	Kit.box(sh, "Bench", Vector3(2.4, 0.08, 0.4), Vector3(0.2, 0.48, 0.5), Kit.flat(Color("#6a4a2e"), 0.7))
	Kit.box(sh, "Ad", Vector3(1.3, 1.8, 0.05), Vector3(1.2, 1.3, 0.76), Kit.flat(Color("#f2e7c9"), 0.4, 0.6))
	Kit.sign(sh, "TERRASSA\nES MOU", Vector3(1.2, 1.5, 0.73), 40, Color("#c8141e"), Vector3(0, PI, 0))
	var pole := Node3D.new(); pole.name = "StopPole"; pole.position = Vector3(STOP_X + 2.4, 0, 2.2); add_child(pole)
	Kit.cyl(pole, "Pole", 0.04, 2.9, Vector3(0, 1.45, 0), Kit.m("metal_dark"))
	Kit.box(pole, "Plate", Vector3(0.7, 0.9, 0.04), Vector3(0, 2.55, 0), Kit.flat(Color("#c8141e"), 0.4))
	Kit.sign(pole, "L2", Vector3(0, 2.75, -0.03), 64, Color.WHITE, Vector3(0, PI, 0))
	Kit.sign(pole, stop, Vector3(0, 2.38, -0.03), 22, Color.WHITE, Vector3(0, PI, 0))
	Kit.sign(sh, stop, Vector3(0, 2.4, -0.86), 30, Color("#f4f0e6"), Vector3(0, PI, 0))
	# edificios detrás de la acera y al otro lado
	var rng := RandomNumberGenerator.new()
	rng.seed = stop.hash()
	for side in [1.0, -1.0]:
		var x := -60.0
		while x < 60.0:
			var w := rng.randf_range(7, 13)
			var h := rng.randf_range(9, 19)
			var col := Color.from_hsv(rng.randf_range(0.04, 0.1), rng.randf_range(0.18, 0.4), rng.randf_range(0.55, 0.82))
			var zc := 10.5 if side > 0 else -12.5
			Kit.box(self, "Block", Vector3(w, h, 6), Vector3(x + w * 0.5, h * 0.5, zc), Kit.flat(col, 0.9))
			var fl := int(h / 2.9)
			for f in fl:
				Kit.box(self, "Windows", Vector3(w - 1.2, 1.1, 0.05), Vector3(x + w * 0.5, 2.0 + f * 2.9, zc - side * 3.02), Kit.flat(Color("#2a2a34"), 0.15))
			if side > 0:
				Kit.box(self, "Shopfront", Vector3(w - 1.0, 2.6, 0.05), Vector3(x + w * 0.5, 1.4, zc - 3.02), Kit.flat(col.darkened(0.45), 0.4))
			x += w + rng.randf_range(0.2, 2.5)
	# farolas y árboles en la acera
	for x in range(-40, 41, 13):
		var lamp := Node3D.new(); lamp.position = Vector3(x + 6, 0, 2.3); add_child(lamp)
		Kit.cyl(lamp, "Pole", 0.08, 6, Vector3(0, 3, 0), Kit.m("metal_dark"))
		Kit.box(lamp, "Arm", Vector3(0.08, 0.08, 1.4), Vector3(0, 5.9, -0.7), Kit.m("metal_dark"))
		var tree := Node3D.new(); tree.position = Vector3(x, 0, 3.0); add_child(tree)
		Kit.cyl(tree, "Trunk", 0.15, 3.0, Vector3(0, 1.5, 0), Kit.flat(Color("#6a5a48"), 0.9))
		Kit.sphere(tree, "Crown", 1.7, Vector3(0, 4.0, 0), Kit.flat(Color("#4f6e2c"), 0.9), Vector3(1, 0.8, 1))
	# luz de atardecer propia del decorado (la del interior viene de otro lado):
	# rasante y cálida, desde la calzada, para que el bus y Adri se vean bien
	var sun := DirectionalLight3D.new()
	sun.name = "CineSun"
	sun.light_color = Color("#ffb878")
	sun.light_energy = 1.6
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 60.0
	add_child(sun)
	sun.look_at_from_position(Vector3(10, 7, -14), Vector3.ZERO)
	Kit.omni(self, "ShelterLight", Vector3(STOP_X - 1.5, 2.3, 4.4), Color("#fff0d0"), 1.2, 6.0)
	# el bus
	bus = load(BUS).instantiate()
	add_child(bus)
	for n in ["door_f_a", "door_f_b", "door_m_a", "door_m_b"]:
		var d := bus.find_child(n, true, false) as Node3D
		if d: doors.append(d)
	for n in ["wheel_fl", "wheel_fr", "wheel_rl", "wheel_rr"]:
		var w := bus.find_child(n, true, false) as Node3D
		if w: wheels.append(w)
	_place_bus(-200.0)


func _place_bus(x: float) -> void:
	var dx := x - _bus_x
	_bus_x = x
	bus.position = Vector3(x, 0, 0)
	for w in wheels:
		w.rotation.z -= dx / 0.5   # radio de la rueda


func _doors(open: bool, d := 0.7) -> Tween:
	var tw := create_tween().set_parallel(true).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
	for i in doors.size():
		var s := 1.0 if i % 2 == 0 else -1.0
		tw.tween_property(doors[i], "rotation:y", (s * 1.35) if open else 0.0, d)
	return tw


## El bus entra en plano general, frena en la parada, abre y Adri sube
func arrive(K: SmoothCam, adri: Person) -> void:
	var O := global_position
	var stop_bus_x := STOP_X - DOOR_X + 0.3
	adri.global_position = O + Vector3(STOP_X + 0.3, 0.16, 2.6)
	adri.rotation.y = PI   # mira a la calzada (-Z), esperando
	adri.set_pose("stand")
	K.cut({"pos": O + Vector3(12.5, 1.1, -8.5), "look": O + Vector3(1.5, 1.5, 2.0), "fov": 46.0, "speed": 1.0})
	Sound.sfx("car_pass", 0.7)
	# llega frenando (ease out)
	var tw := create_tween()
	tw.tween_method(func(x): _place_bus(x), -70.0, stop_bus_x, 6.0).set_trans(Tween.TRANS_QUART).set_ease(Tween.EASE_OUT)
	await tw.finished
	Sound.sfx("buzz", 0.35)
	# primer plano de la puerta: se abre con su soplido
	K.cut({"pos": O + Vector3(STOP_X + 3.4, 1.45, 5.6), "look": O + Vector3(STOP_X - 0.2, 1.3, 1.2), "fov": 42.0, "speed": 1.0})
	await get_tree().create_timer(0.5).timeout
	Sound.sfx("door")
	await _doors(true).finished
	# Adri sube
	adri.rotation.y = PI
	var a0 := adri.global_position
	var a1 := O + Vector3(STOP_X + 0.3, 0.16, 0.9)
	var walk := create_tween()
	walk.tween_method(func(k):
		adri.global_position = a0.lerp(a1, k)
		adri.stride(1.0 / 60.0, 1.2), 0.0, 1.0, 1.4)
	await walk.finished
	adri.stride(0.1, 0.0)


## Adri baja en la parada y el bus se va
func depart(K: SmoothCam, adri: Person) -> void:
	var O := global_position
	var stop_bus_x := STOP_X - DOOR_X + 0.3
	_place_bus(stop_bus_x)
	for d in doors:
		d.rotation.y = 0.0
	_doors(true, 0.01)
	adri.global_position = O + Vector3(STOP_X + 0.3, 0.16, 1.0)
	adri.rotation.y = 0.0   # sale hacia la acera (+Z)
	adri.set_pose("stand")
	K.cut({"pos": O + Vector3(STOP_X + 4.5, 1.5, 6.2), "look": O + Vector3(STOP_X - 0.5, 1.3, 1.3), "fov": 44.0, "speed": 1.0})
	var a0 := adri.global_position
	var a1 := O + Vector3(STOP_X + 0.6, 0.16, 3.0)
	var walk := create_tween()
	walk.tween_method(func(k):
		adri.global_position = a0.lerp(a1, k)
		adri.stride(1.0 / 60.0, 1.2), 0.0, 1.0, 1.5)
	await walk.finished
	adri.stride(0.1, 0.0)
	adri.rotation.y = -PI / 2 - 0.3   # se vuelve a mirar cómo se va
	Sound.sfx("door")
	await _doors(false).finished
	# plano general: el bus arranca y se aleja calle arriba
	K.cut({"pos": O + Vector3(STOP_X - 9.0, 1.35, -5.2), "look": O + Vector3(STOP_X + 9.0, 1.4, 1.6), "fov": 50.0, "speed": 1.0})
	Sound.sfx("car_pass", 0.8)
	var tw := create_tween()
	tw.tween_method(func(x): _place_bus(x), stop_bus_x, stop_bus_x + 75.0, 6.0).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	await tw.finished

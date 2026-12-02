class_name Explorer
extends RefCounted
## Control del jugador en las zonas jugables: mover a Adri con WASD/flechas o
## mando (Shift/X para correr) con la física de Godot (move_and_slide contra
## los StaticBody3D del nivel), objetos con los que interactuar (E/Espacio)
## y marcador del objetivo en pantalla.
## Los objetos salen de los nodos Interactable de cada nivel.

const PR := 0.26  # radio del jugador

var rig: Person
var ui: GameUI
var items: Array = []      # [{label, pos: Vector3, r, cond: Callable, use: Callable}]
var circles: Array = []    # [{x, z, r}]
var boxes: Array = []      # [{x0, x1, z0, z1}]
var bounds := {"x0": -10.0, "x1": 10.0, "z0": -10.0, "z1": 10.0}
var walk_speed := 1.7
var run_speed := 3.8
var marker := Callable()   # -> {pos, label} o {}
var on := false
var speed := 0.0
var dir = null
var near = null
var _step := 0.0
var _yaw = null


static func _cam_yaw(cam: Camera3D) -> float:
	if cam == null:
		return 0.0
	var f := -cam.global_transform.basis.z
	return atan2(-f.x, -f.z)


func _init(p_rig: Person, p_ui: GameUI) -> void:
	rig = p_rig
	ui = p_ui


func start() -> void:
	on = true
	ui.show_explore(true)


func stop() -> void:
	on = false
	near = null
	ui.show_explore(false)
	ui.show_prompt("")


func collide(p: Vector3) -> Vector3:
	for c in circles:
		var d := Vector2(p.x - c.x, p.z - c.z)
		var m: float = c.r + PR
		if d.length() < m and d.length() > 0.0001:
			d = d.normalized() * m
			p.x = c.x + d.x
			p.z = c.z + d.y
	for b in boxes:
		var x0: float = b.x0 - PR
		var x1: float = b.x1 + PR
		var z0: float = b.z0 - PR
		var z1: float = b.z1 + PR
		if p.x > x0 and p.x < x1 and p.z > z0 and p.z < z1:
			var pen := [p.x - x0, x1 - p.x, p.z - z0, z1 - p.z]
			var i := pen.find(pen.min())
			match i:
				0: p.x = x0
				1: p.x = x1
				2: p.z = z0
				3: p.z = z1
	p.x = clampf(p.x, bounds.x0, bounds.x1)
	p.z = clampf(p.z, bounds.z0, bounds.z1)
	return p


## Devuelve la velocidad real (para la animación de andar)
func update(dt: float, cam: Camera3D) -> float:
	var p := rig.position
	var v := Vector2.ZERO
	var running := false
	if on:
		v = Input.get_vector("move_left", "move_right", "move_forward", "move_back")
		running = Input.is_action_pressed("run")
	var m := minf(1.0, v.length())
	var target := (run_speed if running else walk_speed) * maxf(0.45, m) if m > 0.1 else 0.0
	speed += (target - speed) * minf(1.0, dt * (5.0 if target > speed else 9.0))
	# Controles relativos a la cámara fija. Al cortar de plano se mantienen los
	# ejes del plano anterior mientras sigas pulsando (como en los survival de
	# PS2), para no darte la vuelta de golpe en el corte.
	if m < 0.1 or _yaw == null:
		_yaw = _cam_yaw(cam)
	if m > 0.1:
		var y: float = _yaw
		var fwd := Vector2(-sin(y), -cos(y))     # hacia donde mira la cámara (x, z)
		var right := Vector2(cos(y), -sin(y))
		var w := right * v.x + fwd * -v.y
		dir = atan2(w.x, w.y)
	var x0 := p.x
	var z0 := p.z
	if dir != null and speed > 0.02:
		var dy: float = dir - rig.rotation.y
		dy = atan2(sin(dy), cos(dy))
		rig.rotation.y += dy * minf(1.0, dt * 11.0)
		var y0 := p.y
		rig.velocity = Vector3(sin(dir), 0, cos(dir)) * speed
		rig.move_and_slide()
		p = collide(rig.position)
		p.y = y0
		rig.position = p
	var real := Vector2(p.x - x0, p.z - z0).length() / maxf(dt, 0.0001)
	_step += real * dt
	if _step > (0.95 if real > 2.5 else 0.7):
		_step = 0.0
		Sound.sfx("step", 0.8 if real > 2.5 else 0.55)
	# Objetos cercanos
	var best = null
	var bd := 1e9
	if on:
		for it in items:
			if it.has("cond") and not it.cond.call():
				continue
			var d := Vector2(it.pos.x - p.x, it.pos.z - p.z).length()
			if d > it.get("r", 1.6):
				continue
			var face := cos(atan2(it.pos.x - p.x, it.pos.z - p.z) - rig.rotation.y)
			var score := d - face * 0.6
			if score < bd:
				bd = score
				best = it
	if best != near:
		near = best
		ui.show_prompt(best.label if best else "")
		if best:
			Sound.sfx("click", 0.6)
	if on and near and Input.is_action_just_pressed("interact"):
		var it = near
		stop()
		speed = 0.0
		it.use.call()
	# Marcador del objetivo
	var mk: Dictionary = marker.call() if on and marker.is_valid() else {}
	if not mk.is_empty() and cam:
		var dist := Vector2(mk.pos.x - p.x, mk.pos.z - p.z).length()
		if dist < 3.2:
			ui.show_marker(false)
		else:
			var behind := cam.is_position_behind(mk.pos)
			var sp := cam.unproject_position(mk.pos)
			var vs := ui.get_viewport().get_visible_rect().size
			if behind:
				sp = Vector2(vs.x - sp.x, vs.y - 40)
			sp.x = clampf(sp.x, 80, vs.x - 80)
			sp.y = clampf(sp.y, 90, vs.y - 60)
			ui.show_marker(true, sp, "%s · %d m" % [mk.label, int(round(dist))])
	else:
		ui.show_marker(false)
	return real

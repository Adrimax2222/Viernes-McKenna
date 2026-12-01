class_name SmoothCam
extends RefCounted
## Cámara con suavizado: posición, punto de mira y FOV hacia un "plano" objetivo.

var cam: Camera3D
var pos := Vector3(0, 1.6, 4)
var look := Vector3(0, 1, 0)
var fov := 45.0
var target := {}
var shake := 0.0


func _init(c: Camera3D) -> void:
	cam = c


func cut(t: Dictionary) -> void:
	pos = t.pos
	look = t.look
	fov = t.get("fov", 45.0)
	target = t
	_apply(Vector3.ZERO)


func update(dt: float, offset := Vector3.ZERO) -> void:
	if target.is_empty():
		return
	var k := minf(1.0, dt * float(target.get("speed", 2.0)))
	pos = pos.lerp(target.pos, k)
	look = look.lerp(target.look, k)
	fov += (float(target.get("fov", 45.0)) - fov) * k
	shake = maxf(0.0, shake - dt * 0.8)
	var sh := Vector3(randf_range(-1, 1), randf_range(-1, 1), 0) * shake * 0.05
	_apply(offset + sh)


func _apply(offset: Vector3) -> void:
	cam.position = pos + offset
	if not cam.position.is_equal_approx(look):
		cam.look_at(look, Vector3.UP)
	cam.fov = fov

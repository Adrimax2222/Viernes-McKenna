class_name SmoothCam
extends RefCounted
## Cámara de planos fijos (como en los juegos de PS2): cada "plano" es una
## posición, un punto de mira y un FOV. Cuando cambia el plano, la cámara
## CORTA en seco; nunca se desliza sola ni sigue al jugador.
## Solo se mueve si un plano lo pide a propósito ("glide": true, para algún
## movimiento de cámara de una cinemática) y con las sacudidas de impacto.

var cam: Camera3D
var pos := Vector3(0, 1.6, 4)
var look := Vector3(0, 1, 0)
var fov := 45.0
var target := {}
var shake := 0.0
var _applied := {}


func _init(c: Camera3D) -> void:
	cam = c


func cut(t: Dictionary) -> void:
	pos = t.pos
	look = t.look
	fov = t.get("fov", 45.0)
	target = t
	_applied = t
	_apply(Vector3.ZERO)


static func same(a: Dictionary, b: Dictionary) -> bool:
	if a.is_empty() or b.is_empty():
		return a.is_empty() == b.is_empty()
	return (a.pos as Vector3).distance_to(b.pos) < 0.02 and (a.look as Vector3).distance_to(b.look) < 0.02 \
		and absf(float(a.get("fov", 45.0)) - float(b.get("fov", 45.0))) < 0.1


## offset: solo para efectos (temblor de un momento raro), no para seguir a nadie
func update(dt: float, offset := Vector3.ZERO) -> void:
	if target.is_empty():
		return
	if target.get("glide", false):
		var k := minf(1.0, dt * float(target.get("speed", 1.0)))
		pos = pos.lerp(target.pos, k)
		look = look.lerp(target.look, k)
		fov += (float(target.get("fov", 45.0)) - fov) * k
		_applied = target
	elif not same(target, _applied):
		pos = target.pos
		look = target.look
		fov = target.get("fov", 45.0)
		_applied = target
	shake = maxf(0.0, shake - dt * 0.8)
	var sh := Vector3(randf_range(-1, 1), randf_range(-1, 1), 0) * shake * 0.05
	_apply(offset + sh)


func _apply(offset: Vector3) -> void:
	cam.position = pos + offset
	if not cam.position.is_equal_approx(look):
		cam.look_at(look, Vector3.UP)
	cam.fov = fov


## Elige el plano fijo de la zona en la que está el jugador.
## zones: [{"x0","x1","z0","z1", "shot": {pos, look, fov}}]. Con margen para
## no cortar adelante y atrás cuando el jugador está justo en el borde.
static func pick_zone(zones: Array, p: Vector3, current: int, margin := 0.6) -> int:
	if current >= 0 and current < zones.size():
		var z: Dictionary = zones[current]
		if p.x > z.x0 - margin and p.x < z.x1 + margin and p.z > z.z0 - margin and p.z < z.z1 + margin:
			return current
	for i in zones.size():
		var z: Dictionary = zones[i]
		if p.x >= z.x0 and p.x <= z.x1 and p.z >= z.z0 and p.z <= z.z1:
			return i
	return current

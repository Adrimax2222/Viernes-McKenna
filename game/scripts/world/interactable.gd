@tool
class_name Interactable
extends Marker3D
## Punto con el que Adri puede interactuar en las zonas jugables.
## Colócalo en el nivel (dentro del nodo "Interactables") y rellena:
##   label     texto del aviso ("Hablar con Dalmau")
##   entry     punto de entrada del guion (data/dialogue, "entries")
##   entry_again  entrada si ya se habló una vez (opcional)
##   kind      talk = hablar con alguien (mira a "npc"), examine = mirar algo,
##             exit = salir de la zona
##   radius    distancia a la que aparece el aviso
##   once      solo se puede usar una vez (para "mirar")

@export var label := "Mirar"
@export var entry := ""
@export var entry_again := ""
@export_enum("talk", "examine", "exit") var kind := "examine"
@export var npc: NodePath
@export var radius := 1.5:
	set(v):
		radius = v
		update_gizmos()
		_update_ring()
@export var once := false
## flag de GameState que indica que ya se habló (para entry_again)
@export var done_flag := ""

var used := false


func _ready() -> void:
	_update_ring()


## En el editor se dibuja un aro con el radio de interacción
func _update_ring() -> void:
	if not Engine.is_editor_hint() or not is_inside_tree():
		return
	var ring: MeshInstance3D = get_node_or_null("_ring")
	if ring == null:
		ring = MeshInstance3D.new()
		ring.name = "_ring"
		var m := StandardMaterial3D.new()
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		m.albedo_color = Color(1.0, 0.83, 0.42, 0.8)
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		ring.material_override = m
		add_child(ring)   # sin dueño: no se guarda en la escena
	var tm := TorusMesh.new()
	tm.inner_radius = radius - 0.03
	tm.outer_radius = radius
	tm.rings = 48
	tm.ring_segments = 4
	ring.mesh = tm
	ring.position.y = 0.03


func current_entry() -> String:
	if entry_again != "" and done_flag != "" and GameState.flags.get(done_flag, false):
		return entry_again
	return entry


func available() -> bool:
	return not (once and used)

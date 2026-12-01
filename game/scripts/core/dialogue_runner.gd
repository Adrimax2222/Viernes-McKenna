class_name DialogueRunner
extends RefCounted
## Recorre un guion JSON (data/dialogue/*.json) nodo a nodo. No dibuja nada:
## la interfaz (UI) escucha sus señales y la escena reacciona a los "cue".
##
## Campos de un nodo:
##   speaker, expression, text     quién habla, con qué cara y qué dice
##   effects                       cambios en GameState
##   fx / cue                      efecto visual / orden para la escena
##   time                          minutos que pasan en el reloj (flags.min)
##   input                         pedir un nombre
##   choices [{text, next, effects, if}]
##   branch  [{if, next}]          salto condicional sin texto
##   next / goto_scene / end
## "entries" del guion: puntos de entrada con nombre (interacciones jugables).

signal line_started(node: Dictionary)
signal fx_requested(fx_name: String)
signal time_changed(clock: String)
signal finished(goto_scene: String)

var data := {}
var scene_id := ""
var nodes := {}
var entries := {}
var current_id := ""
var current := {}


func load_file(path: String) -> bool:
	if not FileAccess.file_exists(path):
		push_error("DialogueRunner: no existe %s" % path)
		return false
	var d = JSON.parse_string(FileAccess.get_file_as_string(path))
	if typeof(d) != TYPE_DICTIONARY:
		push_error("DialogueRunner: JSON inválido en %s" % path)
		return false
	data = d
	scene_id = d.get("scene", "")
	nodes = d.get("nodes", {})
	entries = d.get("entries", {})
	GameState.apply_effects(d.get("on_enter", []))
	current_id = d.get("start", "")
	return true


func start() -> void:
	enter(current_id)


## Empieza en un punto de entrada con nombre ("dalmau", "puerta"...) o en un id
func start_entry(key: String) -> void:
	enter(entries.get(key, key))


func enter(id: String) -> void:
	if not nodes.has(id):
		finished.emit("")
		return
	current_id = id
	current = nodes[id]
	GameState.apply_effects(current.get("effects", []))
	if current.has("time"):
		GameState.add_minutes(int(current["time"]))
		time_changed.emit(GameState.clock())
	if current.has("branch"):
		for b in current["branch"]:
			if GameState.test(b.get("if", "")):
				enter(b.get("next", ""))
				return
		finished.emit("")
		return
	if current.has("fx"):
		fx_requested.emit(current["fx"])
	line_started.emit(current)


func visible_choices() -> Array:
	var out := []
	for c in current.get("choices", []):
		if GameState.test(c.get("if", "")):
			out.append(c)
	return out


func advance() -> void:
	if current.has("goto_scene"):
		finished.emit(current["goto_scene"])
	elif current.get("end", false) or not current.has("next"):
		finished.emit("")
	else:
		enter(current["next"])


func choose(index: int) -> void:
	var list := visible_choices()
	if index < 0 or index >= list.size():
		return
	var c: Dictionary = list[index]
	GameState.apply_effects(c.get("effects", []))
	if c.has("next"):
		enter(c["next"])
	else:
		advance()


func submit_input(value: String) -> void:
	var spec: Dictionary = current.get("input", {})
	value = value.strip_edges()
	if value.is_empty():
		value = spec.get("default", "")
	GameState.set_value(spec.get("store", "player.chosen_name"), value)
	advance()

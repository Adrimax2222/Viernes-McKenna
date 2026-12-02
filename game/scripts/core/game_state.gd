extends Node
## Estado global de la partida (autoload "GameState").
## Stats, relaciones, flags (incluido el reloj flags.min), objetos y el nombre
## que eliges con el Ente. Las rutas son del tipo "stats.cordura".

signal changed(path: String, value, delta)

const SAVE_PATH := "user://partida.json"
const REAL_NAME := "Adri"

var player := {}
var stats := {}
var relaciones := {}
var flags := {}
var items: Array = []
var distort_enabled := true

## Calidad gráfica: alta = niebla volumétrica, sombras de farolas, SSAO...
## Se guarda en user://ajustes.cfg
signal quality_changed
const SETTINGS_PATH := "user://ajustes.cfg"
var high_quality := true
## Estilo PS2 (halo suave, etalonaje, tramado, imagen algo blanda). Se puede
## quitar en el menú de pausa para comparar, o con --sin-ps2
var ps2_style := true


func _ready() -> void:
	reset()
	var cfg := ConfigFile.new()
	if cfg.load(SETTINGS_PATH) == OK:
		high_quality = bool(cfg.get_value("graficos", "alta", true))
		ps2_style = bool(cfg.get_value("graficos", "ps2", true))
	for a in OS.get_cmdline_user_args():
		if a == "--baja":
			high_quality = false
		if a == "--sin-ps2":
			ps2_style = false


func set_high_quality(on: bool) -> void:
	high_quality = on
	var cfg := ConfigFile.new()
	cfg.load(SETTINGS_PATH)
	cfg.set_value("graficos", "alta", on)
	cfg.save(SETTINGS_PATH)
	quality_changed.emit()


func set_ps2_style(on: bool) -> void:
	ps2_style = on
	var cfg := ConfigFile.new()
	cfg.load(SETTINGS_PATH)
	cfg.set_value("graficos", "ps2", on)
	cfg.save(SETTINGS_PATH)
	quality_changed.emit()


func reset() -> void:
	player = {"chosen_name": ""}
	stats = {"confianza": 50, "conduccion": 0, "cordura": 70, "puestada": 0, "salud": 80}
	relaciones = {"victor": 0, "aleix": 0, "gabriel": 0}
	flags = {}
	items = []


func _table(name: String) -> Dictionary:
	match name:
		"player": return player
		"stats": return stats
		"relaciones": return relaciones
		"flags": return flags
	push_error("GameState: tabla desconocida '%s'" % name)
	return {}


func get_value(path: String, default = null):
	var parts := path.split(".", false, 1)
	if parts.size() != 2:
		return default
	return _table(parts[0]).get(parts[1], default)


func set_value(path: String, value) -> void:
	var parts := path.split(".", false, 1)
	if parts.size() != 2:
		push_error("GameState: ruta inválida '%s'" % path)
		return
	var t := _table(parts[0])
	var old = t.get(parts[1])
	if parts[0] == "stats":
		value = clampi(int(round(float(value))), 0, 100)
	elif parts[0] == "relaciones":
		value = clampi(int(round(float(value))), -100, 100)
	t[parts[1]] = value
	var delta = 0
	if (typeof(old) == TYPE_INT or typeof(old) == TYPE_FLOAT) and (typeof(value) == TYPE_INT or typeof(value) == TYPE_FLOAT):
		delta = value - old
	changed.emit(path, value, delta)


## Efecto del guion: {"set": ruta, "value": x} o {"add": ruta, "value": n}
func apply_effect(effect: Dictionary) -> void:
	if effect.has("set"):
		set_value(effect["set"], effect.get("value"))
	elif effect.has("add"):
		var path: String = effect["add"]
		set_value(path, float(get_value(path, 0)) + float(effect.get("value", 0)))


func apply_effects(effects) -> void:
	if effects is Array:
		for e in effects:
			apply_effect(e)


func _truthy(v) -> bool:
	match typeof(v):
		TYPE_NIL: return false
		TYPE_BOOL: return v
		TYPE_INT, TYPE_FLOAT: return v != 0
		TYPE_STRING: return v != ""
	return true


## Condiciones: "flags.x", "!flags.x", "flags.min > 1259", "flags.pan == payes"
func test(cond) -> bool:
	if cond == null or str(cond).strip_edges() == "":
		return true
	var re := RegEx.new()
	re.compile("^(!?)([a-z_]+\\.[a-z_0-9]+)\\s*(>=|<=|==|!=|>|<)?\\s*(.*)$")
	var m := re.search(str(cond).strip_edges())
	if m == null:
		return false
	var v = get_value(m.get_string(2))
	var op := m.get_string(3)
	if op == "":
		var truthy := _truthy(v)
		return not truthy if m.get_string(1) == "!" else truthy
	var rs := m.get_string(4)
	var r = float(rs) if rs.is_valid_float() else rs
	if typeof(r) == TYPE_FLOAT:
		var fv := float(v) if v != null else 0.0
		match op:
			">": return fv > r
			"<": return fv < r
			">=": return fv >= r
			"<=": return fv <= r
			"==": return is_equal_approx(fv, r)
			"!=": return not is_equal_approx(fv, r)
	else:
		match op:
			"==": return str(v) == r
			"!=": return str(v) != r
	return false


## Hora del reloj de la misión (flags.min = minutos desde las 00:00)
func clock() -> String:
	if not flags.has("min"):
		return ""
	var m := int(flags["min"])
	return "%02d:%02d" % [(m / 60) % 24, m % 60]


func add_minutes(n: int) -> void:
	flags["min"] = int(flags.get("min", 1241)) + n


## {chosen_name} y {adri} en los textos
func format_text(text: String) -> String:
	var chosen: String = player.get("chosen_name", "")
	if chosen.is_empty():
		chosen = "Viajero"
	return text.replace("{chosen_name}", chosen).replace("{adri}", REAL_NAME)


## "Ir puesto": con Puestada > 60 algunas letras se desordenan
func distort_text(text: String, seed_value: int = 0) -> String:
	if not distort_enabled:
		return text
	var amount := maxf(0.0, float(stats["puestada"]) - 60.0) / 400.0
	if amount <= 0.0:
		return text
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(text) + seed_value
	var glyphs := "aeiourstlnmxzkqwy"
	var out := ""
	for ch in text:
		out += glyphs[rng.randi() % glyphs.length()] if (ch != " " and rng.randf() < amount) else ch
	return out


func save_game(path := SAVE_PATH) -> void:
	var f := FileAccess.open(path, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify({"player": player, "stats": stats, "relaciones": relaciones, "flags": flags, "items": items}, "\t"))


func load_game(path := SAVE_PATH) -> bool:
	if not FileAccess.file_exists(path):
		return false
	var data = JSON.parse_string(FileAccess.get_file_as_string(path))
	if typeof(data) != TYPE_DICTIONARY:
		return false
	player = data.get("player", player)
	stats = data.get("stats", stats)
	relaciones = data.get("relaciones", relaciones)
	flags = data.get("flags", flags)
	items = data.get("items", items)
	return true

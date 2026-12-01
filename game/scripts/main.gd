extends Node
## Gestor de escenas de la demo. Mantiene la interfaz (GameUI), el
## post-proceso de pantalla y la escena actual:
##   title -> viaje (Ente) -> salon -> calle -> panaderia -> epilogo -> mision

const SCENES := {
	"viaje": "res://scripts/scenes/ente_trip.gd",
	"ente_trip": "res://scripts/scenes/ente_trip.gd",
	"salon": "res://scripts/scenes/salon.gd",
	"calle": "res://scripts/scenes/street.gd",
	"epilogo": "res://scripts/scenes/street.gd",
	"panaderia": "res://scripts/scenes/bakery.gd",
}

var ui: GameUI
var post: ShaderMaterial
var current: Node
var current_name := ""
var screen: Control      # título / misión cumplida / avance (2D)
var bg_mat: ShaderMaterial
var _started := false
var autoplay := false      # pruebas: avanza solo los diálogos y va a la siguiente zona
var shots_dir := ""        # pruebas: guarda capturas de pantalla en esta carpeta
var _auto_t := 0.0
var _shot_t := 0.0
var _shot_n := 0


func _ready() -> void:
	# Post-proceso por encima del 3D y por debajo de la interfaz
	var pl := CanvasLayer.new()
	pl.layer = 5
	add_child(pl)
	var pr := ColorRect.new()
	pr.set_anchors_preset(Control.PRESET_FULL_RECT)
	pr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	post = ShaderMaterial.new()
	post.shader = load("res://shaders/post.gdshader")
	pr.material = post
	pl.add_child(pr)
	ui = GameUI.new()
	ui.name = "UI"
	add_child(ui)
	# Opciones de prueba (después de "--"): --scene=calle  --autoplay  --shots=carpeta
	var args := OS.get_cmdline_user_args()
	var start := "title"
	for a in args:
		if a.begins_with("--scene="):
			start = a.substr(8)
		elif a == "--autoplay":
			autoplay = true
		elif a.begins_with("--shots="):
			shots_dir = a.substr(8)
	if start != "title":
		GameState.reset()
	go_to(start)


func new_game() -> void:
	GameState.reset()
	ui.history.clear()
	ui.flash_set(Color.BLACK, 1.0)
	ui.fade_to(Color.BLACK, 0.0, 1.5)
	go_to("viaje")


func go_to(scene_name: String) -> void:
	get_tree().paused = false
	if current:
		current.queue_free()
		current = null
	if screen:
		screen.queue_free()
		screen = null
	ui.reset_scene_ui()
	if scene_name != "panaderia" and scene_name != "epilogo":
		ui.objective("")
	current_name = scene_name
	_set_post(0.0012, 0.45, 0.04, 0.0)
	if SCENES.has(scene_name):
		var sc: Node3D = Node3D.new()
		sc.set_script(load(SCENES[scene_name]))
		if scene_name == "epilogo":
			sc.set("epilogue", true)
		add_child(sc)
		current = sc
		sc.setup(self)
	elif scene_name == "mision" or scene_name == "fin":
		_mission_clear()
	else:
		_title()


func _set_post(aberr: float, vignette: float, grain: float, warp: float) -> void:
	post.set_shader_parameter("aberr", aberr)
	post.set_shader_parameter("vignette", vignette)
	post.set_shader_parameter("grain", grain)
	post.set_shader_parameter("warp", warp)
	post.set_shader_parameter("tint", Vector3.ONE)


# ---------------------------------------------------------------------------
# Pantallas 2D
# ---------------------------------------------------------------------------
func _screen_base(intensity: float, spd: float) -> Control:
	var layer := CanvasLayer.new()
	layer.layer = 1
	var c := Control.new()
	c.set_anchors_preset(Control.PRESET_FULL_RECT)
	layer.add_child(c)
	var bg := ColorRect.new()
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg_mat = ShaderMaterial.new()
	bg_mat.shader = load("res://shaders/trip_bg.gdshader")
	bg_mat.set_shader_parameter("mode", 1.0)
	bg_mat.set_shader_parameter("intensity", intensity)
	bg_mat.set_shader_parameter("speed", spd)
	bg_mat.set_shader_parameter("zoom", 0.8)
	bg.material = bg_mat
	c.add_child(bg)
	var dark := ColorRect.new()
	dark.set_anchors_preset(Control.PRESET_FULL_RECT)
	dark.color = Color(0, 0, 0, 0.35)
	c.add_child(dark)
	var holder := Control.new()
	holder.set_anchors_preset(Control.PRESET_FULL_RECT)
	holder.add_child(layer)
	add_child(holder)
	screen = holder
	return c


func _big_label(text: String, size: int, color: Color) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_override("font", ui.display_font)
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	l.add_theme_constant_override("outline_size", maxi(4, size / 8))
	l.add_theme_color_override("font_outline_color", Color.BLACK)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	return l


func _button(text: String, cb: Callable) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(300, 54)
	b.add_theme_font_override("font", ui.display_font)
	b.add_theme_font_size_override("font_size", 26)
	var n := StyleBoxFlat.new(); n.bg_color = Color(0, 0, 0, 0.8); n.border_color = GameUI.C_GOLD; n.border_width_left = 6; n.skew = Vector2(-0.12, 0)
	var h: StyleBoxFlat = n.duplicate(); h.bg_color = GameUI.C_GOLD
	b.add_theme_stylebox_override("normal", n); b.add_theme_stylebox_override("hover", h); b.add_theme_stylebox_override("focus", h)
	b.add_theme_color_override("font_hover_color", Color.BLACK); b.add_theme_color_override("font_focus_color", Color.BLACK)
	b.pressed.connect(func():
		Sound.sfx("select")
		cb.call())
	b.mouse_entered.connect(func(): Sound.sfx("click", 0.5))
	return b


func _title() -> void:
	ui.hud.visible = false
	var c := _screen_base(0.75, 0.18)
	var v := VBoxContainer.new()
	v.set_anchors_preset(Control.PRESET_CENTER)
	v.position = Vector2(-320, -250)
	v.custom_minimum_size = Vector2(640, 500)
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_theme_constant_override("separation", 6)
	v.add_child(_big_label("DEMO JUGABLE", 22, GameUI.C_INK))
	v.add_child(_big_label("VIERNES", 120, GameUI.C_INK))
	v.add_child(_big_label("MCKENNA", 96, GameUI.C_GOLD))
	v.add_child(_big_label("Capítulo 0 · La noche del viernes", 24, GameUI.C_INK))
	var sp := Control.new(); sp.custom_minimum_size = Vector2(0, 26); v.add_child(sp)
	var nb := _button("Nueva partida", new_game)
	var qb := _button("Salir", func(): get_tree().quit())
	for b in [nb, qb]:
		var row := HBoxContainer.new(); row.alignment = BoxContainer.ALIGNMENT_CENTER; row.add_child(b); v.add_child(row)
	c.add_child(v)
	var foot := Label.new()
	foot.text = "v0.5 · Poco truco con el druco · Mejor con sonido"
	foot.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	foot.position = Vector2(-200, -40)
	foot.add_theme_color_override("font_color", Color(1, 1, 1, 0.6))
	c.add_child(foot)
	Sound.play("title")
	if not _started:
		_started = true
		Sound.sfx("shimmer")
	nb.grab_focus.call_deferred()


func _mission_clear() -> void:
	ui.hud.visible = false
	ui.objective("")
	ui.phone_off()
	Sound.play("finale")
	Sound.sfx("mission")
	ui.flash_set(Color.BLACK, 1.0)
	ui.fade_to(Color.BLACK, 0.0, 1.2)
	var c := _screen_base(0.55, 0.18)
	var F := GameState.flags
	var h := HBoxContainer.new()
	h.set_anchors_preset(Control.PRESET_FULL_RECT)
	h.alignment = BoxContainer.ALIGNMENT_CENTER
	h.add_theme_constant_override("separation", 60)
	c.add_child(h)
	var left := VBoxContainer.new(); left.alignment = BoxContainer.ALIGNMENT_CENTER
	left.add_child(_big_label("VIERNES · MISIÓN 1", 22, GameUI.C_INK))
	left.add_child(_big_label("MISIÓN", 96, GameUI.C_INK))
	left.add_child(_big_label("CUMPLIDA", 96, GameUI.C_GOLD))
	var line := Label.new()
	line.text = ("Llegaste tarde (%s), pero Valero te estaba esperando." % GameState.clock()) if F.get("tarde", false) else ("Llegaste a las %s. Justo a tiempo." % (GameState.clock() if GameState.clock() != "" else "20:58"))
	line.add_theme_font_size_override("font_size", 20)
	line.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	left.add_child(line)
	h.add_child(left)
	var card := PanelContainer.new()
	var cs := StyleBoxFlat.new(); cs.bg_color = Color(0.04, 0.03, 0.06, 0.9); cs.border_color = GameUI.C_GOLD; cs.border_width_left = 6
	cs.content_margin_left = 24; cs.content_margin_right = 24; cs.content_margin_top = 18; cs.content_margin_bottom = 18
	card.add_theme_stylebox_override("panel", cs)
	card.custom_minimum_size = Vector2(440, 0)
	card.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var v := VBoxContainer.new(); v.add_theme_constant_override("separation", 6)
	card.add_child(v)
	v.add_child(_section("CONSEGUIDO"))
	var pan: String = {"barras": "Dos barras de pan", "payes": "Una hogaza de payés", "ensaimadas": "Ensaimadas para Gabriel"}.get(F.get("pan", ""), "Pan")
	v.add_child(_text("◆ " + pan))
	if F.get("panecillo", false):
		v.add_child(_text("◆ Panecillo marcado (no te lo comas)"))
	v.add_child(_section("STATS"))
	for k in ["confianza", "cordura", "salud", "puestada"]:
		v.add_child(_bar(k.capitalize(), float(GameState.stats.get(k, 0)), 0.0, 100.0))
	v.add_child(_section("RELACIONES"))
	for k in GameState.relaciones:
		v.add_child(_bar(ui.char_info(k).get("name", k), float(GameState.relaciones[k]), -10.0, 10.0))
	var nm := _text("El Ente te llama «%s». Valero también." % GameState.format_text("{chosen_name}"))
	nm.modulate.a = 0.75
	v.add_child(nm)
	var nb := _button("Continuar", _teaser)
	v.add_child(nb)
	h.add_child(card)
	nb.grab_focus.call_deferred()


func _section(t: String) -> Label:
	var l := Label.new(); l.text = t
	l.add_theme_font_override("font", ui.display_font)
	l.add_theme_font_size_override("font_size", 20)
	l.add_theme_color_override("font_color", GameUI.C_GOLD)
	return l


func _text(t: String) -> Label:
	var l := Label.new(); l.text = t
	l.add_theme_font_size_override("font_size", 17)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size = Vector2(380, 0)
	return l


func _bar(name: String, v: float, lo: float, hi: float) -> Control:
	var row := HBoxContainer.new()
	var n := Label.new(); n.text = name; n.custom_minimum_size = Vector2(120, 0)
	var pb := ProgressBar.new()
	pb.min_value = lo; pb.max_value = hi; pb.value = clampf(v, lo, hi); pb.show_percentage = false
	pb.custom_minimum_size = Vector2(200, 14); pb.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var f := StyleBoxFlat.new(); f.bg_color = GameUI.C_GOLD if v >= 0 else GameUI.C_RED
	pb.add_theme_stylebox_override("fill", f)
	var val := Label.new(); val.text = ("+%d" % v if v > 0 and lo < 0 else "%d" % v)
	val.custom_minimum_size = Vector2(50, 0); val.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	row.add_child(n); row.add_child(pb); row.add_child(val)
	return row


func _teaser() -> void:
	var holder := screen
	var c: Control = holder.get_child(0).get_child(0)
	for i in range(2, c.get_child_count()):
		c.get_child(i).queue_free()
	Sound.sfx("whoosh")
	var v := VBoxContainer.new()
	v.set_anchors_preset(Control.PRESET_FULL_RECT)
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_theme_constant_override("separation", 14)
	c.add_child(v)
	var cal := HBoxContainer.new(); cal.alignment = BoxContainer.ALIGNMENT_CENTER; cal.add_theme_constant_override("separation", 10)
	v.add_child(cal)
	var days := [["SÁB", 2], ["DOM", 3], ["LUN", 4], ["MAR", 5], ["MIÉ", 6], ["JUE", 7], ["VIE", 8]]
	var cells: Array[PanelContainer] = []
	for d in days:
		var p := PanelContainer.new()
		var s := StyleBoxFlat.new(); s.bg_color = Color(0, 0, 0, 0.7); s.border_color = GameUI.C_GOLD; s.set_border_width_all(2)
		s.content_margin_left = 14; s.content_margin_right = 14; s.content_margin_top = 6; s.content_margin_bottom = 6
		p.add_theme_stylebox_override("panel", s)
		var vb := VBoxContainer.new()
		var a := Label.new(); a.text = d[0]; a.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		var b := _big_label(str(d[1]), 40, GameUI.C_INK)
		vb.add_child(a); vb.add_child(b); p.add_child(vb)
		cal.add_child(p); cells.append(p)
	var lines := VBoxContainer.new(); lines.add_theme_constant_override("separation", 10)
	v.add_child(lines)
	await get_tree().create_timer(0.6).timeout
	for i in cells.size():
		if not is_instance_valid(holder):
			return
		for x in cells:
			(x.get_theme_stylebox("panel") as StyleBoxFlat).bg_color = Color(0, 0, 0, 0.7)
		(cells[i].get_theme_stylebox("panel") as StyleBoxFlat).bg_color = GameUI.C_RED if i == 6 else Color(0.35, 0.28, 0.1, 0.9)
		Sound.sfx("impact" if i == 6 else "click")
		await get_tree().create_timer(1.0 if i == 6 else 0.32).timeout
	var seq := [
		["Siete días para entender qué quiere el Cliente.", 24, GameUI.C_INK, "", 1.8],
		["Si no lo cumples, el viernes vuelve. Y tú con él.", 24, GameUI.C_INK, "", 2.0],
		["VIERNES MCKENNA", 72, GameUI.C_GOLD, "boom", 1.6],
		["MISIÓN 2 · ████████ ███ █████████", 30, GameUI.C_RED, "glitch", 1.8],
		["Próximamente: el insti, el bus L9, Les Arenes... y lo que el Cliente pida.", 20, GameUI.C_INK, "", 1.6],
		["Continuará...", 56, GameUI.C_INK, "", 0.8],
	]
	for s in seq:
		if not is_instance_valid(holder):
			return
		var l := _big_label(s[0], s[1], s[2])
		l.modulate.a = 0.0
		lines.add_child(l)
		create_tween().tween_property(l, "modulate:a", 1.0, 0.6)
		if s[3] != "":
			Sound.sfx(s[3])
		await get_tree().create_timer(s[4]).timeout
	if not is_instance_valid(holder):
		return
	var acts := HBoxContainer.new(); acts.alignment = BoxContainer.ALIGNMENT_CENTER; acts.add_theme_constant_override("separation", 20)
	var again := _button("Volver a jugar", new_game)
	acts.add_child(again)
	acts.add_child(_button("Menú principal", func(): go_to("title")))
	v.add_child(acts)
	var th := Label.new(); th.text = "Gracias por jugar la demo · Poco truco con el druco"; th.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; th.modulate.a = 0.6
	v.add_child(th)
	again.grab_focus()


func _process(dt: float) -> void:
	if shots_dir != "":
		_shot_t += dt
		if _shot_t > 2.5:
			_shot_t = 0.0
			_shot_n += 1
			var img := get_viewport().get_texture().get_image()
			img.save_png("%s/%03d_%s.png" % [shots_dir, _shot_n, current_name])
	if not autoplay:
		return
	_auto_t += dt
	if _auto_t < 0.5:
		return
	_auto_t = 0.0
	if current_name == "title" and screen:
		new_game()
	elif current_name == "viaje" and current and current.get("phase") == "tunnel" and current.t > 3.0:
		current.arrive()
	elif ui.is_talking():
		if ui._waiting == "choice":
			ui._choose(0)
		elif ui._waiting == "input":
			ui.name_edit.text = "Kairos"
			ui._submit_name()
		else:
			ui._line_t = 1.0
			ui.press()
			ui.press()
	elif current and current.has_method("is_exploring") and current.is_exploring():
		if not current.has_meta("explore_wait"):
			current.set_meta("explore_wait", true)
			_auto_t = -4.0   # deja ver un rato la zona jugable
			return
		var ex: Explorer = current.explorer
		var last: Dictionary = ex.items[ex.items.size() - 1] if current_name == "salon" else ex.items[2]
		ex.stop()
		last.use.call()
	elif current_name == "mision" and screen and not screen.has_meta("teaser"):
		screen.set_meta("teaser", true)
		_auto_t = -14.0
		_teaser()
	elif current_name == "mision" and shots_dir != "":
		get_tree().quit()

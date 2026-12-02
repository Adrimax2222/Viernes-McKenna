class_name GameUI
extends CanvasLayer
## Toda la interfaz: diálogo (texto a máquina, retrato, opciones, nombre),
## HUD (día/hora/lugar), objetivo, cartel de misión, móvil, objeto conseguido,
## aviso de interacción, marcador, menú de pausa, historial y fundidos.
## Está guardada como escena en scenes/ui/game_ui.tscn: ábrela para mover o
## retocar cualquier panel. Cada nodo que usa el script lleva el metadato
## "ui_var" con el nombre de su variable (no lo borres al editar).

signal line_shown(node: Dictionary)
signal dialogue_finished(goto_scene: String)

const C_GOLD := Color("#ffd36b")
const C_RED := Color("#e4483a")
const C_INK := Color("#fbf7ef")
const C_NIGHT := Color("#0b0710")

var characters := {}
var runner: DialogueRunner
var display_font: Font
var body_font: Font
var text_speed := 45.0
var auto_mode := false
var history: Array = []

var root: Control
var fade: ColorRect
var box: Control
var speaker_tag: PanelContainer
var speaker_label: Label
var text_label: RichTextLabel
var hint: Label
var portrait: TextureRect
var portrait_frame: Control
var choices_box: VBoxContainer
var name_row: HBoxContainer
var name_edit: LineEdit
var hud: VBoxContainer
var hud_time: Label
var hud_day: Label
var hud_place: Label
var objective_panel: PanelContainer
var objective_label: Label
var prompt_panel: PanelContainer
var prompt_label: Label
var marker_ctl: Control
var marker_label: Label
var help_label: Label
var skip_label: Label
var banner: Control
var phone_panel: PanelContainer
var phone_msgs: VBoxContainer
var phone_clock: Label
var item_panel: Control
var toast_box: VBoxContainer
var pause_panel: PanelContainer
var log_panel: PanelContainer
var log_text: RichTextLabel

var _typing := false
var _shown := 0.0
var _full := ""
var _waiting := "none"
var _line_t := 0.0
var _auto_t := 0.0
var _speaker := ""
var _portrait_tw: Tween
var _helped := false


func _ready() -> void:
	layer = 10
	process_mode = Node.PROCESS_MODE_ALWAYS
	var f = JSON.parse_string(FileAccess.get_file_as_string("res://data/characters.json"))
	characters = f if f is Dictionary else {}
	load_fonts()
	if has_node("Root"):
		_bind()
	else:
		_build()
		name_nodes()
	_connect_ui()
	GameState.changed.connect(_on_state_changed)


func load_fonts() -> void:
	var df := SystemFont.new(); df.font_names = PackedStringArray(["Impact", "Anton", "Arial Black", "Sans-Serif"]); display_font = df
	var bf := SystemFont.new(); bf.font_names = PackedStringArray(["Segoe UI", "Inter", "Arial", "Sans-Serif"]); body_font = bf


## Construye la interfaz por código (lo usa tools/generar_escenas.gd para crear
## scenes/ui/game_ui.tscn, y sirve de respaldo si no estuviera la escena)
func build_for_scene() -> void:
	load_fonts()
	_build()
	name_nodes()


## Da a cada nodo de la interfaz el nombre de su variable y lo marca con "ui_var"
func name_nodes() -> void:
	for prop in get_script().get_script_property_list():
		var v = get(prop.name)
		if v is Node and v != self and is_ancestor_of(v):
			(v as Node).name = String(prop.name).to_pascal_case()
			(v as Node).set_meta("ui_var", prop.name)


## Recupera las variables a partir de los nodos de la escena
func _bind() -> void:
	for n in find_children("*", "", true, false):
		if n.has_meta("ui_var"):
			set(n.get_meta("ui_var"), n)


## Señales de los botones (no se guardan en la escena porque usan funciones)
func _connect_ui() -> void:
	name_edit.text_submitted.connect(func(_t): _submit_name())
	var ok := name_row.get_node_or_null("Ok") as Button
	if ok:
		ok.pressed.connect(_submit_name)
	for b in pause_panel.find_children("*", "Button", true, false):
		b.pressed.connect(_on_pause_button.bind(String(b.name), b))
		if b.name == "quality":
			b.text = "Gráficos: " + ("altos" if GameState.high_quality else "bajos")
		if b.name == "style":
			b.text = "Estilo PS2: " + ("sí" if GameState.ps2_style else "no")


# ---------------------------------------------------------------------------
# Construcción
# ---------------------------------------------------------------------------
func _panel(bg: Color, border_left := Color.TRANSPARENT, bw := 0) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = border_left
	s.border_width_left = bw
	s.content_margin_left = 12; s.content_margin_right = 12; s.content_margin_top = 6; s.content_margin_bottom = 6
	return s


func _label(text: String, size: int, color := C_INK, font: Font = null) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	l.add_theme_font_override("font", font if font else body_font)
	return l


func _build() -> void:
	root = Control.new()
	root.name = "Root"
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)

	# HUD (arriba a la derecha)
	hud = VBoxContainer.new()
	hud.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	hud.position = Vector2(-260, 14); hud.size = Vector2(244, 60)
	hud.alignment = BoxContainer.ALIGNMENT_END
	var row := HBoxContainer.new(); row.alignment = BoxContainer.ALIGNMENT_END
	hud_time = _label("", 20, Color.BLACK, display_font)
	var tp := PanelContainer.new(); tp.add_theme_stylebox_override("panel", _panel(C_GOLD)); tp.add_child(hud_time); tp.name = "TimePanel"
	hud_day = _label("VIE", 44, C_INK, display_font)
	hud_day.add_theme_constant_override("outline_size", 6); hud_day.add_theme_color_override("font_outline_color", Color.BLACK)
	row.add_child(tp); row.add_child(hud_day)
	hud.add_child(row)
	var pp := PanelContainer.new(); pp.add_theme_stylebox_override("panel", _panel(Color.BLACK))
	hud_place = _label("", 13, C_INK, display_font); pp.add_child(hud_place)
	var prow := HBoxContainer.new(); prow.alignment = BoxContainer.ALIGNMENT_END; prow.add_child(pp)
	hud.add_child(prow)
	hud.visible = false
	root.add_child(hud)

	objective_panel = PanelContainer.new()
	objective_panel.add_theme_stylebox_override("panel", _panel(Color(0, 0, 0, 0.78), C_RED, 5))
	objective_panel.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	objective_panel.position = Vector2(-430, 100); objective_panel.size = Vector2(414, 30)
	objective_label = _label("", 15)
	objective_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	objective_label.custom_minimum_size = Vector2(390, 0)
	objective_panel.add_child(objective_label)
	objective_panel.visible = false
	root.add_child(objective_panel)

	# Retrato
	# El retrato va dentro de un marco anclado abajo a la derecha; se anima
	# su posición relativa al marco (0, 0 = en su sitio)
	portrait_frame = Control.new()
	portrait_frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	portrait_frame.anchor_left = 1.0; portrait_frame.anchor_right = 1.0
	portrait_frame.anchor_top = 1.0; portrait_frame.anchor_bottom = 1.0
	portrait_frame.offset_left = -500; portrait_frame.offset_right = -20
	portrait_frame.offset_top = -640; portrait_frame.offset_bottom = -160
	root.add_child(portrait_frame)
	portrait = TextureRect.new()
	portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	portrait.size = Vector2(480, 480)
	portrait.pivot_offset = Vector2(240, 480)
	portrait.visible = false
	portrait_frame.add_child(portrait)

	# Caja de diálogo
	box = Control.new()
	box.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	box.offset_top = -200; box.offset_bottom = -18; box.offset_left = 40; box.offset_right = -40
	var bg := Panel.new(); bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	var bgs := StyleBoxFlat.new(); bgs.bg_color = Color(0.06, 0.04, 0.09, 0.94); bgs.border_color = C_GOLD; bgs.border_width_bottom = 6
	bgs.skew = Vector2(-0.06, 0)
	bg.add_theme_stylebox_override("panel", bgs)
	box.add_child(bg)
	speaker_tag = PanelContainer.new(); speaker_tag.position = Vector2(14, -26)
	var sts := StyleBoxFlat.new(); sts.bg_color = C_GOLD; sts.skew = Vector2(-0.2, 0); sts.content_margin_left = 16; sts.content_margin_right = 16
	speaker_tag.add_theme_stylebox_override("panel", sts)
	speaker_label = _label("", 30, Color.BLACK, display_font)
	speaker_tag.add_child(speaker_label)
	box.add_child(speaker_tag)
	text_label = RichTextLabel.new()
	text_label.bbcode_enabled = false
	text_label.set_anchors_preset(Control.PRESET_FULL_RECT)
	text_label.offset_left = 32; text_label.offset_top = 34; text_label.offset_right = -32; text_label.offset_bottom = -20
	text_label.add_theme_font_override("normal_font", body_font)
	text_label.add_theme_font_size_override("normal_font_size", 22)
	text_label.add_theme_color_override("default_color", C_INK)
	text_label.scroll_active = false
	text_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(text_label)
	hint = _label("▼", 20, C_GOLD)
	hint.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT); hint.position = Vector2(-44, -34)
	box.add_child(hint)
	name_row = HBoxContainer.new(); name_row.position = Vector2(32, 96)
	name_edit = LineEdit.new(); name_edit.custom_minimum_size = Vector2(320, 40); name_edit.max_length = 16
	name_edit.add_theme_font_size_override("font_size", 20)
	var ok := Button.new(); ok.name = "Ok"; ok.text = "Aceptar"; ok.add_theme_font_override("font", display_font); ok.add_theme_font_size_override("font_size", 20)
	name_row.add_child(name_edit); name_row.add_child(ok); name_row.visible = false
	box.add_child(name_row)
	box.visible = false
	root.add_child(box)

	choices_box = VBoxContainer.new()
	choices_box.set_anchors_preset(Control.PRESET_CENTER_RIGHT)
	choices_box.position = Vector2(-700, -170); choices_box.size = Vector2(620, 200)
	choices_box.add_theme_constant_override("separation", 10)
	root.add_child(choices_box)

	# Aviso de interacción, marcador y ayuda
	prompt_panel = PanelContainer.new()
	prompt_panel.add_theme_stylebox_override("panel", _panel(Color(0, 0, 0, 0.82), C_GOLD, 5))
	prompt_panel.anchor_left = 0.5; prompt_panel.anchor_right = 0.5
	prompt_panel.anchor_top = 1.0; prompt_panel.anchor_bottom = 1.0
	prompt_panel.offset_top = -86; prompt_panel.offset_bottom = -50
	prompt_panel.grow_horizontal = Control.GROW_DIRECTION_BOTH
	prompt_panel.grow_vertical = Control.GROW_DIRECTION_BEGIN
	prompt_label = _label("", 18)
	prompt_panel.add_child(prompt_label); prompt_panel.visible = false
	root.add_child(prompt_panel)
	marker_ctl = Control.new(); marker_ctl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var dia := ColorRect.new(); dia.color = C_GOLD; dia.size = Vector2(14, 14); dia.position = Vector2(-7, -40); dia.rotation = PI / 4; dia.pivot_offset = Vector2(7, 7)
	marker_ctl.add_child(dia)
	marker_label = _label("", 13, C_GOLD, display_font)
	marker_label.add_theme_constant_override("outline_size", 5); marker_label.add_theme_color_override("font_outline_color", Color.BLACK)
	marker_label.position = Vector2(-80, -22); marker_label.size = Vector2(160, 20); marker_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	marker_ctl.add_child(marker_label); marker_ctl.visible = false
	root.add_child(marker_ctl)
	help_label = _label("Tú mandas.  WASD o flechas para andar · Shift para correr · E o Espacio para interactuar", 15)
	help_label.set_anchors_preset(Control.PRESET_CENTER_TOP); help_label.position = Vector2(-330, 70)
	help_label.add_theme_constant_override("outline_size", 6); help_label.add_theme_color_override("font_outline_color", Color.BLACK)
	help_label.modulate.a = 0.0
	root.add_child(help_label)
	skip_label = _label("Pulsa Espacio para saltar el viaje", 16, C_INK)
	skip_label.set_anchors_preset(Control.PRESET_CENTER_BOTTOM); skip_label.position = Vector2(-140, -60); skip_label.visible = false
	root.add_child(skip_label)

	# Cartel de misión
	banner = Control.new(); banner.set_anchors_preset(Control.PRESET_FULL_RECT); banner.mouse_filter = Control.MOUSE_FILTER_IGNORE; banner.visible = false
	var band := ColorRect.new(); band.color = C_RED; band.set_anchors_preset(Control.PRESET_HCENTER_WIDE); band.offset_top = -90; band.offset_bottom = 90; band.offset_left = -200; band.offset_right = 200
	band.rotation = -0.1; band.pivot_offset = Vector2(900, 90); band.name = "Band"
	banner.add_child(band)
	var bk := _label("MISIÓN 1", 22, C_INK, display_font); bk.set_anchors_preset(Control.PRESET_CENTER); bk.position = Vector2(-70, -110); bk.name = "K"
	var bt := _label("EL PAN", 96, C_INK, display_font); bt.set_anchors_preset(Control.PRESET_CENTER); bt.position = Vector2(-170, -80); bt.name = "T"
	bt.add_theme_constant_override("outline_size", 12); bt.add_theme_color_override("font_outline_color", Color.BLACK)
	var bo := _label("Compra pan en la panadería Valero antes de las 21:00", 20, C_INK); bo.set_anchors_preset(Control.PRESET_CENTER); bo.position = Vector2(-250, 40); bo.name = "O"
	banner.add_child(bk); banner.add_child(bt); banner.add_child(bo)
	root.add_child(banner)

	# Móvil
	phone_panel = PanelContainer.new()
	var ps := StyleBoxFlat.new(); ps.bg_color = Color("#0d0d10"); ps.set_corner_radius_all(24); ps.border_color = Color("#2b2b30"); ps.set_border_width_all(4)
	ps.content_margin_left = 14; ps.content_margin_right = 14; ps.content_margin_top = 12; ps.content_margin_bottom = 14
	phone_panel.add_theme_stylebox_override("panel", ps)
	phone_panel.position = Vector2(60, 180); phone_panel.custom_minimum_size = Vector2(320, 300); phone_panel.rotation = -0.05
	var pv := VBoxContainer.new()
	phone_clock = _label("21:04", 12, Color(1, 1, 1, 0.7))
	pv.add_child(phone_clock)
	var grp := _label("Los del salón", 17); pv.add_child(grp)
	pv.add_child(_label("Aleix, Gabriel, Víctor, tú", 11, Color(1, 1, 1, 0.55)))
	phone_msgs = VBoxContainer.new(); phone_msgs.add_theme_constant_override("separation", 6)
	pv.add_child(phone_msgs)
	phone_panel.add_child(pv); phone_panel.visible = false
	root.add_child(phone_panel)

	# Objeto conseguido
	item_panel = VBoxContainer.new(); item_panel.set_anchors_preset(Control.PRESET_CENTER); item_panel.position = Vector2(-200, -200); item_panel.size = Vector2(400, 260)
	var ik := _label("OBJETO CONSEGUIDO", 18, Color.BLACK, display_font)
	var ikp := PanelContainer.new(); ikp.add_theme_stylebox_override("panel", _panel(C_GOLD)); ikp.add_child(ik)
	var ib := TextureRect.new(); ib.texture = load("res://assets/ui/bun.png") if ResourceLoader.exists("res://assets/ui/bun.png") else null
	ib.custom_minimum_size = Vector2(220, 170); ib.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; ib.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	var iname := _label("Panecillo marcado", 40, C_INK, display_font)
	iname.add_theme_constant_override("outline_size", 8); iname.add_theme_color_override("font_outline_color", Color.BLACK)
	item_panel.add_child(ikp); item_panel.add_child(ib); item_panel.add_child(iname)
	item_panel.visible = false
	root.add_child(item_panel)

	toast_box = VBoxContainer.new(); toast_box.position = Vector2(24, 80); root.add_child(toast_box)

	# Fundidos (por encima de todo salvo menús)
	fade = ColorRect.new(); fade.set_anchors_preset(Control.PRESET_FULL_RECT); fade.color = Color(0, 0, 0, 0); fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(fade)

	_build_pause()
	_build_log()


func _build_pause() -> void:
	pause_panel = PanelContainer.new()
	pause_panel.add_theme_stylebox_override("panel", _panel(Color(0.04, 0.03, 0.06, 0.95), C_GOLD, 6))
	pause_panel.set_anchors_preset(Control.PRESET_CENTER)
	pause_panel.position = Vector2(-200, -240); pause_panel.custom_minimum_size = Vector2(400, 480)
	var v := VBoxContainer.new(); v.add_theme_constant_override("separation", 12)
	v.add_child(_label("PAUSA", 44, C_GOLD, display_font))
	for pair in [["Continuar", "resume"], ["Velocidad del texto", "speed"], ["Avance automático: no", "auto"], ["Gráficos: " + ("altos" if GameState.high_quality else "bajos"), "quality"], ["Estilo PS2: " + ("sí" if GameState.ps2_style else "no"), "style"], ["Historial (H)", "log"], ["Reiniciar la demo", "restart"], ["Menú principal", "title"], ["Salir del juego", "quit"]]:
		var b := Button.new(); b.text = pair[0]; b.name = pair[1]
		b.add_theme_font_override("font", display_font); b.add_theme_font_size_override("font_size", 22)
		v.add_child(b)
	pause_panel.add_child(v); pause_panel.visible = false
	root.add_child(pause_panel)


func _build_log() -> void:
	log_panel = PanelContainer.new()
	log_panel.add_theme_stylebox_override("panel", _panel(Color(0.04, 0.03, 0.06, 0.96), C_GOLD, 6))
	log_panel.set_anchors_preset(Control.PRESET_FULL_RECT)
	log_panel.offset_left = 120; log_panel.offset_right = -120; log_panel.offset_top = 60; log_panel.offset_bottom = -60
	log_text = RichTextLabel.new(); log_text.bbcode_enabled = true; log_text.scroll_following = true
	log_text.add_theme_font_size_override("normal_font_size", 18); log_text.add_theme_font_size_override("bold_font_size", 18)
	log_panel.add_child(log_text); log_panel.visible = false
	root.add_child(log_panel)


# ---------------------------------------------------------------------------
# Diálogo
# ---------------------------------------------------------------------------
func attach(r: DialogueRunner) -> void:
	if runner and runner.line_started.is_connected(_on_line):
		runner.line_started.disconnect(_on_line)
		runner.finished.disconnect(_on_finished)
		runner.time_changed.disconnect(set_clock)
	runner = r
	runner.line_started.connect(_on_line)
	runner.finished.connect(_on_finished)
	runner.time_changed.connect(set_clock)


func is_talking() -> bool:
	return box.visible


func char_info(sp: String) -> Dictionary:
	return characters.get(sp, {"name": sp, "color": "#ffffff"})


func _on_line(node: Dictionary) -> void:
	var sp: String = node.get("speaker", "narrador")
	var info := char_info(sp)
	_speaker = sp
	box.visible = true
	var col := Color(info.get("color", "#ffffff"))
	var nm: String = info.get("name", "")
	speaker_label.text = nm.to_upper()
	speaker_tag.visible = nm != ""
	(speaker_tag.get_theme_stylebox("panel") as StyleBoxFlat).bg_color = col
	(box.get_child(0).get_theme_stylebox("panel") as StyleBoxFlat).border_color = col
	_show_portrait(sp, node.get("expression", "neutral"), info)
	_full = GameState.distort_text(GameState.format_text(node.get("text", "")))
	text_label.text = _full
	text_label.visible_characters = 0
	_shown = 0.0
	_typing = true
	_line_t = 0.0
	_auto_t = 0.0
	hint.visible = false
	for c in choices_box.get_children():
		c.queue_free()
	name_row.visible = false
	_waiting = "choice" if node.has("choices") else ("input" if node.has("input") else "advance")
	if node.get("text", "") != "" and node.get("text", "") != "...":
		history.append({"who": nm, "color": info.get("color", "#ffffff"), "text": _full})
	line_shown.emit(node)
	if text_speed >= 999:
		_finish_typing()


func _show_portrait(sp: String, expr: String, info: Dictionary) -> void:
	if not info.get("portrait", false):
		portrait.visible = false
		return
	var tex: Texture2D = null
	for ext in ["webp", "png"]:
		var p := "res://assets/portraits/%s_neutral.%s" % [sp, ext]
		if ResourceLoader.exists(p):
			tex = load(p); break
	if tex == null:
		portrait.visible = false
		return
	var changed := portrait.texture != tex or not portrait.visible
	portrait.texture = tex
	portrait.visible = true
	if not changed and not expr in ["contento", "sorprendido", "preocupado"]:
		return
	if _portrait_tw:
		_portrait_tw.kill()
	_portrait_tw = create_tween()
	if changed:
		portrait.modulate.a = 0.0; portrait.position = Vector2(30, 0)
		_portrait_tw.set_parallel(true)
		_portrait_tw.tween_property(portrait, "modulate:a", 1.0, 0.25)
		_portrait_tw.tween_property(portrait, "position:x", 0.0, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		_portrait_tw.set_parallel(false)
	# Una sola ilustración por personaje: la emoción se expresa con movimiento
	match expr:
		"contento":
			_portrait_tw.tween_property(portrait, "scale", Vector2(1.04, 0.97), 0.1)
			_portrait_tw.tween_property(portrait, "scale", Vector2.ONE, 0.25).set_trans(Tween.TRANS_BACK)
		"sorprendido":
			_portrait_tw.tween_property(portrait, "position:y", -26.0, 0.1)
			_portrait_tw.tween_property(portrait, "position:y", 0.0, 0.3).set_trans(Tween.TRANS_BOUNCE)
		"preocupado":
			for k in 3:
				_portrait_tw.tween_property(portrait, "rotation", 0.02, 0.06)
				_portrait_tw.tween_property(portrait, "rotation", -0.02, 0.06)
			_portrait_tw.tween_property(portrait, "rotation", 0.0, 0.06)


func _finish_typing() -> void:
	_typing = false
	text_label.visible_characters = -1
	if _waiting == "choice":
		_show_choices()
	elif _waiting == "input":
		name_row.visible = true
		name_edit.text = ""
		name_edit.grab_focus()
	elif _waiting == "advance":
		hint.visible = true


func _show_choices() -> void:
	for c in choices_box.get_children():
		c.queue_free()
	var list := runner.visible_choices()
	for i in list.size():
		var b := Button.new()
		b.text = "%d   %s" % [i + 1, GameState.distort_text(GameState.format_text(list[i].text), i)]
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.add_theme_font_override("font", body_font)
		b.add_theme_font_size_override("font_size", 20)
		var n := StyleBoxFlat.new(); n.bg_color = Color(0, 0, 0, 0.85); n.border_color = C_GOLD; n.border_width_left = 6; n.content_margin_left = 16; n.content_margin_top = 10; n.content_margin_bottom = 10; n.skew = Vector2(-0.08, 0)
		var h: StyleBoxFlat = n.duplicate(); h.bg_color = C_GOLD
		b.add_theme_stylebox_override("normal", n); b.add_theme_stylebox_override("hover", h); b.add_theme_stylebox_override("focus", h)
		b.add_theme_color_override("font_hover_color", Color.BLACK); b.add_theme_color_override("font_focus_color", Color.BLACK)
		b.pressed.connect(_choose.bind(i))
		b.mouse_entered.connect(func(): Sound.sfx("click", 0.5))
		choices_box.add_child(b)
		b.modulate.a = 0.0
		create_tween().tween_property(b, "modulate:a", 1.0, 0.2).set_delay(i * 0.06)
	if choices_box.get_child_count() > 0:
		(choices_box.get_child(0) as Button).grab_focus.call_deferred()


func _choose(i: int) -> void:
	if _waiting != "choice":
		return
	var list := runner.visible_choices()
	if i >= list.size():
		return
	Sound.sfx("select")
	history.append({"who": "→", "color": "#ffd36b", "text": GameState.format_text(list[i].text)})
	_waiting = "none"
	for c in choices_box.get_children():
		c.queue_free()
	runner.choose(i)


func _submit_name() -> void:
	if _waiting != "input":
		return
	_waiting = "none"
	name_row.visible = false
	Sound.sfx("select")
	runner.submit_input(name_edit.text)


func press() -> void:
	if not box.visible or _line_t < 0.18:
		return
	if _typing:
		_finish_typing()
	elif _waiting == "advance":
		_waiting = "none"
		Sound.sfx("click", 0.6)
		runner.advance()


func _on_finished(scene: String) -> void:
	hide_dialogue()
	dialogue_finished.emit(scene)


func hide_dialogue() -> void:
	box.visible = false
	portrait.visible = false
	for c in choices_box.get_children():
		c.queue_free()
	name_row.visible = false
	_waiting = "none"


func _process(dt: float) -> void:
	_line_t += dt
	if _typing and not get_tree().paused:
		var before := int(_shown)
		_shown += text_speed * dt
		var now := int(_shown)
		if now > before:
			text_label.visible_characters = now
			for i in range(before, now):
				if i < _full.length() and i % 2 == 0 and _full[i] != " ":
					_on_char(i)
		if _shown >= _full.length():
			_finish_typing()
	elif auto_mode and _waiting == "advance" and box.visible:
		_auto_t += dt
		if _auto_t > 1.2 + _full.length() * 0.035:
			press()


func _on_char(i: int) -> void:
	if _speaker == "ente":
		if i % 4 == 0:
			Sound.sfx("ente", 0.7)
		return
	var look: Dictionary = Person.LOOKS.get(_speaker, {})
	Sound.sfx("blip_%d" % look.get("blip", 0), 0.5 if look.is_empty() else 0.7, randf_range(0.95, 1.05))


func _unhandled_input(e: InputEvent) -> void:
	if e.is_action_pressed("menu"):
		toggle_pause(); return
	if get_tree().paused:
		return
	if e.is_action_pressed("log") and box.visible:
		_toggle_log(); return
	if log_panel.visible:
		if e.is_action_pressed("advance"):
			_toggle_log()
		return
	if not box.visible:
		return
	if _waiting == "choice":
		for k in 4:
			if e.is_action_pressed("choice_%d" % (k + 1)):
				_choose(k); return
		return
	if e.is_action_pressed("advance") or (e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT):
		press()


# ---------------------------------------------------------------------------
# HUD, objetivo, avisos
# ---------------------------------------------------------------------------
func set_hud(day: String, time: String, place: String) -> void:
	hud.visible = true
	hud_day.text = day
	hud_time.text = time
	hud_place.text = place.to_upper()


func set_clock(t: String) -> void:
	hud_time.text = t
	var m := int(GameState.flags.get("min", 0))
	var warn: bool = m >= 1254 and m < 1260 and not GameState.flags.get("tarde", false)
	(hud_time.get_parent() as PanelContainer).modulate = Color(1, 0.5, 0.45) if warn else Color.WHITE


func objective(text: String, done := false) -> void:
	objective_panel.visible = text != ""
	objective_label.text = ("✓ " if done else "◆ ") + text
	(objective_panel.get_theme_stylebox("panel") as StyleBoxFlat).border_color = Color("#6be08a") if done else C_RED


func show_explore(on: bool) -> void:
	if on and not _helped:
		_helped = true
		var tw := create_tween()
		tw.tween_property(help_label, "modulate:a", 1.0, 0.4)
		tw.tween_interval(7.0)
		tw.tween_property(help_label, "modulate:a", 0.0, 0.8)
	if not on:
		show_marker(false)


func show_prompt(text: String) -> void:
	prompt_panel.visible = text != ""
	prompt_label.text = "[E]  " + text
	prompt_panel.offset_left = 0; prompt_panel.offset_right = 0


func show_marker(on: bool, pos := Vector2.ZERO, text := "") -> void:
	marker_ctl.visible = on
	if on:
		marker_ctl.position = pos + Vector2(0, sin(Time.get_ticks_msec() / 180.0) * 4.0)
		marker_label.text = text.to_upper()


func mission_banner() -> void:
	banner.visible = true
	banner.modulate.a = 1.0
	Sound.sfx("mission")
	for n in ["K", "T", "O"]:
		var c: Control = banner.get_node(n)
		c.scale = Vector2(1.6, 1.6); c.modulate.a = 0.0
	var band: Control = banner.get_node("Band")
	band.scale = Vector2(0, 1)
	var tw := create_tween()
	tw.tween_property(band, "scale", Vector2.ONE, 0.35).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
	for n in ["K", "T", "O"]:
		var c: Control = banner.get_node(n)
		tw.tween_property(c, "modulate:a", 1.0, 0.05)
		tw.parallel().tween_property(c, "scale", Vector2.ONE, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_interval(2.2)
	tw.tween_property(banner, "modulate:a", 0.0, 0.5)
	tw.tween_callback(func():
		banner.visible = false
		objective(_banner_objective))


var _banner_objective := "Compra pan en la panadería Valero antes de las 21:00"


## Cartel de misión con otros textos (misiones 2 en adelante)
func mission_banner_text(kicker: String, title: String, obj: String) -> void:
	var labels := {"K": kicker, "T": title, "O": obj}
	for n in labels:
		var l := banner.get_node(n) as Label
		if l:
			l.text = labels[n]
	_banner_objective = obj
	mission_banner()


func phone(msgs: Array, clock_text: String) -> void:
	phone_clock.text = clock_text + "     5G ▮▮▮ 37%"
	phone_panel.visible = true
	phone_panel.modulate.a = 0.0
	create_tween().tween_property(phone_panel, "modulate:a", 1.0, 0.3)
	var delay := 0.35
	for m in msgs:
		get_tree().create_timer(delay).timeout.connect(_phone_msg.bind(m))
		delay += 0.75


func _phone_msg(m: Dictionary) -> void:
	if not phone_panel.visible:
		return
	var me: bool = m.get("who", "") == "adri"
	var info := char_info(m.get("who", ""))
	var p := PanelContainer.new()
	var s := StyleBoxFlat.new(); s.bg_color = Color("#2a6a4a") if me else Color("#1c1c22"); s.set_corner_radius_all(10)
	s.content_margin_left = 10; s.content_margin_right = 10; s.content_margin_top = 4; s.content_margin_bottom = 6
	p.add_theme_stylebox_override("panel", s)
	var v := VBoxContainer.new()
	if not me:
		v.add_child(_label(info.get("name", ""), 11, Color(info.get("color", "#ffffff"))))
	var l := _label(m.get("text", ""), 15); l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; l.custom_minimum_size = Vector2(250, 0)
	v.add_child(l); p.add_child(v)
	phone_msgs.add_child(p)
	while phone_msgs.get_child_count() > 6:
		phone_msgs.get_child(0).free()
	Sound.sfx("msg_me" if me else "msg")


func phone_off() -> void:
	phone_panel.visible = false
	for c in phone_msgs.get_children():
		c.queue_free()


func item_popup(item_name := "", tex: Texture2D = null) -> void:
	var nl := item_panel.get_node_or_null("Label") as Label
	if nl: nl.text = item_name if item_name != "" else "Panecillo marcado"
	var tr := item_panel.get_node_or_null("TextureRect") as TextureRect
	if tr:
		if not tr.has_meta("t0"): tr.set_meta("t0", tr.texture)
		tr.texture = tex if tex else tr.get_meta("t0")
	item_panel.visible = true
	item_panel.modulate.a = 0.0
	item_panel.scale = Vector2(0.6, 0.6)
	Sound.sfx("item")
	var tw := create_tween()
	tw.tween_property(item_panel, "modulate:a", 1.0, 0.2)
	tw.parallel().tween_property(item_panel, "scale", Vector2.ONE, 0.4).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_interval(2.2)
	tw.tween_property(item_panel, "modulate:a", 0.0, 0.4)
	tw.tween_callback(func(): item_panel.visible = false)


func _on_state_changed(path: String, _value, delta) -> void:
	if not (path.begins_with("stats.") or path.begins_with("relaciones.")) or path == "stats.puestada":
		return
	if typeof(delta) != TYPE_INT and typeof(delta) != TYPE_FLOAT or delta == 0:
		return
	var key := path.split(".")[1]
	var nm: String = char_info(key).get("name", key.capitalize()) if characters.has(key) else key.capitalize()
	var l := _label("%s %s%d" % [nm, "+" if delta > 0 else "", int(delta)], 16, Color("#6be08a") if delta > 0 else Color("#ff7a6a"), display_font)
	l.add_theme_constant_override("outline_size", 6); l.add_theme_color_override("font_outline_color", Color.BLACK)
	toast_box.add_child(l)
	var tw := create_tween()
	tw.tween_interval(2.0)
	tw.tween_property(l, "modulate:a", 0.0, 0.6)
	tw.tween_callback(l.queue_free)


# ---------------------------------------------------------------------------
# Fundidos, pausa e historial
# ---------------------------------------------------------------------------
func flash_set(c: Color, a: float) -> void:
	fade.color = Color(c.r, c.g, c.b, a)


func fade_to(c: Color, a: float, d: float) -> Tween:
	fade.color = Color(c.r, c.g, c.b, fade.color.a)
	var tw := create_tween()
	tw.tween_property(fade, "color:a", a, d)
	return tw


func toggle_pause() -> void:
	if log_panel.visible:
		_toggle_log(); return
	var p := not get_tree().paused
	get_tree().paused = p
	pause_panel.visible = p
	Sound.sfx("click")
	if p:
		(pause_panel.get_child(0).get_child(1) as Button).grab_focus()


func _on_pause_button(id: String, b: Button) -> void:
	Sound.sfx("select")
	match id:
		"resume":
			toggle_pause()
		"speed":
			text_speed = {22.0: 45.0, 45.0: 90.0, 90.0: 999.0, 999.0: 22.0}.get(text_speed, 45.0)
			b.text = "Velocidad del texto: %s" % {22.0: "lenta", 45.0: "normal", 90.0: "rápida", 999.0: "instantánea"}[text_speed]
		"auto":
			auto_mode = not auto_mode
			b.text = "Avance automático: %s" % ("sí" if auto_mode else "no")
		"quality":
			GameState.set_high_quality(not GameState.high_quality)
			b.text = "Gráficos: %s" % ("altos" if GameState.high_quality else "bajos")
		"style":
			GameState.set_ps2_style(not GameState.ps2_style)
			b.text = "Estilo PS2: %s" % ("sí" if GameState.ps2_style else "no")
		"log":
			toggle_pause(); _toggle_log()
		"restart":
			toggle_pause(); get_parent().new_game()
		"title":
			toggle_pause(); get_parent().go_to("title")
		"quit":
			get_tree().quit()


func _toggle_log() -> void:
	log_panel.visible = not log_panel.visible
	if log_panel.visible:
		var s := ""
		for h in history:
			if h.who == "→":
				s += "[color=#ffd36b][b]Tú elegiste:[/b] %s[/color]\n\n" % h.text
			else:
				s += "[color=%s][b]%s[/b][/color]\n%s\n\n" % [h.color, h.who if h.who != "" else "—", h.text]
		log_text.text = s if s != "" else "Aún no hay nada que recordar."


func reset_scene_ui() -> void:
	hide_dialogue()
	show_prompt("")
	show_marker(false)
	phone_off()
	banner.visible = false
	item_panel.visible = false
	skip_label.visible = false
	set_clock(hud_time.text)

class_name MenuSystem
extends Control
## Sistema de menús de Viernes McKenna (según "Menús del juego" del Drive).
##
##  1. Menú de inicio 1 (fuera): ojo psicodélico a la izquierda, título a la
##     derecha con la beta debajo, fondo psicodélico tranquilo sin centro que
##     cambia de paleta cada 7 s. A los 12 s sale «Pulsa cualquier tecla».
##     Cualquier tecla: el ojo parpadea y pasamos al menú 2.
##  2. Menú de inicio 2: cielo estrellado (como al abrir los ojos tumbado en el
##     monte), árboles que se mecen y suenan, hojas, nubes, todo respira a
##     60 bpm. Título arriba al 50 %. Cinco botones de solo texto con su color:
##     Nueva partida, Continuar, Opciones, Info de mierda, Salir. El cielo coge
##     un toque del color del botón elegido.
##     2.1 Nueva partida · 2.2 Continuar (miras tus manos: izquierda continuar
##     rápido, derecha cargar datos) · 2.3 Opciones (cierras los ojos; fondo
##     psicodélico en grises distinto en cada apartado, latido al cambiar)
##     · 2.4 Info de mierda (5 veces: una voz; 20 veces: se cierra el juego)
##     · 2.5 Salir (zoom al cielo rojizo que late a 180 bpm; dos estrellas:
##     Volver arriba y Salir abajo).
## Controles: WASD/flechas para moverse, Espacio/Enter/X aceptar, C atrás.
## En los submenús sale abajo a la izquierda la ayuda «Aceptar [X] Rechazar [C]».

signal new_game_pressed
signal continue_pressed(slot: String)
signal quit_pressed

const BETA := 7    # betas: v0.1, 0.2, 0.3, 0.4, 0.5 (web) · 0.6 (Godot) · esta
const MAIN := ["Nueva partida", "Continuar", "Opciones", "Info de mierda", "Salir"]
const MAIN_COL := [Color("#8fd0ff"), Color("#2b56c8"), Color("#2fae95"), Color("#7a5ad8"), Color("#7e1424")]
const CATS := ["Gráficos", "Audio", "Juego", "Controles", "Guardar y salir"]

static var intro_seen := false
static var info_count := 0

var state := "intro"
var sel := 0
var cat := -1
var row := -1
var t := 0.0
var busy := false
var rebinding := ""

var f_title: Font
var f_body: Font
var f_ui: Font

var bg_psy: ColorRect
var m_psy: ShaderMaterial
var eye: ColorRect
var m_eye: ShaderMaterial
var title1: Label
var beta: Label
var press: Label
var bg_sky: ColorRect
var m_sky: ShaderMaterial
var title2: Label
var main_box: VBoxContainer
var main_labels: Array[Label] = []
var leaves: LeafLayer
var hands: Hands
var load_box: VBoxContainer
var bg_opt: ColorRect
var m_opt: ShaderMaterial
var cat_box: VBoxContainer
var cat_labels: Array[Label] = []
var rows_box: VBoxContainer
var rows_panel: PanelContainer
var rows: Array = []
var row_labels: Array = []
var quit_layer: Control
var star_top: Star
var star_bot: Star
var hint: HBoxContainer
var sub: Label
var black: ColorRect
var _pal := 0
var _pal_t := 0.0
var _rustle_t := 4.0
var _rustle: AudioStreamWAV
var _slots: Array = []


# ---------------------------------------------------------------------------
# Construcción
# ---------------------------------------------------------------------------
static func build() -> MenuSystem:
	var m := MenuSystem.new()
	m.name = "MenuSystem"
	return m


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	f_title = _font("res://assets/fonts/Cinzel.ttf", ["Cinzel", "Trajan Pro", "Times New Roman", "Serif"], 700)
	f_body = _font("res://assets/fonts/CormorantGaramond.ttf", ["Cormorant Garamond", "Garamond", "Georgia", "Serif"], 600)
	f_ui = _font("", ["Segoe UI", "Arial", "Sans-Serif"], 500)
	_build_intro()
	_build_main()
	_build_continue()
	_build_options()
	_build_quit()
	_build_overlay()
	_rustle = _make_rustle()
	if intro_seen:
		_show_main(true)
	else:
		_show_intro()


func _font(path: String, names: Array, weight: int) -> Font:
	if path != "" and ResourceLoader.exists(path):
		var ff: FontFile = load(path)
		var fv := FontVariation.new()
		fv.base_font = ff
		fv.variation_opentype = {"wght": weight}
		return fv
	var sf := SystemFont.new()
	sf.font_names = PackedStringArray(names)
	sf.font_weight = weight
	return sf


func _rect(shader_path: String) -> ColorRect:
	var r := ColorRect.new()
	r.set_anchors_preset(Control.PRESET_FULL_RECT)
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if shader_path != "":
		var m := ShaderMaterial.new()
		m.shader = load(shader_path)
		r.material = m
	add_child(r)
	return r


func _label(text: String, font: Font, size: int, col := Color.WHITE, parent: Node = null) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_override("font", font)
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", col)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	(parent if parent else self).add_child(l)
	return l


func _build_intro() -> void:
	bg_psy = _rect("res://shaders/menu/psy_calm.gdshader")
	m_psy = bg_psy.material
	eye = ColorRect.new()
	eye.mouse_filter = Control.MOUSE_FILTER_IGNORE
	m_eye = ShaderMaterial.new()
	m_eye.shader = load("res://shaders/menu/eye.gdshader")
	eye.material = m_eye
	add_child(eye)
	title1 = _label("VIERNES\nMCKENNA", f_title, 104, Color("#f4efe6"))
	title1.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	title1.add_theme_constant_override("line_spacing", -18)
	title1.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.55))
	title1.add_theme_constant_override("shadow_offset_x", 0)
	title1.add_theme_constant_override("shadow_offset_y", 6)
	title1.add_theme_constant_override("shadow_outline_size", 18)
	beta = _label("beta %d" % BETA, f_body, 26, Color(1, 1, 1, 0.75))
	beta.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	press = _label("Pulsa cualquier tecla para empezar", f_body, 24, Color(1, 1, 1, 0.0))


func _build_main() -> void:
	bg_sky = _rect("res://shaders/menu/sky.gdshader")
	m_sky = bg_sky.material
	for kv in [["tint", Color("#8fd0ff")], ["tint_k", 0.5], ["zoom", 1.0], ["beat", 0.0], ["red", 0.0], ["open", 1.0], ["look", Vector2.ZERO]]:
		m_sky.set_shader_parameter(kv[0], kv[1])
	leaves = LeafLayer.new()
	leaves.set_anchors_preset(Control.PRESET_FULL_RECT)
	leaves.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(leaves)
	title2 = _label("VIERNES MCKENNA", f_title, 52, Color("#f4efe6"))
	title2.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title2.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.6))
	title2.add_theme_constant_override("shadow_outline_size", 14)
	main_box = VBoxContainer.new()
	main_box.add_theme_constant_override("separation", 6)
	main_box.alignment = BoxContainer.ALIGNMENT_CENTER
	main_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(main_box)
	for i in MAIN.size():
		var l := _label(MAIN[i], f_body, 44, Color.WHITE, main_box)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.7))
		l.add_theme_constant_override("shadow_outline_size", 10)
		l.pivot_offset = Vector2(200, 30)
		main_labels.append(l)


func _build_continue() -> void:
	hands = Hands.new()
	hands.set_anchors_preset(Control.PRESET_FULL_RECT)
	hands.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hands.font = f_body
	add_child(hands)
	load_box = VBoxContainer.new()
	load_box.add_theme_constant_override("separation", 8)
	load_box.visible = false
	add_child(load_box)


func _build_options() -> void:
	bg_opt = _rect("res://shaders/menu/options_bg.gdshader")
	m_opt = bg_opt.material
	for kv in [["mode_a", 0.0], ["mode_b", 0.0], ["k", 0.0], ["beat", 0.0]]:
		m_opt.set_shader_parameter(kv[0], kv[1])
	bg_opt.visible = false
	cat_box = VBoxContainer.new()
	cat_box.add_theme_constant_override("separation", 14)
	cat_box.visible = false
	add_child(cat_box)
	var rb := ShaderMaterial.new()
	rb.shader = load("res://shaders/menu/rainbow_text.gdshader")
	for i in CATS.size():
		var l := _label(CATS[i], f_title, 40, Color.WHITE, cat_box)
		l.material = rb
		l.pivot_offset = Vector2(0, 26)
		cat_labels.append(l)
	rows_panel = PanelContainer.new()
	var rp := StyleBoxFlat.new()
	rp.bg_color = Color(0, 0, 0, 0.55)
	rp.set_corner_radius_all(10)
	rp.content_margin_left = 26; rp.content_margin_right = 26; rp.content_margin_top = 18; rp.content_margin_bottom = 18
	rows_panel.add_theme_stylebox_override("panel", rp)
	rows_panel.visible = false
	add_child(rows_panel)
	rows_box = VBoxContainer.new()
	rows_box.add_theme_constant_override("separation", 6)
	rows_box.visible = false
	rows_panel.add_child(rows_box)


func _build_quit() -> void:
	quit_layer = Control.new()
	quit_layer.set_anchors_preset(Control.PRESET_FULL_RECT)
	quit_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	quit_layer.visible = false
	add_child(quit_layer)
	star_top = Star.new(); star_top.text = "Volver"; star_top.font = f_title
	star_bot = Star.new(); star_bot.text = "Salir"; star_bot.font = f_title
	for s in [star_top, star_bot]:
		s.mouse_filter = Control.MOUSE_FILTER_IGNORE
		quit_layer.add_child(s)


func _build_overlay() -> void:
	hint = HBoxContainer.new()
	hint.add_theme_constant_override("separation", 8)
	hint.modulate.a = 0.0
	add_child(hint)
	_hint_part("Aceptar:", "X")
	var sp := Control.new(); sp.custom_minimum_size = Vector2(14, 0); hint.add_child(sp)
	_hint_part("Rechazar:", "C")
	sub = _label("", f_body, 24, Color(1, 1, 1, 0.92))
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sub.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.8))
	sub.add_theme_constant_override("shadow_outline_size", 8)
	black = _rect("")
	black.color = Color.BLACK


func _hint_part(txt: String, key: String) -> void:
	_label(txt, f_ui, 15, Color(1, 1, 1, 0.75), hint).size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var cap := PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.95, 0.95, 0.92, 0.9)
	sb.set_corner_radius_all(5)
	sb.border_color = Color(0.55, 0.55, 0.55)
	sb.border_width_bottom = 3
	sb.content_margin_left = 7; sb.content_margin_right = 7; sb.content_margin_top = 1; sb.content_margin_bottom = 2
	cap.add_theme_stylebox_override("panel", sb)
	var l := _label(key, f_ui, 14, Color("#222222"), cap)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint.add_child(cap)


# ---------------------------------------------------------------------------
# Diseño (posiciones según el tamaño de la ventana)
# ---------------------------------------------------------------------------
func _layout() -> void:
	var s := get_viewport_rect().size
	position = Vector2.ZERO
	size = s
	for r in [bg_psy, bg_sky, bg_opt, black, leaves, hands, quit_layer]:
		r.position = Vector2.ZERO
		r.size = s
	var asp := s.x / maxf(s.y, 1.0)
	for m in [m_psy, m_sky, m_opt]:
		m.set_shader_parameter("aspect", asp)
	var es := minf(s.y * 0.95, s.x * 0.55)
	eye.size = Vector2(es, es * 0.75)
	eye.position = Vector2(s.x * 0.04, s.y * 0.5 - eye.size.y * 0.5)
	title1.size = Vector2(s.x * 0.5, 260)
	title1.position = Vector2(s.x * 0.46, s.y * 0.5 - 150)
	beta.size = Vector2(s.x * 0.5, 40)
	beta.position = Vector2(s.x * 0.46, s.y * 0.5 + 105)
	press.position = Vector2(34, s.y - 58)
	title2.size = Vector2(s.x, 80)
	title2.position = Vector2(0, s.y * 0.08)
	main_box.size = Vector2(400, 360)
	main_box.position = Vector2(s.x * 0.5 - 200, s.y * 0.5 - 140)
	cat_box.position = Vector2(s.x * 0.08, s.y * 0.5 - 170)
	rows_panel.position = Vector2(s.x * 0.42, s.y * 0.13)
	rows_panel.size = Vector2(s.x * 0.52, 0)
	rows_panel.visible = rows_box.visible and cat >= 0
	load_box.position = Vector2(s.x * 0.5 - 300, s.y * 0.22)
	load_box.size = Vector2(600, 0)
	star_top.position = Vector2(s.x * 0.5, s.y * 0.3)
	star_bot.position = Vector2(s.x * 0.5, s.y * 0.72)
	hint.position = Vector2(26, s.y - 44)
	sub.size = Vector2(s.x, 40)
	sub.position = Vector2(0, s.y - 96)


# ---------------------------------------------------------------------------
# Estados
# ---------------------------------------------------------------------------
func _show_intro() -> void:
	state = "intro"
	t = 0.0
	for n in [bg_sky, title2, main_box, leaves, hands]:
		n.visible = false
	for n in [bg_psy, eye, title1, beta, press]:
		n.visible = true
	black.color.a = 1.0
	create_tween().tween_property(black, "color:a", 0.0, 1.6)
	Sound.play("title")


func _show_main(first_time := false) -> void:
	intro_seen = true
	state = "main"
	for n in [bg_psy, eye, title1, beta, press, bg_opt, cat_box, rows_box, quit_layer, load_box]:
		n.visible = false
	for n in [bg_sky, title2, main_box, leaves, hands]:
		n.visible = true
	hands.rise = 0.0
	m_sky.set_shader_parameter("zoom", 1.0)
	m_sky.set_shader_parameter("beat", 0.0)
	m_sky.set_shader_parameter("red", 0.0)
	m_sky.set_shader_parameter("look", Vector2.ZERO)
	_hint(false)
	sel = 1 if has_save() else 0
	_paint_main(true)
	if first_time:
		black.color.a = 1.0
		m_sky.set_shader_parameter("open", 0.0)
		var tw := create_tween()
		tw.tween_property(black, "color:a", 0.0, 0.5)
		tw.parallel().tween_method(func(k): m_sky.set_shader_parameter("open", k), 0.0, 1.0, 1.8).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
		Sound.play("title")


func _paint_main(instant := false) -> void:
	var c: Color = MAIN_COL[sel]
	var pale := c.lerp(Color.WHITE, 0.86)
	for i in main_labels.size():
		var l := main_labels[i]
		l.add_theme_color_override("font_color", c.lightened(0.15) if i == sel else pale)
		var sc := Vector2.ONE * (1.12 if i == sel else 1.0)
		l.pivot_offset = l.size * 0.5
		if instant:
			l.scale = sc
		else:
			create_tween().tween_property(l, "scale", sc, 0.18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	var from: Color = m_sky.get_shader_parameter("tint")
	if instant:
		m_sky.set_shader_parameter("tint", c)
	else:
		create_tween().tween_method(func(k): m_sky.set_shader_parameter("tint", from.lerp(c, k)), 0.0, 1.0, 0.9)
	m_sky.set_shader_parameter("tint_k", 0.5)


func _hint(on: bool) -> void:
	create_tween().tween_property(hint, "modulate:a", 1.0 if on else 0.0, 0.3)


func _say(txt: String, secs := 3.5) -> void:
	sub.text = txt
	sub.modulate.a = 1.0
	var tw := create_tween()
	tw.tween_interval(secs)
	tw.tween_property(sub, "modulate:a", 0.0, 0.6)


# ---------------------------------------------------------------------------
# Entrada
# ---------------------------------------------------------------------------
func _input(e: InputEvent) -> void:
	if not visible or not is_inside_tree():
		return
	if rebinding != "":
		if e is InputEventKey and e.pressed and not e.echo:
			if e.physical_keycode != KEY_C:
				Settings.rebind(rebinding, e.physical_keycode)
				Sound.sfx("select")
			rebinding = ""
			_fill_rows()
			get_viewport().set_input_as_handled()
		return
	# Ratón: pasar por encima selecciona; clic izquierdo acepta SOLO si está
	# encima de una opción (antes aceptaba lo marcado aunque clicaras otra cosa);
	# clic derecho = rechazar; la rueda = arriba/abajo
	if e is InputEventMouseMotion:
		if not busy and state != "intro":
			_hover(e.position)
		return
	if e is InputEventMouseButton:
		if not e.pressed:
			return
		get_viewport().set_input_as_handled()
		if busy:
			return
		if state == "intro":
			_intro_to_main()
		elif e.button_index == MOUSE_BUTTON_LEFT:
			if _hover(e.position):
				_click(e.position)
		elif e.button_index == MOUSE_BUTTON_RIGHT:
			_back()
		elif e.button_index == MOUSE_BUTTON_WHEEL_UP:
			_move(Vector2i(0, -1))
		elif e.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			_move(Vector2i(0, 1))
		return
	var pressed: bool = (e is InputEventKey and e.pressed and not e.echo) or (e is InputEventJoypadButton and e.pressed)
	if not pressed:
		return
	get_viewport().set_input_as_handled()
	if busy:
		return
	if state == "intro":
		_intro_to_main()
		return
	var d := _dir(e)
	if _is_accept(e):
		_accept()
	elif _is_back(e):
		_back()
	elif d != Vector2i.ZERO:
		_move(d)


## Selecciona lo que hay bajo el ratón. Devuelve true si hay una opción debajo
func _hover(p: Vector2) -> bool:
	match state:
		"main":
			for i in main_labels.size():
				if main_labels[i].get_global_rect().grow(8).has_point(p):
					if sel != i:
						sel = i
						Sound.sfx("click", 0.6)
						_paint_main()
					return true
		"cont":
			var vs := get_viewport_rect().size
			if p.y > vs.y * 0.3:
				var want := 0 if p.x < vs.x * 0.5 else 1
				if hands.target_sel != want:
					_move(Vector2i(-1 if want == 0 else 1, 0))
				return true
		"load":
			var labels := load_box.get_children().slice(1)
			for i in mini(labels.size(), _slots.size()):
				if (labels[i] as Control).get_global_rect().grow(6).has_point(p):
					if row != i:
						row = i
						Sound.sfx("click", 0.6)
						_paint_load()
					return true
		"opts", "rows":
			for i in cat_labels.size():
				if cat_labels[i].get_global_rect().grow(8).has_point(p):
					if state == "rows":
						state = "opts"
						row = -1
						_paint_rows()
					if cat != i:
						_select_cat(i)
					return true
			for i in row_labels.size():
				var rr: Rect2 = (row_labels[i][0] as Control).get_global_rect().merge((row_labels[i][1] as Control).get_global_rect()).grow(4)
				if rr.has_point(p):
					if state != "rows" or row != i:
						state = "rows"
						row = i
						Sound.sfx("click", 0.5)
						_paint_rows()
					return true
		"quit":
			for i in 2:
				var st: Control = star_top if i == 0 else star_bot
				if st.get_global_transform().origin.distance_to(p) < 110.0:
					if sel != i:
						_move(Vector2i(0, -1 if i == 0 else 1))
					return true
	return false


## Clic sobre una opción: en las filas de opciones, los deslizadores bajan o
## suben según si clicas a la izquierda o a la derecha del valor
func _click(p: Vector2) -> void:
	if state == "rows" and row >= 0 and row < rows.size() and rows[row].t == "slider":
		var v: Control = row_labels[row][1]
		_change_row(-1 if p.x < v.get_global_rect().get_center().x else 1)
		return
	_accept()


func _dir(e: InputEvent) -> Vector2i:
	if e is InputEventKey:
		match e.physical_keycode:
			KEY_W, KEY_UP: return Vector2i(0, -1)
			KEY_S, KEY_DOWN: return Vector2i(0, 1)
			KEY_A, KEY_LEFT: return Vector2i(-1, 0)
			KEY_D, KEY_RIGHT: return Vector2i(1, 0)
	if e is InputEventJoypadButton:
		match e.button_index:
			JOY_BUTTON_DPAD_UP: return Vector2i(0, -1)
			JOY_BUTTON_DPAD_DOWN: return Vector2i(0, 1)
			JOY_BUTTON_DPAD_LEFT: return Vector2i(-1, 0)
			JOY_BUTTON_DPAD_RIGHT: return Vector2i(1, 0)
	return Vector2i.ZERO


func _is_accept(e: InputEvent) -> bool:
	if e is InputEventKey:
		return e.physical_keycode in [KEY_SPACE, KEY_ENTER, KEY_KP_ENTER, KEY_X]
	if e is InputEventJoypadButton:
		return e.button_index == JOY_BUTTON_A
	if e is InputEventMouseButton:
		return e.button_index == MOUSE_BUTTON_LEFT
	return false


func _is_back(e: InputEvent) -> bool:
	if e is InputEventKey:
		return e.physical_keycode in [KEY_C, KEY_ESCAPE]
	if e is InputEventJoypadButton:
		return e.button_index == JOY_BUTTON_B
	if e is InputEventMouseButton:
		return e.button_index == MOUSE_BUTTON_RIGHT
	return false


func _move(d: Vector2i) -> void:
	match state:
		"main":
			if d.y != 0:
				sel = posmod(sel + d.y, MAIN.size())
				Sound.sfx("click", 0.6)
				_paint_main()
		"cont":
			if d.x != 0:
				hands.target_sel = 0 if d.x < 0 else 1
				Sound.sfx("click", 0.6)
				var lx := -0.04 if d.x < 0 else 0.04
				create_tween().tween_method(func(v): m_sky.set_shader_parameter("look", v), m_sky.get_shader_parameter("look"), Vector2(lx, 0.16), 0.5).set_trans(Tween.TRANS_SINE)
		"load":
			if d.y != 0 and _slots.size() > 0:
				row = clampi(row + d.y, 0, _slots.size() - 1) if row >= 0 else (0 if d.y > 0 else _slots.size() - 1)
				Sound.sfx("click", 0.6)
				_paint_load()
		"opts":
			if d.y != 0:
				var nc := posmod(cat + d.y, CATS.size()) if cat >= 0 else (0 if d.y > 0 else CATS.size() - 1)
				_select_cat(nc)
		"rows":
			if d.y != 0:
				row = clampi(row + d.y, 0, rows.size() - 1)
				Sound.sfx("click", 0.5)
				_paint_rows()
			elif d.x != 0:
				_change_row(d.x)
		"quit":
			if d.y != 0:
				star_top.target = 1.35 if d.y < 0 else 0.7
				star_bot.target = 0.7 if d.y < 0 else 1.35
				sel = 0 if d.y < 0 else 1
				Sound.sfx("click", 0.6)


func _accept() -> void:
	match state:
		"main":
			Sound.sfx("select")
			match sel:
				0: _new_game()
				1: _open_continue()
				2: _open_options()
				3: _info()
				4: _open_quit()
		"cont":
			if hands.target_sel < 0:
				_move(Vector2i(-1, 0))   # sin nada marcado, aceptar marca la primera opción
			elif hands.target_sel == 0:
				if has_save():
					Sound.sfx("select")
					_go(func(): continue_pressed.emit("auto"))
				else:
					Sound.sfx("buzz", 0.5)
					_say("Todavía no hay ninguna partida guardada.")
			elif hands.target_sel == 1:
				Sound.sfx("select")
				_open_load()
		"load":
			if row >= 0 and row < _slots.size():
				Sound.sfx("select")
				var path: String = _slots[row].path
				_go(func(): continue_pressed.emit(path))
		"opts":
			if cat < 0:
				_select_cat(0)
				return
			Sound.sfx("select")
			if cat == 4:
				Settings.save_cfg()
				_say("Ajustes guardados.", 1.5)
				_close_options()
			else:
				state = "rows"
				row = 0
				_paint_rows()
		"rows":
			_activate_row()
		"quit":
			if sel < 0:
				_move(Vector2i(0, -1))
			elif sel == 0:
				_close_quit()
			elif sel == 1:
				Sound.sfx("whoosh")
				busy = true
				create_tween().tween_property(black, "color:a", 1.0, 0.6).finished.connect(func(): quit_pressed.emit())


func _back() -> void:
	Sound.sfx("click", 0.5)
	match state:
		"cont": _close_continue()
		"load":
			load_box.visible = false
			state = "cont"
			hands.visible = true
		"opts":
			# rechazar: se descartan los cambios no guardados
			Settings.load_cfg()
			Settings.apply_all()
			_close_options()
		"rows":
			state = "opts"
			row = -1
			_paint_rows()
		"quit": _close_quit()


# ---------------------------------------------------------------------------
# Transiciones
# ---------------------------------------------------------------------------
func _intro_to_main() -> void:
	busy = true
	Sound.sfx("shimmer", 0.8)
	var tw := create_tween()
	tw.tween_method(func(k): m_eye.set_shader_parameter("blink", k), 0.0, 1.0, 0.14)
	tw.tween_method(func(k): m_eye.set_shader_parameter("blink", k), 1.0, 0.0, 0.18)
	tw.tween_interval(0.25)
	tw.tween_method(func(k): m_eye.set_shader_parameter("blink", k), 0.0, 1.0, 0.35)
	tw.parallel().tween_property(black, "color:a", 1.0, 0.6)
	tw.tween_callback(func():
		_show_main(true)
		busy = false)


func _go(f: Callable) -> void:
	busy = true
	var tw := create_tween()
	tw.tween_property(black, "color:a", 1.0, 0.8)
	tw.tween_callback(f)


func _new_game() -> void:
	busy = true
	var tw := create_tween()
	tw.tween_method(func(k): m_sky.set_shader_parameter("zoom", k), 1.0, 2.5, 1.3).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_IN)
	tw.parallel().tween_property(title2, "modulate:a", 0.0, 0.5)
	tw.parallel().tween_property(main_box, "modulate:a", 0.0, 0.5)
	tw.parallel().tween_property(black, "color:a", 1.0, 1.3).set_delay(0.2)
	tw.tween_callback(func(): new_game_pressed.emit())


func _open_continue() -> void:
	state = "cont"
	hands.target_sel = -1
	hands.labels = ["Continuar rápido", "Cargar partida"]
	hands.has_save = has_save()
	_hint(true)
	var tw := create_tween().set_parallel(true)
	tw.tween_property(title2, "modulate:a", 0.0, 0.4)
	tw.tween_property(main_box, "modulate:a", 0.0, 0.4)
	tw.tween_property(hands, "rise", 1.0, 0.9).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tw.tween_method(func(v): m_sky.set_shader_parameter("look", v), Vector2.ZERO, Vector2(0, 0.16), 0.9).set_trans(Tween.TRANS_SINE)


func _close_continue() -> void:
	state = "main"
	_hint(false)
	var tw := create_tween().set_parallel(true)
	tw.tween_property(title2, "modulate:a", 1.0, 0.5)
	tw.tween_property(main_box, "modulate:a", 1.0, 0.5)
	tw.tween_property(hands, "rise", 0.0, 0.6).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	tw.tween_method(func(v): m_sky.set_shader_parameter("look", v), m_sky.get_shader_parameter("look"), Vector2.ZERO, 0.7).set_trans(Tween.TRANS_SINE)


func _open_load() -> void:
	state = "load"
	row = -1
	_slots = list_saves()
	for c in load_box.get_children():
		c.queue_free()
	var head := _label("Cargar partida", f_title, 34, Color("#f4efe6"), load_box)
	head.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	if _slots.is_empty():
		_label("No hay partidas guardadas todavía.", f_body, 26, Color(1, 1, 1, 0.7), load_box).horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	for s in _slots:
		var l := _label(s.title, f_body, 28, Color(1, 1, 1, 0.8), load_box)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	load_box.visible = true
	hands.visible = false
	_paint_load()


func _paint_load() -> void:
	var labels := load_box.get_children().slice(1)
	for i in labels.size():
		if labels[i] is Label and i < _slots.size():
			(labels[i] as Label).add_theme_color_override("font_color", Color("#2b56c8").lightened(0.35) if i == row else Color(1, 1, 1, 0.75))


func _open_options() -> void:
	busy = true
	# cerrar los ojos: todo a negro y, en menos de un segundo, las opciones
	var tw := create_tween()
	tw.tween_property(black, "color:a", 1.0, 0.3)
	tw.tween_callback(func():
		state = "opts"
		cat = -1
		row = -1
		for n in [bg_sky, title2, main_box, leaves, hands]:
			n.visible = false
		bg_opt.visible = true
		cat_box.visible = true
		rows_box.visible = true
		for l in cat_labels:
			l.scale = Vector2.ONE
		m_opt.set_shader_parameter("mode_a", 0.0)
		m_opt.set_shader_parameter("mode_b", 0.0)
		_fill_rows()
		_hint(true))
	tw.tween_interval(0.35)
	tw.tween_property(black, "color:a", 0.0, 0.5)
	tw.tween_callback(func(): busy = false)


func _close_options() -> void:
	busy = true
	var tw := create_tween()
	tw.tween_property(black, "color:a", 1.0, 0.3)
	tw.tween_callback(func():
		bg_opt.visible = false
		cat_box.visible = false
		rows_box.visible = false
		_show_main(false)
		title2.modulate.a = 1.0
		main_box.modulate.a = 1.0
		sel = 2
		_paint_main(true))
	tw.tween_property(black, "color:a", 0.0, 0.6)
	tw.tween_callback(func(): busy = false)


func _select_cat(nc: int) -> void:
	var prev := cat
	cat = nc
	Sound.sfx("impact", 0.35, 1.6)
	# latido en todo el fondo al cambiar de opción
	var tw := create_tween()
	tw.tween_method(func(k): m_opt.set_shader_parameter("beat", k), 1.0, 0.0, 0.45).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
	# el dibujo de fondo pasa al del apartado
	var cur_a: float = m_opt.get_shader_parameter("mode_a")
	var cur_b: float = m_opt.get_shader_parameter("mode_b")
	var cur_k: float = m_opt.get_shader_parameter("k")
	m_opt.set_shader_parameter("mode_a", cur_b if cur_k > 0.5 else cur_a)
	m_opt.set_shader_parameter("mode_b", float(nc + 1))
	m_opt.set_shader_parameter("k", 0.0)
	create_tween().tween_method(func(k): m_opt.set_shader_parameter("k", k), 0.0, 1.0, 0.9).set_trans(Tween.TRANS_SINE)
	for i in cat_labels.size():
		var l := cat_labels[i]
		l.pivot_offset = Vector2(0, l.size.y * 0.5)
		create_tween().tween_property(l, "scale", Vector2.ONE * (1.28 if i == cat else 1.0), 0.2).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	if prev != nc:
		_fill_rows()


func _open_quit() -> void:
	state = "quit"
	sel = -1
	star_top.target = 1.0
	star_bot.target = 1.0
	quit_layer.visible = true
	quit_layer.modulate.a = 0.0
	_hint(true)
	var tw := create_tween().set_parallel(true)
	tw.tween_method(func(k): m_sky.set_shader_parameter("zoom", k), 1.0, 2.2, 1.2).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_IN_OUT)
	tw.tween_method(func(k): m_sky.set_shader_parameter("red", k), 0.0, 1.0, 1.0)
	tw.tween_method(func(k): m_sky.set_shader_parameter("beat", k), 0.0, 1.0, 1.0)
	tw.tween_property(title2, "modulate:a", 0.0, 0.4)
	tw.tween_property(main_box, "modulate:a", 0.0, 0.4)
	tw.tween_property(quit_layer, "modulate:a", 1.0, 0.8).set_delay(0.6)
	Sound.sfx("riser", 0.5)


func _close_quit() -> void:
	state = "main"
	_hint(false)
	var tw := create_tween().set_parallel(true)
	tw.tween_method(func(k): m_sky.set_shader_parameter("zoom", k), m_sky.get_shader_parameter("zoom"), 1.0, 0.9).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
	tw.tween_method(func(k): m_sky.set_shader_parameter("red", k), 1.0, 0.0, 0.8)
	tw.tween_method(func(k): m_sky.set_shader_parameter("beat", k), 1.0, 0.0, 0.5)
	tw.tween_property(quit_layer, "modulate:a", 0.0, 0.3)
	tw.tween_property(title2, "modulate:a", 1.0, 0.6).set_delay(0.3)
	tw.tween_property(main_box, "modulate:a", 1.0, 0.6).set_delay(0.3)
	tw.chain().tween_callback(func(): quit_layer.visible = false)
	sel = 4
	_paint_main(true)


func _info() -> void:
	info_count += 1
	if info_count >= 20:
		get_tree().quit()
		return
	if info_count == 5:
		var line := "Ya puedes parar de intentarlo, no va a hacer nada, no funciona."
		_say("—" + line, 4.5)
		var voices := DisplayServer.tts_get_voices_for_language("es")
		if voices.size() > 0:
			DisplayServer.tts_speak(line, voices[0], 70, 0.85, 0.95)
		elif DisplayServer.tts_get_voices().size() > 0:
			DisplayServer.tts_speak(line, DisplayServer.tts_get_voices()[0]["id"], 70, 0.85, 0.95)


# ---------------------------------------------------------------------------
# Opciones: filas de cada apartado
# ---------------------------------------------------------------------------
func _cat_rows(c: int) -> Array:
	match c:
		0:
			return [
				{"l": "Calidad gráfica", "k": "quality", "t": "choice", "o": ["Baja", "Alta"]},
				{"l": "Estilo PS2", "k": "ps2", "t": "toggle"},
				{"l": "Relación de aspecto", "k": "aspect", "t": "choice", "o": ["Automática", "16:9", "4:3", "21:9"]},
				{"l": "Pantalla completa", "k": "fullscreen", "t": "toggle"},
				{"l": "Sincronización vertical", "k": "vsync", "t": "toggle"},
				{"l": "Límite de FPS", "k": "fps", "t": "choice", "o": ["Sin límite", "30", "60", "120"]},
				{"l": "Resolución 3D", "k": "render_scale", "t": "slider", "min": 50, "max": 100, "step": 10, "u": "%"},
				{"l": "Brillo", "k": "brightness", "t": "slider", "min": 60, "max": 140, "step": 5, "u": "%"},
				{"l": "Efectos psicodélicos", "k": "motion_fx", "t": "toggle"},
			]
		1:
			var devs := Array(Settings.audio_devices())
			return [
				{"l": "Volumen general", "k": "vol_master", "t": "slider", "min": 0, "max": 100, "step": 5, "u": "%"},
				{"l": "Música", "k": "vol_music", "t": "slider", "min": 0, "max": 100, "step": 5, "u": "%"},
				{"l": "Efectos", "k": "vol_sfx", "t": "slider", "min": 0, "max": 100, "step": 5, "u": "%"},
				{"l": "Voces", "k": "vol_voice", "t": "slider", "min": 0, "max": 100, "step": 5, "u": "%"},
				{"l": "Ambiente", "k": "vol_amb", "t": "slider", "min": 0, "max": 100, "step": 5, "u": "%"},
				{"l": "Salida de audio", "k": "audio_device", "t": "list", "o": devs if devs.size() > 0 else ["Default"]},
				{"l": "Silenciar sin la ventana activa", "k": "mute_unfocused", "t": "toggle"},
			]
		2:
			return [
				{"l": "Tamaño del texto", "k": "text_size", "t": "choice", "o": ["Pequeño", "Normal", "Grande", "Enorme"]},
				{"l": "Velocidad de los diálogos", "k": "text_speed", "t": "choice", "o": ["Lenta", "Normal", "Rápida", "Instantánea"]},
				{"l": "Avance automático", "k": "auto_advance", "t": "toggle"},
				{"l": "Modo daltónico", "k": "colorblind", "t": "choice", "o": ["No", "Protanopía", "Deuteranopía", "Tritanopía"]},
				{"l": "Temblor de cámara", "k": "shake", "t": "toggle"},
				{"l": "Subtítulos", "k": "subtitles", "t": "toggle"},
			]
		3:
			var out := []
			for a in Settings.ACTIONS:
				out.append({"l": a[1], "k": a[0], "t": "key"})
			out.append({"l": "Aceptar (menús)", "t": "info", "v": "Espacio · Enter · X"})
			out.append({"l": "Rechazar / atrás", "t": "info", "v": "C"})
			out.append({"l": "Restablecer controles", "t": "button", "k": "reset_keys"})
			return out
		4:
			return [{"l": "Guarda los ajustes y vuelve al menú principal", "t": "info", "v": ""}]
	return []


func _value_text(r: Dictionary) -> String:
	match r.t:
		"toggle": return "Sí" if Settings.get_v(r.k) else "No"
		"choice": return r.o[clampi(int(Settings.get_v(r.k)), 0, r.o.size() - 1)]
		"slider": return "%d%s" % [int(Settings.get_v(r.k)), r.get("u", "")]
		"list": return str(Settings.get_v(r.k))
		"key": return "[ Pulsa una tecla ]" if rebinding == r.k else Settings.key_name(r.k)
		"info": return r.get("v", "")
	return ""


func _fill_rows() -> void:
	for c in rows_box.get_children():
		c.queue_free()
	row_labels.clear()
	rows = _cat_rows(cat) if cat >= 0 else []
	for r in rows:
		var h := HBoxContainer.new()
		h.add_theme_constant_override("separation", 20)
		rows_box.add_child(h)
		var name := _label(r.l, f_body, 26, Color(0.88, 0.88, 0.88), h)
		name.custom_minimum_size = Vector2(340, 0)
		var val := _label(_value_text(r), f_body, 26, Color(1, 1, 1), h)
		row_labels.append([name, val])
	_paint_rows()


func _paint_rows() -> void:
	for i in row_labels.size():
		var on := state == "rows" and i == row
		var r: Dictionary = rows[i]
		row_labels[i][0].add_theme_color_override("font_color", Color.WHITE if on else Color(0.75, 0.75, 0.75))
		row_labels[i][1].text = ("‹  %s  ›" % _value_text(r)) if on and r.t in ["toggle", "choice", "slider", "list"] else _value_text(r)
		row_labels[i][1].add_theme_color_override("font_color", Color("#ffe27a") if on else Color(0.95, 0.95, 0.95))
	rows_box.modulate.a = 1.0 if state == "rows" else 0.55


func _change_row(dx: int) -> void:
	var r: Dictionary = rows[row]
	match r.t:
		"toggle":
			Settings.set_v(r.k, not Settings.get_v(r.k))
		"choice":
			Settings.set_v(r.k, posmod(int(Settings.get_v(r.k)) + dx, r.o.size()))
		"slider":
			Settings.set_v(r.k, clampi(int(Settings.get_v(r.k)) + dx * int(r.step), int(r.min), int(r.max)))
			if r.k.begins_with("vol_"):
				Sound.sfx("click", 0.8)
		"list":
			var i: int = r.o.find(Settings.get_v(r.k))
			Settings.set_v(r.k, r.o[posmod(i + dx, r.o.size())])
		_:
			return
	Sound.sfx("click", 0.5)
	_paint_rows()


func _activate_row() -> void:
	var r: Dictionary = rows[row]
	match r.t:
		"toggle", "choice", "list":
			_change_row(1)
		"key":
			rebinding = r.k
			Sound.sfx("select")
			_paint_rows()
		"button":
			if r.k == "reset_keys":
				Settings.reset_keys()
				Sound.sfx("item", 0.6)
				_say("Controles restablecidos.", 1.5)
				_fill_rows()


# ---------------------------------------------------------------------------
# Partidas guardadas
# ---------------------------------------------------------------------------
static func has_save() -> bool:
	return FileAccess.file_exists(GameState.SAVE_PATH)


static func list_saves() -> Array:
	var out := []
	for p in [GameState.SAVE_PATH, "user://partida_fuente.json"]:
		if not FileAccess.file_exists(p):
			continue
		var d = JSON.parse_string(FileAccess.get_file_as_string(p))
		if typeof(d) != TYPE_DICTIONARY:
			continue
		var fl: Dictionary = d.get("flags", {})
		var place: String = {"salon": "Casa de Aleix", "calle": "Carrer Major", "panaderia": "Panadería Valero", "epilogo": "Carrer Major",
			"aula": "Institut · Aula 2.14", "bus": "Bus L2", "arenes": "Les Arenes"}.get(fl.get("save_scene", ""), "El viaje")
		var when := Time.get_datetime_string_from_unix_time(int(FileAccess.get_modified_time(p)), true).substr(0, 16)
		var kind := "Autoguardado" if p == GameState.SAVE_PATH else "Fuente de Les Arenes"
		out.append({"path": p, "title": "%s · %s · %s" % [kind, place, when]})
	return out


# ---------------------------------------------------------------------------
# Bucle
# ---------------------------------------------------------------------------
func _process(dt: float) -> void:
	t += dt
	_layout()
	if state == "intro":
		# paleta: cambia cada 7 segundos con un fundido largo
		_pal_t += dt
		var k: float = smoothstep(4.0, 7.0, _pal_t)
		m_psy.set_shader_parameter("mixk", k if _pal % 2 == 0 else 1.0 - k)
		if _pal_t >= 7.0:
			_pal_t = 0.0
			_pal += 1
			_new_palette(_pal % 2 == 0)
		# el ojo mira despacio de un lado a otro
		m_eye.set_shader_parameter("look", Vector2(sin(t * 0.37) * 0.6, sin(t * 0.23) * 0.3))
		if t > 12.0:
			press.add_theme_color_override("font_color", Color(1, 1, 1, 0.45 + 0.35 * sin(t * 2.4)))
	elif bg_sky.visible:
		_rustle_t -= dt
		if _rustle_t <= 0.0:
			_rustle_t = randf_range(6.0, 14.0)
			Sound.ambience(_rustle, randf_range(0.35, 0.75), randf_range(0.85, 1.15))
			leaves.gust()
	# los botones de Opciones se mueven muy poco
	if cat_box.visible:
		for i in cat_labels.size():
			cat_labels[i].position.x = sin(t * 0.8 + i * 1.3) * 2.0
	hands.visible = hands.visible and hands.rise > 0.001 or state == "cont"


const PALETTES := [
	[Color("#1b0b3a"), Color("#7a1f7a"), Color("#f08a3c")],
	[Color("#05262e"), Color("#1d8a86"), Color("#d8e27a")],
	[Color("#2a0a12"), Color("#a0283a"), Color("#f2c46b")],
	[Color("#0a1a3a"), Color("#3a5ad8"), Color("#9ef0ff")],
	[Color("#14220a"), Color("#4a8a2a"), Color("#f5e08a")],
	[Color("#200a30"), Color("#c03a8a"), Color("#7af0d0")],
]


func _new_palette(into_a: bool) -> void:
	var p: Array = PALETTES[randi() % PALETTES.size()]
	var pre := "a" if into_a else "b"
	for i in 3:
		m_psy.set_shader_parameter("%s%d" % [pre, i], p[i])


## Rumor de hojas: ruido filtrado con ráfaga, generado al vuelo (sin archivos)
func _make_rustle() -> AudioStreamWAV:
	var rate := 22050
	var n := int(rate * 3.2)
	var data := PackedByteArray()
	data.resize(n * 2)
	var lp := 0.0
	var hp := 0.0
	var prev := 0.0
	for i in n:
		var x := randf() * 2.0 - 1.0
		lp += (x - lp) * 0.18
		hp = 0.92 * (hp + lp - prev)
		prev = lp
		var ti := float(i) / n
		var env := sin(ti * PI) * (0.6 + 0.4 * sin(ti * 23.0) * sin(ti * 7.0))
		var crackle := 1.0 + (2.5 if randf() < 0.002 else 0.0)
		var v := clampf(hp * env * crackle * 1.6, -1.0, 1.0)
		data.encode_s16(i * 2, int(v * 30000.0))
	var s := AudioStreamWAV.new()
	s.format = AudioStreamWAV.FORMAT_16_BITS
	s.mix_rate = rate
	s.stereo = false
	s.data = data
	return s


# ---------------------------------------------------------------------------
# Piezas dibujadas
# ---------------------------------------------------------------------------
## Hojas que cruzan el cielo con el viento
class LeafLayer extends Control:
	var items := []
	func gust() -> void:
		var s := get_viewport_rect().size
		for i in randi_range(2, 5):
			items.append({"p": Vector2(-40 - randf() * 200, randf() * s.y * 0.6), "v": Vector2(randf_range(90, 170), randf_range(10, 50)),
				"r": randf() * TAU, "w": randf_range(-3, 3), "s": randf_range(8, 16), "c": Color.from_hsv(randf_range(0.05, 0.12), 0.6, randf_range(0.12, 0.25))})
	func _process(dt: float) -> void:
		var s := get_viewport_rect().size
		for it in items:
			it.p += it.v * dt + Vector2(0, sin(it.r) * 20.0 * dt)
			it.r += it.w * dt
		items = items.filter(func(it): return it.p.x < s.x + 60)
		queue_redraw()
	func _draw() -> void:
		for it in items:
			var pts := PackedVector2Array()
			for k in 10:
				var a := TAU * k / 10.0
				var rr: float = it.s * (1.0 if k % 5 != 0 else 0.4)
				pts.append(it.p + Vector2(cos(a + it.r) * rr, sin(a + it.r) * rr * 0.45).rotated(it.r))
			draw_colored_polygon(pts, it.c)


## Las manos de Adri vistas desde los ojos (tumbado, mirándolas)
class Hands extends Control:
	var rise := 0.0
	var sel_x := 0.0
	var target_sel := -1
	var labels := ["", ""]
	var font: Font
	var has_save := false
	func _process(dt: float) -> void:
		var want := 0.0 if target_sel < 0 else (1.0 if target_sel == 0 else -1.0)
		sel_x += (want - sel_x) * minf(1.0, dt * 6.0)
		queue_redraw()
	func _hand(c: Vector2, sc: float, flip: float, on: bool, label: String, enabled: bool) -> void:
		# Mano vista desde los ojos de Adri (tumbado, la levanta delante de la cara):
		# dorso de la mano, dedos que se afinan, nudillos y uñas, manga de la sudadera
		var skin := Color("#e2ae8c")
		var lite := Color("#f3c8a8")
		var dark := Color("#b07c5c")
		var tilt := -0.12 * flip
		var R := func(v: Vector2) -> Vector2: return c + v.rotated(tilt) * sc
		# manga negra con puño
		draw_colored_polygon(PackedVector2Array([R.call(Vector2(-78, 330)), R.call(Vector2(78, 330)), R.call(Vector2(66, 120)), R.call(Vector2(-66, 120))]), Color("#121214"))
		draw_colored_polygon(PackedVector2Array([R.call(Vector2(-68, 132)), R.call(Vector2(68, 132)), R.call(Vector2(62, 96)), R.call(Vector2(-62, 96))]), Color("#1f1f22"))
		for k in 5:
			var yy := 100.0 + k * 7.0
			draw_line(R.call(Vector2(-60, yy)), R.call(Vector2(60, yy)), Color(1, 1, 1, 0.04), 1.0)
		# muñeca y dorso: polígono suave con degradado (más claro arriba)
		var pts := PackedVector2Array()
		var cols := PackedColorArray()
		var outline := [Vector2(-42, 100), Vector2(-52, 40), Vector2(-56, -10), Vector2(-50, -46), Vector2(-24, -58), Vector2(4, -62), Vector2(30, -58), Vector2(52, -44), Vector2(56, -6), Vector2(50, 40), Vector2(40, 100)]
		for v in outline:
			var vv: Vector2 = v * Vector2(flip, 1.0)
			pts.append(R.call(vv))
			cols.append(skin.lerp(lite, clampf(-v.y / 90.0, 0.0, 1.0)).lerp(dark, clampf(v.y / 140.0, 0.0, 1.0) * 0.6))
		draw_polygon(pts, cols)
		# tendones del dorso
		for k in 4:
			var x := -30.0 + k * 20.0
			draw_line(R.call(Vector2(x * 0.55 * flip, 60)), R.call(Vector2(x * flip, -48)), Color(dark, 0.35), 3.0 * sc, true)
		# dedos: índice, corazón, anular, meñique (se afinan; tres falanges)
		var fingers := [[-36, 80, 22.0], [-12, 92, 22.5], [12, 86, 21.5], [35, 68, 19.0]]
		for fi in fingers.size():
			var f: Array = fingers[fi]
			var base := Vector2(f[0] * flip, -54)
			var dirv := Vector2((f[0] * 0.006) * flip, -1).normalized()
			var L: float = f[1]
			var w: float = f[2]
			var segs := [0.0, 0.42, 0.74, 1.0]
			for s in 3:
				var a: Vector2 = base + dirv * L * segs[s]
				var b: Vector2 = base + dirv * L * segs[s + 1]
				var wa: float = w * (1.0 - segs[s] * 0.22)
				var wb: float = w * (1.0 - segs[s + 1] * 0.22)
				var nrm := Vector2(-dirv.y, dirv.x)
				draw_colored_polygon(PackedVector2Array([R.call(a + nrm * wa * 0.5), R.call(b + nrm * wb * 0.5), R.call(b - nrm * wb * 0.5), R.call(a - nrm * wa * 0.5)]), skin.lerp(lite, 0.15 + s * 0.12))
				draw_circle(R.call(b), wb * 0.5 * sc, skin.lerp(lite, 0.2 + s * 0.12))
				# arruga del nudillo
				draw_line(R.call(a + nrm * wa * 0.28), R.call(a - nrm * wa * 0.28), Color(dark, 0.55), 1.6 * sc, true)
			draw_circle(R.call(base), w * 0.52 * sc, skin.lerp(lite, 0.25))
			# uña
			var tip: Vector2 = base + dirv * L
			draw_circle(R.call(tip - dirv * w * 0.35), w * 0.3 * sc, Color("#f7d9c9"))
			draw_arc(R.call(tip - dirv * w * 0.35), w * 0.3 * sc, 0, TAU, 14, Color(dark, 0.5), 1.0 * sc, true)
		# pulgar, hacia dentro
		var tb := Vector2(-50 * flip, 30)
		var td := Vector2(-0.75 * flip, -0.66).normalized()
		var tn := Vector2(-td.y, td.x)
		draw_colored_polygon(PackedVector2Array([R.call(tb + tn * 15), R.call(tb + td * 58 + tn * 11), R.call(tb + td * 58 - tn * 11), R.call(tb - tn * 15)]), skin)
		draw_circle(R.call(tb + td * 58), 11.0 * sc, lite)
		draw_circle(R.call(tb + td * 52), 6.5 * sc, Color("#f7d9c9"))
		# el texto de la opción, flotando sobre la mano
		if font:
			var fs := int(30 * sc)
			var w2 := font.get_string_size(label, HORIZONTAL_ALIGNMENT_CENTER, -1, fs).x
			var col := Color("#ffe27a") if on else Color(1, 1, 1, 0.92)
			if not enabled:
				col = Color(1, 1, 1, 0.45)
			var pos := c + Vector2(-w2 * 0.5, -175 * sc)
			draw_string(font, pos + Vector2(2, 2), label, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color(0, 0, 0, 0.7))
			draw_string(font, pos, label, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, col)

	func _draw() -> void:
		if rise <= 0.001:
			return
		var s := get_viewport_rect().size
		var y := s.y * (1.35 - 0.62 * rise)
		var sc := s.y / 720.0 * 1.25
		# girar un poco la cabeza: las dos manos se desplazan juntas, mismo tamaño
		var shift := sel_x * s.x * 0.09
		_hand(Vector2(s.x * 0.3 + shift, y), sc, 1.0, target_sel == 0, labels[0], has_save)
		_hand(Vector2(s.x * 0.7 + shift, y), sc, -1.0, target_sel == 1, labels[1], true)


## Estrella grande del menú Salir (con su rótulo)
class Star extends Control:
	var text := ""
	var font: Font
	var target := 1.0
	var k := 1.0
	var t := 0.0
	func _process(dt: float) -> void:
		t += dt
		k += (target - k) * minf(1.0, dt * 8.0)
		queue_redraw()
	func _draw() -> void:
		var beat := pow(maxf(0.0, sin(t * TAU * 3.0)), 8.0) * 0.08   # 180 bpm
		var r := 46.0 * k * (1.0 + beat)
		for i in 6:
			draw_circle(Vector2.ZERO, r * (2.6 - i * 0.35), Color(1.0, 0.35, 0.25, 0.05 + i * 0.025))
		var pts := PackedVector2Array()
		for i in 16:
			var a := TAU * i / 16.0 + t * 0.1
			var rr := r * (1.0 if i % 2 == 0 else 0.32) * (1.0 if i % 4 == 0 else 0.62 if i % 2 == 0 else 1.0)
			pts.append(Vector2(cos(a), sin(a)) * rr)
		draw_colored_polygon(pts, Color(1.0, 0.82, 0.75))
		draw_circle(Vector2.ZERO, r * 0.28, Color(1, 1, 1))
		if font:
			var fs := int(36 * k)
			var w := font.get_string_size(text, HORIZONTAL_ALIGNMENT_CENTER, -1, fs).x
			draw_string(font, Vector2(-w * 0.5, r * 1.9 + 10), text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color(1, 0.92, 0.88, clampf(k, 0.4, 1.0)))

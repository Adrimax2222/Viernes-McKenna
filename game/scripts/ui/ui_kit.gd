class_name UIKit
extends RefCounted
## Piezas comunes de las pantallas 2D (título, misión cumplida): fuentes,
## textos grandes, botones dorados y el fondo animado.

static var _display: Font


static func display_font() -> Font:
	if _display == null:
		var df := SystemFont.new()
		df.font_names = PackedStringArray(["Impact", "Anton", "Arial Black", "Sans-Serif"])
		_display = df
	return _display


static func big_label(n: String, text: String, size: int, color: Color) -> Label:
	var l := Label.new()
	l.name = n
	l.text = text
	l.add_theme_font_override("font", display_font())
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	l.add_theme_constant_override("outline_size", maxi(4, size / 8))
	l.add_theme_color_override("font_outline_color", Color.BLACK)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	return l


static func text(n: String, t: String, size := 17) -> Label:
	var l := Label.new()
	l.name = n
	l.text = t
	l.add_theme_font_size_override("font_size", size)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size = Vector2(380, 0)
	return l


static func section(n: String, t: String) -> Label:
	var l := Label.new()
	l.name = n
	l.text = t
	l.add_theme_font_override("font", display_font())
	l.add_theme_font_size_override("font_size", 20)
	l.add_theme_color_override("font_color", GameUI.C_GOLD)
	return l


static func button(n: String, t: String) -> Button:
	var b := Button.new()
	b.name = n
	b.text = t
	b.custom_minimum_size = Vector2(300, 54)
	b.add_theme_font_override("font", display_font())
	b.add_theme_font_size_override("font_size", 26)
	var st := StyleBoxFlat.new(); st.bg_color = Color(0, 0, 0, 0.8); st.border_color = GameUI.C_GOLD; st.border_width_left = 6; st.skew = Vector2(-0.12, 0)
	var h: StyleBoxFlat = st.duplicate(); h.bg_color = GameUI.C_GOLD
	b.add_theme_stylebox_override("normal", st); b.add_theme_stylebox_override("hover", h); b.add_theme_stylebox_override("focus", h)
	b.add_theme_color_override("font_hover_color", Color.BLACK); b.add_theme_color_override("font_focus_color", Color.BLACK)
	return b


## Sonidos de los botones (se conectan al cargar la pantalla)
static func wire_button(b: Button, cb: Callable) -> void:
	b.pressed.connect(func():
		Sound.sfx("select")
		cb.call())
	b.mouse_entered.connect(func(): Sound.sfx("click", 0.5))


## Fondo animado (el shader del viaje) y un velo oscuro encima
static func background(parent: Control, intensity: float, spd: float) -> void:
	var bg := ColorRect.new()
	bg.name = "Background"
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var m := ShaderMaterial.new()
	m.shader = load("res://shaders/trip_bg.gdshader")
	m.set_shader_parameter("mode", 1.0)
	m.set_shader_parameter("intensity", intensity)
	m.set_shader_parameter("speed", spd)
	m.set_shader_parameter("zoom", 0.8)
	bg.material = m
	parent.add_child(bg)
	var dark := ColorRect.new()
	dark.name = "Dark"
	dark.set_anchors_preset(Control.PRESET_FULL_RECT)
	dark.mouse_filter = Control.MOUSE_FILTER_IGNORE
	dark.color = Color(0, 0, 0, 0.35)
	parent.add_child(dark)


static func full_rect(c: Control) -> Control:
	c.set_anchors_preset(Control.PRESET_FULL_RECT)
	c.offset_left = 0; c.offset_top = 0; c.offset_right = 0; c.offset_bottom = 0
	return c

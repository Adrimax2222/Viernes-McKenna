class_name TitleScreen
extends Control
## Pantalla de título (scenes/ui/title.tscn).

signal new_game_pressed
signal quit_pressed


static func build() -> TitleScreen:
	var s := TitleScreen.new()
	s.name = "Title"
	UIKit.full_rect(s)
	UIKit.background(s, 0.75, 0.18)
	var v := VBoxContainer.new()
	v.name = "Menu"
	v.set_anchors_preset(Control.PRESET_CENTER)
	v.offset_left = -320; v.offset_right = 320; v.offset_top = -250; v.offset_bottom = 250
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_theme_constant_override("separation", 6)
	v.add_child(UIKit.big_label("Kicker", "DEMO JUGABLE", 22, GameUI.C_INK))
	v.add_child(UIKit.big_label("Viernes", "VIERNES", 120, GameUI.C_INK))
	v.add_child(UIKit.big_label("Mckenna", "MCKENNA", 96, GameUI.C_GOLD))
	v.add_child(UIKit.big_label("Chapter", "Capítulo 0 · La noche del viernes", 24, GameUI.C_INK))
	var sp := Control.new(); sp.name = "Space"; sp.custom_minimum_size = Vector2(0, 26); v.add_child(sp)
	for pair in [["NewGame", "Nueva partida"], ["Quit", "Salir"]]:
		var row := HBoxContainer.new(); row.name = pair[0] + "Row"; row.alignment = BoxContainer.ALIGNMENT_CENTER
		row.add_child(UIKit.button(pair[0], pair[1]))
		v.add_child(row)
	s.add_child(v)
	var foot := Label.new()
	foot.name = "Footer"
	foot.text = "v0.6 · Poco truco con el druco · Mejor con sonido"
	foot.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	foot.offset_left = -200; foot.offset_right = 200; foot.offset_top = -40; foot.offset_bottom = -14
	foot.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	foot.add_theme_color_override("font_color", Color(1, 1, 1, 0.6))
	s.add_child(foot)
	return s


func _ready() -> void:
	var nb: Button = find_child("NewGame", true, false)
	UIKit.wire_button(nb, func(): new_game_pressed.emit())
	UIKit.wire_button(find_child("Quit", true, false), func(): quit_pressed.emit())
	nb.grab_focus.call_deferred()

class_name MissionScreen
extends Control
## «Misión cumplida» y el avance de la misión 2 (scenes/ui/mission_clear.tscn).
## Los textos fijos están en la escena; el resultado, lo conseguido, las stats
## y las relaciones se rellenan al llegar aquí.

signal replay_pressed
signal menu_pressed
signal next_pressed      # seguir con la siguiente misión

const DAYS := [["SÁB", 2], ["DOM", 3], ["LUN", 4], ["MAR", 5], ["MIÉ", 6], ["JUE", 7], ["VIE", 8]]
const SEQ2 := [
	["Una casilla sin picar. Un billete de cartón. VIERNES 15.", 24, "ink", "", 1.8],
	["Quimet corrió. Valero se quedó. ¿Y tú?", 24, "ink", "", 2.0],
	["VIERNES MCKENNA", 72, "gold", "boom", 1.6],
	["MISIÓN 3 · ██████ ██ ██ ██████", 30, "red", "glitch", 1.8],
	["Próximamente: Codelearn, la Rambla de noche, la Estació del Nord... y la primera vez que el Ente no pide, sino que exige.", 20, "ink", "", 1.8],
	["Continuará...", 56, "ink", "", 0.8],
]
const SEQ := [
	["Siete días para entender qué quiere el Cliente.", 24, "ink", "", 1.8],
	["Si no lo cumples, el viernes vuelve. Y tú con él.", 24, "ink", "", 2.0],
	["VIERNES MCKENNA", 72, "gold", "boom", 1.6],
	["MISIÓN 2 · ████████ ███ █████████", 30, "red", "glitch", 1.8],
	["Próximamente: el insti, el bus L2, Les Arenes... y lo que el Cliente pida.", 20, "ink", "", 1.6],
	["Continuará...", 56, "ink", "", 0.8],
]

var teaser_started := false


static func build() -> MissionScreen:
	var s := MissionScreen.new()
	s.name = "MissionClear"
	UIKit.full_rect(s)
	UIKit.background(s, 0.55, 0.18)
	# Resumen
	var h := HBoxContainer.new()
	h.name = "Summary"
	UIKit.full_rect(h)
	h.alignment = BoxContainer.ALIGNMENT_CENTER
	h.add_theme_constant_override("separation", 60)
	s.add_child(h)
	var left := VBoxContainer.new(); left.name = "Left"; left.alignment = BoxContainer.ALIGNMENT_CENTER
	left.add_child(UIKit.big_label("Kicker", "VIERNES · MISIÓN 1", 22, GameUI.C_INK))
	left.add_child(UIKit.big_label("Mission", "MISIÓN", 96, GameUI.C_INK))
	left.add_child(UIKit.big_label("Clear", "CUMPLIDA", 96, GameUI.C_GOLD))
	var line := Label.new(); line.name = "Result"
	line.text = "Llegaste a las 20:58. Justo a tiempo."
	line.add_theme_font_size_override("font_size", 20)
	line.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	left.add_child(line)
	h.add_child(left)
	var card := PanelContainer.new(); card.name = "Card"
	var cs := StyleBoxFlat.new(); cs.bg_color = Color(0.04, 0.03, 0.06, 0.9); cs.border_color = GameUI.C_GOLD; cs.border_width_left = 6
	cs.content_margin_left = 24; cs.content_margin_right = 24; cs.content_margin_top = 18; cs.content_margin_bottom = 18
	card.add_theme_stylebox_override("panel", cs)
	card.custom_minimum_size = Vector2(440, 0)
	card.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var v := VBoxContainer.new(); v.name = "Content"; v.add_theme_constant_override("separation", 6)
	card.add_child(v)
	v.add_child(UIKit.section("GotTitle", "CONSEGUIDO"))
	var got := VBoxContainer.new(); got.name = "Got"; v.add_child(got)
	got.add_child(UIKit.text("Bread", "◆ Pan"))
	v.add_child(UIKit.section("StatsTitle", "STATS"))
	var stats := VBoxContainer.new(); stats.name = "Stats"; v.add_child(stats)
	v.add_child(UIKit.section("RelTitle", "RELACIONES"))
	var rel := VBoxContainer.new(); rel.name = "Relations"; v.add_child(rel)
	var nm := UIKit.text("NameNote", "El Ente te llama «Kairos». Valero también.")
	nm.modulate.a = 0.75
	v.add_child(nm)
	v.add_child(UIKit.button("Continue", "Continuar"))
	h.add_child(card)
	# Avance (oculto hasta pulsar Continuar)
	var t := VBoxContainer.new()
	t.name = "Teaser"
	UIKit.full_rect(t)
	t.alignment = BoxContainer.ALIGNMENT_CENTER
	t.add_theme_constant_override("separation", 14)
	t.visible = false
	s.add_child(t)
	var cal := HBoxContainer.new(); cal.name = "Calendar"; cal.alignment = BoxContainer.ALIGNMENT_CENTER; cal.add_theme_constant_override("separation", 10)
	t.add_child(cal)
	for d in DAYS:
		var p := PanelContainer.new(); p.name = d[0]
		var st := StyleBoxFlat.new(); st.bg_color = Color(0, 0, 0, 0.7); st.border_color = GameUI.C_GOLD; st.set_border_width_all(2)
		st.content_margin_left = 14; st.content_margin_right = 14; st.content_margin_top = 6; st.content_margin_bottom = 6
		p.add_theme_stylebox_override("panel", st)
		var vb := VBoxContainer.new(); vb.name = "V"
		var a := Label.new(); a.name = "Day"; a.text = d[0]; a.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		vb.add_child(a); vb.add_child(UIKit.big_label("Num", str(d[1]), 40, GameUI.C_INK)); p.add_child(vb)
		cal.add_child(p)
	var lines := VBoxContainer.new(); lines.name = "Lines"; lines.add_theme_constant_override("separation", 10)
	t.add_child(lines)
	var acts := HBoxContainer.new(); acts.name = "Actions"; acts.alignment = BoxContainer.ALIGNMENT_CENTER; acts.add_theme_constant_override("separation", 20)
	acts.add_child(UIKit.button("Replay", "Volver a jugar"))
	acts.add_child(UIKit.button("Menu", "Menú principal"))
	acts.visible = false
	t.add_child(acts)
	var th := Label.new(); th.name = "Thanks"; th.text = "Gracias por jugar la demo · Poco truco con el druco"
	th.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; th.modulate.a = 0.6; th.visible = false
	t.add_child(th)
	return s


func _ready() -> void:
	var cont: Button = find_child("Continue", true, false)
	UIKit.wire_button(cont, play_teaser)
	UIKit.wire_button(find_child("Replay", true, false), func(): replay_pressed.emit())
	UIKit.wire_button(find_child("Menu", true, false), func(): menu_pressed.emit())
	var acts: Node = find_child("Actions", true, false)
	if acts and not GameState.flags.get("mision2", false):
		var nb := UIKit.button("Next", "Seguir: misión 2")
		acts.add_child(nb)
		acts.move_child(nb, 0)
		UIKit.wire_button(nb, func(): next_pressed.emit())
	cont.grab_focus.call_deferred()


## Rellena el resumen con la partida actual
func fill(ui: GameUI) -> void:
	var F := GameState.flags
	var clock := GameState.clock()
	($Summary/Left/Result as Label).text = ("Llegaste tarde (%s), pero Valero te estaba esperando." % clock) if F.get("tarde", false) \
		else ("Llegaste a las %s. Justo a tiempo." % (clock if clock != "" else "20:58"))
	var got := $Summary/Card/Content/Got
	for c in got.get_children(): c.free()
	var pan: String = {"barras": "Dos barras de pan", "payes": "Una hogaza de payés", "ensaimadas": "Ensaimadas para Gabriel"}.get(F.get("pan", ""), "Pan")
	got.add_child(UIKit.text("Bread", "◆ " + pan))
	if F.get("panecillo", false):
		got.add_child(UIKit.text("Bun", "◆ Panecillo marcado (no te lo comas)"))
	var stats := $Summary/Card/Content/Stats
	for k in ["confianza", "cordura", "salud", "puestada"]:
		stats.add_child(_bar(k.capitalize(), float(GameState.stats.get(k, 0)), 0.0, 100.0))
	var rel := $Summary/Card/Content/Relations
	for k in GameState.relaciones:
		rel.add_child(_bar(ui.char_info(k).get("name", k), float(GameState.relaciones[k]), -10.0, 10.0))
	($Summary/Card/Content/NameNote as Label).text = "El Ente te llama «%s». Valero también." % GameState.format_text("{chosen_name}")


## Resumen de la misión 2 (Les Arenes)
func _fill_m2(ui: GameUI) -> void:
	var k := find_child("Kicker", true, false) as Label
	if k: k.text = "VIERNES 8 · MISIÓN 2"
	($Summary/Left/Result as Label).text = "Quimet ya puede dormir. El sol se puso a las 18:58."
	var got := $Summary/Card/Content/Got
	for c in got.get_children(): c.free()
	got.add_child(UIKit.text("Ticket", "◆ Billete de bus antiguo: «VIERNES 15»"))
	got.add_child(UIKit.text("Answer", "◆ Respuesta de clase: " + ("perfecta" if GameState.flags.get("q2", false) else "aprobada")))
	var stats := $Summary/Card/Content/Stats
	for c in stats.get_children(): c.free()
	for s in ["confianza", "cordura", "salud", "puestada"]:
		stats.add_child(_bar(s.capitalize(), float(GameState.stats.get(s, 0)), 0.0, 100.0))
	var rel := $Summary/Card/Content/Relations
	for c in rel.get_children(): c.free()
	for r in GameState.relaciones:
		rel.add_child(_bar(ui.char_info(r).get("name", r), float(GameState.relaciones[r]), -10.0, 10.0))
	($Summary/Card/Content/NameNote as Label).text = "El Ente te llama «%s». Quimet también." % GameState.format_text("{chosen_name}")
	# el calendario pasa a la semana siguiente
	var days := [["SÁB", 9], ["DOM", 10], ["LUN", 11], ["MAR", 12], ["MIÉ", 13], ["JUE", 14], ["VIE", 15]]
	var cells: Array = $Teaser/Calendar.get_children()
	for i in mini(cells.size(), days.size()):
		var num := cells[i].find_child("Num", true, false) as Label
		if num: num.text = str(days[i][1])


func _bar(n: String, v: float, lo: float, hi: float) -> Control:
	var row := HBoxContainer.new()
	var l := Label.new(); l.text = n; l.custom_minimum_size = Vector2(120, 0)
	var pb := ProgressBar.new()
	pb.min_value = lo; pb.max_value = hi; pb.value = clampf(v, lo, hi); pb.show_percentage = false
	pb.custom_minimum_size = Vector2(200, 14); pb.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var f := StyleBoxFlat.new(); f.bg_color = GameUI.C_GOLD if v >= 0 else GameUI.C_RED
	pb.add_theme_stylebox_override("fill", f)
	var val := Label.new(); val.text = ("+%d" % v if v > 0 and lo < 0 else "%d" % v)
	val.custom_minimum_size = Vector2(50, 0); val.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	row.add_child(l); row.add_child(pb); row.add_child(val)
	return row


## El avance de la misión 2: calendario, frases y botones finales
func play_teaser() -> void:
	if teaser_started:
		return
	teaser_started = true
	$Summary.visible = false
	if GameState.flags.get("mision2", false):
		var days := [9, 10, 11, 12, 13, 14, 15]
		var cl: Array = $Teaser/Calendar.get_children()
		for i in mini(cl.size(), 7):
			var num := cl[i].find_child("Num", true, false) as Label
			if num: num.text = str(days[i])
	$Teaser.visible = true
	Sound.sfx("whoosh")
	var cells: Array = $Teaser/Calendar.get_children()
	for c in cells:
		var st := (c.get_theme_stylebox("panel") as StyleBoxFlat).duplicate() as StyleBoxFlat
		c.add_theme_stylebox_override("panel", st)
	await get_tree().create_timer(0.6).timeout
	for i in cells.size():
		if not is_inside_tree():
			return
		for x in cells:
			(x.get_theme_stylebox("panel") as StyleBoxFlat).bg_color = Color(0, 0, 0, 0.7)
		(cells[i].get_theme_stylebox("panel") as StyleBoxFlat).bg_color = GameUI.C_RED if i == 6 else Color(0.35, 0.28, 0.1, 0.9)
		Sound.sfx("impact" if i == 6 else "click")
		await get_tree().create_timer(1.0 if i == 6 else 0.32).timeout
	var cols := {"ink": GameUI.C_INK, "gold": GameUI.C_GOLD, "red": GameUI.C_RED}
	for s in (SEQ2 if GameState.flags.get("mision2", false) else SEQ):
		if not is_inside_tree():
			return
		var l := UIKit.big_label("Line", s[0], s[1], cols[s[2]])
		l.modulate.a = 0.0
		$Teaser/Lines.add_child(l)
		create_tween().tween_property(l, "modulate:a", 1.0, 0.6)
		if s[3] != "":
			Sound.sfx(s[3])
		await get_tree().create_timer(s[4]).timeout
	if not is_inside_tree():
		return
	$Teaser/Actions.visible = true
	$Teaser/Thanks.visible = true
	($Teaser/Actions/Replay as Button).grab_focus()

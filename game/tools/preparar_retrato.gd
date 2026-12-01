extends SceneTree
## Prepara un retrato de diálogo a partir de una ilustración con fondo blanco:
## quita el fondo (relleno desde los bordes), lo deja en 768x768 y lo guarda
## como assets/portraits/<id>_neutral.webp
##   godot --headless --path . -s res://tools/preparar_retrato.gd -- C:/ruta/dalmau.png dalmau

func _init() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() < 2:
		push_error("Uso: -- <imagen.png> <id>")
		quit(1)
		return
	var img := Image.load_from_file(args[0])
	if img == null:
		push_error("No se puede abrir " + args[0])
		quit(1)
		return
	img.convert(Image.FORMAT_RGBA8)
	img.resize(768, 768, Image.INTERPOLATE_LANCZOS)
	var w := img.get_width()
	var h := img.get_height()
	var bg := PackedByteArray()
	bg.resize(w * h)
	var stack: Array[Vector2i] = []
	for x in w:
		stack.append(Vector2i(x, 0))
	# los lados solo en la mitad de arriba: abajo suele tocar la ropa (si es blanca,
	# como la de Valero, el relleno se la comería)
	for y in int(h * 0.5):
		stack.append(Vector2i(0, y))
		stack.append(Vector2i(w - 1, y))
	# relleno: píxeles casi blancos conectados con el borde
	while not stack.is_empty():
		var p: Vector2i = stack.pop_back()
		if p.x < 0 or p.y < 0 or p.x >= w or p.y >= h:
			continue
		var i := p.y * w + p.x
		if bg[i] == 1:
			continue
		var c := img.get_pixelv(p)
		if minf(c.r, minf(c.g, c.b)) < 0.86:
			continue
		bg[i] = 1
		stack.append(p + Vector2i(1, 0))
		stack.append(p + Vector2i(-1, 0))
		stack.append(p + Vector2i(0, 1))
		stack.append(p + Vector2i(0, -1))
	# alfa con borde suave (media de los vecinos)
	for y in h:
		for x in w:
			var n := 0
			var t := 0
			for dy in range(-1, 2):
				for dx in range(-1, 2):
					var xx := x + dx
					var yy := y + dy
					if xx >= 0 and yy >= 0 and xx < w and yy < h:
						t += 1
						n += bg[yy * w + xx]
			if n > 0:
				var c := img.get_pixel(x, y)
				c.a = 1.0 - float(n) / t
				img.set_pixel(x, y, c)
	var out := "res://assets/portraits/%s_neutral.webp" % args[1]
	var err := img.save_webp(ProjectSettings.globalize_path(out), true, 0.9)
	print("guardado ", out, " (", err, ")")
	quit(err)

extends SceneTree
## Prepara las texturas de detalle (fotos CC0 de Poly Haven) para los escenarios:
## - <nombre>_det.png: solo el relieve de luz/sombra de la foto, en gris centrado
##   cerca de 1 (se multiplica por el color original sin cambiarlo de tono)
## - <nombre>_nor.png: su normal map (OpenGL), a 512 px
##   godot --headless --path . -s res://tools/preparar_detalle.gd -- C:/carpeta nombre1 nombre2...

func _init() -> void:
	var args := OS.get_cmdline_user_args()
	var src: String = args[0]
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://assets/textures/detail"))
	for n in args.slice(1):
		var d := Image.load_from_file("%s/%s_diff.jpg" % [src, n])
		d.resize(512, 512, Image.INTERPOLATE_LANCZOS)
		d.convert(Image.FORMAT_RGB8)
		var w := d.get_width()
		var mean := 0.0
		for y in w:
			for x in w:
				mean += d.get_pixel(x, y).get_luminance()
		mean /= w * w
		# paso alto suave: resta la versión muy desenfocada (quita manchas grandes)
		var low := d.duplicate()
		low.resize(16, 16, Image.INTERPOLATE_BILINEAR)
		low.resize(w, w, Image.INTERPOLATE_BILINEAR)
		var out := Image.create(w, w, false, Image.FORMAT_L8)
		for y in w:
			for x in w:
				var l: float = d.get_pixel(x, y).get_luminance() - low.get_pixel(x, y).get_luminance()
				var v: float = clampf(0.82 + l * 2.6, 0.4, 1.0)
				out.set_pixel(x, y, Color(v, v, v))
		out.save_png(ProjectSettings.globalize_path("res://assets/textures/detail/%s_det.png" % n))
		var nm := Image.load_from_file("%s/%s_nor_gl.jpg" % [src, n])
		nm.resize(512, 512, Image.INTERPOLATE_LANCZOS)
		nm.save_png(ProjectSettings.globalize_path("res://assets/textures/detail/%s_nor.png" % n))
		print(n, " ok (media ", snappedf(mean, 0.01), ")")
	quit()

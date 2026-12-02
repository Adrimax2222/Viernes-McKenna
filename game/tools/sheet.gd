extends SceneTree
## Hoja de contactos: junta capturas en una cuadrícula (para revisarlas de un vistazo)
##   godot --headless --path game -s res://tools/sheet.gd -- --in=carpeta --prefix=calle --out=hoja.png
func _initialize() -> void:
	var dir := ""; var prefix := ""; var out := ""; var cols := 3
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--in="): dir = a.substr(5)
		if a.begins_with("--prefix="): prefix = a.substr(9)
		if a.begins_with("--out="): out = a.substr(6)
		if a.begins_with("--cols="): cols = int(a.substr(7))
	var files := []
	for f in DirAccess.get_files_at(dir):
		if f.begins_with(prefix) and f.ends_with(".png"):
			files.append(f)
	files.sort()
	var w := 640; var h := 360
	var rows := ceili(files.size() / float(cols))
	var sheet := Image.create(w * cols, h * rows, false, Image.FORMAT_RGB8)
	for i in files.size():
		var img := Image.load_from_file(dir + "/" + files[i])
		img.convert(Image.FORMAT_RGB8)
		img.resize(w, h, Image.INTERPOLATE_BILINEAR)
		sheet.blit_rect(img, Rect2i(0, 0, w, h), Vector2i((i % cols) * w, (i / cols) * h))
	sheet.save_png(out)
	quit()

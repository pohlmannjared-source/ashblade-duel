extends SceneTree
# godot --headless -s tools/montage.gd -- out cols w a.png b.png ...
func _init() -> void:
	var a := OS.get_cmdline_user_args(); var cols := int(a[1]); var w := int(a[2]); var fs := a.slice(3); var o: Image; var h := 0
	for i in fs.size():
		var im := Image.load_from_file(fs[i]); im.convert(Image.FORMAT_RGB8); h = w * im.get_height() / im.get_width(); im.resize(w, h, Image.INTERPOLATE_LANCZOS)
		if o == null: o = Image.create(w * cols, h * ceili(fs.size() / float(cols)), false, Image.FORMAT_RGB8)
		o.blit_rect(im, Rect2i(0, 0, w, h), Vector2i(w * (i % cols), h * (i / cols)))
	o.save_png(a[0]); quit()

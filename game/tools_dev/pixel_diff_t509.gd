extends SceneTree
## T-509: how many pixels differ between two captures (works headless).
## Usage: godot --headless --path game -s res://tools_dev/pixel_diff_t509.gd -- ABS_A.png ABS_B.png [ABS_C.png ...]
## Compares every image with the first one. Prints "PIXDIFF a b percent" (pixels whose largest channel
## difference is above 10/255).

const THRESH: float = 10.0 / 255.0


func _initialize() -> void:
	var files: PackedStringArray = OS.get_cmdline_user_args()
	if files.size() < 2:
		print("usage: -- A.png B.png [C.png ...]")
		quit(1)
		return
	var a: Image = Image.load_from_file(files[0])
	for i in range(1, files.size()):
		var b: Image = Image.load_from_file(files[i])
		print("PIXDIFF %s %s %.2f%%" % [files[0].get_file(), files[i].get_file(), 100.0 * diff(a, b)])
	quit(0)


static func diff(a: Image, b: Image) -> float:
	if a == null or b == null or a.get_size() != b.get_size():
		return 1.0
	var n: int = 0
	for y in a.get_height():
		for x in a.get_width():
			var ca: Color = a.get_pixel(x, y)
			var cb: Color = b.get_pixel(x, y)
			if maxf(maxf(absf(ca.r - cb.r), absf(ca.g - cb.g)), absf(ca.b - cb.b)) > THRESH:
				n += 1
	return float(n) / float(a.get_width() * a.get_height())

extends SceneTree
## T-506: thumbnails of the ENGINE SOUNDS cards (garage, MECÂNICA > SOM): the REAL waveform of each sound (its "on" loop
## at 1.400 rpm, the first 0,32 s: the firing pulses you hear) in the sound's colour, on transparent background.
## "Padrão" uses the standard engine loop (el_i6, T-404). Headless works (the .ogg is decoded with mix_audio).
##   godot --headless --path game -s res://tools_dev/make_sound_thumbs_t506.gd
## Output: game/assets/ui/thumbs/sounds/<standard|americana|...>.png  (run --import afterwards).

const W: int = 176
const H: int = 96
const SECONDS: float = 0.32
const OUT := "res://assets/ui/thumbs/sounds/"
const STANDARD_COLOUR := Color(0.74, 0.79, 0.88)


func _initialize() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT))
	var jobs: Array = [["standard", "i6", STANDARD_COLOUR]]
	for it in EngineSoundShop.items():
		jobs.append([String(it.id), "cab_" + String(it.id), it.accent])
	for j in jobs:
		var name: String = DieselMix.layer(String(j[1]), "on", 1400.0, "el")
		var path: String = EngineSounds.AUDIO_ROOT + name + ".ogg"
		var s: AudioStream = load(path) as AudioStream
		if s == null:
			printerr("T506_THUMB falta ", path)
			continue
		var img: Image = draw(samples(s), j[2] as Color)
		var out: String = OUT + String(j[0]) + ".png"
		img.save_png(ProjectSettings.globalize_path(out))
		print("T506_THUMB %s <- %s" % [out, name])
	quit()


static func samples(s: AudioStream) -> PackedFloat32Array:
	var pb: AudioStreamPlayback = s.instantiate_playback()
	pb.start(0.0)
	var n: int = int(AudioServer.get_mix_rate() * SECONDS)
	var buf: PackedVector2Array = pb.mix_audio(1.0, n)
	var out := PackedFloat32Array()
	out.resize(buf.size())
	for i in buf.size():
		out[i] = (buf[i].x + buf[i].y) * 0.5
	return out


## Min/max per column (filled), normalized to 80% of the height; a dim halo and a bright core.
static func draw(x: PackedFloat32Array, col: Color) -> Image:
	var img := Image.create(W, H, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	var peak: float = 1e-6
	for v in x:
		peak = maxf(peak, absf(v))
	var mid: float = H * 0.5
	var amp: float = H * 0.40 / peak
	var per: float = float(x.size()) / float(W)
	for c in W:
		var a: int = int(c * per)
		var b: int = mini(int((c + 1) * per), x.size())
		var lo: float = 0.0
		var hi: float = 0.0
		for i in range(a, b):
			lo = minf(lo, x[i])
			hi = maxf(hi, x[i])
		var y0: int = clampi(int(round(mid - hi * amp)), 0, H - 1)
		var y1: int = clampi(int(round(mid - lo * amp)), 0, H - 1)
		for y in range(maxi(y0 - 2, 0), mini(y1 + 3, H)):
			_blend(img, c, y, Color(col, 0.28))
		for y in range(y0, y1 + 1):
			var t: float = absf(float(y) - mid) / maxf(H * 0.40, 1.0)
			_blend(img, c, y, col.lerp(Color.WHITE, 0.35 * (1.0 - t)))
	for c2 in W:                                       # baseline
		_blend(img, c2, int(mid), Color(1, 1, 1, 0.35))
	return img


static func _blend(img: Image, x: int, y: int, c: Color) -> void:
	var d: Color = img.get_pixel(x, y)
	var a: float = c.a + d.a * (1.0 - c.a)
	if a <= 0.0:
		return
	var rgb: Color = (Color(c.r, c.g, c.b) * c.a + Color(d.r, d.g, d.b) * d.a * (1.0 - c.a)) / a
	img.set_pixel(x, y, Color(rgb.r, rgb.g, rgb.b, a))

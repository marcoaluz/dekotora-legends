extends RefCounted
## T-479: minimal animated GIF writer (no external tool on the PC): fixed 6x7x6 colour cube + 4x4 ordered dither, LZW,
## infinite loop. Only for review captures (docs/), never used by the game.

const BAYER: Array[int] = [0, 8, 2, 10, 12, 4, 14, 6, 3, 11, 1, 9, 15, 7, 13, 5]

var w: int = 0
var h: int = 0
var delay_cs: int = 8                             # centiseconds per frame
var _out := PackedByteArray()
var _frames: int = 0


func _init(width: int, height: int, delay_centis: int = 8) -> void:
	w = width
	h = height
	delay_cs = delay_centis
	_out.append_array("GIF89a".to_ascii_buffer())
	_u16(w)
	_u16(h)
	_out.append_array(PackedByteArray([0xF7, 0, 0]))
	for i in 256:
		var r: int = i / 42
		var g: int = (i % 42) / 6
		var b: int = i % 6
		if i >= 252:
			r = 0
			g = 0
			b = 0
		_out.append_array(PackedByteArray([mini(255, r * 51), mini(255, int(g * 42.5)), mini(255, b * 51)]))
	_out.append_array(PackedByteArray([0x21, 0xFF, 0x0B]))
	_out.append_array("NETSCAPE2.0".to_ascii_buffer())
	_out.append_array(PackedByteArray([3, 1, 0, 0, 0]))


func _u16(v: int) -> void:
	_out.append(v & 0xFF)
	_out.append((v >> 8) & 0xFF)


func add_frame(img: Image) -> void:
	var im: Image = img.duplicate() as Image
	im.convert(Image.FORMAT_RGB8)
	if im.get_width() != w or im.get_height() != h:
		im.resize(w, h, Image.INTERPOLATE_BILINEAR)
	var src: PackedByteArray = im.get_data()
	var idx := PackedByteArray()
	idx.resize(w * h)
	for y in h:
		for x in w:
			var o: int = (y * w + x) * 3
			var th: float = (float(BAYER[(y & 3) * 4 + (x & 3)]) + 0.5) / 16.0 - 0.5
			var r: int = clampi(int(src[o] / 51.0 + th + 0.5), 0, 5)
			var g: int = clampi(int(src[o + 1] / 42.5 + th + 0.5), 0, 6)
			var b: int = clampi(int(src[o + 2] / 51.0 + th + 0.5), 0, 5)
			idx[y * w + x] = r * 42 + g * 6 + b
	_out.append_array(PackedByteArray([0x21, 0xF9, 4, 0]))
	_u16(delay_cs)
	_out.append_array(PackedByteArray([0, 0, 0x2C, 0, 0, 0, 0]))
	_u16(w)
	_u16(h)
	_out.append(0)
	_out.append(8)
	var data: PackedByteArray = _lzw(idx)
	var i: int = 0
	while i < data.size():
		var n: int = mini(255, data.size() - i)
		_out.append(n)
		_out.append_array(data.slice(i, i + n))
		i += n
	_out.append(0)
	_frames += 1


var _res := PackedByteArray()
var _acc: int = 0
var _nb: int = 0


func _emit(code: int, sz: int) -> void:
	_acc |= code << _nb
	_nb += sz
	while _nb >= 8:
		_res.append(_acc & 0xFF)
		_acc >>= 8
		_nb -= 8


func _lzw(idx: PackedByteArray) -> PackedByteArray:
	_res = PackedByteArray()
	_acc = 0
	_nb = 0
	var size: int = 9
	var next: int = 258
	var dict: Dictionary = {}
	_emit(256, size)
	var prefix: int = idx[0]
	for i in range(1, idx.size()):
		var k: int = idx[i]
		var key: int = prefix * 256 + k
		if dict.has(key):
			prefix = dict[key]
			continue
		_emit(prefix, size)
		if next < 4096:
			dict[key] = next
			if next == (1 << size) and size < 12:
				size += 1
			next += 1
		else:
			_emit(256, size)
			dict.clear()
			size = 9
			next = 258
		prefix = k
	_emit(prefix, size)
	_emit(257, size)
	if _nb > 0:
		_res.append(_acc & 0xFF)
	return _res


func save(path: String) -> void:
	var f: FileAccess = FileAccess.open(path, FileAccess.WRITE)
	f.store_buffer(_out)
	f.store_8(0x3B)
	f.close()

class_name AvatarPhoto
extends RefCounted
## T-485: the player's own photo (Profile > FOTO > "Usar foto do aparelho"). Never leaves the device: not in the save,
## not in the descriptor, not to the server (the others see the gallery avatar; docs/PERFIL.md, DECISOES).
##  - import_file(path): reads a PNG / JPG / WebP chosen in the system file picker, cuts the centred square (a tall
##    picture keeps more of the top, where faces usually are), resizes it to 256 x 256 and saves a PNG in
##    user://profile/avatar_photo.png (temporary file + rename). A file that cannot be read returns an error code;
##    nothing crashes and the old photo stays.
##  - texture(): the saved photo as a texture (null = none).

const FILE := "user://profile/avatar_photo.png"
const SIZE: int = 256
const MIN_SIDE: int = 32                         # smaller than this is not a photo
const MAX_BYTES: int = 25 * 1024 * 1024          # bigger files are refused before decoding (phones: 12-50 MP JPG ~ 5-15 MB)
## Where the photo is saved (tests point it to another file).
static var path: String = FILE


## Reads and saves. {ok: bool, error: "" | "missing" | "too_big" | "unreadable" | "too_small" | "save"}.
static func import_file(src: String) -> Dictionary:
	if src == "":
		return {"ok": false, "error": "missing"}
	var f := FileAccess.open(src, FileAccess.READ)    # (no file_exists first: Android may hand a content:// address)
	if f == null:
		return {"ok": false, "error": "missing"}
	var n: int = f.get_length()
	if n > MAX_BYTES:
		f.close()
		return {"ok": false, "error": "too_big"}
	var bytes: PackedByteArray = f.get_buffer(n)
	f.close()
	var img: Image = decode(bytes)
	if img == null:
		return {"ok": false, "error": "unreadable"}
	return save_image(img)


## Decodes PNG / JPG / WebP from the bytes (by the first bytes, not the extension). null = not an image we read.
static func decode(bytes: PackedByteArray) -> Image:
	if bytes.size() < 12:
		return null
	var img := Image.new()
	var err: int = ERR_FILE_UNRECOGNIZED
	if bytes[0] == 0x89 and bytes[1] == 0x50 and bytes[2] == 0x4E and bytes[3] == 0x47:
		err = img.load_png_from_buffer(bytes)
	elif bytes[0] == 0xFF and bytes[1] == 0xD8:
		err = img.load_jpg_from_buffer(bytes)
	elif bytes[0] == 0x52 and bytes[1] == 0x49 and bytes[2] == 0x46 and bytes[3] == 0x46 and bytes[8] == 0x57 and bytes[9] == 0x45:
		err = img.load_webp_from_buffer(bytes)
	if err != OK or img.is_empty():
		return null
	return img


## Cut + resize + save. Same answer as import_file.
static func save_image(img: Image) -> Dictionary:
	if img == null or img.is_empty() or mini(img.get_width(), img.get_height()) < MIN_SIDE:
		return {"ok": false, "error": "too_small"}
	var sq: Image = square(img)
	DirAccess.make_dir_recursive_absolute(path.get_base_dir())
	var tmp: String = path + ".tmp.png"
	if sq.save_png(tmp) != OK:
		return {"ok": false, "error": "save"}
	if FileAccess.file_exists(path):
		DirAccess.remove_absolute(path)
	if DirAccess.rename_absolute(tmp, path) != OK:
		return {"ok": false, "error": "save"}
	return {"ok": true, "error": ""}


## Pure: the centred square (tall picture: 30% of the extra height above, 70% below) at SIZE x SIZE, RGBA8.
static func square(img: Image) -> Image:
	var src: Image = img.duplicate() as Image
	if src.is_compressed():
		src.decompress()
	src.convert(Image.FORMAT_RGBA8)
	var w: int = src.get_width()
	var h: int = src.get_height()
	var side: int = mini(w, h)
	var x: int = (w - side) / 2
	var y: int = int(float(h - side) * 0.3)
	var out: Image = src.get_region(Rect2i(x, y, side, side))
	out.resize(SIZE, SIZE, Image.INTERPOLATE_LANCZOS if side > SIZE else Image.INTERPOLATE_BILINEAR)
	return out


static func exists() -> bool:
	return FileAccess.file_exists(path)


static func remove() -> void:
	if FileAccess.file_exists(path):
		DirAccess.remove_absolute(path)


## The saved photo as a NEW texture (256 px PNG: decoding is cheap; no static cache of resources, it would leak at
## exit); null = none or unreadable. Callers keep it while they show it.
static func texture() -> Texture2D:
	if not exists():
		return null
	var img: Image = decode(FileAccess.get_file_as_bytes(path))
	return ImageTexture.create_from_image(img) if img != null else null

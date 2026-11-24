class_name PhotoCapture
extends RefCounted
## T-496: VIP photo mode, the pictures (LOJA_PROPOSTA 6.1: "high resolution, no mark, a card to share").
##  - shoot(): renders the 3D scene AGAIN from the same camera into an off-screen SubViewport of PHOTO_LONG px on the long
##    side (4K-class, the window's aspect), sharing the scene's World3D: only the truck and the shed, NO interface and no
##    mark of any kind. Works in the Compatibility renderer (PC and phone).
##  - save(): writes PNGs to user://photos/ (cd_YYYYMMDD_HHMMSS.png and _cartao.png) and, when the system has a native
##    save dialog (Windows, Android), lets the player put a copy anywhere (gallery, Drive...) to share.
## The card itself is PhotoCard.

const PHOTO_LONG: int = 3840
const DIR := "user://photos/"


## Size of the photo for a window of `win` pixels: PHOTO_LONG on the long side, same aspect, even numbers.
static func photo_size(win: Vector2) -> Vector2i:
	var w: float = maxf(win.x, 1.0)
	var h: float = maxf(win.y, 1.0)
	if w >= h:
		return Vector2i(PHOTO_LONG, int(roundf(PHOTO_LONG * h / w / 2.0)) * 2)
	return Vector2i(int(roundf(PHOTO_LONG * w / h / 2.0)) * 2, PHOTO_LONG)


## Renders the scene seen by the camera of `from` (any node in the 3D viewport) at `size`. null if there is no camera
## or the renderer gives nothing (headless).
static func shoot(from: Node, size: Vector2i) -> Image:
	var vp: Viewport = from.get_viewport()
	var src: Camera3D = vp.get_camera_3d() if vp != null else null
	if src == null:
		return null
	var sv := SubViewport.new()
	sv.name = "PhotoViewport"
	sv.size = size
	sv.world_3d = vp.find_world_3d()
	sv.own_world_3d = false
	sv.transparent_bg = false
	sv.msaa_3d = Viewport.MSAA_4X
	sv.render_target_update_mode = SubViewport.UPDATE_ONCE
	var cam := Camera3D.new()
	cam.fov = src.fov
	cam.near = src.near
	cam.far = src.far
	cam.keep_aspect = src.keep_aspect
	cam.cull_mask = src.cull_mask
	cam.environment = src.environment
	cam.attributes = src.attributes
	sv.add_child(cam)
	from.add_child(sv)
	cam.global_transform = src.global_transform
	cam.current = true
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	var img: Image = sv.get_texture().get_image() if DisplayServer.get_name() != "headless" else null
	sv.queue_free()
	return img


## File stem for a photo taken at unix time `t` ("cd_20270115_083000").
static func stem(t: int) -> String:
	var d: Dictionary = Time.get_datetime_dict_from_unix_time(t)
	return "cd_%04d%02d%02d_%02d%02d%02d" % [int(d["year"]), int(d["month"]), int(d["day"]), int(d["hour"]),
		int(d["minute"]), int(d["second"])]


## Writes the photo and the card. Returns {photo, card} (user:// paths; "" when that image was null or failed).
static func save(photo: Image, card: Image, t: int) -> Dictionary:
	DirAccess.make_dir_recursive_absolute(DIR)
	var base: String = DIR + stem(t)
	var out: Dictionary = {"photo": "", "card": ""}
	if photo != null and photo.save_png(base + ".png") == OK:
		out["photo"] = base + ".png"
	if card != null and card.save_png(base + "_cartao.png") == OK:
		out["card"] = base + "_cartao.png"
	return out


static func has_save_dialog() -> bool:
	return DisplayServer.get_name() != "headless" and DisplayServer.has_feature(DisplayServer.FEATURE_NATIVE_DIALOG_FILE)


## The system's own "save as" for `img` (to share it: gallery, Drive, e-mail...). done.call(ok: bool).
static func export_dialog(img: Image, file_name: String, title: String, done: Callable) -> void:
	if img == null or not has_save_dialog():
		done.call(false)
		return
	var start: String = OS.get_system_dir(OS.SYSTEM_DIR_PICTURES)
	var err: int = DisplayServer.file_dialog_show(title, start, file_name, false, DisplayServer.FILE_DIALOG_MODE_SAVE_FILE,
		PackedStringArray(["*.png ; PNG"]),
		func(status: bool, paths: PackedStringArray, _f: int) -> void:
			done.call(status and not paths.is_empty() and img.save_png(paths[0]) == OK))
	if err != OK:
		done.call(false)

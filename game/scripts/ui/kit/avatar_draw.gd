class_name AvatarDraw
extends RefCounted
## T-485: the player's avatar as something to draw: {id, tex, region (pixels of tex), photo}. One place for every screen
## that shows it (Profile, menu chip, duel opening band, result header, Campaign map) and for the online cards.
##  - of_id(id): a gallery avatar (AvatarCatalog). The protagonists' tall portraits use the face square.
##  - local(gs): THIS player: the own photo when it is on and readable, else the gallery avatar of the profile.
##  - of_loadout(desc): another player online: ONLY the gallery id of the descriptor (never a photo).
##  - circle(ci, av, centre, r) / square(ci, av, rect): draw it on any CanvasItem (round cut by a textured polygon).

const BACK := Color("#14234a")                     # KitPalette.NAVY_LIGHT behind transparent portraits
const SEGMENTS: int = 48


static func of_id(id: String) -> Dictionary:
	var e: AvatarEntry = AvatarCatalog.find(id)
	if e == null:
		e = AvatarCatalog.find(AvatarCatalog.DEFAULT_M)
	if e == null or not ResourceLoader.exists(e.image):
		return {"id": id, "tex": null, "region": Rect2(), "photo": false}
	var tex: Texture2D = load(e.image) as Texture2D
	return {"id": e.id, "tex": tex, "region": region_of(tex, e.face_crop), "photo": false}


## Square to show of a texture: the whole picture, or the face of a 4:5 portrait (StageCard.face_crop's cut).
static func region_of(tex: Texture2D, face: bool) -> Rect2:
	if tex == null:
		return Rect2()
	var w: float = float(tex.get_width())
	var h: float = float(tex.get_height())
	if face:
		var side: float = w * 0.56
		return Rect2(w * 0.22, h * 0.06, side, side)
	var s: float = minf(w, h)
	return Rect2((w - s) * 0.5, (h - s) * 0.5, s, s)


## This device's player (GameState-like node with `profile`).
static func local(gs: Object) -> Dictionary:
	var p: Dictionary = gs.get("profile") if gs != null and gs.get("profile") is Dictionary else {}
	if ProfileInfo.use_photo(p):
		var t: Texture2D = AvatarPhoto.texture()
		if t != null:
			return {"id": ProfileInfo.avatar(p), "tex": t, "region": Rect2(Vector2.ZERO, Vector2(t.get_size())), "photo": true}
	return of_id(ProfileInfo.avatar(p))


## Another player online: the descriptor's gallery id ("" or unknown = the default face).
static func of_loadout(desc: Dictionary) -> Dictionary:
	return of_id(AvatarCatalog.resolve(String(desc.get("avatar", ""))))


## Round avatar on `ci`, centred at `c`, radius `r`, over the navy disc (transparent portraits).
static func circle(ci: CanvasItem, av: Dictionary, c: Vector2, r: float, back: Color = BACK) -> void:
	ci.draw_circle(c, r, back)
	var tex: Texture2D = av.get("tex", null)
	if tex == null:
		return
	var reg: Rect2 = av.get("region", Rect2())
	var ts: Vector2 = Vector2(tex.get_size())
	if reg.size.x <= 0.0 or ts.x <= 0.0:
		return
	var pts := PackedVector2Array()
	var uvs := PackedVector2Array()
	for i in SEGMENTS:
		var a: float = TAU * float(i) / float(SEGMENTS)
		var d := Vector2(cos(a), sin(a))
		pts.append(c + d * r)
		uvs.append((reg.position + (d * 0.5 + Vector2(0.5, 0.5)) * reg.size) / ts)
	ci.draw_polygon(pts, PackedColorArray([Color.WHITE]), uvs, tex)


## Square avatar filling `rect` (duel band).
static func square(ci: CanvasItem, av: Dictionary, rect: Rect2, back: Color = BACK) -> void:
	ci.draw_rect(rect, back)
	var tex: Texture2D = av.get("tex", null)
	if tex != null:
		ci.draw_texture_rect_region(tex, rect, av.get("region", Rect2(Vector2.ZERO, Vector2(tex.get_size()))))

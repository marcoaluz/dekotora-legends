class_name BrandLogo
extends RefCounted
## T-595: the company logo (GDM Game Development Studio) for the screens that say who made the game: the opening
## (CompanySplash, big), the loading screen (under the game name), the title, the age/terms and welcome screens (bottom
## left corner) and Créditos e licenças (above the text). One texture: res://assets/ui/brand/gdm_logo.png, made from
## docs/conta/Logo Empresa.jpg by tools_dev/make_gdm_logo_t595.gd (black background turned transparent: it sits on the
## dark screens of the game without a black box). A missing file (server export without assets/ui) = nothing shown.

const PATH := "res://assets/ui/brand/gdm_logo.png"
const CORNER_H: float = 52.0          # bottom-left corner logo (title, age/terms, welcome)
const MARGIN: float = 14.0            # docs/DIRECAO_UI.md: nothing important in the 14-unit border

static var _tex: Texture2D = null
static var _tried: bool = false


static func texture() -> Texture2D:
	if not _tried:
		_tried = true
		_tex = load(PATH) as Texture2D if ResourceLoader.exists(PATH) else null
	return _tex


## Width / height of the picture (1.6 if the file is missing, so layouts still compute).
static func aspect() -> float:
	var t: Texture2D = texture()
	return float(t.get_width()) / float(t.get_height()) if t != null and t.get_height() > 0 else 1.6


## The logo `height` units tall (width by the picture). Smooth filter: it is a painting, not pixel art.
static func make(height: float) -> TextureRect:
	var r := TextureRect.new()
	r.name = "BrandLogo"
	r.texture = texture()
	r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	r.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	r.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	r.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	r.custom_minimum_size = Vector2(roundf(height * aspect()), height)
	r.visible = r.texture != null
	return r


## A logo in the bottom-left corner of a full-screen Control (margin + phone safe area), placed again on every resize.
## `room_fn` (optional) answers true when there is room for it (else it hides: a wide plate in the middle).
static func attach_corner(parent: Control, height: float = CORNER_H, room_fn: Callable = Callable()) -> TextureRect:
	var r: TextureRect = make(height)
	r.name = "BrandCorner"
	parent.add_child(r)
	var place := func() -> void:
		if not is_instance_valid(r) or not is_instance_valid(parent):
			return
		r.size = r.custom_minimum_size
		var rect: Rect2 = corner_rect(parent.size, r.size)
		r.position = rect.position
		r.visible = r.texture != null and (not room_fn.is_valid() or bool(room_fn.call(rect)))
	parent.resized.connect(place)                  # (the connection goes away with the parent)
	place.call()
	return r


## Where the corner logo of `logo` units goes on a screen of `view` units.
static func corner_rect(view: Vector2, logo: Vector2) -> Rect2:
	var ins: Rect2 = SafeArea.insets(view)
	return Rect2(Vector2(MARGIN + ins.position.x, view.y - MARGIN - ins.size.y - logo.y).round(), logo)

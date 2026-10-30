class_name PartThumbs
extends RefCounted
## Miniaturas da garagem (T-271): PNG com transparencia renderizados dos modelos 3D reais pelo
## `tools_dev/make_thumbs_t271.gd`, em res://assets/ui/thumbs/<tipo>/<id>.png (tipo = parts | bodies | cabs | mech).
## Sem arquivo, cai num icone do lugar/tipo (fallback): da para acrescentar miniaturas depois sem mexer no codigo.

const DIR := "res://assets/ui/thumbs/"
## Icone de reserva por lugar do caminhao (GarageDecoNav.area_of) ou tipo de item.
const FALLBACK_ICON: Dictionary = {"front": "car_front", "roof": "roof", "side": "side", "rear": "rear", "wheels": "wheel",
	"interior": "seat", "other": "wrench", "bodies": "truck", "cabs": "car_front", "engine": "cog", "turbo": "zap",
	"exhaust": "waves", "upgrade": "wrench", "engine_sys": "gauge", "steering": "shield"}

static var _cache: Dictionary = {}


static func path(kind: String, id: String) -> String:
	return DIR + kind + "/" + id + ".png"


## Textura da miniatura ou null (sem arquivo).
static func texture(kind: String, id: String) -> Texture2D:
	var p: String = path(kind, id)
	if not _cache.has(p):
		_cache[p] = load(p) as Texture2D if id != "" and ResourceLoader.exists(p) else null
	return _cache[p]


static func has(kind: String, id: String) -> bool:
	return texture(kind, id) != null


## Moldura com a miniatura (ou o icone de reserva centralizado). `dim` = item bloqueado/indisponivel (apagado).
static func frame(kind: String, id: String, fallback: String, min_h: float = 62.0, dim: bool = false) -> PanelContainer:
	var f := PanelContainer.new()
	f.name = "Thumb"
	var sb: StyleBoxFlat = GarageStyle.box(Color(GarageStyle.BG, 0.85), Color(1, 1, 1, 0.05), 1, 6, 0)
	sb.content_margin_left = 2
	sb.content_margin_right = 2
	sb.content_margin_top = 2
	sb.content_margin_bottom = 2
	f.add_theme_stylebox_override("panel", sb)
	f.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var tr := TextureRect.new()
	tr.name = "Image"
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.custom_minimum_size = Vector2(0, min_h)
	tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var tex: Texture2D = texture(kind, id)
	if tex != null:
		tr.texture = tex
		tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		tr.set_meta("thumb", true)
	else:                                        # reserva: icone do lugar, pequeno e cinza
		tr.texture = UiKit.icon(String(FALLBACK_ICON.get(fallback, "wrench")))
		if tr.texture == null:
			tr.texture = UiKit.icon("wrench")
		tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		tr.modulate = Color(GarageStyle.DIM, 0.55)
		tr.custom_minimum_size = Vector2(0, min_h)
		tr.set_meta("thumb", false)
		var m := MarginContainer.new()
		m.mouse_filter = Control.MOUSE_FILTER_IGNORE
		for side in ["margin_left", "margin_right", "margin_top", "margin_bottom"]:
			m.add_theme_constant_override(side, int(min_h * 0.26))
		m.add_child(tr)
		f.add_child(m)
		if dim:
			f.modulate = Color(1, 1, 1, 0.55)
		return f
	if dim:
		tr.modulate = Color(0.55, 0.55, 0.6, 0.75)
	f.add_child(tr)
	return f

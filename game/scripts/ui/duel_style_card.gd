class_name DuelStyleCard
extends RefCounted
## T-606 (PROMPT 32 Parte 2, etapa 2; docs/CORRIDA_E_CHEFES.md 8.2 "Legibilidade"): the boss's style card in the duel
## opening, above the player's band (left side; the boss photo is on the right): the nickname of his style ("O muro"),
## his truck in 3 bars (acceleration, curve, weight; BossProfile.bars) and the hint. Only with the switch
## chefes_personalidade (DuelCards.rival fills "style"/"hint"/"bars"); without them nothing is drawn. Drawing only.

const W: float = 158.0
const H: float = 82.0
const BAR_W: float = 64.0
const LABELS: Array[String] = ["intro.bar_accel", "intro.bar_curve", "intro.bar_weight"]


## True when the rival card carries a style (boss with a profile, switch on).
static func has_style(card: Dictionary) -> bool:
	return String(card.get("style", "")) != ""


## Draws the card on `ci` (DuelBand, 480x270 layout). `slide` 0..1 = out..in place (same curve as the bands).
static func draw(ci: CanvasItem, card: Dictionary, slide: float, w: float, h: float, band_top: float,
		hf: Font, bf: Font) -> void:
	if not has_style(card) or slide <= 0.0:
		return
	var red := Color("#ff2a2a")
	var gold := Color("#f5cc5a")
	var x0: float = 10.0 - (W + 20.0) * (1.0 - slide)
	var r := Rect2(x0, band_top - H - 8.0, minf(W, w * 0.5 - 22.0), H)
	ci.draw_rect(r, Color(0.03, 0.02, 0.07, 0.84))
	ci.draw_rect(Rect2(r.position, Vector2(3.0, r.size.y)), red)
	ci.draw_rect(r, Color(red, 0.6), false, 1.0)
	var tx: float = r.position.x + 9.0
	var tw: float = r.size.x - 15.0
	ci.draw_string(bf, Vector2(tx, r.position.y + 10.0), Tr.t("intro.style_label"), HORIZONTAL_ALIGNMENT_LEFT, tw, 7,
		Color(1, 1, 1, 0.6))
	var style: String = String(card["style"]).to_upper()
	ci.draw_string(hf, Vector2(tx + 1.0, r.position.y + 24.0), style, HORIZONTAL_ALIGNMENT_LEFT, tw, 14, Color(0, 0, 0, 0.7))
	ci.draw_string(hf, Vector2(tx, r.position.y + 23.0), style, HORIZONTAL_ALIGNMENT_LEFT, tw, 14, gold)
	var bars: Vector3 = card.get("bars", Vector3(0.5, 0.5, 0.5))
	for i in 3:
		var y: float = r.position.y + 29.0 + i * 8.0
		ci.draw_string(bf, Vector2(tx, y + 6.0), Tr.t(LABELS[i]), HORIZONTAL_ALIGNMENT_LEFT, tw - BAR_W - 4.0, 7, Color.WHITE)
		var bx: float = r.end.x - BAR_W - 8.0
		ci.draw_rect(Rect2(bx, y + 1.0, BAR_W, 5.0), Color(1, 1, 1, 0.15))
		ci.draw_rect(Rect2(bx, y + 1.0, BAR_W * clampf(bars[i], 0.0, 1.0), 5.0), red.lerp(gold, 0.35))
	var hint: String = String(card.get("hint", ""))
	if hint != "":
		ci.draw_multiline_string(bf, Vector2(tx, r.position.y + 63.0), hint, HORIZONTAL_ALIGNMENT_LEFT, tw, 7, 2,
			Color("#21e6ff"))

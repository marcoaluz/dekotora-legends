class_name ResultText
extends RefCounted
## Frases da tela de resultado (T-138): explicam em portugues simples o que aconteceu na corrida, a partir do
## Dictionary de RaceRules.build_result (dados da T-102: perda de carga, batidas, encostadas, pecas).
## Funcoes puras (testaveis sem tela); textos em game/data/i18n/pt-BR.json.


## Relogio m:ss (prazo, folga).
static func clock(t: float) -> String:
	var s: int = maxi(roundi(t), 0)
	return "%d:%02d" % [s / 60, s % 60]


## Tempo de prova m:ss,cc. T-328: rounded to hundredths FIRST (179.996 s used to print "2:60,00").
static func race_clock(t: float) -> String:
	var cs: int = maxi(roundi(t * 100.0), 0)
	return "%d:%02d,%02d" % [cs / 6000, (cs / 100) % 60, cs % 100]


## T-328: payment lines of the Financeiro group, built from the result so that they ADD UP to `pay` (the T-310 card
## left out the Fame bonus, Fama x RaceRules.FAME_TO_YEN, so freight - loss + bonus never matched the payment).
## Each line = [i18n key, signed yen, args]. The cargo line takes the rounding rest (at most 1 yen) so the sum is
## exact; nothing is recalculated for the economy (pay itself comes from RaceRules.build_result). Loss/timeout: only
## the freight that was NOT paid (the screen says SEM PAGAMENTO).
static func pay_breakdown(res: Dictionary) -> Array:
	if res.get("eco_lines", null) is Array:            # T-434: new economy, Economy.settle wrote the lines (sum = pay)
		return res["eco_lines"]
	var freight: int = int(res.get("freight", 0))
	if String(res.get("outcome", "win")) != "win":
		return [["result.freight", freight, []]]
	var pos_b: int = int(res.get("position_bonus", 0))
	var fame_b: int = int(res.get("fame", 0)) * RaceRules.FAME_TO_YEN
	var style_b: int = int(res.get("style_bonus", 0))
	var level_b: int = int(res.get("level_bonus", 0))  # T-434: truck level (estrelas) on the old payment
	var pay: int = int(res.get("pay", 0))
	var loss: int = freight + pos_b + fame_b + style_b + level_b - pay
	var out: Array = [["result.freight", freight, []]]
	if level_b > 0:
		out.append(["eco.line.level", level_b, [int(res.get("level", 1)), roundi(float(level_b) * 100.0 / maxf(float(freight), 1.0))]])
	out.append_array([["result.cargo_row", -loss, []], ["result.position_bonus", pos_b, []]])
	if fame_b > 0:
		out.append(["result.fame_bonus", fame_b, [int(res.get("fame", 0))]])
	if style_b > 0:
		out.append(["result.style_bonus", style_b, [int(res.get("style_best", 0))]])
	return out


## Sum of the payment lines (= pay on a win).
static func breakdown_total(lines: Array) -> int:
	var s: int = 0
	for l in lines:
		s += int((l as Array)[1])
	return s


## "1 batida" / "3 batidas" (chave .one / .many no pt-BR.json).
static func count(n: int, key: String) -> String:
	return Tr.t(key + (".one" if n == 1 else ".many"), [n])


## Titulo grande do resultado.
static func title(res: Dictionary) -> String:
	match String(res.get("outcome", "win")):
		"win":
			return Tr.t("result.title_win", [int(res.get("position", 1))])
		"lose_rival":
			return Tr.t("result.title_lose")
	return Tr.t("result.title_timeout")


## T-310: big headline (VITÓRIA / DERROTA / TEMPO ESGOTADO). The game has no tie: positions are always distinct.
static func headline(res: Dictionary) -> String:
	match String(res.get("outcome", "win")):
		"win":
			return Tr.t("result.headline_win")
		"lose_rival":
			return Tr.t("result.headline_lose")
	return Tr.t("result.headline_timeout")


## T-310: position line under the headline ("1º LUGAR").
static func position_text(res: Dictionary) -> String:
	return Tr.t("result.position", [int(res.get("position", 1))])


## T-310: short summary chips [icon, text, color] (cargo, parts, fame or why there is none; the spare time is in the
## line under the title): the long phrases of lines() turned into a few words each, same data.
static func chips(res: Dictionary) -> Array:
	var out: Array = []
	var won: bool = String(res.get("outcome", "win")) == "win"
	var loss: float = float(res.get("cargo_loss", 0.0))
	if loss <= 0.0005:
		out.append(["package", Tr.t("result.chip_cargo_ok"), UiTheme.GOOD])
	else:
		var pct: int = maxi(roundi(loss / TruckSim.MAX_CARGO_LOSS * 100.0), 1)
		var why: PackedStringArray = []
		if int(res.get("cargo_hits", 0)) > 0:
			why.append(count(int(res["cargo_hits"]), "result.hits"))
		if int(res.get("cargo_touches", 0)) > 0:
			why.append(count(int(res["cargo_touches"]), "result.touches"))
		var t: String = Tr.t("result.chip_cargo_lost", [pct])
		if not why.is_empty():
			t += " (" + ", ".join(why) + ")"
		out.append(["package", t, UiTheme.WARN])
	var broken: int = 0
	var dent: int = 0
	for p in res.get("parts", []) as Array:
		match String((p as Dictionary).get("state", "ok")):
			"broken":
				broken += 1
			"dent":
				dent += 1
	if broken == 0 and dent == 0:
		out.append(["shield", Tr.t("result.chip_parts_ok"), UiTheme.GOOD])
	else:
		var bits: PackedStringArray = []
		if broken > 0:
			bits.append(count(broken, "result.broken"))
		if dent > 0:
			bits.append(count(dent, "result.dented"))
		out.append(["wrench", ", ".join(bits), UiTheme.BAD if broken > 0 else UiTheme.WARN])
	if won or int(res.get("fame", 0)) > 0:             # T-434: a defeat also gives a little Fame
		out.append(["star", Tr.t("result.chip_fame", [int(res.get("fame", 0)), count(int(res.get("overtakes", 0)), "result.overtakes")]), UiTheme.CYAN])
	else:
		out.append(["star", Tr.t("result.chip_no_fame"), UiTheme.TEXT_DIM])
	return out


## T-310: why there was no payment ("" = there was).
static func no_pay_reason(res: Dictionary) -> String:
	if int(res.get("pay", 0)) > 0:
		return ""
	match String(res.get("outcome", "win")):
		"lose_rival":
			return Tr.t("result.no_pay_lose")
		"timeout":
			return Tr.t("result.no_pay_timeout")
	return Tr.t("result.no_pay_zero")


## Frases em ordem: desfecho, carga, pecas, fama.
static func lines(res: Dictionary) -> Array[String]:
	var out: Array[String] = []
	var outcome: String = String(res.get("outcome", "win"))
	var won: bool = outcome == "win"
	match outcome:
		"win":
			out.append(Tr.t("result.why_win", [int(res.get("position", 1)), clock(float(res.get("time_left", 0.0)))]))
		"lose_rival":
			out.append(Tr.t("result.why_lose", [int(res.get("position", 2))]))
		_:
			out.append(Tr.t("result.why_timeout", [clock(float(res.get("deadline", 0.0)))]))
	out.append(cargo_line(res, won))
	out.append(parts_line(res.get("parts", []) as Array))
	if won or int(res.get("fame", 0)) > 0:
		out.append(Tr.t("result.why_fame", [int(res.get("fame", 0)), count(int(res.get("overtakes", 0)), "result.overtakes")]))
	else:
		out.append(Tr.t("result.why_no_fame"))
	return out


## Perda de carga: quanto da carga estragou, por que (batidas, encostadas, dano no bau) e quanto custou.
static func cargo_line(res: Dictionary, won: bool) -> String:
	var loss: float = float(res.get("cargo_loss", 0.0))
	if loss <= 0.0005:
		return Tr.t("result.cargo_ok")
	var pct: int = maxi(roundi(loss / TruckSim.MAX_CARGO_LOSS * 100.0), 1)        # % da carga estragada
	var causes: PackedStringArray = []
	var hits: int = int(res.get("cargo_hits", 0))
	var touches: int = int(res.get("cargo_touches", 0))
	if hits > 0:
		causes.append(count(hits, "result.hits"))
	if touches > 0:
		causes.append(count(touches, "result.touches"))
	if float(res.get("cargo_from_damage", 0.0)) > 0.0005:
		causes.append(Tr.t("result.cause_box"))
	var why: String = Tr.t("result.cause_hits") if causes.is_empty() else (" " + Tr.t("result.and") + " ").join(causes)
	var text: String = Tr.t("result.cargo_lost", [pct, why])
	if won:
		text += " " + Tr.t("result.cargo_cost", [Tr.yen(int(res.get("cargo_loss_yen", 0)))])
	if String(res.get("cargo_trait", "normal")) == "fragile":
		text += " " + Tr.t("result.cargo_fragile")
	return text


## T-436: "As batidas custaram: 1.200 ¥ de carga + 2 peças na oficina (~1 h 30 min)" (economia nova, reparo_tempo).
## "" sem res["eco_crash"] (economia desligada). Os numeros vem de EcoGame.note_crash_cost (o ¥ = a linha da carga do recibo).
static func crash_line(res: Dictionary) -> String:
	var c: Variant = res.get("eco_crash", null)
	if not (c is Dictionary):
		return ""
	var bits: PackedStringArray = []
	var cargo: int = int((c as Dictionary).get("cargo_yen", 0))
	var n: int = int((c as Dictionary).get("parts", 0))
	if cargo > 0:
		bits.append(Tr.t("result.crash_cargo", [Tr.yen(cargo)]))
	if n > 0:
		var secs: int = roundi(float((c as Dictionary).get("minutes", 0.0)) * 60.0)
		bits.append(Tr.t("result.crash_parts", [count(n, "result.crash_n"), EcoGame.wait_text(secs)]))
	if bits.is_empty():
		return Tr.t("result.crash_none")
	return Tr.t("result.crash_cost", [" + ".join(bits)])


## Pecas quebradas/amassadas: quantas e o que fazer.
static func parts_line(parts: Array) -> String:
	var broken: int = 0
	var dent: int = 0
	for p in parts:
		match String((p as Dictionary).get("state", "ok")):
			"broken":
				broken += 1
			"dent":
				dent += 1
	if broken == 0 and dent == 0:
		return Tr.t("result.parts_ok") if not parts.is_empty() else Tr.t("result.parts_none")
	var bits: PackedStringArray = []
	if broken > 0:
		bits.append(count(broken, "result.broken"))
	if dent > 0:
		bits.append(count(dent, "result.dented"))
	return Tr.t("result.parts_damaged", [(" " + Tr.t("result.and") + " ").join(bits)])


## Estado da peca para a tela: "inteira" / "amassada" / "quebrada".
static func state_name(state: String) -> String:
	return Tr.t("part_state." + (state if state in ["ok", "dent", "broken"] else "ok"))


static func state_color(state: String) -> Color:
	match state:
		"broken":
			return UiTheme.BAD
		"dent":
			return UiTheme.WARN
	return UiTheme.GOOD

class_name ShopConfirm
extends RefCounted
## T-489: the purchase confirmation (docs/LOJA_PROPOSTA.md 7.4) as a DialogoDekotora. Safety rules (ECA Digital / Play):
## price and the full fixed content BEFORE buying, "nothing random", gems never become yen nor buy performance, focus
## starts on CANCELAR (Esc / Back = cancel), and never a countdown or "offer ends" line. Real money adds the store's
## own sheet as the 2nd confirmation (PurchaseProvider). No screen calls it yet (the shop screens wait for Marco).
##
## offer = {title: item name, contents: [lines], gems: price in gems (0 = real money), price_text: store price
##          ("R$ 49,90", from the store, never typed here), balance: gems now (server copy)}
## Answers "comprar" or "cancelar".


static func spec(offer: Dictionary) -> Dictionary:
	var gems: int = int(offer.get("gems", 0))
	var real: bool = gems <= 0
	var lines: PackedStringArray = [Tr.t("shop.confirm.you_get", [String(offer.get("title", ""))])]
	for c in offer.get("contents", []):
		lines.append("- " + String(c))
	if real:
		lines.append(Tr.t("shop.confirm.price_real", [String(offer.get("price_text", ""))]))
	else:
		lines.append(Tr.t("shop.confirm.price_gems", [gems]))
		lines.append(Tr.t("shop.confirm.balance_after", [int(offer.get("balance", 0)) - gems]))
	lines.append(Tr.t("shop.confirm.fixed"))
	lines.append(Tr.t("shop.confirm.no_yen"))
	var ok_text: String = Tr.t("shop.confirm.pay", [String(offer.get("price_text", ""))]) if real else Tr.t("shop.confirm.buy")
	return {"nome": "ShopConfirm", "titulo": Tr.t("shop.confirm.title_real" if real else "shop.confirm.title"),
		"texto": "\n".join(lines), "icone": "coins", "cancelar": "cancelar", "foco": "cancelar",
		"botoes": [{"id": "cancelar", "texto": Tr.t("menu.cancel"), "estilo": "cancelar", "nome": "Cancel"},
			{"id": "comprar", "texto": ok_text, "estilo": "primario", "nome": "Buy"}]}


static func ask(offer: Dictionary, pai: Node = null) -> DialogoDekotora:
	var s: Dictionary = spec(offer)
	if pai != null:
		s["pai"] = pai
	return Dialogos.mostrar(s)

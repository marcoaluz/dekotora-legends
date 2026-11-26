class_name ChromePaint
extends RefCounted
## T-510 (decisao do Marco na T-509): Frisos frontais, Frisos cromados triplos e Trilhos cromados passam a ser
## PINTAVEIS. O cromo deles virou o papel "corpo" (deco_body) no catalogo; a cor de fabrica (cromo/ciano) tem corpo
## cromo, entao de fabrica continuam cromados. Para ninguem perder o visual:
## - perfil: uma cor guardada nessas pecas ANTES da T-510 (nao fazia nada e agora pintaria) sai uma vez, com o preco
##   devolvido (`migrate`, chamada pelo GameState.migrate_profile; marca `KEY` no perfil);
## - rivais antigos: a cor unica do caminhao (RivalDef.part_style, aplicada a todas as pecas) nao vale nessas pecas
##   (`strip`); niveis salvos no editor com estilo por peca continuam como estao.

const IDS: Array[String] = ["front_trim_set", "trim_chrome_triple", "skirt_chrome_rails"]
const KEY := "chrome_paint_t510"


static func handles(id: String) -> bool:
	return id in IDS


## Tira a cor de um estilo copiado para uma destas pecas (cor de fabrica = cromo). Devolve o estilo (copia).
static func strip(id: String, style: Dictionary) -> Dictionary:
	if not handles(id) or not style.has("color"):
		return style
	var out: Dictionary = style.duplicate(true)
	out.erase("color")
	return out


## Uma vez por perfil: apaga a cor guardada nessas pecas e devolve o preco dela (se nao era a de fabrica).
## Devolve true se mudou o perfil.
static func migrate(profile: Dictionary) -> bool:
	if int(profile.get(KEY, 0)) >= 1:
		return false
	profile[KEY] = 1
	var styles: Variant = profile.get("part_style", null)
	if styles is Dictionary:
		var refund: int = 0
		var cat: AccessoryCatalog = AccessoryCatalog.get_instance()
		for id in IDS:
			var st: Variant = (styles as Dictionary).get(id, null)
			if not (st is Dictionary) or not (st as Dictionary).has("color"):
				continue
			var cid: String = String((st as Dictionary)["color"])
			var cd: DecoColorDef = DecoColorDef.find(cid)
			if cd != null and cid != DecoStyle.default_color(cat.entry(id)):
				refund += cd.price
			(st as Dictionary).erase("color")
		if refund > 0:
			var key: String = "money_real" if profile.has("money_real") else "money"
			profile[key] = int(profile.get(key, 0)) + refund
	return true

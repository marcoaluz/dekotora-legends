class_name PartColorRoles
extends RefCounted
## T-509 (pedido do Marco: "mudo a cor e nao muda nada"): o que a cor L/R de uma peca da oficina REALMENTE pinta.
## A tabela `TABLE` (gerada por tools_dev/audit_color_t509.gd -- --write-roles) guarda, por peca do catalogo, a fatia da
## area que cada papel ocupa depois de montada (deco_body, deco_trim, deco_led, deco_neon). Com ela a garagem:
## - so oferece cores que mudam algo NESTA peca (duas cores que dao o mesmo visual viram uma so: a atual, a de fabrica
##   ou a mais barata) e pinta a amostra com a cor que vai aparecer de verdade (papel maior + 2a cor);
## - so mostra a grade de LED/neon quando a peca tem esse papel;
## - esconde a grade de cor da peca que nao tem nada pintavel (cromo/textura fixa da Meshy).
## O teste tests/test_part_color_t509.gd monta as pecas e confere que a tabela esta em dia e que toda cor oferecida muda.
## Peca fora da tabela: cai na lista de materiais do catalogo (comportamento de antes).

const TABLE := "res://assets/vehicles/dekotora/truck/part_color_roles.json"
const STRUCTURE: Array[String] = ["deco_body", "deco_trim"]
## Fatia minima de um papel de estrutura para a 2a cor aparecer na faixa da amostra.
const STRIPE_MIN: float = 0.05
## Faixa escura da amostra de cromo sem 2a cor (distingue cromo de branco na grade).
const CHROME_BAND := Color(0.36, 0.40, 0.47)

static var _table: Dictionary = {}
static var _loaded: bool = false


static func table() -> Dictionary:
	if not _loaded:
		_loaded = true
		if FileAccess.file_exists(TABLE):
			var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(TABLE))
			if parsed is Dictionary:
				_table = (parsed as Dictionary).get("parts", {}) as Dictionary
	return _table


## Fatia da area de cada papel {papel: 0..1} da peca (vazio = peca fora da tabela).
static func shares(entry: Dictionary) -> Dictionary:
	return table().get(String(entry.get("id", "")), {}) as Dictionary


static func known(entry: Dictionary) -> bool:
	return table().has(String(entry.get("id", "")))


## A peca tem o papel `role` ("deco_body" | "deco_trim" | "deco_led" | "deco_neon") montada?
static func has_role(entry: Dictionary, role: String) -> bool:
	if known(entry):
		return float(shares(entry).get(role, 0.0)) > 0.0
	return role in (entry.get("materials_used", []) as Array)


## A cor L/R pinta alguma estrutura (corpo ou painel) desta peca?
static func paintable(entry: Dictionary) -> bool:
	for r in STRUCTURE:
		if has_role(entry, r):
			return true
	return false


## Visual que a cor `cd` da a esta peca com o estilo `style` (as luzes escolhidas a parte nao mudam com a cor).
static func look_key(entry: Dictionary, cd: DecoColorDef, style: Dictionary = {}) -> String:
	var roles: Dictionary = cd.roles()
	var parts: Array = []
	for r in ["deco_body", "deco_trim", "deco_led", "deco_neon"]:
		if not has_role(entry, r):
			continue
		var light: String = r.trim_prefix("deco_")
		if r in ["deco_led", "deco_neon"] and String(style.get(light, "")) != "":
			continue                                   # (a luz escolhida na grade de luz fica)
		parts.append("%s=%s" % [r, String(roles[r])])
	return ";".join(parts)


## Cores da grade desta peca: uma por visual diferente. Do grupo de cores iguais fica a atual, senao a de fabrica,
## senao a mais barata (DecoColorDef.all ja vem por preco). Ordem da grade = a de DecoColorDef.all.
static func offered(entry: Dictionary, current: String, style: Dictionary = {}) -> Array[DecoColorDef]:
	var factory: String = DecoStyle.default_color(entry)
	var pick: Dictionary = {}                          # visual -> DecoColorDef escolhida
	var rank: Dictionary = {}                          # visual -> 0 atual, 1 fabrica, 2 outra
	var order: Array[String] = []
	for cd in DecoColorDef.all():
		var k: String = look_key(entry, cd, style)
		var r: int = 0 if String(cd.id) == current else (1 if String(cd.id) == factory else 2)
		if not pick.has(k):
			order.append(k)
			pick[k] = cd
			rank[k] = r
		elif r < int(rank[k]):
			pick[k] = cd
			rank[k] = r
	var out: Array[DecoColorDef] = []
	for cd in DecoColorDef.all():                      # mantem a ordem da grade (por preco)
		var k: String = look_key(entry, cd, style)
		if pick.get(k) == cd:
			out.append(cd)
	return out


## Amostra da cor `cd` nesta peca: [cor principal, faixa] (faixa com alfa 0 = sem faixa). A principal e o papel de
## estrutura que ocupa mais area; a faixa e a luz de fabrica da cor (se a peca tem luz e ela nao foi trocada) ou o
## outro papel de estrutura.
static func swatch(entry: Dictionary, cd: DecoColorDef, style: Dictionary = {}) -> Array[Color]:
	var sh: Dictionary = shares(entry)
	var body: bool = has_role(entry, "deco_body")
	var trim: bool = has_role(entry, "deco_trim")
	var main: String = "deco_body"
	if trim and (not body or float(sh.get("deco_trim", 0.0)) > float(sh.get("deco_body", 0.0))):
		main = "deco_trim"
	var other: String = "deco_trim" if main == "deco_body" else "deco_body"
	var a: Color = _mat_color(cd, String(cd.roles()[main]))
	var b := Color(0, 0, 0, 0)
	for r in ["deco_neon", "deco_led"]:
		if has_role(entry, r) and String(style.get(r.trim_prefix("deco_"), "")) == "":
			b = AccessoryMaterials.color_of(String(cd.roles()[r]))
			break
	if b.a <= 0.0 and has_role(entry, other) and (not known(entry) or float(sh.get(other, 0.0)) >= STRIPE_MIN) \
			and String(cd.roles()[other]) != String(cd.roles()[main]):
		b = _mat_color(cd, String(cd.roles()[other]))
	if b.a <= 0.0 and String(cd.roles()[main]) == "chrome":
		b = CHROME_BAND                                # (cromo = claro + escuro lado a lado; sem isso parece o branco)
	return [a, b]


## Cor de amostra de um material: a amostra curada da cor quando e o corpo dela, senao a cor do material.
static func _mat_color(cd: DecoColorDef, mat: String) -> Color:
	if mat == cd.body:
		return cd.swatch_a
	return AccessoryMaterials.color_of(mat)

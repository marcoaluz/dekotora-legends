class_name PartUnlocks
extends RefCounted
## T-382: pecas fora da loja (PartDef.shop_hidden) e as flags que as liberam. Codigo puro (sem cena): GameState, garagem,
## servidor e testes usam. Uma peca escondida so entra em GameState.all_parts() quando a flag dela (`unlock_flag`) esta
## ligada; nunca se compra (GameState.can_buy recusa sempre, mesmo com a flag ligada ou o modo de teste).
## Hoje so o EDITOR DE RIVAIS (Modo Criador) liga flags (RivalSandbox.enter -> enter_editor, leave -> leave_editor): os tetos
## raros e as pecas de interior da T-391 aparecem na garagem do rival (perfil-sandbox, tudo "possuido") e em nenhum outro lugar.

## Flags ligadas dentro do editor de rivais. Tirar uma daqui = as pecas dela somem tambem do editor.
const EDITOR_FLAGS: Array[String] = ["rare_roofs_t382", "interior_t391",   # T-391: banco, volante, painel, console, radio
	"boss_parts_t399",                                                      # T-399: pecas exclusivas dos 2 ultimos chefes
	"wheels_t407"]                                                          # T-407: 6 rodas da Meshy (lote 1)

static var _on: Dictionary = {}


static func enable(flag: String) -> void:
	if flag != "":
		_on[flag] = true


static func disable(flag: String) -> void:
	_on.erase(flag)


static func is_on(flag: String) -> bool:
	return _on.has(flag)


static func enter_editor() -> void:
	for f in EDITOR_FLAGS:
		enable(f)


static func leave_editor() -> void:
	for f in EDITOR_FLAGS:
		disable(f)


## A peca aparece nas listas (garagem)? Peca normal sempre; escondida so com a flag dela ligada.
static func listed(d: PartDef) -> bool:
	if d == null:
		return false
	return not d.shop_hidden or (String(d.unlock_flag) != "" and is_on(String(d.unlock_flag)))

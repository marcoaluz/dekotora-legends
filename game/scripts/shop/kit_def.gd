class_name KitDef
extends Resource
## T-489: a boss kit (docs/LOJA_PROPOSTA.md section 2). STRUCTURE ONLY: no kit is filled in yet (the parts of bosses
## 1-5 and the prices wait for Marco, questions 9.3 / 9.4). Fixed content listed piece by piece before buying; a kit
## part is never sold loose in the common shop. The boss paints stay a free prize (they are not in `parts`).

const UNLOCK_FIRST_WIN := "first_win"                  # beat the boss once in the Campaign
const UNLOCK_CAMPAIGN := "campaign_complete"           # whole Campaign done (Daichi)

@export var id: StringName = &""
@export var display_key: String = ""
@export var boss: String = ""                          # RivalDef id (boss_kanto, boss_suit...)
@export var parts: PackedStringArray = []              # part ids granted by the kit
@export var gems_price: int = 0                        # whole kit, in gems (0 = not for sale)
@export var single_part_gems: int = 0                  # one part alone, only on the kit screen (0 = not allowed)
@export var unlock: String = UNLOCK_FIRST_WIN
@export var alternative: bool = false                  # the 2nd kit of Renji / Daichi
@export var provisorio: bool = true

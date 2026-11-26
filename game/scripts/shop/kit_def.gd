class_name KitDef
extends Resource
## T-489: a boss kit (docs/LOJA_PROPOSTA.md section 2). Fixed content listed piece by piece before buying; a kit part
## is never sold loose in the common shop (a single part, 200 gems, only on the kit screen). The boss paints stay a free
## prize (2nd win on bosses 1-5) and are not in `parts`. Marco (T-491): option D for bosses 1-5 (1 new signature part +
## 3 crest variants each, kit 500 gems; the parts are still to be made, so those kits have no `parts` and are never
## sold); Renji 1.200 / 900 (alternative), Daichi 1.300 / 1.000; the kit opens on the 1st win, Daichi's with the whole
## Campaign. A kit with no parts, or with a part above the yen shop (Destaque / weight / durability), is never sold.

const UNLOCK_FIRST_WIN := "first_win"                  # beat the boss once in the Campaign
const UNLOCK_CAMPAIGN := "campaign_complete"           # whole Campaign done (Daichi)

@export var id: StringName = &""
@export var display_key: String = ""
@export var boss: String = ""                          # RivalDef id (boss_kanto_02, boss_suit...)
@export var parts: PackedStringArray = []              # part ids granted by the kit
@export var gems_price: int = 0                        # whole kit, in gems (0 = not for sale)
@export var single_part_gems: int = 0                  # one part alone, only on the kit screen (0 = not allowed)
@export var unlock: String = UNLOCK_FIRST_WIN
@export var alternative: bool = false                  # the 2nd kit of Renji / Daichi
@export var provisorio: bool = true

class_name RivalDef
extends Resource
## Rival (bot): nome, dificuldade da IA, cor do caminhao e pecas instaladas. `boss` = chefe do trecho.

@export var id: StringName
@export var display_name: String = ""          # nome provisorio (decisao aberta do Marco)
@export var difficulty: int = 1                # BotDriver.Difficulty
@export var paint: Color = Color.WHITE
@export var part_ids: PackedStringArray = []
@export var boss: bool = false
@export var taunt_key: String = ""              # short taunt in the face-to-face opening (T-156)
@export var truck_key: String = ""             # name of the rival's truck (i18n, T-156)
@export var crest: String = ""                 # one LETTER on the crest of the band (T-156; T-309: no kanji in the UI)
@export var min_fame: int = 0                  # Fama minima do jogador para o rival aceitar o desafio
@export var min_destaque: int = 0              # Destaque minimo (pecas, pintura, adesivos) para aceitar
@export var refuse_key: String = ""            # fala curta de recusa (i18n)
## Caminhao do rival (T-218): id de BodyDef (ex.: "pinkbox"); "" = sorteado a cada corrida (RaceScene3D.RIVAL_POOL).
@export var body: String = ""
## T-276: fixed voice of this rival (VoiceDef id in data/voices/voices/; "" = VoiceBank.bot_voice by seed).
@export var voice: String = ""
## T-301: 3D figure / portrait of this rival (RivalFigure.MODELS id, e.g. "rival1"); "" = drawn driver of the bands.
@export var figure: String = ""
## T-313: nickname under the name ("O Homem de Naniwa"; i18n) and the colour/light of EVERY part of his truck
## ({"color": DecoColorDef id, "led": DecoLightDef id, "neon": DecoLightDef id}; empty = factory colours).
@export var title_key: String = ""
@export var part_style: Dictionary = {}
## T-314 (rival editor, data/rivals/<id>/rival.tres): the 2 trucks are nivel_1/2.tres (T-375; there were 3) (RivalLevelDef). The fields above
## (part_ids, paint, part_style, body) stay as the LEGACY truck: used when the rival has no level files.
## `kanji` = name on the truck sign (WORLD only, never in the UI, T-309). `portrait` = res:// image ("" = figure/drawn).
@export var kanji: String = ""
@export var portrait: String = ""
@export var aggression: float = 0.5            # 0..1, base aggression (T-604: with ritmo_disputa = the aggression of his profile)
## T-604 (PROMPT 32): fighting profile (RivalBehavior id in data/ai/behavior_<id>.tres; "" = "estradeiro" with `aggression`).
## Bosses use data/ai/bosses/<id>.tres (BossProfile) when chefes_personalidade is on.
@export var behavior: StringName = &""
## T-606 (editor, aba Comportamento): adjustments over the profile above, {field: value} (RivalBehavior.TWEAKABLE).
## Empty = the profile as it is. Only read with ritmo_disputa on (the brain), like `behavior`.
@export var behavior_tweaks: Dictionary = {}
@export var slot: int = 0                      # position in the editor list (1..30; 0 = after the others)
@export var boss_rank: int = 0                 # "truck of boss N" (0 = not a boss truck)
@export var planned_stage: String = ""         # CampaignStageDef id where the creator plans to use the rival ("" = none)
## Forced level per campaign stage: {stage_id: 1|2}; a stage not listed uses the encounter count (RivalAppearance).
@export var stage_levels: Dictionary = {}
## T-380: how many trucks this rival has: 2 (Level 1 + Level 2, the default) or 1 = SINGLE LEVEL (the last bosses of the
## campaign: one truck, already at the final strength; only nivel_1.tres is used and nothing asks for a Level 2).
@export var levels: int = 2
@export var notes: String = ""
## T-397: what this boss gives after `reward_wins` WINS against him in the campaign (different boss stages; 2 = the 2nd
## encounter, the rematch f06-f10; 1 = Renji/Daichi, single encounter): his paints (PartDef.reward_of = this id, linked
## by themselves) + `win_rewards` ("part:<id>" or "mech:<id>"; empty today). BossRewards applies it.
@export var reward_wins: int = 2
@export var win_rewards: PackedStringArray = []


func level_count() -> int:
	return clampi(levels, 1, RivalCatalog.LEVELS)


func single_level() -> bool:
	return level_count() == 1


## Styles for TruckNode.apply_loadout: the same `part_style` on each part id.
func styles_for(ids: PackedStringArray) -> Dictionary:
	var out: Dictionary = {}
	if part_style.is_empty():
		return out
	for id in ids:
		out[id] = ChromePaint.strip(String(id), part_style.duplicate())   # T-510: frisos/trilhos cromados ficam cromo
	return out


## Name shown on screen (T-309): i18n "rival.<id>.name" (pt-BR / en), else display_name.
static func shown_name(rv: RivalDef) -> String:
	if rv == null:
		return ""
	var key: String = "rival.%s.name" % String(rv.id)
	var txt: String = Tr.t(key)
	return txt if txt != key else rv.display_name

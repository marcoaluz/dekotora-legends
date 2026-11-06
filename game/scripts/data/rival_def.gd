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


## Styles for TruckNode.apply_loadout: the same `part_style` on each part id.
func styles_for(ids: PackedStringArray) -> Dictionary:
	var out: Dictionary = {}
	if part_style.is_empty():
		return out
	for id in ids:
		out[id] = part_style.duplicate()
	return out


## Name shown on screen (T-309): i18n "rival.<id>.name" (pt-BR / en), else display_name.
static func shown_name(rv: RivalDef) -> String:
	if rv == null:
		return ""
	var key: String = "rival.%s.name" % String(rv.id)
	var txt: String = Tr.t(key)
	return txt if txt != key else rv.display_name

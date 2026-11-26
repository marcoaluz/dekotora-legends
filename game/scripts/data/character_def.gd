class_name CharacterDef
extends Resource
## T-370 (23A): a character of the game, one file per character in data/characters/<id>.tres (read through
## CharacterRegistry). Bosses, rivals, the mechanic, the dispatcher and the protagonists share this registry. A stage
## (StageDef) points to ONE character id; the race rival comes from `rival_id` (RivalDef: the truck and the AI).
## `kanji` = the name on the truck sign / world only (never in the UI, T-309). Pure data.

@export var id: StringName
@export var display_name: String = ""
## T-380: nickname from the folder of docs/Personagens/ ("Primeiro Chefe", "Gótica"...): data/editor/docs only, not a UI title
## (the title under the name on screen is RivalDef.title_key).
@export var nickname: String = ""
## Kanji of the name: WORLD only (truck sign). T-380: the bosses' kanji are a PROPOSAL pending a native speaker
## (docs/REVISAO_JAPONES.md).
@export var kanji: String = ""
## "boss" | "rival" (common rival) | "protagonist" | "mentor" | "npc".
@export var role: StringName = &"npc"
@export var model: String = ""                 # res:// .glb of the 3D model ("" = none: the character only has portraits)
@export var portrait: String = ""              # res:// base portrait (expressions: <id>_<expr>.png next to it)
@export var voice_id: String = ""              # VoiceDef id (VoiceBank.voice); "" = to choose. T-375: today PROVISIONAL (player voices)
                                               # until Marco says which voice is whose; edited in the rival sheet (VoiceCast warns)
@export var extra_anims: PackedStringArray = []
@export var scale: float = 1.0
@export var offset: Vector3 = Vector3.ZERO
@export var tri_budget: int = 0                # triangles allowed on the phone (0 = no 3D model)
@export var rival_id: String = ""              # RivalDef this character races as ("" = does not race)
@export var notes: String = ""
## T-479: portrait frames (BossFrames). Prefix of the frame set, e.g. "res://assets/ui/boss_frames/daigo_tanaka_n1"
## (+ "_round.svg", "_rect.svg"...). "" = none (the generic kit frame). Single-level bosses only have frame_n2.
@export var frame_n1: String = ""
@export var frame_n2: String = ""


func races() -> bool:
	return rival_id != ""


func is_boss() -> bool:
	return role == &"boss"


## The RivalDef of this character (null if it does not race). T-511: a missing rival (deleted in the editor) gives a
## generic bot rival and a warning (RivalCatalog.find_or_stub); `where` = who asks (the stage), for the warning.
func rival(where: String = "") -> RivalDef:
	if rival_id == "":
		return null
	return RivalCatalog.find_or_stub(rival_id, where if where != "" else "personagem %s" % id)

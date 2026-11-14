class_name VoiceDef
extends Resource
## T-276: one voice (a fixed speaker: archetype x gender x age). Player voices: tools/gen_voice_data_t276.py into
## game/data/voices/voices/<id>.tres; boss/rival voices (T-375): tools/gen_voices_t375.py into data/voices/<id>/voz.tres.
## Audio files: game/assets/audio/voices/<id>/<id>_<line>.ogg (or <id>/<line>.ogg; .mp3/.wav too).
## A voice without files still works: the subtitle shows, nothing plays.

@export var id: String = ""                    # e.g. "yankii_m35"
@export var gender: String = "m"               # "m" | "f" (picks VoiceLineDef.ja / ja_f)
@export var age: int = 30                      # approximate age (docs and the garage)
@export var age_band: String = "adult"         # young | adult | old
@export var archetype: String = ""             # yankii | educado | debochado | veterano | durona
@export var wave: int = 2                      # 1 = first batch to generate in ElevenLabs
@export var lines: PackedStringArray = []      # the 24 line ids of this voice's profile
@export var default_taunt: String = "15"       # short tap of the player's voice button
@export var chatty: float = 1.0                # multiplies every trigger chance (the mocking kid talks more)
@export var timbre_pt: String = ""             # timbre description (pt-BR) to pick/design the voice
@export var design_prompt: String = ""         # ElevenLabs "Voice Design" prompt (English, voice speaks Japanese)
## Per-line text for this voice: id -> "ja|romaji|pt|duration" (pt and duration optional, "" = keep the line's).
@export var overrides: Dictionary = {}
## T-280: real length (s) of each generated audio file (line id -> s), measured by `tools/gen_voices.py --durations`
## (via tools/gen_voice_data_t276.py). The director holds the channel for max(target, real): no overlap.
@export var audio_durations: Dictionary = {}

## T-375: role of the voice. "jogador" = the 17 voices above (T-276..T-295): the player picks one for Kaito/Aiko in the
## garage, the bots draw from them. "chefe" (one exclusive voice per boss) and "rival" (common rivals, may be shared) live
## in data/voices/<id>/voz.tres and are PROVISIONAL ("aguardando") until Marco says which voice is whose.
@export var uso: String = "jogador"            # jogador | chefe | rival
@export var status: String = "pronta"          # pronta | aguardando (skeleton: no own lines and no audio yet)
@export var display_name: String = ""          # editor name of a new voice ("Chefe 1 (rascunho)")
@export var design_pt: String = ""             # description for the voice generator, in Portuguese (design_prompt = English)
@export var pitch: String = "medio"            # grave | medio | agudo, relative to the gender (matrix "quem é diferente de quem")
@export var rhythm: String = "medio"           # lento | medio | rapido
@export var dialect: String = "padrao"         # padrao | kansai | kyoto | hiroshima | tohoku | hakata | nagoya (docs/REVISAO_JAPONES.md)
@export var fx_pitch: float = 1.0              # post-processing: AudioEffectPitchShift (clamped to 0.9..1.1)
@export var fx_speed: float = 1.0              # post-processing: playback speed (clamped to 0.9..1.1)
## Boss only: "boss_intro" | "boss_defeat" | "boss_win" -> "ja|romaji|pt|en|duration" ("" = still to write).
@export var exclusive_lines: Dictionary = {}
@export var suggested_for: String = ""         # PROVISIONAL hint: character the draft was thought for (NOT an assignment)
@export var direction_pt: String = ""          # general acting direction (pt-BR)
## T-394: the REAL voice Marco made in ElevenLabs for a boss (status "escolhida" = chosen, own lines written, audio still
## missing; "pronta" once tools/importar_vozes_personagem.py brings the files). Written by tools/gen_vozes_chefes_t394.py.
@export var elevenlabs_name: String = ""       # name exactly as in ElevenLabs ("Homem_Jovem_adulto_ch1")
@export var sample_path: String = ""           # timbre sample, relative to the project root (docs/Personagens/<pasta>/<arquivo>.mp3)
@export var energy: String = "media"           # baixa | media | alta (matrix "quem é diferente de quem")
@export var used_by: PackedStringArray = []    # characters that use this voice (kept equal to CharacterDef.voice_id by the tests)
## Numbers measured on the sample (tools/analisar_amostras_vozes_t394.py): f0_hz (median pitch), f0_range_st (spread in
## semitones), syll_s (energy peaks per second of speech ~ syllables/s), bright_hz (spectral centroid). {} = not measured.
@export var measured: Dictionary = {}

const OWN_LINES_FILE := "falas.tres"           # T-394: data/voices/<id>/falas.tres (VoiceLinesDef: the voice's own lines)

const FX_MAX: float = 0.1                       # post-processing never beyond +-10% (it would sound artificial)


func speed() -> float:
	return clampf(fx_speed, 1.0 - FX_MAX, 1.0 + FX_MAX)


func pitch_scale() -> float:
	return clampf(fx_pitch, 1.0 - FX_MAX, 1.0 + FX_MAX)


func waiting() -> bool:
	return status == "aguardando"


## T-394: chosen by Marco (real ElevenLabs voice + own lines), with or without audio yet.
func chosen() -> bool:
	return status in ["escolhida", "pronta"] and uso != "jogador"

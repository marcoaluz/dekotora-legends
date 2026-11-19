class_name PlayerVoiceEntry
extends Resource
## T-484: how one voice of the common bank shows up in the player's voice picker (data/voices/player_voices.tres).
## The voice itself (lines, audio, gender of the Japanese register) stays in VoiceDef; this is only what the player
## sees: the fixed number ("Voz 3"), the row (male/female), whether that gender is confirmed and the sample line of ▶.
## Never shown on screen: the id. The display name lives in the i18n (`voice.pick.name.<id>`) and only shows once
## PlayerVoiceCatalog.names_approved is true.

@export var voice_id: String = ""             # VoiceDef.id (data/voices/voices/<id>.tres)
@export var number: int = 0                   # "Voz N" inside its row; fixed, never reused (a new voice gets the next one)
@export var gender: String = "m"              # "m" = row MASCULINAS, "f" = row FEMININAS
## false = the gender was not clear from the voice description: Marco has to confirm (docs/NOMES_VOZES.md). The voice
## still shows in the row of `gender`, the doc lists it as "a confirmar".
@export var gender_confirmed: bool = true
@export var sample_line: String = "28"        # line played by ▶ (with subtitle); must have audio and not be strong

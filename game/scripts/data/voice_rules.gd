class_name VoiceRules
extends Resource
## T-276: numbers of the voice system (game/data/voices/voice_rules.tres). The director (sim/voice_director.gd)
## reads them on the server and offline; the presentation reads the radio/duck ones.

## Every trigger the simulation can raise (VoiceTriggers). Each must have at least one line (tests).
const TRIGGERS: Array[String] = ["behind_close", "blocked_traffic", "cut_suffered", "front_braking", "crash_suffered",
	"crash_side", "crash_given", "traffic_hit", "heavy_damage", "rival_crash", "overtake", "overtaken", "lead_pressured",
	"lead_comfortable", "pressing", "target_slow", "given_way", "boost", "duel_start", "win", "lose", "provoked",
	"retake", "rival_close_pass", "rival_scrape", "rival_combo",     # T-308 etapa 2 (A2: the rival reacts)
	# T-606 (corrida intensa): raised ONLY by the dispute brain (DisputeVoice), i.e. with the switch ritmo_disputa on;
	# off, nothing asks for them and the voices are the ones of before.
	"chase_start", "recovered_contact", "door_closed", "vanish_mirror", "shove_given", "risk_taken", "punish_error",
	"adapt_noticed", "adapt_left", "adapt_right", "phase_two", "horn_annoyed", "horn_ignored"]
## T-606: the triggers of the dispute brain (subset of TRIGGERS).
const DISPUTE_TRIGGERS: Array[String] = ["chase_start", "recovered_contact", "door_closed", "vanish_mirror", "shove_given",
	"risk_taken", "punish_error", "adapt_noticed", "adapt_left", "adapt_right", "phase_two", "horn_annoyed", "horn_ignored"]
## Triggers that wait (up to `pending_s`) when the channel is busy instead of being dropped.
## (T-606: Daichi's second phase is said once per race and must be heard: it waits like the start, win and lose.)
const MUST: Array[String] = ["duel_start", "win", "lose", "phase_two"]

@export var rival_cooldown: float = 8.0        # s between two lines of the same rival
@export var player_cooldown: float = 4.0       # s between two presses of the player's voice button
@export var gap_s: float = 0.35                # silence after a line before the next one may start
@export var state_cooldown: float = 12.0       # s before the same rival repeats the same state trigger (behind_close...)
@export var range_m: float = 220.0             # a rival only talks within this distance of a human
## T-461: in a 1-on-1 duel (the Campaign) the only rival talks from farther (on the radio): a boss that pulled away
## more than range_m used to go silent for the rest of the race.
@export var duel_range_m: float = 700.0
@export var check_every: float = 0.5           # s between the state checks (behind, leading, side by side...)
@export var retort_chance: float = 0.55        # chance the provoked rival answers the player
@export var retort_delay: float = 0.4          # s after the player's line ends
@export var retort_range_m: float = 90.0       # the player's line provokes the nearest rival within this distance
@export var mood_s: float = 6.0                # provoked: s of bad mood (more lines, stronger lines, BotDriver.provoke)
@export var mood_chance_mul: float = 1.6
@export var pending_s: float = 1.5             # MUST lines wait this long for the channel
## T-483: a boss's start/win/lose waits this long (it also cuts a common rival's line and skips the 8 s rule): the
## result screen comes 2.6 s after the finish, so a lost "you won" line would never be heard.
@export var boss_pending_s: float = 6.0
@export var radio_m: float = 70.0              # presentation: farther than this = radio filter
@export var duck_db: float = -4.0              # presentation: engine and music while someone talks (T-463: was -7; AudioMixDef caps it)
## trigger -> chance (0..1) each time it fires (configurable; missing = 0.5)
@export var chances: Dictionary = {}


func chance(trigger: String) -> float:
	return float(chances.get(trigger, 0.5))


static func current() -> VoiceRules:
	var r: VoiceRules = load("res://data/voices/voice_rules.tres") as VoiceRules
	return r if r != null else VoiceRules.new()

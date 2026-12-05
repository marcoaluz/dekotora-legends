class_name RivalDifficulty
extends RefCounted
## T-606 (PROMPT 32 Parte 2, etapa 2; docs/CORRIDA_E_CHEFES.md 3 and questions 8/9): "Dificuldade dos rivais" =
## Fácil / Normal / Difícil / Chefão for EVERY rival (Campaign, freights, quick race), saved in the PROFILE.
## Only with the switch dificuldade_ajustavel; off = the old option "Dificuldade dos chefes" (Settings.boss_difficulty,
## 0..2, bosses only) exactly as before.
##   - Chefão (3) unlocks after the whole Campaign is won (question 8); locked, a saved 3 counts as Difícil.
##   - It changes only DECISIONS (the DisputeRules table: pedal, risk, persistence, adaptation, error, reaction) and the
##     boss engine diff of DisputeRules.boss_power_diff; physics never changes.
##   - The PROMPT 31 formula (RivalPerf.boss_level, BossTuning) is untouched (question 9): it gets legacy() = 0..2
##     (Chefão = Difícil there).
## Migration (profile without the key): the value of the old option (Settings.boss_difficulty), nothing written until the
## player chooses.

const KEY := "rival_difficulty"
const CHEFAO: int = 3
const NAMES: Array[String] = ["options.boss_diff.0", "options.boss_diff.1", "options.boss_diff.2", "options.rival_diff.3"]


static func enabled() -> bool:
	return EconomyFlags.is_on("dificuldade_ajustavel")


static func _settings_value() -> int:
	var st: Node = Engine.get_main_loop().root.get_node_or_null("Settings") if Engine.get_main_loop() is SceneTree else null
	return clampi(int(st.get("boss_difficulty")), 0, 2) if st != null else 1


## The option in force (0..3). Switch off = Settings.boss_difficulty (0..2), as before.
static func option(profile: Dictionary) -> int:
	if not enabled():
		return _settings_value()
	var v: int = clampi(int(profile.get(KEY, _settings_value())), 0, CHEFAO)
	if v == CHEFAO and not chefao_unlocked(profile):
		return 2
	return v


## The value for the systems of before (BossTuning, RivalPerf.boss_level of PROMPT 31): Chefão = Difícil.
static func legacy(v: int) -> int:
	return clampi(v, 0, 2)


## Chefão: the whole Campaign won (the edition's stages; demo = the demo stages).
static func chefao_unlocked(profile: Dictionary) -> bool:
	var camp: CampaignDef = CampaignDef.main()
	return camp != null and CampaignProgress.next_stage(profile, camp) == null


## Choose (switch on): saved in the profile; the old option follows (0..2) so the old systems stay coherent.
static func choose(profile: Dictionary, v: int) -> int:
	var c: int = clampi(v, 0, CHEFAO)
	if c == CHEFAO and not chefao_unlocked(profile):
		c = 2
	profile[KEY] = c
	var st: Node = Engine.get_main_loop().root.get_node_or_null("Settings") if Engine.get_main_loop() is SceneTree else null
	if st != null:
		st.set("boss_difficulty", legacy(c))
	return c

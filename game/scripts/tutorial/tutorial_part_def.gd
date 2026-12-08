class_name TutorialPartDef
extends Resource
## T-630: one part of the guided tutorial (data/tutorial/<id>.tres): race, result, garage, mech, modes. Each part
## shows the first time the player reaches it (TutorialProgress), with SKIP, and can be seen again from Options.

@export var id: String = ""
## Feature the whole part needs ("" = always; "mech_tab" = the MECÂNICA tab exists).
@export var needs: String = ""
@export var steps: Array[TutorialStepDef] = []


## The steps this run can show (a step whose feature is missing is left out).
func steps_for(features: Dictionary) -> Array[TutorialStepDef]:
	var out: Array[TutorialStepDef] = []
	for s in steps:
		if s != null and (s.needs == "" or bool(features.get(s.needs, false))):
			out.append(s)
	return out

class_name VoiceLinesDef
extends Resource
## T-394: the own lines of one voice (data/voices/<voz>/falas.tres). Today only the 7 boss voices have them.

@export var voice_id: String = ""
@export var lines: Array = []                  # VoiceOwnLine sub-resources, in display order


func by_id(id: String) -> VoiceOwnLine:
	for l in lines:
		if l is VoiceOwnLine and (l as VoiceOwnLine).id == id:
			return l
	return null


func of_situation(sit: String) -> Array[VoiceOwnLine]:
	var out: Array[VoiceOwnLine] = []
	for l in lines:
		if l is VoiceOwnLine and (l as VoiceOwnLine).situation == sit:
			out.append(l)
	return out

class_name RouteDef
extends Resource
## Trecho de rota: forma da pista (secoes), frete, cenario e rival. Gera um Track para a simulacao.

@export var id: StringName
@export var display_key: String = ""
@export var region: StringName = &"kanto"
@export var freight: int = 0
@export var sections: Array[Dictionary] = []   # {length, curve, hill}
@export var scenery: StringName = &"coast"     # coast, city, mountain
@export var rival_id: StringName
@export var traffic: int = 1                   # TrafficSim.Density
@export var night: bool = true                 # musica e farois; derivado da hora do dia (dia = false)
@export var time_of_day: StringName = &"night" # preset em data/time/ (night, dusk, day)
@export var fame_required: int = 0
@export var tunnels: Array[Vector2] = []        # (inicio m, comprimento m) so visual: Tunnel3D
@export var places: PackedStringArray = []      # cidades do trecho (origem/destino dos contratos)
@export var deadline_s: float = 0.0             # prazo de entrega (s); 0 = calculado pelo comprimento do trecho
## Eventos de pista (T-139): fixos {kind: accident|works|narrow, z, length, lanes:[1..3]} (z = inicio do afunilamento,
## length inclui o afunilamento) + ate `random_events` sorteados pela semente da corrida, cada um com `random_chance`.
@export var events: Array[Dictionary] = []
@export var random_events: int = 1
@export var random_chance: float = 0.45
## Trechos com 2 faixas (T-153): {start, end, lanes: 2, taper, look} (formato e regras em LaneSections). A faixa da
## DIREITA acaba; `look` (tunnel | bridge | old_viaduct) so muda o visual.
@export var lane_sections: Array[Dictionary] = []
## Pontes (T-153): (inicio m, comprimento m), so visual (pilares, guarda-corpo, mar embaixo): SectionStructures3D.
@export var bridges: Array[Vector2] = []
## T-621: transito FIXO do trecho (TrafficGroups): grupos de carros lentos que entram na pista num ponto fixo quando o
## caminhao da frente chega perto, iguais para todos. Formato em TrafficGroups. So valem com o interruptor ritmo_disputa
## (RaceAISetup.fixed_traffic); desligado, a corrida e a de antes.
@export var traffic_groups: Array[Dictionary] = []

const DEADLINE_REF_SPEED: float = 27.0           # m/s (~97 km/h) de referencia para o prazo
const DEADLINE_SLACK: float = 1.2                # folga sobre o tempo de referencia


func length_m() -> float:
	var total: float = 0.0
	for s in sections:
		total += float(s["length"])
	return total


## Prazo de entrega em segundos: vence quem chega primeiro E dentro deste tempo (docs/DECISOES.md, ATB-1).
func deadline() -> float:
	if deadline_s > 0.0:
		return deadline_s
	return roundf(length_m() / DEADLINE_REF_SPEED * DEADLINE_SLACK)


## Eventos desta corrida: os fixos da rota + os sorteados por `race_seed` (o servidor sorteia e manda no setup).
func build_events(track: Track, race_seed: int) -> TrackEvents:
	return TrackEvents.roll(events, track, race_seed * 31 + String(id).hash(), random_events, random_chance, tunnels)


func build_track(seed_: int = 7) -> Track:
	var t := Track.new()
	for s in sections:
		t.add_section(float(s["length"]), float(s["curve"]), float(s.get("hill", 0.0)))
	t.set_lane_sections(lane_sections)
	t.decorate_roadside(seed_)
	t.set_toll(TollPlaza.DEFAULT_Z)                 # T-207: the road splits around the booth island at the toll gate
	return t

class_name Protocol
extends RefCounted
## Constantes do protocolo de rede (docs/MULTIPLAYER.md).

const VERSION: int = 35                  # 2 = T-139: eventos de pista no setup; 3 = T-144/T-141: buzina no comando, buzina/freada/empurrao e carro arremessado no snapshot; 4 = T-152: tranco da batida no snapshot; 5 = T-153: trechos de 2 faixas (`lane_sections`) no setup; 6 = T-156: abertura frente a frente (`intro`, `countdown_total` no setup; contagem do servidor mais longa), grid lado a lado e comboio; 7 = T-173: descritor com `horn` (buzina escolhida) e os outros tocam motor/turbo/escape do descritor; 8 = T-183: carro acidentado no snapshot (1 byte por carro); 9 = T-204: abertura nova do duelo (5 s + 3 s de contagem: `countdown_total` 8 s em vez de 9,4 s); 10 = T-207: pedagio com ilha central e fisica (a simulacao mudou: cliente antigo preveria errado); 11 = T-208: abertura de 8,9 s (`countdown_total` 11,9 s) e o servidor so comeca a contar quando todos montaram a corrida (`c_race_loaded`; `s_state(COUNTDOWN)` = o relogio comecou agora); 12 = T-211: descritor com `style` (cor L/R e letreiro) por peca e acoes set_part_color/set_part_sign; 13 = T-214/T-215: estilo com cor das luzes (`led`/`neon`) e 2o nivel do deque (`top`), acoes set_part_light/install_top; 14 = T-218: caminhoes de homenagem (modelos novos no descritor, bots com modelo sorteado no setup, acao buy_body); 15 = T-219: peso do caminhao (aceleracao, troca de faixa e inercia da carga/pecas pelo data/feel/truck_feel.tres; histerese do bot preso atras de um lento): a simulacao mudou, cliente antigo preveria errado; 16 = T-231: pecas da oficina lote 2 (para-choque traseiro com lanternas, foguete, contorno do bau; encaixes novos `rocket`/`box_light_*`) e bots com pecas sorteadas pela semente (descritor e massa mudaram); 17 = T-232: pinturas (mural de cada lado, traseira, teto: encaixes `mural`/`rear_paint`/`roof_paint`) e bots/rivais com pinturas sorteadas (descritor mudou); 18 = T-233: pecas da oficina lote 4 (para-choque da frente com seta/placa, retrovisor, escada, saias; encaixes `mirror_stay`/`ladder`) e bots com para-choque/saia/retrovisor sorteados (descritor e massa mudaram); 19 = T-239: luz de freio no snapshot (flags2, 1 byte por caminhao) e porta traseira do bau sem luzes; 20 = T-240: cabine trocavel nos caminhoes de homenagem e cabines HAYATE (`flat_wide`/`flat_quad`) nos baus antigos (o `cab` do descritor passa a valer nesses modelos; bots online com a cabine de fabrica); 21 = T-234: pecas da oficina lote 5 (calotas, escapamentos, grades, buzinas no topo da carga, interior no para-brisa; encaixes `horn`/`interior`) e bots com calota/grade novas sorteadas (descritor e massa mudaram); 22 = T-256: estilo com a disposicao das cornetas (`side`) e a arte na lata da grade (`art`), acoes set_part_side/set_part_art; buzina em 2 encaixes (`horn_r`/`horn_l`); 23 = T-264: para-choques grandes da frente (abas ate a roda) no descritor e nos bots (sorteio e massa mudaram); 24 = T-273: montagem por cabine e por carga e modelos salvos (acoes select_body/select_cab/set_paint/set_decals/set_light_pattern/save_preset/load_preset/delete_preset; perfil com `builds`/`presets`/`cab_paint`; descritor com `cab_paint`); 25 = T-272 etapa 3: pecas retiradas (reembolso na migracao do perfil do servidor), compra/instalacao de peca que nao cabe recusada no servidor, grade x frisos exclusivos, bots com mais pecas (viseira, deque, contorno do bau) e so as que cabem (descritor e massa mudaram); 26 = T-272 etapa 4a: pecas novas da frente (grades por familia de cabine, extensoes do para-choque, farois auxiliares, frisos) que o servidor precisa conhecer, farois auxiliares so no para-choque com lugar (regra no servidor), acao set_part_ledopt (LED do retrovisor no estilo `ledopt`) e bots com a grade da familia da cabine (descritor e massa mudaram); 27 = T-276: vozes (evento "voice" {truck, line, voice, trigger, dur} em s_events, decidido pelo servidor; mensagem c_voice(slot) do botao de voz; descritor com `voice`; rival provocado fica mais agressivo); 28 = T-282: segunda parte do teto (lugar `roof_box`, 4 pecas novas no 2o nivel do deque, POR CIMA ou POR BAIXO no estilo `pos`, acao set_part_pos; descritor e massa mudaram); 29 = T-283: cargas abertas (cacamba com murais/pinturas/LED e lona `dump_cover`; graneleira e lona verde com tampas `gate_r`/`gate_l`/`gate_rear` de imagem/cor, estilo `img`, acao set_part_img; pecas de fabrica das tampas da graneleira); 30 = T-292: 6 vozes novas (boss_m50, leader_m35, rookie_m18, cool_f30, fierce_f20, gentle_f18): o sorteio da voz dos bots pela semente (servidor e cliente) passa a usar 17 vozes e o servidor aceita os ids novos no descritor; 31 = T-339: placas do teto da carga (lugar `cargo_sign`, 5 pecas novas, estilo `pos` both/front/rear pela acao set_part_pos; descritor e massa mudaram), "Andon painel grande" retirado (reembolso) e tampa da graneleira sem escolha = cor lisa (antes o mural de fabrica); 32 = T-340: modo das luzes por peca (estilo `pattern` no descritor, acao set_part_pattern; a secao LUZES geral saiu: o perfil migra o padrao antigo para as pecas com luz) e cor da luz do neon de chao original (set_part_light aceita underglow_neon_dx); 33 = T-354: regra de sala `climate` (night, night_rain, day, dusk; "" = a hora da rota) e trechos mais longos (Montanha 3:30, Praia 4:00, Cidade 5:00: a pista do cliente antigo nao bate); 34 = T-436: encosto lateral entre caminhoes estraga bem menos as pecas (Collision.side_damage_mult): a simulacao mudou (massa de peca quebrada), cliente antigo preveria errado; 35 = T-450: 7 pecas novas da Segunda parte do teto (descritor e massa mudaram) e bau/cilindro POR CIMA dos deques sem face plana (sobrancelhas, capa de 3 luzes; RoofPerch)
const DEFAULT_PORT: int = 24600
const MAX_PLAYERS: int = 4
const COMMAND_RATE: float = 30.0          # comandos por segundo (cliente -> servidor)
const SNAPSHOT_RATE: float = 20.0         # snapshots por segundo (servidor -> clientes)
const SERVER_TICK: float = 1.0 / 30.0     # igual a RaceSim.FIXED_DT
const COUNTDOWN_SECONDS: float = 3.0
## T-208: o servidor espera cada jogador montar a corrida (c_race_loaded) antes de contar; no maximo isto (celular lento).
const LOAD_WAIT_MAX: float = 30.0
const ROOM_CODE_LENGTH: int = 6
const ROOM_CODE_ALPHABET: String = "ABCDEFGHJKLMNPQRSTUVWXYZ23456789"
const INTERPOLATION_DELAY: float = 0.1    # outros caminhoes desenhados 100 ms no passado

enum RoomState { LOBBY, COUNTDOWN, RACING, FINISHED }
enum DamageMode { REAL, RACE_ONLY }

static func default_rules() -> Dictionary:
	return {
		"route": "kanto_1_coast",
		"damage": DamageMode.REAL,       # "Real" grava o dano no perfil; "Só na corrida" nao grava
		"bots": 1,                       # bots para completar o grid (ate 4 caminhoes no total)
		"traffic": 1,                    # TrafficSim.Density
		"night": true,
		"events": true,                  # T-139: eventos de pista (fixos da rota + sorteados pelo servidor)
		"climate": "",                   # T-354: RaceClimate (night, night_rain, day, dusk); "" = a hora da propria rota
	}


static func make_room_code(rng: RandomNumberGenerator) -> String:
	var s: String = ""
	for i in ROOM_CODE_LENGTH:
		s += ROOM_CODE_ALPHABET[rng.randi_range(0, ROOM_CODE_ALPHABET.length() - 1)]
	return s

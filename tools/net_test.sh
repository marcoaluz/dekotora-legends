#!/usr/bin/env bash
# Teste de ponta a ponta do multiplayer: 1 servidor + 2 clientes automaticos no mesmo PC.
# Uso: bash tools/net_test.sh [latencia_ms] [perda]    (padrao: 0 e 0)
# BODY=graneleira bash tools/net_test.sh  -> o cliente Beto corre com essa carroceria
# T-208: LOAD_DELAY=4000 bash tools/net_test.sh -> o Beto demora 4 s para "montar a corrida"; a Ana espera e larga junto.
# T-173: Beto corre com HORN (padrao horn_ship_deep) e EXH (padrao exh_stack); Ana precisa receber os dois no descritor.
# T-600: PERF=1 bash tools/net_test.sh -> Oficina ligada (--eco=) no servidor e nos clientes; sala "igual para todos";
#        o Beto compra Pneus N2 e manda um N3 trancado (o servidor recusa); todos correm no N3.
# T-454: ACCOUNT=1 bash tools/net_test.sh -> servidor no modo conta (--account=on) contra um Supabase FALSO local
#        (tools/fake_supabase_t454.py, chaves de teste descartaveis); Ana e Beto entram com token. Sem rede externa.
#        O banco falso ja tem um save com muito dinheiro/Fama (como uma conta tester), para as mesmas compras do teste.
source "$(dirname "$0")/env.sh"
LAT=${1:-0}; LOSS=${2:-0}
HORN=${HORN:-horn_ship_deep}; EXH=${EXH:-exh_stack}
PORT=$((24600 + RANDOM % 300))
LOGDIR=${TMPDIR:-/tmp}/kb_nettest; mkdir -p "$LOGDIR"; rm -f "$LOGDIR"/*.log
cd "$(dirname "$0")/.."
ACC_SERVER=""; ACC_ANA=""; ACC_BETO=""; FAKE=""
ECO=""; PERF_RULE=""
if [ "${PERF:-0}" = "1" ]; then ECO="--eco=progressao_desempenho,progressao_travas_campanha,progressao_sala_igual"; PERF_RULE="--perf-rule=equal"; fi
if [ "${ACCOUNT:-0}" = "1" ]; then
  FAKE_PORT=$((25000 + RANDOM % 300))
  SEED=$(cygpath -m "$LOGDIR/seed_t454.json" 2>/dev/null || echo "$LOGDIR/seed_t454.json")
  "$GODOT" --headless --path game -s res://tools_dev/mint_test_token_t454.gd -- --seed-out="$SEED" 2>/dev/null | grep '^SEED '
  python -I tools/fake_supabase_t454.py $FAKE_PORT "$SEED" > "$LOGDIR/fake_supabase.log" 2>&1 &
  FAKE=$!
  export SUPABASE_URL="http://127.0.0.1:$FAKE_PORT" SUPABASE_SECRET_KEY="sb_secret_fake_local_test"
  mint() { "$GODOT" --headless --path game -s res://tools_dev/mint_test_token_t454.gd -- --sub=$1 --iss-base=$SUPABASE_URL 2>/dev/null | grep '^TOKEN ' | awk '{print $2}'; }
  ACC_SERVER="--account=on"
  ACC_ANA="--token=$(mint aaaaaaaa-0000-4000-8000-00000000a7a7)"
  ACC_BETO="--token=$(mint bbbbbbbb-0000-4000-8000-00000000b3b3)"
fi
"$GODOT" --headless --path game -- --server --port=$PORT $ACC_SERVER $ECO > "$LOGDIR/server.log" 2>&1 &
SERVER=$!
sleep 4
"$GODOT" --headless --path game -- --bot-client --port=$PORT --name=Ana --code=ANA22222 --create --players=2 --bots=1 --latency=$LAT --loss=$LOSS $ACC_ANA $ECO $PERF_RULE > "$LOGDIR/ana.log" 2>&1 &
ANA=$!
CODE=""
for i in $(seq 1 40); do
  CODE=$(grep -o "entrou na sala [A-Z0-9]*" "$LOGDIR/ana.log" | head -1 | awk '{print $4}')
  [ -n "$CODE" ] && break
  sleep 0.5
done
echo "sala criada: $CODE"
"$GODOT" --headless --path game -- --bot-client --port=$PORT --name=Beto --code=BETO3333 --join=$CODE --latency=$LAT --loss=$LOSS ${BODY:+--body=$BODY} --horn=$HORN --exhaust=$EXH --voice=anego_f30 ${LOAD_DELAY:+--load-delay=$LOAD_DELAY} $ACC_BETO $ECO > "$LOGDIR/beto.log" 2>&1 &
BETO=$!
wait $ANA; RA=$?
wait $BETO; RB=$?
kill $SERVER 2>/dev/null
[ -n "$FAKE" ] && kill $FAKE 2>/dev/null
echo "--- servidor"; grep -E "^\[servidor\]" "$LOGDIR/server.log" | head -20
echo "--- Ana (saida $RA)"; grep -E "RESULTADO|PRED:|LARGADA|abertura|erro_pred|erro do servidor|desconectado" "$LOGDIR/ana.log" | tail -9
echo "--- Beto (saida $RB)"; grep -E "RESULTADO|PRED:|LARGADA|abertura|erro_pred|erro do servidor|desconectado" "$LOGDIR/beto.log" | tail -9
echo "--- carro acidentado (T-183: estado no snapshot, protocolo 8)"; grep -h "ACIDENTADOS:" "$LOGDIR/ana.log" "$LOGDIR/beto.log"
echo "--- largada (T-156: abertura e relogio comum; T-208: o servidor espera todos montarem, LOAD_DELAY=ms atrasa o Beto)"; grep -hE "todos montaram" "$LOGDIR/server.log"; grep -hE "abertura|LARGADA|relogio comum|corrida montada depois" "$LOGDIR/ana.log" "$LOGDIR/beto.log"
echo "--- som (T-173: buzina e escapamento no descritor)"; grep -h "SOM:" "$LOGDIR/ana.log"
SOM_OK=0
if grep -q "SOM:.*bot=false buzina=$HORN escape=$EXH" "$LOGDIR/ana.log"; then echo "SOM_REDE: OK (Ana ouve a buzina $HORN e o escape $EXH do Beto)"; else echo "SOM_REDE: FALHOU"; SOM_OK=1; fi
echo "--- cabine/carga e modelos salvos (T-273, protocolo 24)"; grep -h "CABINE:" "$LOGDIR/ana.log" | head -3; grep -h "T273_PERFIL" "$LOGDIR/beto.log"
if grep -q "CABINE:.*cab=jac cor_cabine=#2b2f3a viseira=true" "$LOGDIR/ana.log" && grep -q "T273_PERFIL: cab=jac cor_cabine=#2b2f3a modelos_cabine=1" "$LOGDIR/beto.log"; then echo "T273_REDE: OK (Ana ve a JAC grafite com a viseira do modelo salvo do Beto; o servidor guardou o modelo)"; else echo "T273_REDE: FALHOU"; SOM_OK=1; fi
echo "--- pecas retiradas, compatibilidade e grade x frisos (T-272 etapa 3, protocolo 25)"; grep -h "BOT_PECAS:" "$LOGDIR/ana.log" | head -3; grep -hE "T272E3_PERFIL|recusada: buy_part rocket_round" "$LOGDIR/beto.log"
if grep -q "recusada: buy_part rocket_round (só para baú fechado)" "$LOGDIR/beto.log" && grep -q "T272E3_PERFIL: grade= friso=front_trim_set grade_comprada=true foguete=false" "$LOGDIR/beto.log" && grep -q "BOT_PECAS:.*viseira=true" "$LOGDIR/ana.log"; then echo "T272E3_REDE: OK (servidor recusou o foguete na graneleira com o motivo, os frisos tiraram a grade no servidor, bot com viseira)"; else echo "T272E3_REDE: FALHOU"; SOM_OK=1; fi
echo "--- frente (T-272 etapa 4a, protocolo 26; T-281: farois em qualquer para-choque)"; grep -hE "T272E4A_PERFIL|recusada: install aux_cannon" "$LOGDIR/beto.log"
if grep -q "recusada: install aux_cannon (com a extensão no para-choque de fábrica" "$LOGDIR/beto.log" && grep -q "T272E4A_PERFIL: led_retrovisor=1 para_choque=fb_wrap_lamps farol_aux_comprado=true farol_aux_instalado=aux_cannon" "$LOGDIR/beto.log"; then echo "T272E4A_REDE: OK (servidor guardou o LED do retrovisor e os farois no para-choque de paineis de luz; recusou os farois com a extensao no para-choque de fabrica da plana, com o motivo)"; else echo "T272E4A_REDE: FALHOU"; SOM_OK=1; fi
echo "--- traseira e placas (T-272 etapa 6, protocolo 27)"; grep -hE "T272E6_PERFIL|recusada: buy_part boxlight_neon_rear" "$LOGDIR/beto.log"
if grep -q "T272E6_PERFIL: placa_frente=plate_led_front placa_tras=plate_bulbs_rear contorno_porta_comprado=true" "$LOGDIR/beto.log"; then echo "T272E6_REDE: OK (servidor guardou as placas da frente e de tras; T-283: o contorno da porta agora cabe na tampa de tras da graneleira)"; else echo "T272E6_REDE: FALHOU"; SOM_OK=1; fi
echo "--- cargas abertas (T-283, protocolo 29)"; grep -hE "T283_PERFIL|recusada: install mural_ryu_kumo" "$LOGDIR/beto.log"
if ! grep -q "recusada: install mural_ryu_kumo" "$LOGDIR/beto.log" && grep -q "T283_PERFIL: tampa_dir=gate_paint_r img=factory contorno_porta=true" "$LOGDIR/beto.log"; then echo "T283_REDE: OK (servidor guardou a tampa direita com o mural de fabrica e aceitou o mural da loja na graneleira, que desde a T-398 vai NA LONA)"; else echo "T283_REDE: FALHOU"; SOM_OK=1; fi
echo "--- segunda parte do teto (T-282, protocolo 28)"; grep -h "T282_PERFIL" "$LOGDIR/beto.log"
if grep -q "T282_PERFIL: teto=roofbox_led posicao=under deque=deck_led_box" "$LOGDIR/beto.log"; then echo "T282_REDE: OK (o servidor guardou o bau de teto POR BAIXO do deque)"; else echo "T282_REDE: FALHOU"; SOM_OK=1; fi
echo "--- neon de chao entre as rodas (T-291, protocolo 29)"; grep -h "T291_PERFIL" "$LOGDIR/beto.log"
if grep -q "T291_PERFIL: neon_chao=underglow_twin luz=rosa" "$LOGDIR/beto.log"; then echo "T291_REDE: OK (o servidor guardou o neon de chao de 2 linhas com a luz rosa)"; else echo "T291_REDE: FALHOU"; SOM_OK=1; fi
echo "--- modo das luzes por peca (T-340, protocolo 32)"; grep -h "T340_PERFIL" "$LOGDIR/beto.log"
if grep -q "T340_PERFIL: neon_chao=underglow_twin modo=sequential" "$LOGDIR/beto.log"; then echo "T340_REDE: OK (o servidor guardou o neon de chao de 2 linhas no modo sequencial)"; else echo "T340_REDE: FALHOU"; SOM_OK=1; fi
echo "--- vozes (T-276, protocolo 27: so (evento, fala, voz) no s_events; o Beto usa a voz anego_f30)"; grep -h "VOZES_REDE" "$LOGDIR/ana.log" "$LOGDIR/beto.log"; grep -h "VOZ:" "$LOGDIR/ana.log" | head -4
if grep -q "VOZ:.*voz=anego_f30" "$LOGDIR/ana.log" && grep -qE "VOZES_REDE: falas recebidas [1-9][0-9]*, do meu botao [1-9]" "$LOGDIR/ana.log" && grep -qE "VOZES_REDE: falas recebidas [1-9][0-9]*, do meu botao [1-9]" "$LOGDIR/beto.log"; then echo "T276_REDE: OK (o servidor decidiu as falas, os dois receberam as do proprio botao e a Ana ouviu a voz do Beto)"; else echo "T276_REDE: FALHOU"; SOM_OK=1; fi
echo "--- combo de estilo (T-321: o servidor conta e manda eventos combo/combo_break no s_events; campo novo, protocolo igual)"; grep -h "COMBO_REDE" "$LOGDIR/ana.log" "$LOGDIR/beto.log"
if grep -qE "COMBO_REDE: eventos [1-9][0-9]*, melhor x[1-9][0-9]*.*style_best=[1-9]" "$LOGDIR/ana.log" "$LOGDIR/beto.log" && grep -q "COMBO_REDE:.*style_bonus=[0-9]" "$LOGDIR/ana.log" && grep -q "COMBO_REDE:.*style_bonus=[0-9]" "$LOGDIR/beto.log"; then echo "T321_REDE: OK (o combo veio do servidor e o melhor combo voltou no resultado)"; else echo "T321_REDE: FALHOU"; SOM_OK=1; fi
if [ "${PERF:-0}" = "1" ]; then
  echo "--- Oficina com niveis (T-600, protocolo 39: perf no descritor, acao perf_up, regra de sala igual)"
  grep -h "T600_CORRIDA" "$LOGDIR/ana.log" | head -3; grep -hE "T600_PERFIL|recusada: perf_up" "$LOGDIR/beto.log"
  if grep -q 'T600_CORRIDA:.*bot=false perf=.*"engine":3.*"tires":3' "$LOGDIR/ana.log" && grep -q "recusada: perf_up tires" "$LOGDIR/beto.log" && grep -q "T600_PERFIL: pneus=2" "$LOGDIR/beto.log"; then echo "T600_REDE: OK (servidor guardou Pneus N2, recusou o N3 trancado com o motivo e a sala igual pos todos no N3)"; else echo "T600_REDE: FALHOU"; SOM_OK=1; fi
fi
if [ "${ACCOUNT:-0}" = "1" ]; then
  echo "--- conta (T-454: modo conta, Supabase falso; token no c_hello, conta no s_welcome, save por srv_put_save)"
  grep -h "conta:" "$LOGDIR/server.log" | head -4; grep -h "CONTA_T454" "$LOGDIR/ana.log" "$LOGDIR/beto.log"
  NSAVE=$(grep -c "FAKE_SUPABASE_SAVE" "$LOGDIR/fake_supabase.log")
  echo "saves gravados no Supabase falso: $NSAVE"
  if grep -q "CONTA_T454: Teste aaaa #1234 direitos=\[\"cab:americana\"\] gemas=3" "$LOGDIR/ana.log" && grep -q "CONTA_T454: Teste bbbb" "$LOGDIR/beto.log" && grep -q "conectado; dinheiro 99000000, codigo TESTE234" "$LOGDIR/beto.log" && [ "$NSAVE" -ge 4 ]; then echo "T454_REDE: OK (os dois entraram por token; conta, direitos e gemas vieram do banco; saves gravados)"; else echo "T454_REDE: FALHOU"; SOM_OK=1; fi
fi
if [ $SOM_OK -eq 0 ] && grep -q BOTCLIENT_DONE "$LOGDIR/ana.log" && grep -q BOTCLIENT_DONE "$LOGDIR/beto.log"; then echo "NET_TEST: PASSOU"; exit 0; else echo "NET_TEST: FALHOU (logs em $LOGDIR)"; exit 1; fi

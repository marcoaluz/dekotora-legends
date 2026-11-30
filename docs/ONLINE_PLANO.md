# Plano do online: capacidade, servidores, ranqueado, chat e guildas (T-536, 2026-11-30) — APROVADO pelo Marco

> **Aprovado pelo Marco em 2026-11-30** (todas as recomendações da seção 7; ver `docs/DECISOES.md`). **Nada foi implementado ainda.** Nenhum código do jogo e nenhum
> protocolo foram alterados; o único arquivo novo de código é o medidor `game/tools_dev/bench_server_t536.gd`.
> Pagamentos (Google Play e PC) são outra tarefa; aqui só aparece o que eles mudam no ranqueado.

## Resumo em 12 linhas

1. Hoje existe um servidor que funciona, mas ele é para amigos: **até 32 conexões por processo**, um thread só, sem
   criptografia, sem fila, sem servidor público. O modo conta existe e está desligado.
2. **Medido neste PC:** cada sala em corrida gasta de **2,3% a 5,4% de um núcleo**, conforme quantos bots e quanto trânsito
   ela tem. A memória não é problema (cerca de 1 MB por sala). A rede gasta **de 48 a 75 kbit/s por jogador** (para baixo).
3. **Na conta para um VPS** (estimativa com margem): **1 vCPU = 1 processo = 6 salas ≈ 25 jogadores online**.
4. Custo aproximado por mês: **50 jogadores ao mesmo tempo ≈ US$ 50**; **500 ≈ US$ 270 a 320**; **5000 ≈ US$ 2.500 a 3.000**.
5. Organização: **vários processos por máquina, um por vCPU, cada um na sua porta**. O "diretor" que distribui os
   jogadores **não precisa ser um programa novo**: é uma tabela e funções no Supabase que já usamos.
6. Antes de abrir para o público: corrigir 5 falhas pequenas do servidor que a medição achou, ligar a **criptografia
   (DTLS)** e o **modo conta**.
7. Ranqueado: nota com incerteza (**OpenSkill**, feito para corridas com 2 a 4 pessoas) mostrada como pontos e divisões;
   temporadas de 8 semanas; quem abandona fica em último e espera para entrar de novo.
8. **Ranqueado com caminhão igualado** (as peças compradas só mudam a aparência): assim ninguém paga para vencer.
9. Chat **local** (sala) pelo próprio servidor da corrida, **só com frases prontas** (traduzidas para cada jogador:
   pt/en/ja). Chat **de guilda e geral** pelo Supabase, com filtro, limite, denúncia e bloqueio.
10. Menores de 18 anos: **sem texto livre por padrão** (ECA Digital: interação limitada); só frases prontas.
11. A Google Play exige **denunciar e bloquear dentro do jogo** assim que outros jogadores veem nomes. Isso vem
    antes de qualquer chat.
12. São 12 fases pequenas (seção 6). As perguntas que mudam o projeto estão na seção 7.

---

## 1. Como está hoje (conferido no código em 2026-11-30)

| Item | Como está | Onde |
| --- | --- | --- |
| Servidor | O próprio jogo em modo headless (`-- --server`), porta UDP 24600 (`--port=`) | `game/scripts/autoload/net.gd`, `server/README.md` |
| Conexões | **No máximo 32 por processo** (`peer.create_server(port, 32)`). Conta todo mundo que está conectado, até quem só está no menu multiplayer | `net.gd:67` |
| Salas | 1 a 4 humanos por sala (`MAX_PLAYERS = 4`), bots completam até 4. Entrada por código de 6 letras. **Sem limite próprio de salas** (o limite real vem das 32 conexões). Sem fila, sem lista de salas | `protocol.gd`, `room.gd`, `server_main.gd` |
| Thread | **Um thread só.** O `ServerHost._process` avança todas as salas uma depois da outra, 60 vezes por segundo (`Engine.max_fps = 60`). Simulação 30 ticks/s, snapshots 20/s, comandos do cliente 30/s | `server_main.gd` |
| Criptografia | **Nenhuma.** ENet sem DTLS. No modo conta, o token do Supabase viajaria às claras | `net.gd` (nenhum `dtls_*`) |
| Identidade sem modo conta | O **código de jogador** funciona como senha | `profile_store.gd` |
| Perfil sem modo conta | **O servidor adota o perfil do cliente** quando o `rev` do cliente é maior (`sync_from_client`). Só gemas, histórico, recibos, direitos e vagas de cortesia ficam com a cópia do servidor. Dinheiro, peças e motor vêm do cliente, então um cliente modificado consegue inventar um caminhão. O `_sanitize_loadout` monta o caminhão "pelo perfil guardado", mas esse perfil veio do cliente | `profile_store.gd:56`, `server_main.gd:53` |
| Modo conta | Pronto e **desligado** (`--account=on`). Ligado, ignora o perfil do cliente, lê e grava o save no Supabase e desliga o modo de teste | `docs/conta/README.md` |
| Servidor público | **Nenhum.** Só o PC do Marco e os testes | `server/README.md` |
| Filtro de palavrões | **Não existe no código** (procurei por profan/palavr/blocklist em `game/scripts`). O `docs/conta/README.md` prevê o filtro no servidor | — |

### Falhas que a medição encontrou (não corrigi: a tarefa não permite mexer no código)

1. **Snapshots desiguais entre salas.** O `_snap_acc` do `ServerHost` é **um contador só para todas as salas**. Medido com
   3 salas correndo: **duas salas receberam 0 snapshots por segundo e uma recebeu 60** (o certo é 20 para cada). Com 1, 8 e
   32 salas deu 20 por acaso: a conta fecha certinho nesses números. No servidor de verdade o quadro não tem tempo fixo,
   então o efeito vira tremedeira dos outros caminhões. Correção: um contador por sala (cerca de 5 linhas, sem mudar o protocolo).
2. **Montar uma corrida trava o servidor inteiro.** O `try_start` (pista, eventos, caminhões) levou **de 82 a 340 ms**
   (a primeira corrida depois de ligar: **de 0,5 a 1 s**). Como é um thread só, **todas as outras salas param** nesse tempo
   e os jogadores delas veem um soluço. Com 6 salas e corridas de 4 minutos, isso acontece a cada 40 s mais ou menos.
   Correção: guardar a pista montada de cada rota (só os eventos mudam com a semente) e montar o resto aos poucos.
3. **`c_create_room` não confere as regras.** Ele copia `traffic`, `bots` e `route` do cliente sem limite (o `c_set_rules`
   limita). O `route` vira nome de arquivo (`res://data/routes/%s.tres`). Não testei se um valor absurdo derruba a sala;
   precisa da mesma limpeza do `set_rules` e de uma lista de rotas permitidas.
4. **Perfis nunca saem da memória.** O `ProfileStore` guarda um `GameState` por jogador e não solta quando o jogador sai.
   Medido: cerca de 19 KB por jogador, crescendo até o servidor reiniciar. Pouco, mas cresce sem parar.
5. **Sem limite de mensagens por segundo.** Um cliente pode mandar `c_action`, `c_voice`, `c_set_rules` e `c_set_loadout`
   à vontade, e cada um faz trabalho no servidor (alguns gravam o perfil).

---

## 2. Capacidade por servidor (com medição real)

### 2.1 O que foi medido

Medidor: `game/tools_dev/bench_server_t536.gd`. Ele cria N salas **com o `Room` e o `RaceSim` reais do servidor**, larga
todas, e roda o mesmo laço do `ServerHost._process` (avançar a sala, pegar eventos e dano, empacotar o snapshot 20 vezes
por segundo) em quadros de 1/60 s, num thread só. Os "humanos" são dirigidos pelo `BotDriver` **fora** da parte
cronometrada (no jogo de verdade quem calcula isso é o celular). Rotas: as 3 do Kanto, alternadas. 60 a 120 s de corrida simulada.

```
source tools/env.sh
"$GODOT" --headless --path game -s res://tools_dev/bench_server_t536.gd -- --rooms=1,8,32 --secs=120 --mode=4h
# --mode=4h (4 humanos) | 2h2b (2 humanos + 2 bots) | 1h3b ; --traffic=0..2 ; --profiles=N
```

Máquina: **Intel i3-8100 (3,6 GHz, 4 núcleos), Windows 10, Godot 4.7.2 do editor (versão de depuração)**, 2026-11-30.

**Custo de CPU por sala em corrida** (porcentagem de **um** núcleo deste PC):

| Cenário | 1 sala | 3 salas | 8 salas | 32 salas |
| --- | --- | --- | --- | --- |
| 4 humanos, trânsito normal (o comboio deixa o trânsito mais leve) | 2,59% | — | 2,26% | 2,26% |
| 2 humanos + 2 bots, trânsito normal | — | 2,89% | 2,87% | — |
| 2 humanos + 2 bots, trânsito pesado | — | — | 5,17% | 4,78% |
| 1 humano + 3 bots, trânsito pesado | — | 4,46% | 5,43% | — |

Bots custam CPU no servidor (a IA roda lá); humanos não. O trânsito pesado quase dobra o custo.

**Tempo de cada quadro** (o orçamento é 16,7 ms; um tick da simulação é 33 ms):

| Situação | Média | 99% dos quadros abaixo de | Pior quadro |
| --- | --- | --- | --- |
| 8 salas, 4 humanos | 3,0 ms | 9,5 ms | 73 ms |
| 8 salas, 1 humano + 3 bots, trânsito pesado | 7,2 ms | 23,1 ms | 136 ms |
| 32 salas, 4 humanos | 12,0 ms | **52,7 ms** | 133 ms |
| 32 salas, 2 humanos + 2 bots, trânsito pesado | 25,5 ms | 81,9 ms | 230 ms |

Com 32 salas, mesmo leves, 1 quadro em cada 100 passa de 50 ms: os jogadores sentiriam. **32 salas por processo é demais.**

**Memória** (memória "estática" do Godot, não o total do processo): 66 MB com o jogo carregado e nenhuma sala;
**+0,7 a 1,0 MB por sala** a mais (as primeiras salas custam +1,9 a 3,7 MB porque carregam as rotas). Cada perfil guardado
no `ProfileStore`: 19 KB. O `server/README.md` cita cerca de 150 MB para o processo inteiro (não medi o total aqui).

**Rede** (tamanhos reais do `Snapshot.pack`):

| Item | Valor |
| --- | --- |
| Snapshot | **242 B** (4 humanos, 8 carros de trânsito) · **314 B** (trânsito normal, 14 carros) · **410 B** (pesado, 22 carros). Cada caminhão 35 B, cada carro 12 B |
| Eventos (vozes, combo, batidas) | 0,3 a 2 mensagens por segundo por sala |
| Para baixo (servidor → jogador) | **48 a 75 kbit/s por jogador**, com o cabeçalho estimado abaixo |
| Para cima (jogador → servidor) | **até 24,5 kbit/s por jogador** (teto: mediu os argumentos com `var_to_bytes`, que é maior que a codificação do RPC; o `MULTIPLAYER.md` fala em ~13 B por comando, o que daria uns 14 kbit/s) |
| Uma hora de corrida | cerca de **34 MB para baixo** por jogador |

### 2.2 O que é estimativa (não medido)

- **Cabeçalho de cada pacote: 46 B** (IPv4 + UDP 28 B, ENet ~12 B, RPC ~6 B). Estimado, não capturado na rede.
- **O envio pelo ENet** (codificar o RPC para cada jogador e mandar pelo socket) ficou fora da medição. É código C++,
  barato perto da simulação; entra na margem.
- **A versão exportada (release)** costuma rodar GDScript um pouco mais rápido que o editor. Não medi; **não contei esse
  ganho** (fica como folga).
- **1 vCPU de VPS ≈ 0,6 núcleo deste i3-8100.** Uma vCPU compartilhada é metade de um núcleo físico (hyper-threading),
  de 2 a 3,5 GHz, dividida com vizinhos. **Isto é a maior incerteza**: rodar o mesmo medidor no VPS escolhido antes de abrir.
- Jogadores com batidas de verdade geram mais eventos e mensagens de dano que os bots do teste (o teste teve quase zero de dano).

### 2.3 Conta para um VPS

- Orçamento: usar **no máximo 50% da vCPU** com a simulação. O resto é margem para os picos (montar corrida, coleta de
  memória, o sistema, o ENet, mais batidas).
- Por vCPU: 0,6 × 50% = **0,30 núcleo do i3** disponível.
- Pior caso medido (5,4% por sala): 5 salas. Caso comum (2,9%): 10 salas. Só humanos (2,3%): 13 salas.
- **Número de planejamento: 6 salas por processo de 1 vCPU.** Com média de 3 humanos por sala, são 18 jogadores
  correndo; contando que uns 30% dos jogadores online estão no menu, na garagem ou na fila, **≈ 25 jogadores online por vCPU**.

| VPS | Processos | Salas | Jogadores online (aprox.) | Memória necessária |
| --- | --- | --- | --- | --- |
| 1 vCPU | 1 | 6 | 25 | ~200 MB (cabe em 1 GB) |
| 2 vCPU | 2 | 12 | 50 | ~400 MB (cabe em 2 GB) |
| 4 vCPU | 4 | 24 | 100 | ~800 MB (cabe em 4 GB) |

### 2.4 Limite do ENet e do thread

- O ENet aceita até 4095 conexões por porta. O nosso código pede **32**. Com 6 salas de 4 = 24 jogadores, 32 sobra,
  **desde que** quem está no menu ou na fila não fique conectado ao servidor de corrida (seção 3). Proposta: o número vira
  argumento (`--max-peers=32`), junto com `--max-rooms=6`.
- O processo usa **um núcleo só**. Um VPS de 4 vCPU com um processo usa 1/4 da máquina. Por isso: **um processo por vCPU**.
  Threads dentro do Godot seriam possíveis, mas o `RaceSim` e os `Room` não foram feitos para isso; vários processos é mais
  simples e mais seguro (um processo que trava não derruba os outros).

---

## 3. Como organizar

### 3.1 Desenho

```
                 Supabase (já usamos: conta, save, loja)
                 ├─ tabela game_servers  (cada processo avisa a cada 10 s: porta, versão, salas, jogadores, carga)
                 ├─ tabela room_codes    (código da sala → qual processo)
                 ├─ fila: mm_queue + funções mm_*  ("diretor": escolhe processo e forma partidas)
                 ├─ ranqueado, guildas, chat de guilda e geral, denúncias, bloqueios
                 ▲                ▲
   celular/PC ───┘ (HTTPS)        │ (HTTPS, chave secreta, só no VPS)
        │                         │
        └── UDP + DTLS ──► VPS São Paulo: processo :24600, :24601, :24602 ... (um por vCPU)
```

- **Servidor de corrida** = o que já existe, com limites (`--max-rooms`, `--max-peers`) e o aviso periódico para o Supabase.
- **"Diretor" = funções no Supabase, não um programa novo.** O cliente pede "quero jogar casual/ranqueado" para uma função
  SQL; ela guarda na fila e, quando forma uma partida, escolhe o processo com folga (pela tabela `game_servers`) e devolve
  `ip:porta + bilhete`. O cliente conecta no processo e manda o bilhete no `c_hello` (argumento novo no fim, como o token).
  Vantagem: zero máquina a mais, usa o `SupabaseApi`/`HttpQueue` que o jogo já tem e o Marco lê SQL/PL. Desvantagem: a fila
  funciona por consulta a cada 2 s (não é instantânea), o que para fila de corrida é aceitável.
- Quando passar de alguns milhares de jogadores, aí sim vale um diretor próprio (processo Godot ou serviço) que segura as
  conexões da fila. Não agora.

### 3.2 Vários processos por máquina

- Um processo por vCPU, portas seguidas (24600, 24601...). Serviço `systemd` "modelo" (`kaido-server@24601.service`), um
  por porta; o `install_ubuntu.sh` libera a faixa de portas UDP (e o Marco libera a mesma faixa no painel do provedor).
- **Sala por código (amigos) continua.** Ao criar, o processo grava `código → processo` na `room_codes`; quem entra pelo
  código pergunta ao Supabase onde está a sala e conecta lá.

### 3.3 Região

- **Só São Paulo** no começo (público no Brasil; ping de 10 a 60 ms no país). Jogadores de fora jogam com ping alto.
- A tabela `game_servers` já guarda a região; uma segunda região (ex.: EUA) é só mais uma máquina e um filtro na fila.

### 3.4 Filas

| Fila | Quem entra | Como forma | Espera máxima |
| --- | --- | --- | --- |
| **Casual** | Qualquer conta (convidado também) | Junta 2 a 4 pessoas; depois de 25 s sem gente, completa com bots | 25 s, depois corre com bots |
| **Ranqueada** | Conta Google (não convidado), sem bots | Junta 2 a 4 com nota parecida; a faixa de nota aceita **abre com o tempo** (estreita → qualquer um depois de 60 s) | Sem bots; aceita 2 pessoas |
| **Sala por código** | Amigos | Como hoje | — |

### 3.5 Quando lota

1. O processo cheio (`--max-rooms` ou `--max-peers`) recusa sala nova com "servidor cheio" e o aviso periódico diz que
   está cheio. A fila não manda mais ninguém para ele.
2. Se **todos** estiverem cheios, a fila continua com o aviso "servidores lotados, você é o N.º da fila" (melhor que travar).
3. Alerta para o Marco quando a capacidade usada passar de **70%** no horário de pico (é a hora de pôr mais uma máquina).
4. Pôr máquina nova é manual no começo (instalar e ligar; ela aparece sozinha na `game_servers`). Subir máquinas
   automaticamente pela API do provedor fica para quando houver centenas de jogadores.

### 3.6 Atualização de versão (protocolo)

O servidor recusa cliente de outra versão (`Protocol.VERSION` igual nos dois). Na Google Play a atualização chega aos
poucos, então por alguns dias existem duas versões:

1. Ligar os processos **novos** em outras portas, **junto** com os antigos. O aviso periódico informa a versão de cada um.
2. A fila manda cada jogador para um processo **da versão dele**.
3. Os antigos entram em **"drenagem"**: não aceitam sala nova e desligam quando a última corrida acabar.
4. Depois de 3 a 7 dias, `game_config.min_version` (já existe) obriga a atualizar. O ranqueado já pode exigir a versão nova no dia 1.

### 3.7 Monitoramento

- **Aviso periódico** (a cada 10 s, função `srv_server_heartbeat`): versão, salas, jogadores, ms de CPU por segundo, pior
  quadro, tempo ligado. Uma "view" `server_health` mostra tudo no painel do Supabase.
- **Alerta:** processo sem aviso há mais de 60 s, ou carga acima de 70%. (Como mandar o alerta: e-mail por uma tarefa
  agendada no Supabase, ou um serviço de "ping" como o healthchecks.io; **não conferi preços nem limites** desses.)
- Logs no `journalctl` (já existe). Rodar o medidor da T-536 no VPS depois de cada mudança grande na simulação.
- Números do jogo para acompanhar: tempo de espera na fila, % de abandono, partidas por hora.

### 3.8 Custo por faixa (jogadores **ao mesmo tempo** no horário de pico)

Preços conferidos em **2026-11-30**:
- **Vultr**: API pública de planos (`api.vultr.com/v2/plans`), só planos com a região São Paulo (`sao`) na lista:
  Regular 1 vCPU/1 GB **US$ 5**, 1 vCPU/2 GB US$ 10, 2 vCPU/4 GB US$ 20, 4 vCPU/8 GB US$ 40; High Performance
  1 vCPU/1 GB US$ 6, 2 vCPU/4 GB **US$ 24**, 4 vCPU/8 GB **US$ 48**, 8 vCPU/16 GB **US$ 96**; CPU dedicada
  (Optimized, CPU) 2 vCPU/4 GB US$ 40, 4 vCPU/8 GB US$ 80. Tráfego incluído de 1 a 8 TB por mês conforme o plano.
  Preço do tráfego excedente e do backup automático: **não conferidos**.
- **AWS Lightsail** (página de preços): 2 vCPU/1 GB US$ 7, 2 vCPU/2 GB US$ 12, 2 vCPU/4 GB US$ 24; **em São Paulo o tráfego
  incluído é a metade**. Os planos pequenos do Lightsail são do tipo "com cota de CPU" (burstable), ruins para servidor de
  jogo que usa CPU o tempo todo [a conferir na documentação da AWS antes de escolher].
- **Supabase** (página de preços): Free US$ 0 (pausa depois de 1 semana sem uso; 200 conexões Realtime); **Pro US$ 25/mês**
  (não pausa; 8 GB de banco; 250 GB de tráfego; Realtime 500 conexões e 5 milhões de mensagens, depois US$ 10 por 1.000
  conexões e US$ 2,50 por milhão de mensagens).
- Recomendação de provedor: **Vultr High Performance em São Paulo** (preço por hora, região confirmada na API, painel simples).
  Em escala grande, CPU dedicada ou servidor dedicado.

| Jogadores ao mesmo tempo | vCPU (≈25 por vCPU) | Máquinas (exemplo Vultr São Paulo) | Supabase | **Total aproximado por mês** |
| --- | --- | --- | --- | --- |
| Teste com amigos (até ~20) | 1 | 1 × 1 vCPU/1 GB, US$ 6 | Free (risco da pausa) ou Pro | **US$ 6 a 31** |
| **50** | 2 | 1 × 2 vCPU/4 GB, US$ 24 | Pro US$ 25 | **≈ US$ 50** |
| **500** | 20 | 5 × 4 vCPU/8 GB, US$ 240 | Pro US$ 25 + banco maior (não conferido) | **≈ US$ 270 a 320** |
| **5000** | 200 | 25 × 8 vCPU/16 GB, US$ 2.400 | Pro com banco maior ou Team (não conferido) | **≈ US$ 2.500 a 3.000** |

- Em reais: multiplicar pelo dólar do dia (não converti).
- O tráfego cabe no incluído: 500 no pico dá uns 4 TB por mês para baixo (média de 35% do pico ao longo do dia); 5 máquinas
  de 4 vCPU incluem 30 TB.
- Para ter 500 jogadores ao mesmo tempo no pico, um jogo costuma ter milhares de jogadores por dia (regra de bolso, não medida).
- Antes de chegar a 5000: medir a versão release, deixar bots e trânsito mais baratos e, se preciso, passar o miolo da
  simulação para C++. Cortar o custo por sala pela metade corta a conta das máquinas pela metade.

---

## 4. Ranqueado

### 4.1 Qual sistema de nota

| Sistema | Corridas de 2 a 4 | Incerteza (jogador novo anda rápido) | Complexidade | Observação |
| --- | --- | --- | --- | --- |
| **ELO** por pares (cada corrida vira duelos 1 contra 1) | Adaptado | Não | Muito simples | Jogador novo demora muito para chegar no lugar certo |
| **Glicko-2** por pares | Adaptado | Sim | Média | Foi feito para "períodos" de várias partidas; em partida a partida fica estranho |
| **OpenSkill (Weng-Lin, modelo Plackett-Luce)** | **Nativo**: ordem de chegada de N jogadores | Sim | Média (fórmulas curtas) | Licença livre (MIT), feito para isso; existem implementações de referência com testes |
| TrueSkill | Nativo | Sim | Média | Da Microsoft, com patente/marca: evitar |

**Recomendação: OpenSkill (Plackett-Luce).** Motivo: o resultado da corrida é uma **ordem de chegada de 2 a 4 pessoas**, e
é exatamente isso que ele usa; ele também sabe quando ainda não conhece o jogador (o "σ", a incerteza) e move rápido quem é novo.
- Cada conta guarda `μ` (habilidade) e `σ` (incerteza). A tabela de líderes usa a nota **conservadora** `μ − 3σ`.
- O jogador **não vê** o `μ`: vê **Pontos de Ranking** e a divisão. O site fala em "ranked/ELO": pode continuar assim
  (todo mundo entende "ELO"), mas o cálculo é este.
- O cálculo roda **no banco** (uma função PL/pgSQL chamada pelo servidor de corrida no fim da partida), com testes contra os
  números da implementação de referência. Fica num lugar só e o Marco consegue ler.
- Quem não termina (tempo esgotado) é ordenado pela distância percorrida. Bots não existem no ranqueado.

### 4.2 Divisões e temporadas

- **5 divisões × 3 degraus + "Lenda"** (as 100 melhores notas da temporada). Nomes sugeridos do tema dekotora:
  Aprendiz, Estradeiro, Cromado, Neon, Dinastia, e Lenda. Os nomes são só sugestão.
- **5 corridas de colocação** antes de mostrar a divisão.
- **Temporada de 8 semanas.** Na virada, a nota se aproxima da média (metade do caminho) e a incerteza sobe: todos
  "recolocam" rápido.
- **Prêmios só visuais**: título, placa, pintura, neon da temporada. Nada aleatório, nada que dê velocidade, nada pago.
- **Pré-temporada (beta)** no começo: a nota conta, mas sem prêmio, para calibrar com pouca gente.

### 4.3 Abandono e queda de conexão

- Hoje, quem sai no meio da corrida vira bot até o fim (`Room.remove_member`). Não existe "voltar para a corrida": a sala recusa
  quem tenta entrar fora do lobby.
- Proposta:
  1. **Voltar para a corrida** em até 60 s (funcionalidade nova): o bot devolve o caminhão.
  2. Não voltou em 60 s, ou saiu de propósito: conta como **último lugar** para a nota, mesmo que o bot chegue antes. Os
     outros jogadores são comparados com ele como último.
  3. **Espera para jogar de novo** só no ranqueado: 5 min, 15 min, 1 h, 24 h (sobe a cada abandono na semana e zera na semana seguinte).
  4. **Servidor caiu** ou todos caíram juntos: partida anulada, ninguém ganha nem perde.
  5. Quem pegou partida na fila e **não conectou** em 30 s: espera curta (2 min); quem conectou volta para a fila na frente.

### 4.4 Trapaça

**O que já protege:** o servidor manda na simulação inteira (posição, velocidade, batida, dano, chegada, pagamento). O
cliente só manda volante, acelerador, freio, Passing e buzina. Não dá para "teleportar" nem correr mais que o caminhão permite.

**O que falta, e é obrigatório antes do ranqueado:**

| Buraco | Correção |
| --- | --- |
| Sem modo conta, o servidor **adota o perfil do cliente** (dinheiro, peças, motor) | Ranqueado **só em servidor com `--account=on`**, que ignora o perfil do cliente. E o caminhão igualado (4.5) tira o valor do perfil na corrida |
| Token do Supabase às claras (sem DTLS) | DTLS no ENet antes de ligar o modo conta em público |
| Comandos não são conferidos | Servidor limita volante a −1/0/+1, acelerador e freio a 0..1, ignora números inválidos e mais de 40 comandos por segundo |
| Mensagens confiáveis sem limite | Limite por tipo (ex.: 5 ações por segundo; o excesso é ignorado e anotado) |
| `create_room` sem limpar regras | Mesma limpeza do `set_rules` e lista de rotas permitidas |
| Contas combinando resultado (uma entrega a vitória para a outra) | Mesmo par de jogadores mais de 3 vezes no dia vale menos; alerta quando um par repete muito |
| Conta nova para ganhar de iniciante ("smurf") | Ranqueado só para conta Google (não convidado) com um mínimo de corridas (ex.: 10 online ou o capítulo X da Campanha) |
| Robô de direção (programa que dirige) | Difícil de impedir e o ganho é pequeno; categoria "suspeita de trapaça" na denúncia e revisão manual |

### 4.5 Caminhão comprado e peças no ranqueado (não pode ser "pague para vencer")

Hoje as peças mudam a massa e o motor muda a força (descritor e massa). No ranqueado isso seria vantagem para quem compra.

| Opção | Como | Prós | Contras |
| --- | --- | --- | --- |
| **A. Caminhão igualado (recomendada)** | No ranqueado todos têm o mesmo desempenho (motor, turbo, massa e direção de uma ficha fixa). Cabine, pintura, peças, luzes, buzina e voz aparecem, mas não mudam nada. Dano só na corrida (não estraga o caminhão de verdade) | Justo, simples de explicar, fácil de conferir | Quem montou um caminhão forte não usa a força no ranqueado (usa na Campanha, fretes e casual) |
| B. Faixas de potência | Classes por índice de desempenho (C, B, A); cada classe tem a sua fila | Valoriza a montagem | Divide a fila em 3 (ruim com pouca gente); calcular o índice é trabalho e sempre tem brecha |
| C. Livre | Cada um com o seu caminhão | Nenhum trabalho | Pague para vencer; ruim para a imagem e para a avaliação na loja |

As compras do Android e do PC (outra tarefa) ficam **só visuais ou de conveniência** no ranqueado. Isso vale para os dois
aparelhos, que jogam na mesma fila. (Toque no celular e teclado no PC: a direção por faixa deixa os dois parecidos; se
aparecer diferença, dá para criar uma fila "só celular" depois.)

### 4.6 Poucos jogadores no começo

- **Uma fila só** (sem dividir por divisão, aparelho ou região) e faixa de nota que abre com a espera.
- **Ranqueado com 2 pessoas** vale (o duelo 1 contra 1 é o coração do jogo).
- Mostrar "N pessoas na fila agora".
- **Horário de ranqueado** no começo (ex.: todo dia das 19h às 23h, horário de Brasília) para juntar as pessoas no mesmo horário.
- **Contra o relógio ranqueado** (opcional, sem precisar de gente ao mesmo tempo): melhor tempo da semana por rota, com o
  caminhão igualado. O celular manda os comandos da volta inteira e o servidor **refaz a corrida** com eles: o tempo que vale é
  o do servidor, então não dá para inventar tempo. Tabela por semana.

---

## 5. Chat (local, geral, guilda) e guildas

### 5.1 Onde cada coisa roda

| Opção | Bom | Ruim |
| --- | --- | --- |
| **ENet no servidor de corrida** | Já está conectado; atraso mínimo; custo zero; o servidor sabe quem está na sala | Geral e guilda cruzam processos e máquinas (precisaria de um "correio" entre eles); quem está no menu teria que ficar conectado (gasta as 32 vagas); histórico e moderação precisam de banco de qualquer jeito |
| **Supabase Realtime** (mensagem chega na hora) | Pronto, com login e regras de acesso (RLS); funciona sem estar numa corrida | Precisa escrever um cliente WebSocket (protocolo Phoenix) em GDScript; **cada mensagem conta 1 + N** (N = quem está ouvindo): chat geral com 300 pessoas ouvindo pode passar de US$ 200 por mês |
| **Supabase Postgres, lendo de tempos em tempos** | Usa o `SupabaseApi`/`HttpQueue` que o jogo já tem; custo quase zero; a função SQL valida tudo | Atraso de 2 a 5 s; só busca com a janela do chat aberta |
| Servidor de chat próprio | Custo baixo em escala | Mais um programa para manter e cuidar 24 h |

**Recomendação:**
- **Local (sala: lobby, contagem, fim de corrida)**: pelo **ENet do servidor de corrida**, **só frases prontas e emojis do jogo**
  (como os botões de voz da T-276). Cada jogador vê a frase **na língua dele** (pt/en/ja), então gente de países diferentes se
  entende. Sem texto livre na sala, nunca. Isso dispensa filtro no GDScript.
- **Guilda e geral**: **Supabase**. Enviar = função SQL `chat_send` (confere conta, idade, silenciamento, limite, filtro e
  grava). Receber = **consulta a cada 3 s (guilda) e 5 s (geral) só com o chat aberto**. Trocar por Realtime ou por um
  servidor próprio só se o atraso incomodar ou passar de ~1000 jogadores, olhando o custo.
- **Mensagem direta (1 para 1): não fazer no lançamento.** É o canal de maior risco com menores e, pela Google Play, exige bloqueio.

### 5.2 Limites de mensagens

| Canal | Tamanho | Ritmo por pessoa | Outros |
| --- | --- | --- | --- |
| Local | frase pronta | 1 a cada 2 s, 5 por minuto | — |
| Guilda | 120 caracteres | 1 a cada 2 s, rajada de 3 | mensagem repetida em 60 s é recusada |
| Geral | 120 caracteres | **1 a cada 10 s** (modo lento) | canais por língua (pt, en, ja); conta com mais de 24 h e mais de 10 corridas; convidado não escreve |

### 5.3 Filtro de palavrões (pt, en, ja)

Fica **num lugar só: a função SQL** (o texto livre só existe em guilda e geral):
1. Normalizar: `normalize(texto, NFKC)` (letras largas japonesas viram normais), minúsculas, tirar acentos (`unaccent`),
   katakana → hiragana, números que imitam letras (4→a, 3→e, 0→o, 1→i, 5→s, @→a, $→s), letras repetidas (`poooorra` → `pora`)
   e espaços ou pontos no meio da palavra.
2. Comparar com a **lista de palavras** (tabela `chat_blocklist`, por língua, editável pelo painel). Ponto de partida: listas
   abertas de palavrões em pt/en/ja [a conferir a licença antes de usar], mais as gírias que o Marco quiser.
3. **Bloquear sempre**: links, e-mails, telefones (8 ou mais dígitos), "@usuario" e nomes de outros apps de conversa
   (zap, whats, insta, discord, telegram). É a principal proteção contra alguém levar um menor para fora do jogo.
4. Palavra proibida: a mensagem **não sai** e a pessoa vê "mensagem não enviada". Repetir muito: silenciamento automático de 10 min.
5. Os **nomes de jogador e de guilda** passam pelo mesmo filtro (hoje não existe filtro de nome no código).

### 5.4 Denúncia, bloqueio e silenciar

- **Denunciar** (em qualquer mensagem, nome de jogador ou guilda): motivo (ofensa, assédio, conteúdo sexual, golpe, trapaça,
  nome impróprio). Guarda junto as últimas 20 mensagens do canal (local: as últimas frases que o servidor de corrida guarda da sala).
- **Bloquear**: some tudo daquela pessoa para mim (chat, convites de guilda, pedido de amizade). Fica gravado na conta.
- **Silenciar**: esconde só o chat daquela pessoa, só no meu aparelho, por 24 h ou para sempre.
- **Ações do Marco** (painel do Supabase no começo): aviso, silenciar 24 h ou 7 dias, sem chat, banimento da conta (o
  `player_profiles` já tem a situação `banned`).
- **Automático**: 3 denúncias de contas diferentes em 24 h silenciam até o Marco olhar.

### 5.5 Guarda de registros

| O quê | Por quanto tempo | Por quê |
| --- | --- | --- |
| Mensagens de guilda e geral | **30 dias** (depois apagadas por uma tarefa agendada) | Dar tempo para denúncias; guardar o mínimo (LGPD) |
| Denúncias e as mensagens anexadas | **6 meses** depois de resolvidas | Prova e reincidência |
| Sanções (aviso, silêncio, banimento) | Enquanto a conta existir | Histórico |
| Registros de acesso (IP, data e hora) | 6 meses se a lei exigir (Marco Civil, art. 15, para empresa) [ADVOGADO] | Lei |

A Política de Privacidade e o mapa de dados (`docs/legal/`) precisam citar o chat e as denúncias quando o chat existir.

### 5.6 Regras para 13 a 17 anos (ECA Digital) e Google Play

Vem de `docs/TERMOS_LEGAIS.md` (seções 2 e 3: "online com amigos desligado até autorizar"; interação limitada por padrão,
art. 21, parágrafo único) e de `docs/POLITICAS_PLAY_2026-10.md`:

| Regra | 18+ | 13 a 17 sem autorização | 13 a 17 com autorização do responsável |
| --- | --- | --- | --- |
| Online (corrida) | sim | não | sim |
| Chat local (frases prontas) | sim | — | sim |
| Chat de guilda | texto livre | — | **frases prontas**; texto livre só se o responsável ligar no Painel |
| Chat geral | texto livre | — | **só leitura com frases prontas; nunca texto livre** |
| Guilda | criar e entrar | — | só entrar (não cria) |
| Painel do responsável | — | — | vê a guilda e com quem o jogador conversou (art. 18, III) e liga/desliga o chat |

**Exigências da Google Play para conteúdo de usuário** (política de UGC, lida em 2026-11-30): aceitar os termos **antes** de
criar conteúdo; os termos definem o que é proibido; **denunciar e bloquear dentro do app**; moderação contínua; bloqueio
obrigatório em recursos de 1 para 1. **Os nomes visíveis já contam como conteúdo de usuário**, então denunciar e bloquear
precisam existir **antes** de o online abrir ao público, mesmo sem chat.

**Lançamento mais seguro:** online e ranqueado **sem chat de texto**: só frases prontas na sala e na guilda, com denunciar e
bloquear. Texto livre em guilda e geral numa segunda etapa, só 18+, com o filtro e a moderação funcionando.

### 5.7 Guildas

| Item | Proposta |
| --- | --- |
| Criar | Conta Google (não convidado), 18+, um mínimo de progresso; custa **dinheiro do jogo** (não dinheiro real). Nome (filtrado, único) + sigla de 2 a 4 letras + emblema da galeria (sem imagem enviada pelo jogador, como os avatares da T-485) |
| Tamanho | **30 membros** no começo (sobe depois, se fizer sentido) |
| Cargos | **Líder** (1), **Vice** (até 3), **Membro**. O líder promove, rebaixa e passa a liderança; o vice convida e expulsa membros (não expulsa vice); o membro sai quando quer |
| Entrar | Convite pelo **código de amigo** (já existe no `player_profiles`) ou pedido para entrar, que o líder ou um vice aceita. Ao sair, 24 h para entrar em outra |
| Líder sumido | 30 dias sem entrar: a liderança passa para o vice mais antigo |
| Onde fica | Tabelas no Supabase (`guilds`, `guild_members`, `guild_invites`, `guild_log`) e funções SQL. O servidor de corrida só mostra a sigla ao lado do nome (campo novo no descritor: protocolo novo) |
| Depois | Ranking de guildas (soma dos pontos do ranqueado), missões semanais. Não no começo |

---

## 6. Ordem de construção

Esforço: **P** = parte de uma sessão · **M** = uma sessão · **G** = uma sessão cheia (as maiores estão divididas em duas).

| # | Fase | Depende de | Esforço | Como testar |
| --- | --- | --- | --- | --- |
| 1 | **Correções do servidor** (seção 1): contador de snapshot por sala, limpar regras do `create_room`, soltar perfil ao sair, limite de mensagens por segundo, `--max-rooms`/`--max-peers`. Sem mudar protocolo | — | M | `--only=net_room`, `tools/net_test.sh`, medidor da T-536 (`SHARED_ACC` 20/20 com `--rooms=3`) |
| 2 | **Montar corrida sem travar** (pista de cada rota guardada; só os eventos mudam) | 1 | M | Medidor: o tempo de montar cai de ~200 ms para poucos ms; `net_test.sh` igual |
| 3 | **DTLS no ENet** (certificado próprio embutido no jogo; protocolo novo) | 1 | M | `net_test.sh` com DTLS; medir a CPU de novo; cliente sem DTLS recusado |
| 4 | **Denunciar, bloquear, silenciar e aceite dos termos** (tabelas + telas; nomes já contam como conteúdo de usuário) | conta (pronta), telas de termos | G (2 partes) | Testes SQL (`supabase_checagens`), teste da tela, bloqueado some da sala |
| 5 | **VPS São Paulo + modo conta ligado + aviso periódico** (`game_servers`) + backup; 1 processo | 3, 4, Supabase Pro, VPS contratado | M | Amigos jogando de casa; `server_health` no painel; medidor no VPS |
| 6 | **Vários processos por máquina** + `room_codes` (achar a sala pelo código) + drenagem para atualizar | 5 | M | 2 processos no PC; sala criada no 2º achada pelo código; drenagem sem derrubar corrida |
| 7 | **Fila casual** (funções `mm_*`, bilhete no `c_hello`, bots depois de 25 s) | 6 | G (2 partes: SQL + cliente) | 3 clientes de teste na fila formam a sala; 1 sozinho corre com bots em 25 s |
| 8 | **Frases prontas na sala** (chat local, pt/en/ja) | 4 | M | 2 clientes em línguas diferentes veem a frase traduzida; limite de ritmo |
| 9 | **Ranqueado v1**: OpenSkill em PL/pgSQL, relatório do servidor, caminhão igualado, abandono, voltar para a corrida, tela de divisão, pré-temporada | 7 | G (3 partes) | Testes da nota contra números de referência; corrida com queda e volta; abandono = último |
| 10 | **Guildas** (sem chat de texto) | 4, 5 | G (2 partes) | Criar, convidar, cargos, limite de 30, sair e entrar de novo |
| 11 | **Chat de guilda e geral** (texto livre 18+, filtro, limites, guarda de 30 dias) | 4, 10, tela de idade | G (2 partes) | Lista de frases que precisam ser barradas e liberadas em pt/en/ja; limite de ritmo; denúncia leva as mensagens |
| 12 | **Painel do responsável** com chat e guilda | tela de idade (T-488) | M | Menor sem autorização não vê chat; com autorização vê só frases prontas |

Dependências de fora do código: **Supabase Pro** (o grátis pausa e não tem backup com volta no tempo) e **VPS contratado**
antes da fase 5; **tela de idade e termos** (T-488/T-535) antes das fases 4 e 11; advogado para a guarda de registros e o chat de menores.

---

## 7. Perguntas para o Marco (só as que mudam o projeto)

1. **Ranqueado com caminhão igualado?** As peças e o caminhão comprado só mudam a aparência no ranqueado; na Campanha, nos
   fretes e no casual continuam valendo. **Recomendo: sim (opção A da seção 4.5).**
2. **Lançar o online sem chat de texto?** Só frases prontas na sala e na guilda, com denunciar e bloquear; texto livre em
   guilda e geral depois, só 18+. **Recomendo: sim.** É o caminho mais seguro com a Google Play e o ECA Digital.
3. **Menores (13 a 17) nunca escrevem texto livre no chat geral**, mesmo com autorização? **Recomendo: sim, nunca.**
4. **Sistema de nota: OpenSkill mostrado como "Pontos de Ranking" e divisões** (o site pode continuar falando "ELO")?
   **Recomendo: sim.**
5. **Ranqueado aceita duelo de 2 e não tem bots;** no começo, com **horário fixo** (ex.: 19h às 23h)? **Recomendo: 2
   pessoas sim, sem bots sim; horário fixo só se a fila ficar vazia na pré-temporada.**
6. **Guildas**: criar custa dinheiro do jogo, exige conta Google e 18+, limite de 30 membros? **Recomendo: sim.**
7. **Quando pagar Supabase Pro (US$ 25) e o VPS (≈ US$ 24 para 50 jogadores)?** É necessário antes de abrir o online
   ao público (fase 5). **Recomendo: só quando as fases 1 a 4 estiverem prontas.**

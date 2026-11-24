# Loja: o que já existe, o que falta e o que entra na DEMO (T-488, 2026-11-19) — PROPOSTA

Status: **análise e proposta, nada implementado.** Base: código de `game/` lido nesta data, `docs/STATUS.md`,
`docs/CONTA_LOJA.md`, `docs/LOJA_PROPOSTA.md`, `docs/TERMOS_LEGAIS.md`, `docs/ROADMAP.md`, `docs/DECISOES.md`.

Esforço: **P** = pequeno (até 1 sessão, fácil ou média); **M** = médio (2 a 4 sessões); **G** = grande (5 ou mais
sessões, especialista). 1 sessão ≈ 2 a 4 horas de trabalho do Claude (régua da `CONTA_LOJA.md` (h)).

---

## Resumo em 10 linhas

1. **Já existe e funciona:** loja de peças com ¥ na garagem, Fama/Destaque/nível do caminhão, prêmios dos chefes, conta
   (convidado e Google) com Supabase, servidor que sabe ler a conta, banco com as tabelas de compra, direito e gemas.
2. **Já existe mas está desligado ou é só gancho:** economia nova (6 interruptores), modo conta do servidor, botões
   "em breve" de anúncio e gemas, aviso "VIP em breve".
3. **Não existe:** cobrança do Google Play, gemas de verdade, Passe, VIP, kits, conquistas, tela da loja, tela de idade,
   termos, excluir conta, painel do responsável.
4. **Achado:** a cabine americana (que será paga) **só está trancada no cadastro**; na garagem qualquer um troca para ela
   (`GameState.select_cab` não confere nada).
5. **Achado:** o banco já tem as funções de compra, estorno e gasto de gema (`srv_record_purchase`, `srv_revoke_purchase`,
   `srv_spend_gems`...), mas **nenhum código do jogo ou do servidor as chama** ainda.
6. **Achado:** o tráfego online (ENet) não é criptografado e leva o token da conta; precisa de DTLS antes de vender.
7. Para vender tudo da `LOJA_PROPOSTA.md`: **~45 a 70 sessões** de trabalho + calendário do Google e do advogado.
8. **Demo (recomendação): sem loja de dinheiro real.** Loja de ¥ completa, 3 chefes com os 2 níveis (6 fases), americana só
   para olhar e testar, vitrine "em breve" dos kits, sem gemas, sem Passe, sem VIP.
9. Termos mínimos da demo: Termos de Uso, Privacidade nova, tela de idade, excluir conta, formulários do Play, aviso de saúde.
10. Perguntas abertas no fim (demo offline ou com online, quais chefes, economia nova na demo, mesmo app ou app separado).

---

## (a) Inventário: o que já existe × o que falta

### a.1 O que JÁ EXISTE (conferido no código em 2026-11-19)

| Área | O que existe | Onde | Estado |
| --- | --- | --- | --- |
| Loja de peças com ¥ | comprar, instalar, vender, prévia antes de comprar, cadeado por Fama (`fame_required`), recusa com motivo (`refusal_reason`, `PartRules`) | `game/scripts/ui/garage_shop.gd`, `GameState.can_buy/buy`, `scripts/data/part_rules.gd` | **pronto** |
| Peças | 381 arquivos (271 compráveis com ¥, 59 de chefe, 15 fora da loja: 9 do futuro Passe + 6 de interior, 36 retiradas) | `game/data/parts/` | pronto (1 dado errado: `fender_checker_led.tres` com `rarity = "raro"` em vez de `"rara"`; **não corrigido**, só anotado) |
| Mecânica e carrocerias com ¥ | motores, turbos, escapes, pneus, freio-motor, 5 carrocerias pagas | `GameState.buy_mech/buy_body` | pronto |
| Iene, Fama, Destaque, nível do caminhão, combustível, oficina com tempo, curva de preço | economia nova da T-434 | `game/scripts/economy/` + `game/data/economy/flags.tres` | **desligada** (6 interruptores + `perfil_troca_nome_custo`); só offline; o online usa a economia antiga |
| Prêmios dos chefes | pinturas na 2ª vitória (chefes 1–5) ou 1ª (Renji, Daichi); aviso "peça exclusiva na garagem" | `scripts/data/boss_rewards.gd`, `PartDef.reward_of` | pronto |
| Exclusivas do Renji e do Daichi | 36 peças, só no editor de rivais | `rival_exclusive` nos `.tres` | prontas (fora da loja) |
| Ganchos de anúncio e gema | `AdProvider` e `GemProvider` (usos `recover_pay`, `rush_repair`, `refuel`), sempre "indisponível"; botões "em breve" atrás dos interruptores | `scripts/economy/ad_provider.gd`, `gem_provider.gd`, `ui/eco/` | só gancho |
| "VIP em breve" | caixa de diálogo pronta | `Dialogos.vip_em_breve` (`scripts/ui/kit/dialogos.gd`) | só aviso |
| Troca de nome com custo | moeda ainda indefinida | `scripts/economy/profile_coins.gd` (stub) | desligado |
| Conta | convidado (anônimo do Supabase), Google no Android (nativo, T-457) e no PC (navegador, T-456), sessão criptografada no aparelho, cadastro (nome, personagem, cabine com a americana trancada, baú, cores), Opções > Conta | `scripts/account/`, `scripts/ui/account/` | pronto, **login opcional**; falta o Marco terminar a configuração (STATUS, T-456/T-457) |
| Servidor com conta | `--account=on`: confere o token, carrega perfil, direitos e gemas do banco, ignora o perfil do cliente e o modo de teste | `scripts/account/server_accounts.gd`, `account_service.gd` | pronto, **desligado por padrão** |
| Banco (Supabase, aplicado na T-453) | tabelas `products`, `product_grants`, `purchases`, `entitlements`, `gem_ledger`, `account_deletion_requests`, `audit_log`, `game_config`; funções `srv_record_purchase`, `srv_mark_purchase`, `srv_revoke_purchase`, `srv_transfer_purchase`, `srv_grant/revoke_entitlement`, `srv_set_role`, `srv_spend_gems`, `srv_merge_accounts`, `request/cancel_account_deletion`, `my_entitlement_keys` | `docs/conta/supabase_schema.sql` | pronto no banco; **o jogo só usa** `srv_get_account`, `srv_put_save`, `srv_complete_onboarding`, `srv_set_display_name` |
| Android | exportação com Gradle (aceita plugins), pacote `com.gdm.chromedynasty`, plugin próprio de login | `game/export_presets.cfg`, `android_plugins/` | pronto (base para os plugins de cobrança e de idade) |
| Perfil | foto (galeria ou do aparelho), nome com 1ª troca grátis, voz, carreira | `scripts/profile/`, `ui/profile/` (T-485) | pronto |
| Montagens salvas | 10 de cabine e 10 de carga | `ProfileBuilds.MAX_PRESETS` | pronto (base do "+5 do VIP") |
| Caixas de diálogo no padrão | base da confirmação de compra | `DialogoDekotora` / `Dialogos` (T-466) | pronto |
| Material da ficha da loja | textos, ícone, artes | `docs/LOJA.md`, `docs/store/` | pronto (sem citar compras) |
| Política de privacidade | rascunho | `docs/POLITICA_PRIVACIDADE.md` | **desatualizado** (diz "sem cadastro" e "sem compras") |

### a.2 O que FALTA (com esforço e dependências)

| # | Bloco | O que falta | Esforço | Depende de |
| --- | --- | --- | --- | --- |
| **Base e segurança (obrigatório antes de vender qualquer coisa)** |||||
| B1 | Servidor que não confia no cliente | servidor de produção com `--account=on` sempre; perfis de teste viram contas `tester`; `net_test` com conta | M | Marco terminar a configuração do Supabase/Google |
| B2 | Criptografia do online | DTLS no ENet (domínio + certificado no VPS) | M | domínio (Marco) |
| B3 | Americana trancada de verdade | cadeado na garagem (`select_cab` confere o direito), cópia dos direitos no perfil, `_sanitize_loadout` no servidor, migração de quem já usa | M | B1 |
| B4 | Auditoria da americana para venda | encaixes iguais aos das japonesas (`CONTA_LOJA.md` E6b) | M | — |
| B5 | Economia nova no online | interruptores no servidor (P64); hoje o online roda a economia antiga | G | B1 |
| **Cobrança (Google Play Billing)** |||||
| C1 | Plugin de cobrança | `BillingProvider` (Play no Android, "sem cobrança" no PC/testes), biblioteca de cobrança 8+ | G | conta do Play Console e app criado (Marco) |
| C2 | Validar recibo no servidor | Google Play Developer API com conta de serviço; chamar `srv_record_purchase`/`srv_mark_purchase`; reconhecer em até 3 dias | G | C1, B1 |
| C3 | Estornos | consulta das compras anuladas ou avisos em tempo real (Edge Function); `srv_revoke_purchase`; aviso ao jogador | M | C2 |
| C4 | Restaurar compras | botão em Opções > Conta; `srv_transfer_purchase` | P | C2 |
| C5 | Tela de confirmação e histórico | dupla confirmação, "você recebe", gasto do mês, histórico | M | C1 |
| **Loja (telas)** |||||
| L1 | Tela "Loja" | abas KITS / GEMAS / PASSE / VIP no kit de UI (rascunhos em `docs/loja_mockups/`) | M | C5 |
| L2 | Preço em gema na garagem | IENE_OU_GEMA: "ou 450 ◆" na ficha da peça | P | G1 |
| **Gemas** |||||
| G1 | Saldo e gasto pelo servidor | `GemProvider` de verdade usando `srv_spend_gems`; preços por uso; teto de 2 atalhos por dia; ordem grátis → pagas (o extrato precisa marcar a origem); tirar `recover_pay` | M | B1 |
| G2 | Pacotes de gemas | 5 pacotes + estreia + pacote do chefe no Play Console e no catálogo `products` | P | C2, G1 |
| G3 | Gemas grátis | 1ª vitória de cada chefe (conferida pelo servidor), **sistema de conquistas (não existe)**, pendentes de corrida offline (**`offline_log` não existe**) | M a G | B1, B5 |
| G4 | Itens só de gema novos | acabamentos de pintura, buzinas melódicas, molduras, títulos | M por lote | arte |
| **Kits dos chefes** |||||
| K1 | Dados do kit | **feito na T-491**: 9 `KitDef` em `game/data/shop/kits/` (preço, avulsa 200, condição); falta o direito `kit:<chefe>` no Supabase | P | G1 |
| K2 | Caminhões reais dos chefes 2–7 | montar no editor de rivais (hoje Reika Nakamura, Renji e Daichi usam a lista do Daigo) | M | — |
| K3 | 20 peças dos chefes 1–5 | **opção D decidida (T-491)**: 5 peças-assinatura (Meshy) + 15 variantes com brasão; tarefa T-495 | G | créditos Meshy (renovam 2026-12-10) |
| K4 | Corte de Destaque e peso | ~25 arquivos (regra 1.3.1 **aprovada na T-491**); até lá os kits do Renji/Daichi não vendem | P | — |
| K5 | Tela "Monte igual ao chefe" | prévia, lista de peças da loja com atalho, compra do kit | M | K1, K2, L1 |
| **Passe** |||||
| P1 | Sistema do Passe | XP por corrida, teto diário pela hora do servidor, temporadas, faixas, recolher, níveis de bônus em ¥, compra tardia | G | B1, G1, C2 |
| P2 | Tela do Passe | as duas faixas com rolagem (`TouchScroll`) | M | P1 |
| P3 | Conteúdo da temporada 1 | ~25 itens visuais novos (adesivos, padrões de luz, buzinas, molduras, bustos, pinturas) | G (vários lotes) | arte, decisão 9.7 |
| **VIP** | construído na T-496, atrás do interruptor `vip` (desligado); ver `docs/LOJA_PROPOSTA.md` seção 6.1 (tabela "No jogo") ||||
| V1 | Assinatura | produto de assinatura no Play, estado da assinatura no servidor (avisos em tempo real), renovação e cancelamento | G | C2, C3 |
| V2 | Benefícios | **T-491:** +1 vaga de caminhão, acelerar automático no online, vale diário de oficina, troca de nome 1 por semana, modo foto, 2º mecânico (hoje a oficina tem 1: `RepairQueue`), +5 montagens, visual do mês, selo; tarefa T-496 | M a G | V1 |
| **Termos, idade e menores (`TERMOS_LEGAIS.md`)** |||||
| T1 | Tela de idade e autorização | mês/ano, bloqueio de menor de 13, termo do responsável (13–17), padrão "online e compras desligados" | M | textos (T4) |
| T2 | Painel do responsável | PIN, compras, limite por mês, online, tempo de jogo | M | T1 |
| T3 | Sinal de idade do Google | plugin Play Age Signals (Android) | M | Gradle (já existe) |
| T4 | Páginas e links | Termos, Privacidade, Exclusão (web); links no Boas-vindas e em Opções > Sobre; aviso de saúde; créditos | P (+ advogado) | e-mail e hospedagem (Marco) |
| T5 | Excluir conta no jogo | Opções > Conta > Excluir conta (as funções do banco já existem) | P | B1 |
| T6 | Denunciar nome | botão no nome do jogador + fila para o Marco olhar | M | B1 |
| **Outros** |||||
| O1 | Acelerar automático | opção em Opções > Controles: **grátis nos modos offline, só VIP no online** (T-491; T-465). Hoje não existe em modo nenhum | P a M | V1 (parte online) |
| O3 | Vagas de caminhão | **construído (T-493, 2026-11-23)**, atrás do interruptor `vagas_caminhao` (**desligado**): 1 grátis + 800/1.500 💎, teto 3 (VIP 4), cortesia para quem já tem mais, trava ao cancelar o VIP. Regras em `docs/LOJA_PROPOSTA.md` seção 1.6 (T-491; T-493) | M a G | G1 |
| O4 | Prédio da Loja no cenário | **construído (T-494, 2026-11-24)**: prédio no pátio do menu, câmera própria, portas que correm, porta "Em breve" no beta; com os interruptores, tela da Loja (GEMAS, VIP, KITS, PASSE, EXTRAS) | G | — |
| O2 | Play Console | Segurança dos dados, classificação (IARC), público-alvo, teste fechado 12 × 14 dias | P (+ calendário) | Marco |

### a.3 Ordem sugerida

| Ordem | O quê | Blocos | Esforço somado |
| --- | --- | --- | --- |
| 0 | Decisões abertas do Marco (`LOJA_PROPOSTA.md` seção 9; `TERMOS_LEGAIS.md` seção 7) e marcar o advogado | — | calendário |
| 1 | **Demo** (sem dinheiro real): termos mínimos e tela de idade, excluir conta, acelerar automático, Play Console | T1, T4, T5, O1, O2 (+ B1 se a demo tiver online) | ~6–10 sessões |
| 2 | Base de segurança | B1, B2, B3, B4 | ~8–14 |
| 3 | 1º produto pago: a americana (testa a cobrança inteira com um item só) | C1, C2, C3, C4, C5 | ~12–18 |
| 4 | Gemas e loja | G1, G2, L1, L2, T2, T3 | ~8–12 |
| 5 | Kits (Renji e Daichi primeiro: as peças já existem) | K1, K2, K4, K5, depois K3 | ~6–10 (+ K3) |
| 6 | Passe da temporada 1 | P1, P2, P3, G3 | ~10–16 |
| 7 | VIP (por último: é o que mais depende de avisos do Google) | V1, V2 | ~5–8 |
| — | Economia nova no online (pode correr em paralelo a 3–5) | B5 | ~5–8 |

Total: **~45 a 70 sessões**, mais o calendário do Google (teste fechado de 14 dias, revisão) e do advogado.

---

## (b) A DEMO: o que entra e o que fica de fora

O que já foi decidido (`DECISOES.md`, 2026-11-14 e T-456): a demo tem **3 a 4 chefes** (quais, ainda não); **Renji Kuroda
(f11) e Daichi Shirogane (f12) ficam fora**; **nada é tirado do jogo completo** por causa da demo; cabines novas da Meshy
só depois da demo.

### b.1 Recomendação em uma frase

> **Demo grátis no Google Play, no mesmo app do jogo completo, sem nenhuma compra com dinheiro real.** Mostra a loja de ¥
> inteira e o ciclo "correr → ganhar → decorar → vencer o chefe → ganhar a pintura"; o resto da loja aparece só como
> vitrine "em breve".

Por que sem dinheiro real: a cobrança, o servidor de compras e a revisão do advogado são os itens mais caros e lentos
(blocos B, C e T2/T3, ~25–40 sessões). Uma demo sem compras pode sair **muito antes**, precisa de menos termos e não cai
nas regras de compra de menores do ECA Digital. E constrói confiança: o jogador vê que o jogo não é "pague para ganhar".

### b.2 O que entra, o que fica trancado e o que fica escondido

| Item | Na demo | Observação |
| --- | --- | --- |
| Campanha | **3 chefes com os 2 níveis** (recomendado): Daigo f01 + f06, Reika Nakamura f02 + f08, Takeshi f03 + f07 = 6 fases nas 3 rotas | a pintura de chefe só sai na **2ª vitória** (regra T-397); com os 2 níveis o jogador ganha as 3 pinturas e vê o ciclo inteiro. Alternativa: 4 chefes só no 1º nível (f01–f04), com as pinturas aparecendo trancadas ("vença de novo no jogo completo") |
| Fases fora da demo | aparecem no mapa com cadeado "no jogo completo" | não somem: mostram o que vem |
| Fretes e corrida rápida | sim | rotas das fases da demo |
| Loja de ¥ (peças, mecânica, carrocerias, cores) | **inteira** | é o coração do jogo; o Destaque das fases da demo não pede nada além disso |
| Cabines | 5 grátis | |
| Americana | **trancada, com "provar na corrida rápida"** (decisão T-456: test-drive sim) | sem botão de comprar; texto "no jogo completo" |
| Exclusivas do Renji e do Daichi | escondidas | os dois estão fora da demo |
| Loja de dinheiro real (gemas, pacotes) | **não**: a aba GEMAS não aparece | nada de "em breve" com preço |
| Kits dos chefes | **vitrine opcional**: "Monte igual ao chefe" só com as peças da loja de ¥ (sem gema) | depende dos caminhões reais dos chefes (K2); se não der tempo, a aba não aparece |
| Passe | não | o Passe precisa de temporada no servidor |
| VIP | não | o aviso "VIP em breve" não aparece na demo |
| Gemas | **não aparecem** (nenhum contador) | ver b.4 |
| Acelerar automático | **sim, para todos** (decisão T-488) | |
| Online com amigos | **pergunta aberta** (b.5) | se entrar: servidor com conta (B1) e o padrão de menores (online desligado até autorizar) |
| Anúncios | não | |
| Economia nova | **proposta: ligar** `curva_preco`, `estrelas` e `reparo_tempo`; **desligar** `combustivel` | sem gema nem anúncio, o tanque só faz esperar (a corrida rápida é a saída, mas cansa); ligar o resto testa o equilíbrio com gente de verdade |
| Perfil, vozes, garagem completa, opções | sim | |

Como fazer (proposta técnica, tarefa P/M): um recurso de dados `game/data/release/release.tres` (nome a definir) com as fases
liberadas, as abas da loja visíveis e os interruptores da economia. A versão completa é **a mesma build com outro
arquivo**, então o save e a conta continuam iguais quando a demo virar o jogo completo por atualização.

### b.3 Mesmo app ou app separado?

| Opção | A favor | Contra |
| --- | --- | --- |
| **Mesmo app** `com.gdm.chromedynasty` (recomendado) | o save e a conta continuam; as avaliações e os downloads ficam no app certo; a versão completa chega por atualização; o teste fechado de 12 × 14 dias é feito uma vez só | a ficha precisa dizer que é demo (título ou descrição) e mudar depois |
| App "Demo" separado | dá para manter a demo para sempre ao lado do completo | outro pacote, outro teste fechado, o save não passa sozinho, avaliações divididas |
| Demo só no PC (itch.io) | nada do Google; rápido | o foco do jogo é o celular |

Também dá para lançar a demo como **teste aberto** ("acesso antecipado") no Play. [A CONFERIR] se a conta pessoal nova
precisa de acesso de produção antes do teste aberto.

### b.4 Como a demo apresenta gemas e kits

- **Gemas:** não aparecem. Não prometer nada ("suas vitórias vão valer gemas") na demo: promessa de moeda vira obrigação.
  Quando as gemas existirem no jogo completo, o servidor pode dar as gemas da **1ª vitória de cada chefe** a quem já
  venceu na demo (o progresso da Campanha está no save da conta), uma vez por chefe. Decidir na hora.
- **Kits:** se a vitrine entrar, a tela mostra o caminhão do chefe girando, "PROVAR NO MEU CAMINHÃO" e a lista das peças
  da loja de ¥ que ele usa ("monte igual com ¥"). As peças exclusivas aparecem com "no jogo completo", **sem preço**.
- **Loja:** o botão LOJA no menu pode abrir só a vitrine (kits) ou nem existir. Nada com preço em dinheiro.
- Regra do Play: a ficha só pode citar compras se o app tiver compras. Na demo a ficha **não** fala em gemas nem em Passe.

### b.5 Termos mínimos para publicar a demo

| Item | Demo **offline** (sem online, login opcional desligado) | Demo **com online** (conta + servidor) |
| --- | --- | --- |
| Termos de Uso | sim (curto) | sim |
| Política de Privacidade nova (web + link no jogo) | sim (dados só no aparelho; diz isso) | sim (conta, e-mail do Google, IP, servidor) |
| Tela de idade + bloqueio de menor de 13 | sim | sim |
| Autorização do responsável (13–17) | simples (só aceite dos termos) | sim, com o online desligado até autorizar |
| Excluir conta (no app + página web) | não precisa se não houver conta | **sim** (exigência do Play) |
| Segurança dos dados, IARC, público-alvo | sim | sim |
| Aviso de saúde, créditos, contato | sim | sim |
| Canal de denúncia | e-mail | e-mail + "denunciar nome" (T6) |
| DTLS (criptografia do online) | — | recomendado; sem ele, o formulário do Play diz "não criptografado" |
| Política de compras, gemas, Passe, VIP | **não** | **não** |
| Advogado | revisão leve dos Termos e da Privacidade | revisão dos Termos, da Privacidade e do termo do responsável |
| Teste fechado 12 testadores × 14 dias | sim | sim |
| Esforço | ~4–6 sessões | ~8–14 sessões (B1, B2, T1, T5, T6) |

---

## Perguntas abertas (curtas)

1. Demo **com online** (amigos por código, precisa do servidor e da conta) ou **offline** primeiro?
2. Demo com **3 chefes e os 2 níveis** (6 fases, pinturas ganháveis) ou **4 chefes só no 1º nível** (f01–f04)? Quais chefes?
3. Demo no **mesmo app** do jogo completo (recomendado) ou app separado? E também no PC?
4. Economia nova na demo: ligar preço, nível do caminhão e oficina com tempo, **sem combustível**?
5. Vitrine "Monte igual ao chefe" (só com ¥) entra na demo, ou a demo fica sem nenhuma tela de loja nova?
6. Depois da demo, o 1º item pago continua sendo a **americana** (testa a cobrança com um item só)?
7. Quer que o ajudante já escreva as páginas web (Termos, Privacidade, Exclusão) a partir dos rascunhos do `TERMOS_LEGAIS.md`?

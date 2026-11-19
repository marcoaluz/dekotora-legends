# Diálogos, avisos e confirmações (T-466, 2026-11-18)

Regra: **todo aviso, confirmação e escolha que para a tela é um `DialogoDekotora`**, aberto pelo serviço `Dialogos`.
Nada de `AcceptDialog`, `ConfirmationDialog`, `PopupPanel`, `FileDialog`, `Popup`/`Window` novos nem `OS.alert` no jogo
(o teste `test_dialogos_t466.gd` falha se aparecer um fora da lista da seção 4).

## 1. Como o diálogo é

| Parte | Peça do kit | Regra |
| --- | --- | --- |
| Fundo | `ColorRect` noite 62% | Escurece a tela de trás e segura os toques (modal) |
| Painel | `MetalPlate` (aço escovado, 4 rebites; 6 com retrato) | Largura 500 (600 com retrato), nunca maior que a tela menos a borda de 14 px e a área segura |
| Título | `TitleBand` + `GoldText` (Saira, ouro com reflexo) | Uma linha; a fonte encolhe até caber. Brasão (`KamonIcon`) ou ícone de linha opcional |
| Kanji | selo de laca vinho com 1 kanji (Noto Sans JP) | **Desligado** (`Dialogos.kanji_on = false`): a regra T-309 proíbe japonês na interface. PRECISA MARCO |
| Tom "perigo" | faixa vinho + fita zebrada (`HudTrim` "hazard") | Ações que apagam algo |
| Texto | Barlow Semi Condensed 16, cor texto | Quebra linha |
| Alerta | vidro escuro com lâmpada vermelha (`GarageKit.well` + `lamp_text`) | "Não tem volta" etc. |
| Retrato | `BossPortrait` da T-479 (moldura do chefe; genérica para os outros) ou imagem com a luz de estúdio (`PortraitBack`) | Nome de quem fala em âmbar em cima do texto |
| Botões | `NeonButton` (principal, um só), `Keycap` (secundário/cancelar), `Keycap` vinho (perigo, nunca neon) | Lado a lado à direita; um por linha quando não cabem |
| Entrada | a placa cresce de 84% a 100% (curva "back", 0,22 s) + fade 0,12 s + som `steel_plate_clank` (-10 dB) | "Reduzir efeitos da interface": sem escala, só o fade |
| Camada | `CanvasLayer` 80 | Acima do HUD (5), da pausa (30) e da dica de controles (60); abaixo da tela de carregamento (100/101) |

Teclado / controle / toque: o foco começa em `foco` (padrão: o neon; no "perigo", a tecla segura) e as setas nunca saem
do diálogo. Esc, botão B do controle e o Voltar do Android respondem o botão de cancelar (`cancelar`; vazio = o Voltar
não faz nada, escolha obrigatória). Teclas não chegam na tela de trás (buzina H, atalhos).

Cena: `game/scenes/ui/kit/DialogoDekotora.tscn`. Código: `game/scripts/ui/kit/dialogo_dekotora.gd` (o diálogo),
`dialogo_partes.gd` (peças e regras puras), `dialogos.gd` (o serviço).

## 2. Como abrir um diálogo (para quem programa)

```gdscript
# Sim / não. "sim" ou "nao" (Esc / Voltar = "nao"). perigo = true: tecla vinho, foco no CANCELAR, faixa vinho.
var d: DialogoDekotora = Dialogos.confirmar(Tr.t("x.pergunta"), Tr.t("x.texto"), Tr.t("x.sim"), Tr.t("menu.cancel"), true)
d.answered.connect(func(id: String) -> void:
	if id == "sim":
		apagar())

# Aviso com OK (Esc / Voltar = OK). Também dá para esperar: var id: String = await Dialogos.aviso(...).answered
Dialogos.aviso(Tr.t("x.titulo"), Tr.t("x.texto"))

# Completo:
Dialogos.mostrar({"titulo": "...", "texto": "...", "alerta": "...", "icone": "gauge", "tom": "perigo",
	"botoes": [{"id": "a", "texto": "...", "estilo": "primario"}, {"id": "b", "texto": "...", "estilo": "cancelar"},
		{"id": "c", "texto": "...", "estilo": "secundario", "desligado": true, "dica": "..."}],
	"cancelar": "b", "foco": "b", "retrato": "daigo_tanaka", "fase": 6, "falante": "Daigo Tanaka",
	"corpo": um_control, "nome": "MeuDialogo", "pai": self})
```

- Textos sempre por `Tr.t` (pt-BR e en). Botões: `estilo` = `primario` | `secundario` | `cancelar` | `perigo`.
- `pai` padrão = a cena atual: o diálogo some junto com a tela. Dois diálogos ao mesmo tempo = fila: o segundo abre quando
  o primeiro fecha; o que estava na fila de uma tela que saiu não aparece em outra.
- `Dialogos.atual()`, `Dialogos.aberto()`, `Dialogos.na_fila()`, `Dialogos.fechar_todos()` (testes).
- **"Recurso VIP — em breve" (pronto para a T-465):** `Dialogos.vip_em_breve()` ou `Dialogos.vip_em_breve(Tr.t("nome.do.recurso"))`.
  Só informa (título RECURSO VIP, texto `dlg.vip_soon` / `dlg.vip_soon_named`, botão OK). Não vende nem libera nada.

## 3. Lista final (conferida em 2026-11-18; tabela g da `docs/DIAG_CELULAR_2026-11.md` + o que faltava)

| # | O quê | Antes | Agora | Onde (chamada) |
| --- | --- | --- | --- | --- |
| 1 | NOVA CARREIRA (Diário e `--screen=newcareer`) | `CareerConfirm` próprio (placa do kit) | **DialogoDekotora** perigo: CANCELAR / SIM, RECOMEÇAR | `scripts/ui/menu/career_confirm.gd` (`CareerConfirm.ask`); `main_menu.gd:239` |
| 2 | APAGAR PERFIL (Opções > Conta) | tecla com tampa + "toque de novo para confirmar" | tampa + **DialogoDekotora** perigo: CANCELAR / SIM, APAGAR (CANCELAR fecha a tampa) | `options_pages.gd:161` (`OptionsPages.ask_reset`, `:172`) |
| 3 | APAGAR modelo salvo (Garagem > Modelo > Salvos) | "toque de novo para apagar" no botão | **DialogoDekotora** perigo: CANCELAR / APAGAR | `garage_presets.gd:175` (`GaragePresets.ask_delete`, `:17`) |
| 4 | Tanque vazio (só com o interruptor `combustivel`) | painel `UiTheme` | **DialogoDekotora**: CORRIDA RÁPIDA (GRÁTIS) neon, ESPERAR (Esc), anúncio/gemas desligados "em breve" (interruptores `ganchos_*`) | `eco/eco_ui.gd:60`; chamado em `freight_market.gd:269` e `campaign_briefing.gd:276` |
| 5 | Prêmio da 1ª vitória na Campanha | painel `UiTheme` | **DialogoDekotora** com corpo (dinheiro LED, Fama, miniaturas): PEGAR O PRÊMIO. A tela de prêmio completa é a T-467 | `campaign_briefing.gd:316` (`reward_dialog`), `:345` |
| 6 | Escolha do piloto (1ª vez na Campanha; Opções > Conta > Trocar personagem) | modal `UiTheme` | **DialogoDekotora** com os 2 cartões em vidro e ESCOLHER em teclas; na Campanha sem cancelar (como antes), nas Opções Esc/Voltar mantém o atual | `components/protagonist_picker.gd` (`ask`); `campaign_briefing.gd:144`, `account/account_options.gd:57` |
| 7 | Recurso VIP — em breve | não existia | **pronto** (`Dialogos.vip_em_breve`), ninguém chama ainda (T-465) | `kit/dialogos.gd` |
| 8 | Diálogo da Campanha (`DialogueBox`, antes/depois da fase) | caixa `UiTheme` (borda dourada) | **restilizada no kit**: placa de aço com rebites, fontes do kit, PULAR em tecla. Lógica, vozes e retratos iguais | `components/dialogue_box.gd` |
| 9 | Reação do chefe no resultado (`ReactionBox`) | caixa `UiTheme` | **restilizada**: vidro escuro do kit (como o Oyassan), fontes do kit | `components/reaction_box.gd` |
| 10 | Dica do mapa no menu (`MenuMapTip`, só PC) | etiqueta `UiTheme` | **restilizada**: vidro do kit | `menu/menu_map_tip.gd` |
| 11 | Dica do mouse (tooltip) nas telas `UiTheme` | painel cinza padrão do Godot | **vidro escuro do kit** (a garagem já tinha) | `ui_theme.gd` (`TooltipPanel`/`TooltipLabel`) |
| 12 | Aviso rápido da garagem (`flash`: comprou, salvou, não cabe, reembolso) | vidro do kit com texto âmbar | **mantido** (já é do kit; é toast dentro da tela, não para nada) | `garage_screen.gd:405`, `garage_layout.gd:128` |
| 13 | Avisos únicos da garagem (peças retiradas / clássicas) | `flash` | **mantido** (toast: virar janela pediria um toque a mais) | `garage_screen.gd:61-66` |
| 14 | Boas-vindas / "Agora existem contas" | tela no kit | **mantida** (é tela com espera do Google, botão CANCELAR e estado; já é placa do kit) | `account/welcome_screen.gd` |
| 15 | Cadastro (erro do nome etc.) | texto no passo | **mantido** (mensagem dentro do passo) | `account/onboarding_flow.gd` |
| 16 | Opções > Conta (Ligar/Sair, mensagens) | texto na linha | **mantido** (sem confirmação hoje; não inventei uma) | `account/account_options.gd` |
| 17 | Sala online (conectado, falhou, caiu) | texto de estado | **mantido** (linha de estado da tela) | `lobby_screen.gd:78` |
| 18 | Pausa | menu no kit sem confirmação | **mantida** (DESISTIR continua sem confirmação, como antes) | `pause_menu.gd` |
| 19 | Aviso de evento da pista, carga antes da largada, peça danificada | HUD | **mantidos** (HUD da corrida, estilo T-410) | `event_hud.gd`, `race_hud.gd:199`, `hud/damage_segments.gd:139` |
| 20 | Fala do Oyassan na garagem | vidro do kit | **mantida** (caixa de fala, não para a tela) | `mechanic_talk_box.gd` |
| 21 | Imagem trancada na garagem | bloco na ficha | **mantido** (dentro da ficha) | `garage_gate.gd` |
| 22 | Botões "em breve" de anúncio/gemas no resultado e no reparo | botão desligado com dica | **mantidos** (são botões, não diálogos; só com `ganchos_*`) | `result_screen.gd:212`, `eco/eco_repair_sheet.gd:50` |
| 23 | Toast da câmera livre | texto ciano | **mantido** (ferramenta de depuração) | `debug/freecam_overlay.gd:182` |

## 4. Nativos que ficam (justificados; o teste confere)

| O quê | Onde | Por quê |
| --- | --- | --- |
| `FileDialog` (exportar/importar rival, escolher retrato) | `scripts/creator/rival_editor.gd`, `rival_sheet_view.gd` | Modo Criador = ferramenta só do PC do Marco; `scripts/creator/*` e `scenes/creator/*` estão no `exclude_filter` dos presets Android e Windows (o teste lê o `export_presets.cfg`) |
| `OptionButton` (listas suspensas) | `scripts/creator/*` | Mesmo motivo (fora do APK) |
| `OptionButton` | `scripts/ui/lobby_screen.gd` | Lista de regras da sala online; o `PopupMenu` usa o tema escuro do `UiTheme`, não é diálogo |
| `OptionButton` | `scripts/ui/voice_test.gd` | Cena de teste das vozes (`scenes/tools`, só por `--goto`, nunca aparece no menu) |

## 5. O que acontece em cada botão (igual ao de antes)

| Diálogo | Botão | Faz |
| --- | --- | --- |
| NOVA CARREIRA | SIM, RECOMEÇAR | Perfil novo, caminhão atualizado no pátio, volta ao menu |
| | CANCELAR / Esc / Voltar | Fecha; no Diário a tampa da tecla desce |
| APAGAR PERFIL | SIM, APAGAR | Perfil novo e as telas se atualizam (`profile_changed`) |
| | CANCELAR / Esc / Voltar | Nada muda; a tampa desce |
| APAGAR modelo | APAGAR | Apaga o modelo, aviso "Modelo apagado" |
| | CANCELAR / Esc / Voltar | Nada muda |
| Tanque vazio | CORRIDA RÁPIDA | Abre a corrida rápida grátis |
| | ESPERAR / Esc / Voltar | Fecha |
| Prêmio | PEGAR O PRÊMIO / Esc / Voltar | Fecha (o prêmio já foi entregue antes, como sempre) e o foco volta ao CORRER |
| Escolha do piloto | ESCOLHER | Grava o piloto |

## 6. Testes e capturas

- Testes: `godot --headless --path game -s res://tests/run_tests.gd -- --only=dialogos_t466` (10): cada botão devolve o id,
  Esc/Voltar cancelam, fila sem sobreposição (e tela que saiu leva o seu diálogo), "Reduzir efeitos" sem escala, só peças e
  fontes do kit, retrato (BossPortrait) e kanji desligado, foco dentro e o aviso VIP, todos os diálogos reais cabem em
  960x540 e 1200x540 nos 2 idiomas, largura com área segura, **varredura de nativos** (seção 4).
- Capturas: `bash tools/capture_t466.sh` → `docs/capturas_t466/` (cada diálogo em 960x540 e 1200x540, kanji ligado,
  reduzido, inglês e a NOVA CARREIRA no menu de verdade) + `contact_sheet.png`. Ferramenta: `tools_dev/dialogos_demo_t466.tscn`
  (`-- --dlg-case=career|reset|preset|fuel|reward|picker|vip|retrato|kanji|info`, perfil de demonstração).

## 7. Para o Marco decidir

1. **Aprovar o visual** (folha `docs/capturas_t466/contact_sheet.png`). PRECISA MARCO.
2. **Kanji no título**: hoje desligado (regra T-309: sem japonês na interface). Ligar = exceção, como a que a T-479 propôs
   para o selo das molduras (`Dialogos.kanji_on`).

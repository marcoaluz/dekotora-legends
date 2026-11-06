# Créditos e licença dos objetos do menu (T-315) — PENDENTE

**Estado: PENDENTE. Nenhum destes arquivos está no jogo.** Eles ficam só em `docs/Referencias/Menu - Objetos/`, que é
local e não vai para o Git. Um modelo só entra no jogo quando o Marco confirmar a origem e a licença (regra de
2026-10-17 em `docs/DECISOES.md`: link, tipo de licença e marcas apagadas).

Nenhum dos pacotes tem arquivo de licença, LEIA-ME ou link. A origem abaixo foi deduzida dos metadados dos próprios
arquivos (cabeçalho do FBX, `.meta` do Unity, datas). Isto **não é** prova de licença.

| Pacote (pasta) | O que os arquivos dizem | Origem provável | Risco se usar sem comprovante | O que o Marco precisa mandar |
| --- | --- | --- | --- | --- |
| `Industrial+Map/` (barris, caixas, galpões, contêineres, caçambas, cercas, tanques, paletes, canos, estradas) | 342 arquivos `.meta` com `licenseType: Store`; criados entre 03/2017 e 09/2017; FBX do 3ds Max; malhas com `_LD1/_LD2/_LD3` (LOD), cena `Map_v1.unity` | **Unity Asset Store** (o Unity grava `licenseType: Store` quando o pacote vem da loja). Os nomes (`Hangar_v1`, `Barrel_v1`...) batem com a linha "RPG/FPS Game Assets for PC/Mobile (Industrial Set)" de Dmitrii Kutsenko, que hoje é grátis, mas **não confirmei** que é este pacote | Médio. A licença padrão da Asset Store (EULA) permite usar em jogo comercial e em outro motor (Godot), mas não permite redistribuir os arquivos-fonte; pacote "Restricted" ou com licença própria do autor seria outra história | Nome exato do pacote e link da Asset Store, e a tela "My Assets" mostrando que está na conta dele (compra ou grátis). Se veio de outro lugar (site de "assets grátis", torrent, cópia de amigo): **não usar** |
| `IBuilding49.fbx` + `Textures/` (prédio, 10 mapas PBR 8192 px) | FBX salvo no 3ds Max; texturas feitas no Photoshop CC 2019 com data 20/02/2026 (fuso +04:00); texturas também embutidas no FBX | Loja de modelos (CGTrader, TurboSquid ou parecida); a busca pelo nome não achou a página | Alto enquanto a origem for desconhecida | Link da página do modelo e o tipo de licença (Royalty Free / Standard / Editorial). "Editorial" ou "uso pessoal" = não serve |
| `Warehouse/` (galpão com 3 portas de enrolar, "with dirt" e "without durt") | FBX e `.mb` do Maya, datas 12/2018 e 01/2019, 2 imagens de vitrine (`Warehouse2.jpg`, `Warehouse3.jpg`) típicas de página de loja | Loja/site de modelos grátis (CGTrader, TurboSquid, Free3D...) | Alto enquanto a origem for desconhecida | Link da página e o tipo de licença |
| `Storage_Solutions.fbx` + `Storage_Solutions_FBX/` (caixas de papelão, escadas, chapa xadrez, sacos, caixa plástica, madeira) | FBX exportado pelo Blender 3.6.5; texturas PBR 2048 px; os dois `Storage_Solutions.fbx` são idênticos (mesmo conteúdo byte a byte) | Desconhecida (Sketchfab, CGTrader, itch.io...) | Alto enquanto a origem for desconhecida | Link da página e o tipo de licença |

## Como fica no jogo quando for aprovado

- Os arquivos originais **nunca** vão para o Git; o jogo recebe só os `.glb` reduzidos que os scripts do Blender geram
  (como na T-193 e na T-301).
- Cada modelo aprovado ganha uma linha em `game/assets/LICENCAS.md` (autor, link, licença) e esta tabela muda de
  PENDENTE para APROVADO com a data e a resposta do Marco.
- Nada de marca, logotipo ou texto de empresa real nos modelos (conferir contêineres, caçambas e tanques: costumam ter
  nomes de transportadora pintados).

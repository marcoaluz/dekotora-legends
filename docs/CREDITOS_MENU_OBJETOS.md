# Créditos e licença dos objetos do menu (T-315 / T-323 / T-329) — APROVADO

**Estado: APROVADO pelo Marco em 2026-11-06** (T-323: "os 4 pacotes de Menu - Objetos são livres"). Os arquivos
originais ficam só em `docs/Referencias/Menu - Objetos/`, que está no `.gitignore` (linha própria desde a T-323) e não
vai para o Git nem para o APK. O jogo recebe só versões reduzidas geradas por `blender/scripts/build_t323_menu.py` (T-323) e
`blender/scripts/build_t329_menu.py` (T-329).

## O que entrou no jogo (T-323 e T-329)

| Pacote | Objetos usados | Onde estão no jogo | Como foram reduzidos |
| --- | --- | --- | --- |
| `Industrial+Map/` | ar-condicionado, caixa elétrica, caçamba de lixo, paletes (pilha e solto), sacos no palete, tambores (azul e vermelho), caixotes de madeira (comprido e quadrado) | `game/assets/scenery/menu_t323/freight_booth.glb` (em volta da casinha de Fretes) | LOD mais leve do próprio pacote (`_LD2`/`_LD3`), malhas juntadas, só a cor das texturas `.tga` num atlas de 1024 px (`game/assets/textures/menu_t323/props.png`); sem normal/rugosidade |
| `Storage_Solutions_FBX/` | estantes de metal e madeira (3 modelos), caixas de papelão, caixas plásticas | `game/assets/scenery/menu_t323/store_front.glb` (estantes da loja atrás da mesa do mapa) | malhas juntadas, cor no mesmo atlas `props.png` |
| `Warehouse/` (T-329) | o galpão inteiro (versão "without durt") = a garagem nova do menu, com as 2 portas de enrolar separadas para subir | `game/assets/scenery/menu_t329/garage.glb` (+ oficina por dentro, nossa) | escala x 100 (o FBX vem em cm), esfera vazia apagada, 4,7 mil tri do pacote; as 7 texturas de cor x AO num atlas 2048 x 1024 (`game/assets/textures/menu_t329/garage.png`: parede 1024, telhado/piso/porta 512, frades/corrimão/pilares 256); sem normal/especular |
| `IBuilding49.fbx` + `Textures/` (T-329) | o prédio (fachada, telhado, portas das pontas, calhas e canos da frente, respiros do telhado) = o centro de distribuição da 丸八運輸 ao fundo do menu | `game/assets/scenery/menu_t329/building.glb` | sem fios, alças, braçadeiras, parafusos, dobradiças, grelhas, luminárias miúdas e canos de trás (26 mil -> 9,2 mil tri); cor 8192 px x AO reduzida para 1024 px (`building.png`); os vidros viram janelas acesas com a nossa textura `windows.png` (256 px) |

Sem marcas nem textos de empresa: os letreiros do prédio (丸八運輸, transportadora fictícia), da garagem (整備工場) e
o quadro 安全第一 são do jogo (Label3D, mundo 3D, regra T-309). Os rótulos das caixas e cartazes são nossos (`t323_tex.py`, numpy). O personagem da
casinha é o "Homem" de `docs/Modelos/Homem` (licença em `game/assets/LICENCAS.md`).

## Análise original (T-315, antes da liberação)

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

# Análise do site (T-517) — `site/chrome-dynasty-site-v3/chrome-dynasty-site/`

Data: 2026-11-27. Medido no Chrome headless (1440x900 e 390x844, celular com toque) antes da mudança.
Capturas do antes e do depois: `docs/capturas_t517/`.

## 1. Diagnóstico do site como estava

| Assunto | O que tinha | Problema |
| --- | --- | --- |
| Estrutura | 1 página estática: topo fixo, hero com 4 capturas trocando, painel de números, 9 seções (Jogo, Garagem, Chefes, Rotas, Fretes, Multiplayer, Som, Demo, Roadmap), chamada final, rodapé, modal do trailer. HTML + CSS + JS num arquivo (119 KB) | Boa base. Página longa no celular (18.000 px) |
| Identidade | Já usava a paleta e as 3 fontes do kit do jogo (DIRECAO_UI) | **Não tinha o logo do jogo**: "CHROME DYNASTY" era texto com degradê cinza, sem o cromo de pôr do sol, sem o contorno escuro com aro dourado e sem o selo neon 爆走. Cartões lisos de borda fina ("cara de aplicativo", o que a DIRECAO_UI manda evitar); nada de placa de aço com rebites, faixa laqueada com ouro, brasões (kamon), botão neon de tubo nem teclas de painel como no jogo; fundo liso, sem o padrão seigaiha do menu e da tela de abertura |
| Hero | Captura da corrida com o HUD inteiro (velocímetro, tempo, retrovisor) atrás do título | HUD atrás do texto polui, principalmente no celular; o trailer ficava escondido num modal |
| Trailer | Modal com `trailer-pt/en.mp4`; texto "teaser de 25 segundos" | Texto desatualizado (o trailer novo tem 75 s, mais 15 s e vertical); 15 s e vertical não eram usados |
| Música | **Player de rádio** com 9 MP3 (`a/m-*.mp3`, 10,4 MB) e playlist tocável | Contra a regra do Marco: no site as músicas só são mencionadas |
| Clipes | `clip-lanes`/`clip-crash` com `width="854" height="480"` e a nota "versão anterior, painel antigo" | Clipes novos são 1280x720 com o HUD atual: nota errada; `clip-build`/`clip-build-loop` (montagem na garagem) não eram usados |
| Chefes | 7 cartões com retrato, brasão, fala e dados | Sem as fotos dos caminhões dos chefes (nível 1 e 2) feitas na T-515 |
| Roadmap | Concluído / Agora / Em seguida / Depois | Misturava tarefas internas (instalador, conta, loja) com o plano de produto; não seguia o `ROADMAP_FUTURO.md` (Android agora, iOS futuro sem data, temporadas, carga preciosa e ideias "em estudo") |
| Celular | Sem rolagem lateral; menu do topo rola de lado | Rótulos do painel de números com 9,9 px; botões PT/EN 33x26 px e chips do hero 34x36 px (abaixo de 44 px de toque) |
| Desempenho | Imagens WebP com `srcset` e `loading="lazy"`, vídeos com `preload="none"` | Fontes vindas do Google Fonts (3 conexões externas, 25 arquivos de peso); hero com 4 imagens grandes |
| Acessibilidade | Link "pular para o conteúdo", foco visível, `aria` nos carrosséis, respeita "reduzir movimento" | Alvos de toque pequenos (acima); texto 9,9 px no celular |
| SEO / Open Graph | `title`, `description`, `og:*`, `twitter:card`, JSON-LD `VideoGame` | `og:image` relativo e em WebP (WhatsApp/Facebook pedem URL absoluta e JPG/PNG 1200x630); sem favicon nem ícone de atalho |
| Erros | Nenhum erro de console, nenhum arquivo faltando, nenhum link interno quebrado | — |

## 2. O que mudou (resumo; detalhes no LOG da T-517)

- **Logo de verdade**: o `ChromeLogo` do jogo (cromo de pôr do sol, contorno, aro dourado, TRUCK DEKOTORA dourado) com o
  selo neon 爆走, renderizado pelo próprio Godot em PNG transparente (`a/logo-seal-*.webp`, `a/logo-480.webp`) e a marca
  curta "CD" (`a/brand-cd-128.webp`, favicon).
- **Materiais do kit do jogo** em CSS puro: placa de aço escovado com rebites (monitores das capturas, trailer, painéis),
  faixa laqueada vinho com borda dourada e padrão seigaiha + brasão (kamon do jogo) nos títulos das seções, botão neon de
  tubo (1 por tela: o trailer), teclas de painel com lâmpada verde (secundários, idioma, abas), vidro de LCD (números),
  papel de recibo (pagamento e lista de músicas), madeira laqueada com moldura dourada (chefes), placas de rodovia
  (rotas e roadmap), fileiras de luzes de marcação entre as seções. Títulos com o mesmo cromo do logo.
- **Hero**: logo + frase + trailer novo num monitor de aço, sobre a parada 24 horas com chuva (escurecida); trailer em 3
  versões (75 s, 15 s, vertical), em PT ou EN conforme o idioma; só carrega e só toca (com som) quando o visitante aperta.
- **Música**: o player saiu. Seção "Música e som" lista os nomes das 12 músicas da Campanha (fase, chefe, duração) e as
  outras faixas, só como texto. Os 9 MP3 foram movidos (não apagados) para `site/chrome-dynasty-site-v3/musicas-fora-do-site/`.
- **Clipes**: pista e batida em 1280x720 sem a nota antiga; montagem da garagem em laço sem som (WebM/MP4) no destaque da
  Garagem, com a montagem inteira (38 s, com som só no play) na mesma tela.
- **Chefes**: cada cartão ganhou as fotos do caminhão com legenda "Nível 1" / "Nível 2" (chefes 6 e 7: só Nível 1 e a placa
  "Duelo único"); tocar na foto abre a imagem grande.
- **Roadmap** = `docs/ROADMAP_FUTURO.md`: Android agora (teste fechado, Google Play, perfil na nuvem), iOS futuro sem data,
  Temporadas 1 a 4, carga preciosa e ideias marcadas "em estudo"; sem preço, sem data, sem métricas de adesão e sem citar
  o filme ou o personagem que inspirou o modo.
- **Sem dependência externa**: fontes do jogo (OFL) locais em `a/fonts/` (WOFF, 216 KB as 5, licenças junto); nenhuma
  conexão a outro site. Favicon, ícone de atalho (o ícone do app) e `og-image.jpg` 1200x630.
- **Celular**: alvos de toque de 44 px, nenhum texto abaixo de 12 px, hero sem HUD atrás do texto.

## 3. Pendências que dependem do Marco

1. **Endereço do site**: quando houver domínio, trocar `og:image`/`og:url` para URL absoluta (instrução no `LEIA-ME.txt`).
2. **Títulos das músicas** em romaji que não estavam escritos nos docs (f03 *Ano Hi no Yō ni*, f04 *Genkai o Koete Yuke*,
   f05 *Kurenai no Koiji*, f06 *Hagane no Tamashii*): conferir.
3. **Crédito da trilha**: o rodapé diz "trilha original do jogo" sem nome de autor; se quiser crédito com nome, dizer qual.
4. **Peso no Git**: os vídeos do site somam ~140 MB (os MP4 não estão no LFS); os MP3 movidos seguem no LFS.

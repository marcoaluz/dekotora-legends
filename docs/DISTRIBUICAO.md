# Distribuição: repositório, downloads, Google Play, login e amigos (T-530 a T-533)

Escrito em 2026-11-30. Regras da Google e do GitHub conferidas nesse dia; telas e regras mudam, confira antes de agir.

## 1. Como as peças se ligam

| Peça | Onde fica | Quem vê |
| --- | --- | --- |
| Código do jogo | GitHub `marcoaluz/dekotora-legends` (**privado**) | só você |
| Instalador do PC | GitHub Releases de um **segundo repositório, público**, só de downloads | todo mundo |
| Android | Google Play (teste fechado, depois produção) | testadores, depois todo mundo |
| Site | Vercel (hoje) | todo mundo |

**Por que dois repositórios:** arquivos de Releases de um repositório privado só baixam com login. Se o único
repositório for privado, o botão do site dá "Not Found" para o visitante.

## 2. Repositório privado (passos do Marco)

1. Abra <https://github.com/marcoaluz/dekotora-legends/settings>.
2. Role até **Danger Zone** > **Change repository visibility** > **Change to private** e confirme.
3. Crie o repositório de downloads em <https://github.com/new>: nome sugerido `chrome-dynasty-downloads`,
   **Public**, marque *Add a README*. **Nunca** envie código nem chaves para ele.

Efeitos: estrelas e observadores se perdem; quem já copiou o código continua com a cópia; o GitHub Pages deste
repositório para no plano grátis (o site está na Vercel, que aceita repositório privado). Conferido em 2026-11-30:
nenhum arquivo `.env`, keystore ou chave secreta no repositório (só chaves **de teste** em `game/tests/fixtures/`).

## 3. Publicar o instalador do PC (T-557: o site entrega a DEMO)

> **T-557 (2026-12-01):** o botão do site é da **demo**: `WIN_PRESET="Windows Demo" bash tools/build_windows_installer.sh`
> gera `builds/windows/demo/ChromeDynasty-Demo-Setup.exe`, que vai para o Release junto com `ChromeDynasty-Demo.apk`.
> Os passos abaixo com `ChromeDynasty-Setup.exe` ficam para o jogo completo.

1. Instale o **Inno Setup 6** (grátis): <https://jrsoftware.org/isdl.php>.
2. Na pasta do projeto (Git Bash): `bash tools/build_windows_installer.sh`
   Saída: `builds/windows/ChromeDynasty-Setup.exe`.
3. No repositório de downloads: **Releases** > **Draft a new release** > tag `v0.1.0` > arraste o instalador >
   **Publish release**. Não marque *pre-release* (o link "latest" ignora pré-lançamentos).
4. No site, preencha `LINKS.windows` no `index.html`:
   `https://github.com/marcoaluz/chrome-dynasty-downloads/releases/latest/download/ChromeDynasty-Setup.exe`

O visitante clica e o download começa; a página do site continua aberta. O nome do arquivo precisa ser sempre o
mesmo. Limite: menos de 2 GiB por arquivo.

**Aviso do Windows:** sem certificado de assinatura (pago), o SmartScreen mostra "editor desconhecido". O site já
explica como continuar.

**Antes de publicar para estranhos:** Opções > Avançado tem o **modo de teste** (dinheiro e Fama infinitos, tudo
liberado) e os interruptores da economia, visíveis também na versão de lançamento. Precisa da sua decisão.

## 4. Google Play: os testadores

Regra para conta **pessoal** criada depois de 13/11/2023 ([Ajuda do Play Console](https://support.google.com/googleplay/android-developer/answer/14151465)):
teste **fechado** com **pelo menos 12 testadores inscritos por 14 dias seguidos**; depois você pede acesso à
produção (a análise costuma levar até 7 dias). Quem sai e volta recomeça a contagem. O Google também olha se os
testadores usaram o app. Convide uns 20, para ter folga.

Ordem:

1. Conta de desenvolvedor Google Play (taxa única) com identidade verificada.
2. Chave de envio e **AAB** assinado: chave criada pelo Marco em 2026-12-01; script pronto (`tools/export_aab_play.ps1`); falta o Marco gerar o AAB e enviar (passos em `docs/RELEASE_ANDROID.md`, seções 2 e 3).
3. Play Console > criar o app > pacote `com.gdm.chromedynasty` > preencher a ficha, classificação, segurança dos
   dados e **declarar compras no app**.
4. Criar um **Grupo do Google** (<https://groups.google.com>) em que qualquer pessoa pode entrar.
5. Play Console > **Teste fechado** > Testadores > adicionar o e-mail do grupo > enviar o AAB para a faixa.
6. Depois da aprovação, copiar o **link de participação** (só aparece com o teste publicado).
7. No site, preencher `LINKS.playGroup`, `LINKS.playTest` e `LINKS.playStore`.

O visitante faz: entra no grupo > aceita o teste > instala pela Play Store. Com a mesma conta Google nos três.

**Para o login com Google funcionar no app da loja:** a Play reassina o app com outra chave. Copie o SHA-1 em
Play Console > *Integridade do app* e crie **mais um Client ID Android** no Google Cloud
(`docs/AUDITORIA_LOGIN_GOOGLE_T520.md`, P1 e P2). Sem isso o login falha para quem baixar pela loja.

### O que ainda bloqueia a publicação

| Falta | Detalhe |
| --- | --- |
| Chave de release e AAB | chave de envio criada pelo Marco em 2026-12-01; script pronto (tools/export_aab_play.ps1); falta o Marco gerar o AAB e enviar |
| Tamanho | AAB da demo medido na T-561: base 31,7 MB, asset pack install-time ~349 MB, total 380,7 MB de download (limites atuais: base 500 MB, asset pack 1,5 GB, total 4 GB): cabe |
| Termos e privacidade | minutas prontas no site (`legal/`), com campos a preencher e faixa MINUTA; falta o advogado, publicar e pôr os links e o aceite no jogo |
| Excluir conta | página pronta (minuta); **falta o botão no jogo** |
| Denunciar e bloquear jogador | exigido porque os nomes aparecem para outros; não existe no jogo |
| Declaração de comerciante e Japão | prazos em `docs/POLITICAS_PLAY_2026-10.md` |
| Compras | ver seção 6 |

## 5. Login e jogar com amigos (como é hoje)

**Login (opcional):**

- **Convidado:** um toque, sem cadastro.
- **Google no Android:** janela de contas do celular. **PC:** abre o navegador e volta para o jogo.
- A conta fica no Supabase. **Nunca foi testado com um login Google de verdade** (T-520).
- **O progresso não passa de um aparelho para outro ainda:** o jogo só lê a conta; quem grava na nuvem é o
  servidor em modo conta (`--account=on`), que está desligado. Convidado ou Google, o save fica no aparelho.
- No plano grátis, o Supabase pausa o projeto depois de 7 dias com pouco uso.

**Amigos (sala com código):**

1. Alguém deixa um **servidor** ligado.
2. Todos abrem ONLINE, digitam o endereço do servidor e conectam.
3. Um cria a sala e passa o **código de 6 letras**; os outros entram, marcam PRONTO, o dono inicia.
4. De 2 a 4 pessoas, celular e PC juntos, todos na **mesma versão**. Bots completam as vagas.

**O que falta para um desconhecido jogar online:** não há servidor público. O jogo vem apontando para
`127.0.0.1:24600` (o próprio aparelho). Opções:

| Opção | Custo | Serve para |
| --- | --- | --- |
| PC do Marco ligado, mesma Wi-Fi (`docs/REDE_WIFI.md`) | zero | testar em casa |
| VPS em São Paulo com o servidor (`server/README.md`) | ~US$ 6 a 10/mês (preço de 16/10/2026) | testadores e público |

Com o VPS, o passo seguinte é o jogo já vir com o endereço preenchido (mudança pequena, exige build nova).
Não existe lista de amigos dentro do jogo; o "código de amigo" existe só no banco.

**Ranked e ELO:** não existem; no site aparecem como "em breve". Vão exigir o servidor público e o modo conta
ligado (o ELO precisa ser guardado e calculado no servidor).

## 6. VIP e compras

- O código da loja, das gemas e da assinatura VIP (R$ 14,99/mês de referência, provisório) existe, **desligado**.
- A versão de lançamento **trava** todos os interruptores e `compra_real`: ninguém é cobrado.
- **Não há cobrança de verdade integrada.** No Android é obrigatório usar o **Google Play Billing** (plugin,
  produtos na Play Console, conferência do recibo no servidor).
- **No PC** haverá compras por um provedor de pagamento (Marco, 2026-11-30): `docs/PUBLICACAO_E_PAGAMENTOS.md`. A demo não vende.
- O plano **Hobby da Vercel é só para uso não comercial** ([regras](https://vercel.com/docs/limits/fair-use-guidelines)).
  Um jogo com compras tende a contar como comercial: plano Pro, ou mudar o site para Cloudflare Pages ou Netlify.
  Confirme os termos antes de ligar as vendas.

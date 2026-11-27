# APK completo e APK DEMO (T-519, 2026-11-27)

Pedido do Marco: "acabou todos os ajustes, vamos gerar um APK completo do jogo e outro para DEMO".
Os dois arquivos ficam só no PC, na pasta `builds/` (fora do Git). Nada foi publicado nem enviado para fora.

## 1. Os dois arquivos

| | Completo | Demo |
| --- | --- | --- |
| Arquivo | `D:\DEV\dekotora-legends\dekotora-legends\builds\chrome-dynasty-completo-2026-11-27.apk` | `D:\DEV\dekotora-legends\dekotora-legends\builds\chrome-dynasty-demo-2026-11-27.apk` |
| Tamanho | 447.029.827 bytes (~447 MB) | 447.029.871 bytes (~447 MB) |
| SHA-256 | `1a62553f5582415ae7c2bb0848599853b8d214d7d31b468fd0acf5e7cbfa535a` | `b664d20ffb04655872649c784aaa90536a44b97351c62d0c2885ffeb35f72ca9` |
| Preset de exportação | `Android` | `Android Demo` (feature tag `demo`) |
| Nome do app no celular | Chrome Dynasty | Chrome Dynasty Demo |
| Versão | 0.1.0 (código 1) | 0.1.0-demo (código 1) |
| Pacote | `com.gdm.chromedynasty` | `com.gdm.chromedynasty` (o mesmo) |
| Commit | `4b73294f` | `4b73294f` |

Para os dois:
- Assinados com a chave de debug do Godot deste PC: SHA-1 `1D:CB:6A:65:B8:5A:15:96:2B:CA:4B:09:90:EB:1D:2C:DA:03:67:06`
  (o mesmo do Client ID Android cadastrado no Google Cloud).
- Android 8.0 ou mais novo (Min SDK 26), Target SDK 36, só arm64.
- Plugin do Google nativo (`GdmGoogleSignIn` + Credential Manager) dentro do APK; `client_config.json` (Supabase, chave
  publicável) dentro; nenhuma chave secreta.
- Fora do APK: Modo Criador (`scenes/creator`, `scripts/creator`), modo cinema (`scripts/cinema`), loops `el_cab_curta_*`,
  caminhões brutos da Meshy (`meshy_t420/truck`).
- **Protocolo de rede 38** e SAVE_VERSION 2. **O online só funciona com o servidor atualizado (protocolo 38)**: o servidor que
  está rodando hoje é mais antigo; antes de jogar online com os amigos, é preciso subir o servidor novo.

Conferido nos dois APKs (zip + `apksigner` + `aapt2`): certificado `CN=Android Debug` com o SHA-1 acima; `com.gdm.chromedynasty`,
Min 26 / Target 36, `arm64-v8a`; `GdmGoogleSignIn` e `CredentialManager` no `classes.dex`; `client_config.json` dentro; 0
`sb_secret_`; 0 arquivos de `scenes/creator`, `scripts/creator`, `scripts/cinema`, `el_cab_curta` e `meshy_t420/truck`;
10.764 arquivos (536 MB descompactados). A tag `demo` (`_custom_features`) está no `assets/project.binary` **só** da demo.
Nome do app: "Chrome Dynasty" e "Chrome Dynasty Demo"; versão "0.1.0" e "0.1.0-demo". O APK está ~60 MB maior que o de
18/11 (~387 MB) por causa do que entrou depois (músicas das 10 rotas de frete, sons de motor das cabines, tela de título...).

## 2. O que muda entre o completo e a demo

A demo é o MESMO jogo com uma etiqueta de exportação (`demo`). A etiqueta liga o arquivo de dados `game/data/edition/demo.tres`.
Nenhum código foi duplicado, e nada saiu do jogo completo.

| | Completo | Demo |
| --- | --- | --- |
| Campanha | 12 fases | **fases 1 a 4**: Daigo Tanaka, Reika Nakamura, Takeshi Mori e Ren Kurogane, no nível 1 |
| Fases 5 a 12 | normais | aparecem no mapa e na lista com cadeado e o texto "No jogo completo" |
| Aviso | nenhum | "Demo: chefes 1 a 4" no topo da tela de título (com "Versão 0.1.0-demo"), embaixo no meio do menu e no cabeçalho da Campanha (capturas em `docs/capturas_t519/`) |
| Depois do chefe 4 | segue para a fase 5 | depois do prêmio abre a caixa "Fim da demo"; a revanche com o Ren (fase 4) continua aberta |
| Contador da Campanha | x/12 | x/4 |
| Economia | `flags.tres` (tudo desligado) e o interruptor de teste em Opções > Avançado | congelada: só o `flags.tres` (o interruptor de teste não faz efeito) |
| Compra com dinheiro real | travada no código | travada no código |
| Fretes, corrida rápida, garagem, loja de ¥, perfil, online | sim | sim (iguais) |
| Arquivos dentro do APK | todos | os mesmos do completo (ver abaixo) |

Por que a demo não ficou menor: os arquivos dos chefes 5 a 7 somam só ~30 MB de ~447 MB. Se a demo não tivesse esses
arquivos, um save do completo com uma pintura da Miyuki instalada quebraria ao abrir na demo. Não compensa.

## 3. Pacote, login com Google e conta

- **Os dois usam o mesmo pacote (`com.gdm.chromedynasty`) e a mesma chave.** Por isso o login com Google que já funciona
  vale também na demo, sem cadastrar nada no Google Cloud (o Client ID Android é por pacote + SHA-1).
- **Conta e save são os mesmos**: a demo e o completo leem o mesmo save do celular e a mesma conta.
- **Não dá para ter os dois instalados ao mesmo tempo**: instalar um **substitui** o outro, e o save continua lá.
  - Completo → Demo: as fases 5 a 12 que você já venceu ficam guardadas (só aparecem trancadas). Voltar ao completo
    mostra tudo de novo.
- Se um dia quiser os dois lado a lado, a demo precisa de outro pacote (`com.gdm.chromedynasty.demo`), de um Client ID
  Android novo no Google Cloud (pacote novo + o mesmo SHA-1) e terá um save separado. Não foi feito.

## 4. Como instalar no celular

**Jeito 1, sem cabo:**
1. Copie o arquivo `.apk` para o celular (cabo USB como pendrive, Google Drive ou WhatsApp para você mesmo).
2. No celular, abra o arquivo pelo app "Arquivos". Se pedir, permita "Instalar apps desconhecidos" para esse app.
3. Toque em "Instalar" (ou "Atualizar"). Se já houver um Chrome Dynasty instalado, ele é substituído e o save fica.

**Jeito 2, com cabo e depuração USB** (no PC, Git Bash ou Prompt, na pasta do projeto):
```
D:\DEV\android-tools\sdk\platform-tools\adb.exe install -r builds\chrome-dynasty-completo-2026-11-27.apk
D:\DEV\android-tools\sdk\platform-tools\adb.exe install -r builds\chrome-dynasty-demo-2026-11-27.apk
```
Instale um de cada vez: o segundo substitui o primeiro.

Se aparecer "conflito com pacote existente" ou "assinatura diferente": o app instalado foi assinado em outro PC.
Desinstale o Chrome Dynasty antigo (isso **apaga o save do celular**) e instale de novo.

## 5. O que testar

**Completo:**
1. Abrir: tela de título com "Versão 0.1.0" e sem aviso de demo; menu sem aviso.
2. Entrar com Google (janela nativa de contas, sem navegador). Ver `docs/AUDITORIA_LOGIN_GOOGLE_T520.md`, seções 5 e 6.
3. Campanha: as 12 fases na lista; correr a fase atual.
4. Fretes: escolher uma rota e correr (T-518). Garagem: comprar e instalar uma peça.
5. Cabine por dentro (botão do volante, T-514), som do motor, vozes dos chefes.

**Demo** (instalar por cima do completo):
1. O ícone se chama "Chrome Dynasty Demo". Na tela de título: "Demo: chefes 1 a 4" no topo e "Versão 0.1.0-demo" no canto;
   no menu, o mesmo aviso embaixo, no meio.
2. Campanha: aviso no cabeçalho; fases 5 a 12 com cadeado "No jogo completo"; tocar nelas não faz nada.
3. Vencer até o chefe 4 (Ren Kurogane). Depois do prêmio aparece "Fim da demo". Tocar OK: o jogo continua
   (Campanha mostra "Você venceu os 4 chefes da demo" e o botão REVANCHE com o Ren).
4. Login com Google: deve entrar com a mesma conta do completo.
5. Reinstalar o completo por cima: o progresso continua (fases da demo vencidas, fases 5+ como estavam).

**Atalho:** Opções > Avançado > Modo de teste dá dinheiro e faz os chefes aceitarem o desafio, mas a ordem e a Fama
de cada fase continuam valendo (é preciso vencer 1, 2 e 3 e ter Fama 60 para chegar ao Ren; a Fama vem das vitórias e dos fretes).

## 6. Como gerar de novo

Na raiz do projeto, Git Bash (um de cada vez, com pouca coisa aberta no PC):
```
APK_OUT=builds/chrome-dynasty-completo-AAAA-MM-DD.apk bash tools/export_apk_clean.sh /d/DEV/tmp_claude/apk_completo
APK_OUT=builds/chrome-dynasty-demo-AAAA-MM-DD.apk APK_PRESET="Android Demo" bash tools/export_apk_clean.sh /d/DEV/tmp_claude/apk_demo
```
Cada cópia limpa ocupa ~4,4 GB em `D:\DEV\tmp_claude\` (pode apagar depois, com o seu OK).
No PC, a demo abre com `-- --edition=demo`. Teste: `-- --only=demo_edition_t519`.

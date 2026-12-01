# Builds de release (P80)

Pesquisado em 2026-10-16 ([Android Developers — target API](https://developer.android.com/google/play/requirements/target-sdk)):
**desde 31/08/2026, apps novos e atualizações no Google Play precisam ter `targetSdk` 36 (Android 16) ou maior**
(prorrogação possível até 01/11/2026 pelo Play Console). O preset **Android** do projeto já usa **min SDK 26 / target SDK 36**.
Confira de novo no site antes de publicar: as regras mudam.

## 1. Instalar as ferramentas (uma vez) — PRECISA MARCO

Siga `docs/SETUP.md`, passo 5 (Android Studio + SDK Platform 36, Build-Tools, Command-line Tools, NDK; JDK 17 Temurin).
No Godot: *Editor → Configurações do Editor → Export → Android*: caminho do JDK e do Android SDK.
Modelos de exportação do Godot 4.7.2: já instalados neste PC (`%APPDATA%\Godot\export_templates\4.7.2.stable`).

## 2. Chave de envio (upload key) da Google Play (T-561)

Com a **assinatura de apps do Google Play** (padrão para app novo), o Google guarda a chave que assina o app no celular
e você assina o AAB com a sua **chave de envio**. Perder a chave de envio tem conserto (pedido de troca na Play Console),
mas dá trabalho: faça cópia em dois lugares (pendrive e nuvem privada). **Nunca** no Git (`.gitignore` bloqueia
`*.jks`, `*.keystore`, `*.p12`, `*.pepk`).

- Criar (uma vez, numa janela do PowerShell sua): `powershell -ExecutionPolicy Bypass -File tools\create_upload_key.ps1`
  → `D:\DEV\chaves-chrome-dynasty\chrome-dynasty-upload.jks`, PKCS12, apelido `chromedynasty`.
- A senha nunca vai para arquivo nem para o chat.

## 3. Gerar o AAB da DEMO assinado (Google Play, T-561)

Preset **"Android Demo AAB"** = o "Android Demo" (tag `demo`, `com.gdm.chromedynasty`, arm64, Min SDK 26 / Target SDK 36,
mesmos filtros: sem `tests/` e `tools_dev/`, scripts compilados) com **Export Format = AAB**. O teste
`-- --only=demo_edition_t519` confere que os dois só diferem no formato.

```powershell
powershell -ExecutionPolicy Bypass -File D:\DEV\dekotora-legends\dekotora-legends\tools\export_aab_play.ps1 [-VersionCode N]
```

- Pede a senha sem mostrar; põe `GODOT_ANDROID_KEYSTORE_RELEASE_PATH/USER/PASSWORD` **só no processo** e apaga no fim;
  confere a senha com o `keytool` antes de começar (senha errada = para em segundos, código 2).
- Chama `tools/export_aab_play.sh`: cópia limpa do commit (`D:/DEV/tmp_claude/aab_<commit>_<hora>`), `client_config.json`,
  `--export-release "Android Demo AAB"`, Gradle sem daemon. Saída `builds/play/chrome-dynasty-demo-v<code>-<commit>.aab`
  + relatório `.txt` (de `tools/check_aab.sh`: módulos, estimativa de download, manifesto, plugin, arquivos, assinatura).
- **Version code:** cada envio à Play precisa de um número maior que o anterior. `-VersionCode N` muda só na cópia;
  depois de enviar, suba `version/code` nos presets Android no Git.
- Nunca rode o export com `--verbose`: o modo verboso imprime o comando do Gradle, que leva a senha.
- O Godot 4.7.2 põe os arquivos do jogo num **asset pack install-time** (`assetPackInstallTime`) dentro do AAB; o
  módulo base fica só com o motor e o Java. Limites da Play (conferidos em 2026-12-01,
  [ajuda](https://support.google.com/googleplay/android-developer/answer/9859372)): base 500 MB, cada asset pack 1,5 GB,
  total install-time 4 GB, sempre em tamanho de download comprimido. Medição em `docs/DECISOES.md` (T-561).

APK de teste (debug) continua com `tools/export_apk_clean.sh`.

## 4. Windows

```powershell
godot --headless --path game --export-release "Windows" ../builds/dekotora.exe
```
Gera um `.exe` único (pacote embutido). Opcional: assinar o `.exe` com um certificado de código para tirar o aviso do SmartScreen.

## 5. Requisitos da Play Store a conferir (no dia)

- Conta de desenvolvedor Google Play (taxa única) e, conforme as regras do momento, verificação de identidade.
- **Política de privacidade** com URL pública (`docs/legal/pt/privacidade.md` serve de base).
- Questionário de **classificação de conteúdo** e de **segurança de dados** (o jogo guarda um código de jogador e o
  progresso no servidor; sem anúncios nem compras no app).
- Ícone 512×512, imagem de destaque 1024×500, capturas de tela: prontos em `docs/store/`.
- Testes fechados exigidos para contas pessoais novas (verifique o número de testadores/dias atual na Play Console).
- Binários arm64-v8a (o preset já exporta só arm64) e compatibilidade com páginas de memória de 16 KB: confirme na
  versão do Godot usada (4.7.x) nas notas da versão antes de enviar.

## 6. itch.io (mais simples para amigos)

1. Crie a página em itch.io → *Create new project* → tipo **Downloadable**.
2. Envie `dekotora.exe` (Windows) e o `.apk` (Android). Marque *Visibility: Restricted/Draft* até estar pronto.
3. Use os textos de `docs/LOJA.md`.

## APK de teste (feito em 2026-10-18, T-140)

Ferramentas instaladas SEM administrador em `D:\DEV\android-tools\` (JDK 17 Temurin 17.0.20.1, SHA-256 conferido;
Android command-line tools 23.0; SDK Platform 36, Build-Tools 36.0.0, Platform-Tools 37.0.1; licenças aceitas pelo Marco).
O Godot aponta para elas em `%APPDATA%\Godot\editor_settings-4.7.tres` (backup `.bak_2026-10-18` ao lado).
O comando novo do SDK é `android.exe sdk install "pacote;versao"` (o `sdkmanager.bat` quebra nomes com `;`).

- **Chave:** a APK de teste usa a chave de debug (`%APPDATA%\Godot\keystores\debug.keystore`). Para a loja use a chave de release (seção 2).
- **Config do projeto:** `rendering/textures/vram_compression/import_etc2_astc=true` (obrigatório no Android; reimporta texturas em ETC2/ASTC).
- **Gradle LIGADO desde a T-457** (antes era desligado e o "Min SDK"/"Target SDK" eram esvaziados numa cópia). Agora o APK sai com
  Min SDK 26 e Target SDK 36 de verdade e o pacote é **`com.gdm.chromedynasty`** (antes `com.marco.kaidobakuso`: é OUTRO app no celular).
  Cache do Gradle em `D:/DEV/android-tools/gradle-home` (`GRADLE_USER_HOME`; o C: está quase cheio). A 1ª exportação baixou o
  Gradle 8.11.1, o plugin do Android e o Build-Tools 36.1.0 (instalado sozinho no SDK).
- **APK de teste:** `APK_OUT=builds/<nome>.apk bash tools/export_apk_clean.sh` (cópia limpa do commit, modelo Gradle instalado na cópia,
  confere assinatura, pacote, SDK e o plugin dentro do APK).
- **Gerar:** `godot --headless --path game --export-debug "Android" ../builds/kaido-bakuso-debug.apk` (84 MB na T-140; 105 MB em 2026-10-19 com graneleira, kit de beira de estrada e sons novos; `builds/` é ignorado pelo Git).
- **Instalar no celular:** (1) copie o APK para o celular (cabo, nuvem) e abra, permitindo "instalar apps desconhecidos"; ou (2) com cabo e
  "Depuração USB" ligada: `D:\DEV\android-tools\sdk\platform-tools\adb.exe install -r builds\kaido-bakuso-debug.apk`.
- **Pendente:** testar no celular de verdade (FPS e temperatura nos 3 presets de qualidade: T-097); AAB de loja com Gradle + chave de release.

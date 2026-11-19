# Medir o desempenho no celular (V8, T-289)

Roteiro curto para o Marco. Leva uns 30 minutos. Você precisa do celular Android com o cabo USB e do PC.

## 1. Instalar o APK de teste

1. No celular: **Configurações > Sobre o telefone**, toque 7 vezes em **Número da versão** (libera as "Opções do
   desenvolvedor"). Depois **Configurações > Sistema > Opções do desenvolvedor > Depuração USB**: ligar.
2. Ligue o cabo no PC. No celular aparece "Permitir depuração USB?": marque "Sempre permitir" e toque **Permitir**.
3. No PC, abra o Git Bash na pasta do projeto e confira se o celular aparece:
   ```
   /d/DEV/android-tools/sdk/platform-tools/adb.exe devices
   ```
   Tem que aparecer uma linha com um código e a palavra `device` (se aparecer `unauthorized`, olhe o celular e aceite).
4. Instale (o `-r` mantém o seu progresso se o jogo já estava instalado):
   ```
   /d/DEV/android-tools/sdk/platform-tools/adb.exe install -r builds/chrome-dynasty-teste-2026-11-18-t460.apk
   ```
   Deve terminar com `Success`. (Sem cabo: copie o `.apk` para o celular e abra pelo gerenciador de arquivos.)

## 2. Ligar o medidor

No jogo: **OPÇÕES > Avançado > Medidor de desempenho (teste)**: ligar. (Só aparece no APK de teste.)
Para correr em qualquer trecho, ligue também **Modo de teste** na mesma tela.

Durante a corrida aparece uma linha amarela no alto: FPS, tempo do quadro, pior quadro, memória, trecho, modo gráfico.
Quando a corrida acaba (ou você sai dela pela pausa), o jogo grava o relatório e o **copia** para a área de
transferência do celular.

## 3. O que correr

**Log do celular (T-460):** antes da 1ª corrida, com o cabo ligado, deixe o log gravando num terminal do PC
(só no APK de teste T-460; deixe rodando até o fim das corridas):
```
D:\DEV\android-tools\sdk\platform-tools\adb.exe logcat -s godot > builds\logcat_t460.txt
```
No Git Bash (barras normais): `/d/DEV/android-tools/sdk/platform-tools/adb.exe logcat -s godot > builds/logcat_t460.txt`.
Para parar, aperte Ctrl+C e mande o arquivo `builds/logcat_t460.txt`.

Faça as 6 corridas abaixo, sempre até o fim (cada uma leva 2–4 minutos). Antes de cada uma, troque o modo em
**OPÇÕES > Gráficos > Qualidade gráfica**.

| # | Trecho (MERCADO DE FRETES ou CONTINUAR) | Qualidade gráfica |
| --- | --- | --- |
| 1 | Trecho 1 · Rodovia costeira | Média (a que o celular usa sozinho) |
| 2 | Trecho 2 · Viaduto urbano (o mais pesado: prédios) | Média |
| 3 | Trecho 3 · Montanha (chefe) | Média |
| 4 | Trecho 2 · Viaduto urbano | Baixa |
| 5 | Trecho 2 · Viaduto urbano | Alta |
| 6 | Trecho 3 · Montanha, com "Vida do cenário" ligada (OPÇÕES > Gráficos) | Média |

Dicas: deixe o celular com bateria acima de 50% e fora da capa (esquentar muda o resultado); não use outros apps.
Na corrida, dirija normal (não precisa ganhar). Anote também se sentiu travadinhas e em que parte.

## 4. Me mandar o resultado

O jeito mais fácil: depois de **cada** corrida, abra o WhatsApp (ou e-mail) e **cole** (segurar no campo de texto >
Colar). Ou, no fim, em **OPÇÕES > Avançado > Copiar relatórios de desempenho** e cole tudo de uma vez.

Pelo PC (com o cabo), os arquivos saem assim:
```
/d/DEV/android-tools/sdk/platform-tools/adb.exe shell run-as com.gdm.chromedynasty cat files/perf/resumo.txt > builds/perf_resumo.txt
/d/DEV/android-tools/sdk/platform-tools/adb.exe shell run-as com.gdm.chromedynasty ls files/perf
```
(cada corrida tem um `perf_<data>_<trecho>_<modo>.txt`; troque `resumo.txt` pelo nome para puxar um). O registro ao vivo
também sai no `adb logcat -s godot` (linhas `PERF_T289`).

Mande também: o modelo do celular (o relatório já traz, mas confirme) e o que você sentiu.

## O que o relatório tem

Por fase (corrida e abertura do duelo; os 2 primeiros segundos de cada fase ficam de fora porque são carregamento):
FPS médio, FPS do pior segundo, "1% pior" (a média dos quadros mais lentos: mostra as travadinhas), tempo de quadro médio,
mediana, 95%, 99% e o pior, quantos quadros passaram de 33 ms e de 50 ms, memória RAM e de vídeo (média e pico),
chamadas de desenho e triângulos. No cabeçalho: aparelho, Android, CPU, GPU, tela, trecho, hora, modo gráfico e opções.

Ainda não há meta de FPS decidida para o celular (a apresentação foi feita para até 60 FPS, `docs/ARQUITETURA.md`).
Com os números você decide: referência comum em jogos de celular é 30 FPS estáveis, "1% pior" acima de 20 e quase
nenhum quadro acima de 50 ms.

## O que pode dar errado

- `adb devices` vazio: troque o cabo (alguns só carregam) ou a porta USB; confira a Depuração USB.
- `INSTALL_FAILED_UPDATE_INCOMPATIBLE`: o jogo instalado veio de outra chave. Desinstale o antigo no celular (perde o
  progresso desse aparelho) e instale de novo.
- Sem a opção "Medidor de desempenho": você está com um APK de loja/release; use o `builds/chrome-dynasty-teste-2026-11-18-t460.apk`.

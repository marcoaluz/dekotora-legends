# T-561: cria a CHAVE DE ENVIO (upload key) da Google Play. Rode numa janela do PowerShell SUA (nao pelo chat):
#   powershell -ExecutionPolicy Bypass -File D:\DEV\dekotora-legends\dekotora-legends\tools\create_upload_key.ps1
# A senha e digitada direto no keytool (Java); este script nao a le, nao grava e nao mostra.
$ErrorActionPreference = 'Stop'
$dir = 'D:\DEV\chaves-chrome-dynasty'                     # FORA do projeto: nunca vai para o Git
$store = Join-Path $dir 'chrome-dynasty-upload.jks'
$keytool = Get-ChildItem 'D:\DEV\android-tools\jdk\*\bin\keytool.exe' | Select-Object -First 1

if (-not $keytool) { Write-Host 'ERRO: keytool nao encontrado em D:\DEV\android-tools\jdk' -ForegroundColor Red; exit 1 }
if (Test-Path $store) {
    Write-Host "A chave JA EXISTE: $store" -ForegroundColor Yellow
    Write-Host 'Nada foi alterado. Nao apague nem crie outra por cima.'
    exit 0
}
New-Item -ItemType Directory -Force $dir | Out-Null

Write-Host ''
Write-Host 'Crie uma SENHA com 12 caracteres ou mais (use so letras sem acento, numeros e simbolos).' -ForegroundColor Cyan
Write-Host 'Ela sera pedida duas vezes. Ao digitar, e normal nada aparecer na tela.'
Write-Host 'Anote a senha ANTES: sem ela a chave nao serve.' -ForegroundColor Cyan
Write-Host ''

& $keytool.FullName -genkeypair -keystore $store -storetype PKCS12 -alias chromedynasty -keyalg RSA -keysize 2048 -validity 10000 -dname 'CN=GameDev.M, O=GameDev.M, C=BR'

if ($LASTEXITCODE -ne 0 -or -not (Test-Path $store)) {
    Write-Host 'A chave NAO foi criada. Rode de novo.' -ForegroundColor Red
    exit 1
}
Write-Host ''
Write-Host "PRONTO: $store" -ForegroundColor Green
Write-Host 'Apelido da chave (alias): chromedynasty'
Write-Host 'Agora: copie o arquivo para DOIS lugares seguros (ex.: pendrive e uma nuvem privada)'
Write-Host 'e guarde a senha num gerenciador de senhas. Nunca envie o arquivo nem a senha no chat.'
explorer.exe $dir

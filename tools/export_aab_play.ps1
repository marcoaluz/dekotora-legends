# T-561: gera o AAB da DEMO para a Google Play, assinado com a CHAVE DE ENVIO. Rode numa janela do PowerShell SUA
# (nao pelo chat), na pasta que quiser:
#   powershell -ExecutionPolicy Bypass -File D:\DEV\dekotora-legends\dekotora-legends\tools\export_aab_play.ps1
# Opcional: -VersionCode 2   (cada envio para a Play precisa de um numero MAIOR que o anterior; o 1o envio pode ser 1)
# A senha e pedida sem aparecer na tela, fica so na memoria deste processo (variaveis de ambiente que o Godot le) e e
# apagada no fim. Nada e gravado em arquivo. Feche o Godot antes se o PC estiver com pouca memoria.
param(
    [int]$VersionCode = 0,
    [string]$Keystore = 'D:\DEV\chaves-chrome-dynasty\chrome-dynasty-upload.jks',
    [string]$Alias = 'chromedynasty',
    [string]$Out = ''          # vazio = builds\play\chrome-dynasty-demo-v<code>-<commit>.aab
)
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$names = 'GODOT_ANDROID_KEYSTORE_RELEASE_PATH', 'GODOT_ANDROID_KEYSTORE_RELEASE_USER', 'GODOT_ANDROID_KEYSTORE_RELEASE_PASSWORD'

if (-not (Test-Path $Keystore)) {
    Write-Host "A chave de envio NAO existe: $Keystore" -ForegroundColor Red
    Write-Host 'Crie primeiro com: powershell -ExecutionPolicy Bypass -File tools\create_upload_key.ps1'
    exit 1
}
$bash = @('D:\Git\bin\bash.exe', 'C:\Program Files\Git\bin\bash.exe') | Where-Object { Test-Path $_ } | Select-Object -First 1
if (-not $bash) {
    $git = Get-Command git -ErrorAction SilentlyContinue
    if ($git) { $bash = Join-Path (Split-Path (Split-Path (Split-Path $git.Source))) 'bin\bash.exe' }
}
if (-not $bash -or -not (Test-Path $bash)) { Write-Host 'ERRO: Git Bash nao encontrado' -ForegroundColor Red; exit 1 }

Write-Host ''
Write-Host 'Gerar o AAB da DEMO para a Google Play (teste fechado)' -ForegroundColor Cyan
Write-Host "Chave: $Keystore  (apelido $Alias)"
Write-Host 'Digite a senha da chave. E normal nada aparecer na tela.'
$sec = Read-Host -AsSecureString 'Senha'
$code = 1
$bstr = [Runtime.InteropServices.Marshal]::SecureStringToBSTR($sec)
try {
    $env:GODOT_ANDROID_KEYSTORE_RELEASE_PATH = ($Keystore -replace '\\', '/')
    $env:GODOT_ANDROID_KEYSTORE_RELEASE_USER = $Alias
    $env:GODOT_ANDROID_KEYSTORE_RELEASE_PASSWORD = [Runtime.InteropServices.Marshal]::PtrToStringBSTR($bstr)
    if ($VersionCode -gt 0) { $env:AAB_VERSION_CODE = "$VersionCode" } else { Remove-Item Env:AAB_VERSION_CODE -ErrorAction SilentlyContinue }
    if ($Out -ne '') { $env:AAB_OUT = ($Out -replace '\\', '/') } else { Remove-Item Env:AAB_OUT -ErrorAction SilentlyContinue }
    & $bash (Join-Path $root 'tools\export_aab_play.sh')
    $code = $LASTEXITCODE
}
finally {
    [Runtime.InteropServices.Marshal]::ZeroFreeBSTR($bstr)
    foreach ($n in $names + 'AAB_VERSION_CODE', 'AAB_OUT') { Remove-Item "Env:$n" -ErrorAction SilentlyContinue }
    $sec.Dispose()
}
Write-Host ''
if ($code -eq 0) {
    Write-Host 'PRONTO. Envie o arquivo .aab de builds\play para o Teste fechado na Play Console.' -ForegroundColor Green
    Write-Host 'O relatorio .txt ao lado do AAB mostra tamanho, versao e conferencias.'
    explorer.exe (Join-Path $root 'builds\play')
} elseif ($code -eq 3) {
    Write-Host "AAB RECUSADO: os dados do jogo dentro dele sairam diferentes do projeto (T-565). NAO envie; mande o texto acima no chat." -ForegroundColor Red
} elseif ($code -eq 2) {
    Write-Host 'Senha errada (ou apelido errado). Nada foi gerado. Rode de novo.' -ForegroundColor Red
} else {
    Write-Host "Deu erro (codigo $code). Copie o texto acima e mande no chat (a senha nunca aparece nele)." -ForegroundColor Red
}
exit $code

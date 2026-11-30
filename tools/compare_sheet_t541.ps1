# T-541/T-546: folha comparativa (tela do inicio ao lado de cada tela nova, PC 16:9 e celular 20:9).
# Uso (raiz do projeto): powershell -ExecutionPolicy Bypass -File tools\compare_sheet_t541.ps1
param([string]$Dir = "docs\capturas_t541")
Add-Type -AssemblyName System.Drawing
$root = (Resolve-Path $Dir).Path
$h = 270; $wPc = 480; $wCel = 600; $gap = 10; $cap = 28; $sep = 30
$screens = @(
	@("0a_titulo", "Referencia: titulo"),
	@("1_luzes", "Aviso de luzes"),
	@("2_idade", "Idade"),
	@("3_regras_adulto", "Regras: adulto"),
	@("4_regras_menor", "Regras: 13 a 17"),
	@("5_bloqueio", "Menor de 13"),
	@("6_responsavel", "Autorizacao do responsavel"),
	@("7_pin", "PIN"),
	@("8_painel", "Painel do responsavel"),
	@("8b_lobby", "Online fechado"),
	@("9_opcoes_conta", "Opcoes > Conta")
)
$width = 2 * $wPc + 2 * $wCel + 3 * $gap + $sep + 2 * $gap
$height = $screens.Count * ($h + $cap + $gap) + $gap
$bmp = New-Object System.Drawing.Bitmap($width, $height)
$g = [System.Drawing.Graphics]::FromImage($bmp)
$g.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
$g.Clear([System.Drawing.Color]::FromArgb(24, 24, 28))
$font = New-Object System.Drawing.Font("Segoe UI", 13, [System.Drawing.FontStyle]::Bold)
$gold = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(240, 200, 90))
$white = [System.Drawing.Brushes]::White

function Add-Shot([string]$name, [int]$x, [int]$y, [int]$w, [string]$label, $brush) {
	$g.DrawString($label, $font, $brush, [single]$x, [single]($y + 2))
	$path = Join-Path $root "$name.png"
	if (-not (Test-Path $path)) { throw "falta a captura $path" }
	$img = [System.Drawing.Image]::FromFile($path)
	$g.DrawImage($img, $x, $y + $cap, $w, $h)
	$img.Dispose()
}

$y = $gap
foreach ($s in $screens) {
	$id = $s[0]; $title = $s[1]
	$x = $gap
	Add-Shot "0b_entrada_960x540_pt" $x $y $wPc "INICIO (PC)" $gold; $x += $wPc + $gap
	Add-Shot "${id}_960x540_pt" $x $y $wPc "$title (PC)" $white; $x += $wPc + $sep
	Add-Shot "0b_entrada_1200x540_pt" $x $y $wCel "INICIO (celular)" $gold; $x += $wCel + $gap
	Add-Shot "${id}_1200x540_pt" $x $y $wCel "$title (celular)" $white
	$y += $h + $cap + $gap
}
$out = Join-Path $root "comparativo_t541.png"
$bmp.Save($out, [System.Drawing.Imaging.ImageFormat]::Png)
$g.Dispose(); $bmp.Dispose()
"folha: $out (${width}x${height})"

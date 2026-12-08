# T-630: folha comparativa do tutorial guiado: a tela do inicio (cadastro) ao lado de cada caixa do Oyassan, PC 16:9 e
# celular 20:9. Antes: bash tools/capture_t630.sh docs/capturas_t630
# Uso (raiz do projeto): powershell -ExecutionPolicy Bypass -File tools\compare_sheet_t630.ps1
param([string]$Dir = "docs\capturas_t630")
Add-Type -AssemblyName System.Drawing
$root = (Resolve-Path $Dir).Path
$h = 270; $wPc = 480; $wCel = 600; $gap = 10; $cap = 28; $sep = 30
$screens = @(
	@("inicio_titulo", "Referencia: titulo"),
	@("corrida_0", "Corrida: acelerar e frear"),
	@("corrida_2", "Corrida: vacuo e passagem"),
	@("corrida_3", "Corrida: dano"),
	@("resultado_0", "Resultado: frete e Fama"),
	@("garagem_1", "Garagem: decoracao"),
	@("garagem_3", "Garagem: aponta a MECANICA"),
	@("mecanica_0", "Mecanica: motor"),
	@("mecanica_3", "Mecanica: reparo"),
	@("modos_1", "Menu: Fretes")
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
	if (-not (Test-Path $path)) { $g.DrawString("(falta $name)", $font, $white, [single]$x, [single]($y + $cap + 40)); return }
	$img = [System.Drawing.Image]::FromFile($path)
	$g.DrawImage($img, $x, $y + $cap, $w, $h)
	$img.Dispose()
}

$y = $gap
foreach ($s in $screens) {
	$id = $s[0]; $title = $s[1]
	$x = $gap
	Add-Shot "inicio_cadastro_pc" $x $y $wPc "INICIO: cadastro (PC)" $gold; $x += $wPc + $gap
	Add-Shot "${id}_pc" $x $y $wPc "$title (PC)" $white; $x += $wPc + $sep
	Add-Shot "inicio_cadastro_cel" $x $y $wCel "INICIO: cadastro (celular)" $gold; $x += $wCel + $gap
	Add-Shot "${id}_cel" $x $y $wCel "$title (celular)" $white
	$y += $h + $cap + $gap
}
$out = Join-Path $root "comparativo_t630.png"
$bmp.Save($out, [System.Drawing.Imaging.ImageFormat]::Png)
$g.Dispose(); $bmp.Dispose()
"folha: $out (${width}x${height})"

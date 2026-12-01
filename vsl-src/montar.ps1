# Monta a VSL final (../vsl.mp4) a partir dos clipes gravados, da narração (audio/bN.mp3) e das legendas.
# Sem narração, usa as durações estimadas do vsl.json e gera uma prévia só com legendas.
$ErrorActionPreference = 'Stop'
Set-Location $PSScriptRoot
$inv = [Globalization.CultureInfo]::InvariantCulture
function F($x) { ([double]$x).ToString('0.000', $inv) }
function Dur($arq) { [double]::Parse((& ffprobe -v error -show_entries format=duration -of csv=p=0 $arq).Trim(), $inv) }

$cfg = Get-Content vsl.json -Raw -Encoding UTF8 | ConvertFrom-Json
$tmp = Join-Path $PSScriptRoot 'tmp'; New-Item -ItemType Directory -Force $tmp | Out-Null
$temVoz = Test-Path 'audio\b1.mp3'

# 1) duração de cada bloco
$blocos = @(); $t = 0.0; $posClip = @{}
for ($i = 0; $i -lt $cfg.blocos.Count; $i++) {
  $b = $cfg.blocos[$i]
  $aud = "audio\b$($i + 1).mp3"
  $d = if ($temVoz) { (Dur $aud) + 0.35 } else { [double]$b.est }
  $de = if ($b.de -eq 'continua') { $posClip[$b.clip] } else { [double]$b.de }
  $posClip[$b.clip] = $de + $d
  $blocos += [pscustomobject]@{ i = $i; b = $b; ini = $t; dur = $d; de = $de; aud = $aud }
  $t += $d
}

# 2) vídeo de cada bloco (congela o último quadro se o clipe acabar antes)
$lista = New-Object Text.StringBuilder
foreach ($x in $blocos) {
  $seg = Join-Path $tmp ("seg{0}.mp4" -f $x.i)
  & ffmpeg -y -hide_banner -loglevel error -ss (F $x.de) -i ("clips\{0}.mp4" -f $x.b.clip) `
    -vf ("tpad=stop_mode=clone:stop_duration={0},trim=duration={0},setpts=PTS-STARTPTS,fps=30,format=yuv420p" -f (F $x.dur)) `
    -an -c:v libx264 -crf 16 -preset fast $seg
  [void]$lista.AppendLine("file '$($seg -replace '\\','/')'")
}
[IO.File]::WriteAllText("$tmp\lista.txt", $lista.ToString())
& ffmpeg -y -hide_banner -loglevel error -f concat -safe 0 -i "$tmp\lista.txt" -c copy "$tmp\video.mp4"

# 3) áudio: narração de cada bloco completada com silêncio até o fim do bloco
if ($temVoz) {
  $ins = @(); $fc = ''
  foreach ($x in $blocos) { $ins += @('-i', $x.aud); $fc += "[$($x.i):a]aresample=44100,apad,atrim=0:$(F $x.dur)[a$($x.i)];" }
  $fc += (($blocos | ForEach-Object { "[a$($_.i)]" }) -join '') + "concat=n=$($blocos.Count):v=0:a=1,loudnorm=I=-16:TP=-1.5[out]"
  & ffmpeg -y -hide_banner -loglevel error @ins -filter_complex $fc -map '[out]' -ar 44100 "$tmp\narracao.wav"
}

# 4) legendas em pedaços curtos, com destaque em amarelo
function Tempo($s) { $s = [Math]::Max(0, $s); '{0}:{1:00}:{2:00}.{3:00}' -f [int][Math]::Floor($s / 3600), [int][Math]::Floor(($s % 3600) / 60), [int][Math]::Floor($s % 60), [int][Math]::Floor(($s * 100) % 100) }
$ass = New-Object Text.StringBuilder
[void]$ass.AppendLine(@"
[Script Info]
ScriptType: v4.00+
PlayResX: 1080
PlayResY: 1920
WrapStyle: 0

[V4+ Styles]
Format: Name, Fontname, Fontsize, PrimaryColour, SecondaryColour, OutlineColour, BackColour, Bold, Italic, Underline, StrikeOut, ScaleX, ScaleY, Spacing, Angle, BorderStyle, Outline, Shadow, Alignment, MarginL, MarginR, MarginV, Encoding
Style: Cima,Arial Black,96,&H00FFFFFF,&H00FFFFFF,&H00000000,&H64000000,0,0,0,0,100,100,0,0,1,9,3,8,70,70,440,1
Style: Baixo,Arial Black,96,&H00FFFFFF,&H00FFFFFF,&H00000000,&H64000000,0,0,0,0,100,100,0,0,1,9,3,2,70,70,250,1

[Events]
Format: Layer, Start, End, Style, Name, MarginL, MarginR, MarginV, Effect, Text
"@)
foreach ($x in $blocos) {
  $txt = $x.b.legenda
  # faixas de destaque
  $marcas = New-Object bool[] ($txt.Length)
  foreach ($d in $x.b.destaque) { $p = $txt.IndexOf($d, [StringComparison]::OrdinalIgnoreCase); if ($p -ge 0) { for ($c = $p; $c -lt $p + $d.Length; $c++) { $marcas[$c] = $true } } }
  # palavras com posição
  $palavras = [regex]::Matches($txt, '\S+') | ForEach-Object { [pscustomobject]@{ w = $_.Value; hl = $marcas[$_.Index] } }
  # agrupa em pedaços de até 3 palavras / 20 letras, quebrando na pontuação
  $pedacos = @(); $cur = @()
  foreach ($p in $palavras) {
    $cur += $p
    $len = (($cur | ForEach-Object { $_.w }) -join ' ').Length
    if ($cur.Count -ge 3 -or $len -ge 20 -or $p.w -match '[\.\?\!:,…]$') { $pedacos += ,@($cur); $cur = @() }
  }
  if ($cur.Count) { $pedacos += ,@($cur) }
  $totalLetras = ($pedacos | ForEach-Object { (($_ | ForEach-Object { $_.w }) -join ' ').Length + 4 } | Measure-Object -Sum).Sum
  $t0 = $x.ini + 0.08; $util = $x.dur - 0.3
  $estilo = if ($x.b.embaixo) { 'Baixo' } else { 'Cima' }
  foreach ($pd in $pedacos) {
    $l = (($pd | ForEach-Object { $_.w }) -join ' ').Length + 4
    $t1 = $t0 + $util * $l / $totalLetras
    $txtAss = ($pd | ForEach-Object { if ($_.hl) { '{\c&H4AD5FF&}' + $_.w + '{\c&HFFFFFF&}' } else { $_.w } }) -join ' '
    [void]$ass.AppendLine("Dialogue: 0,$(Tempo $t0),$(Tempo $t1),$estilo,,0,0,0,,{\fscx82\fscy82\t(0,110,\fscx100\fscy100)}$txtAss")
    $t0 = $t1
  }
}
[IO.File]::WriteAllText("$PSScriptRoot\legendas.ass", $ass.ToString(), (New-Object Text.UTF8Encoding($false)))

# 5) final
$saida = Join-Path (Split-Path $PSScriptRoot) $(if ($temVoz) { 'vsl.mp4' } else { 'vsl-previa.mp4' })
$args_ = @('-y', '-hide_banner', '-loglevel', 'error', '-i', "$tmp\video.mp4")
if ($temVoz) { $args_ += @('-i', "$tmp\narracao.wav") }
$args_ += @('-vf', 'scale=720:1280:flags=lanczos,subtitles=legendas.ass:fontsdir=fonts', '-c:v', 'libx264', '-crf', '24', '-preset', 'slow', '-profile:v', 'high', '-pix_fmt', 'yuv420p', '-movflags', '+faststart')
if ($temVoz) { $args_ += @('-c:a', 'aac', '-b:a', '128k', '-shortest') }
$args_ += $saida
& ffmpeg @args_
& ffmpeg -y -hide_banner -loglevel error -ss (F ($blocos[3].ini + 1.5)) -i "$tmp\video.mp4" -frames:v 1 -vf scale=540:-1 -q:v 4 (Join-Path (Split-Path $PSScriptRoot) 'vsl-poster.jpg')
Write-Host ("Pronto: {0} ({1:N1} s, {2:N1} MB){3}" -f $saida, $t, ((Get-Item $saida).Length / 1MB), $(if ($temVoz) { '' } else { ' — prévia sem narração' }))


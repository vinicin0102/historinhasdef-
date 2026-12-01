# Grava uma página em vídeo 1080x1920 usando o Edge sem janela (DevTools screencast) e o ffmpeg.
# Uso: powershell -File gravar.ps1 -Url "http://localhost:5173/app/?lista=cc&demo" -Passos passos-app.json -Saida app.mp4
# Passos: lista de { js, espera (ms), log, pre }. Os passos com "pre": true rodam antes de a gravação começar.
param(
  [Parameter(Mandatory)][string]$Url,
  [Parameter(Mandatory)][string]$Passos,
  [Parameter(Mandatory)][string]$Saida,
  [int]$Porta = 9333
)
$ErrorActionPreference = 'Stop'
$edge = "${env:ProgramFiles(x86)}\Microsoft\Edge\Application\msedge.exe"
$work = Join-Path $env:TEMP ("gravacao_" + [guid]::NewGuid().ToString('N').Substring(0,8))
$frames = Join-Path $work 'frames'
New-Item -ItemType Directory -Force $frames | Out-Null
$todos = Get-Content $Passos -Raw -Encoding UTF8 | ConvertFrom-Json

$proc = Start-Process $edge -PassThru -ArgumentList @(
  '--headless=new', "--remote-debugging-port=$Porta", "--user-data-dir=$work\perfil",
  '--autoplay-policy=no-user-gesture-required', '--mute-audio', '--hide-scrollbars',
  '--window-size=405,720', '--no-first-run', '--no-default-browser-check', 'about:blank')

try {
  $alvo = $null
  for ($i = 0; $i -lt 50 -and -not $alvo; $i++) {
    Start-Sleep -Milliseconds 200
    try { $alvo = (Invoke-RestMethod "http://127.0.0.1:$Porta/json") | Where-Object type -eq 'page' | Select-Object -First 1 } catch {}
  }
  if (-not $alvo) { throw 'O Edge não abriu a porta de depuração.' }

  $ws = New-Object System.Net.WebSockets.ClientWebSocket
  $ws.Options.KeepAliveInterval = [TimeSpan]::FromSeconds(30)
  $ws.ConnectAsync([Uri]$alvo.webSocketDebuggerUrl, [Threading.CancellationToken]::None).Wait()

  $script:id = 0; $script:pend = $null; $script:n = 0; $script:lista = New-Object System.Collections.Generic.List[object]
  $buf = New-Object byte[] 1048576

  function Enviar($metodo, $params) {
    $script:id++
    $json = @{ id = $script:id; method = $metodo; params = $(if ($params) { $params } else { @{} }) } | ConvertTo-Json -Depth 10 -Compress
    $b = [Text.Encoding]::UTF8.GetBytes($json)
    $ws.SendAsync((New-Object ArraySegment[byte] (,$b)), 'Text', $true, [Threading.CancellationToken]::None).Wait()
    return $script:id
  }
  function Receber([int]$ms) {
    # devolve uma mensagem ou $null se o tempo acabar
    $ms_ = New-Object IO.MemoryStream
    while ($true) {
      if (-not $script:pend) { $script:pend = $ws.ReceiveAsync((New-Object ArraySegment[byte] (,$buf)), [Threading.CancellationToken]::None) }
      if (-not $script:pend.Wait($ms)) { if ($ms_.Length -eq 0) { return $null } else { continue } }
      $r = $script:pend.Result; $script:pend = $null
      $ms_.Write($buf, 0, $r.Count)
      if ($r.EndOfMessage) { break }
    }
    return ([Text.Encoding]::UTF8.GetString($ms_.ToArray()) | ConvertFrom-Json)
  }
  function Tratar($m) {
    if ($m.method -eq 'Page.screencastFrame') {
      $script:n++
      $f = Join-Path $frames ('f{0:D6}.jpg' -f $script:n)
      [IO.File]::WriteAllBytes($f, [Convert]::FromBase64String($m.params.data))
      $script:lista.Add([pscustomobject]@{ f = $f; t = [double]$m.params.metadata.timestamp })
      [void](Enviar 'Page.screencastFrameAck' @{ sessionId = $m.params.sessionId })
    }
  }
  function Comando($metodo, $params) {
    $meu = Enviar $metodo $params
    while ($true) { $m = Receber 30000; if (-not $m) { throw "Sem resposta para $metodo" }; if ($m.id -eq $meu) { return $m }; Tratar $m }
  }
  function Bombear([int]$ms) {
    $fim = (Get-Date).AddMilliseconds($ms)
    while ((Get-Date) -lt $fim) { $resto = [int]($fim - (Get-Date)).TotalMilliseconds; if ($resto -le 0) { break }; $m = Receber ([Math]::Min($resto, 200)); if ($m) { Tratar $m } }
  }
  function JS($expr) { $r = Comando 'Runtime.evaluate' @{ expression = $expr; awaitPromise = $true; returnByValue = $true }; return $r.result.result.value }

  [void](Comando 'Page.enable' $null)
  [void](Comando 'Emulation.setDeviceMetricsOverride' @{ width = 405; height = 720; deviceScaleFactor = 2.6666667; mobile = $false })
  [void](Comando 'Page.navigate' @{ url = $Url })
  Bombear 2500
  for ($i = 0; $i -lt 40 -and (JS 'document.readyState') -ne 'complete'; $i++) { Bombear 250 }
  [void](JS 'document.fonts.ready.then(() => true)')
  foreach ($p in @($todos | Where-Object { $_.pre })) { $v = JS $p.js; Write-Host "[antes] $v" }

  [void](Comando 'Page.startScreencast' @{ format = 'jpeg'; quality = 88; maxWidth = 1080; maxHeight = 1920; everyNthFrame = 1 })
  foreach ($p in @($todos | Where-Object { -not $_.pre })) {
    if ($p.js) {
      $v = JS $p.js
      $t0 = if ($script:lista.Count) { $script:lista[0].t } else { $null }
      $agora = if ($t0) { ((JS 'Date.now()/1000') - $t0) } else { 0 }
      Write-Host ("[{0,6:N2}s] {1}{2}" -f $agora, $p.js.Substring(0, [Math]::Min(40, $p.js.Length)), $(if ($p.log) { " => $v" } else { '' }))
    }
    if ($p.espera) { Bombear ([int]$p.espera) }
  }
  [void](Comando 'Page.stopScreencast' $null)
  Bombear 300
  try { [void](Enviar 'Browser.close' $null) } catch {}
} finally {
  Start-Sleep -Milliseconds 500
  if (-not $proc.HasExited) { Stop-Process -Id $proc.Id -Force -ErrorAction SilentlyContinue }
}

if ($script:lista.Count -lt 2) { throw "Poucos quadros gravados ($($script:lista.Count))." }
# monta o vídeo respeitando o tempo real de cada quadro
$concat = Join-Path $work 'lista.txt'
$sb = New-Object Text.StringBuilder
[void]$sb.AppendLine('ffconcat version 1.0')
for ($i = 0; $i -lt $script:lista.Count; $i++) {
  $d = if ($i -lt $script:lista.Count - 1) { $script:lista[$i+1].t - $script:lista[$i].t } else { 0.1 }
  [void]$sb.AppendLine("file '$($script:lista[$i].f -replace '\\','/')'")
  [void]$sb.AppendLine(('duration {0}' -f ([Math]::Max($d, 0.001)).ToString([Globalization.CultureInfo]::InvariantCulture)))
}
[IO.File]::WriteAllText($concat, $sb.ToString())
$total = $script:lista[$script:lista.Count-1].t - $script:lista[0].t
& ffmpeg -y -hide_banner -loglevel error -f concat -safe 0 -i $concat -vf "scale=1080:1920:force_original_aspect_ratio=decrease,pad=1080:1920:(ow-iw)/2:(oh-ih)/2:color=0x0d0f2b,fps=30,format=yuv420p" -c:v libx264 -crf 19 -preset medium $Saida
Write-Host ("Gravado: {0} quadros, {1:N1} s, {2:N1} quadros/s -> {3}" -f $script:lista.Count, $total, ($script:lista.Count / [Math]::Max($total,0.1)), $Saida)
Remove-Item $work -Recurse -Force -ErrorAction SilentlyContinue

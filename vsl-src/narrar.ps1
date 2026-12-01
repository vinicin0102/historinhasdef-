# Gera a narração de cada bloco do vsl.json com a ElevenLabs.
# Precisa da variável de ambiente ELEVENLABS_API_KEY. Uso: powershell -File narrar.ps1 [-Voz <voice_id>]
param([string]$Voz)
$ErrorActionPreference = 'Stop'
Set-Location $PSScriptRoot
$cfg = Get-Content vsl.json -Raw -Encoding UTF8 | ConvertFrom-Json
if (-not $Voz) { $Voz = $cfg.voz }
# a chave salva pelo salvar-chave.ps1 (variável de usuário) tem prioridade
$k = [Environment]::GetEnvironmentVariable('ELEVENLABS_API_KEY', 'User'); if (-not $k) { $k = $env:ELEVENLABS_API_KEY }
if (-not $k) { throw 'Defina ELEVENLABS_API_KEY.' }
$h = @{ 'xi-api-key' = $k }

$precisa = ($cfg.blocos | ForEach-Object { $_.fala.Length } | Measure-Object -Sum).Sum
$sub = Invoke-RestMethod 'https://api.elevenlabs.io/v1/user/subscription' -Headers $h
$resta = $sub.character_limit - $sub.character_count
if ($resta -lt $precisa) { throw "Créditos insuficientes na ElevenLabs: precisa de $precisa caracteres e restam $resta." }

New-Item -ItemType Directory -Force audio | Out-Null
for ($i = 0; $i -lt $cfg.blocos.Count; $i++) {
  $b = $cfg.blocos[$i]
  $corpo = @{
    text = $b.fala; model_id = $cfg.modelo; language_code = 'pt'
    previous_text = $(if ($i -gt 0) { $cfg.blocos[$i-1].fala } else { $null })
    next_text = $(if ($i -lt $cfg.blocos.Count - 1) { $cfg.blocos[$i+1].fala } else { $null })
    voice_settings = @{ stability = 0.5; similarity_boost = 0.8; style = 0.25; use_speaker_boost = $true }
  } | ConvertTo-Json -Depth 5
  $saida = Join-Path $PSScriptRoot ("audio\b{0}.mp3" -f ($i + 1))
  Invoke-WebRequest -Method Post -Uri "https://api.elevenlabs.io/v1/text-to-speech/$Voz`?output_format=mp3_44100_128" `
    -Headers $h -ContentType 'application/json; charset=utf-8' -Body ([Text.Encoding]::UTF8.GetBytes($corpo)) -OutFile $saida -UseBasicParsing
  Write-Host "Bloco $($i + 1): $saida"
}

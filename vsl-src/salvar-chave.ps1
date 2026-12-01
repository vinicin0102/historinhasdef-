# Salva a chave da ElevenLabs só neste computador (variável de usuário ELEVENLABS_API_KEY).
# A chave não aparece na tela, não vai para o chat e não fica no projeto.
Write-Host ''
Write-Host '=== Chave da ElevenLabs ===' -ForegroundColor Yellow
Write-Host 'Cole a chave abaixo e aperte Enter (ela não aparece enquanto você cola).'
$seg = Read-Host 'Chave' -AsSecureString
$ptr = [Runtime.InteropServices.Marshal]::SecureStringToBSTR($seg)
$chave = [Runtime.InteropServices.Marshal]::PtrToStringBSTR($ptr).Trim()
[Runtime.InteropServices.Marshal]::ZeroFreeBSTR($ptr)
if (-not $chave) { Write-Host 'Nenhuma chave colada. Nada foi alterado.' -ForegroundColor Red; return }

try {
  $s = Invoke-RestMethod 'https://api.elevenlabs.io/v1/user/subscription' -Headers @{ 'xi-api-key' = $chave }
} catch {
  Write-Host 'A ElevenLabs recusou essa chave. Confira se copiou inteira e tente de novo.' -ForegroundColor Red
  return
}
[Environment]::SetEnvironmentVariable('ELEVENLABS_API_KEY', $chave, 'User')
$resta = $s.character_limit - $s.character_count
Write-Host ''
Write-Host "Chave salva. Plano: $($s.tier). Caracteres disponíveis: $resta." -ForegroundColor Green
if ($resta -lt 1000) { Write-Host 'Atenção: a narração precisa de cerca de 900 caracteres.' -ForegroundColor Yellow }
Write-Host 'Pode voltar para a conversa e avisar que salvou.'

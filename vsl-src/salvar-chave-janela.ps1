# Abre uma janelinha para colar a chave da ElevenLabs e salva só neste computador.
Add-Type -AssemblyName System.Windows.Forms, System.Drawing
[Windows.Forms.Application]::EnableVisualStyles()

$f = New-Object Windows.Forms.Form
$f.Text = 'Chave da ElevenLabs'; $f.Size = New-Object Drawing.Size(460, 210); $f.StartPosition = 'CenterScreen'
$f.FormBorderStyle = 'FixedDialog'; $f.MaximizeBox = $false; $f.MinimizeBox = $false; $f.TopMost = $true
$f.Font = New-Object Drawing.Font('Segoe UI', 10)

$l = New-Object Windows.Forms.Label
$l.Text = 'Cole a chave (sk_...) e clique em Salvar. Ela fica escondida.'; $l.SetBounds(16, 16, 420, 24)
$t = New-Object Windows.Forms.TextBox
$t.UseSystemPasswordChar = $true; $t.SetBounds(16, 46, 410, 28)
$s = New-Object Windows.Forms.Label
$s.SetBounds(16, 80, 420, 40); $s.ForeColor = [Drawing.Color]::Firebrick
$b = New-Object Windows.Forms.Button
$b.Text = 'Salvar'; $b.SetBounds(326, 124, 100, 32)
$f.AcceptButton = $b
$f.Controls.AddRange(@($l, $t, $s, $b))

$b.Add_Click({
  $chave = $t.Text.Trim()
  if (-not $chave) { $s.Text = 'Cole a chave antes de salvar.'; return }
  $s.ForeColor = [Drawing.Color]::DimGray; $s.Text = 'Testando a chave...'; $f.Refresh()
  try {
    $r = Invoke-RestMethod 'https://api.elevenlabs.io/v1/user/subscription' -Headers @{ 'xi-api-key' = $chave }
  } catch {
    $s.ForeColor = [Drawing.Color]::Firebrick; $s.Text = 'A ElevenLabs recusou essa chave. Copie de novo, inteira.'; return
  }
  [Environment]::SetEnvironmentVariable('ELEVENLABS_API_KEY', $chave, 'User')
  $resta = $r.character_limit - $r.character_count
  [Windows.Forms.MessageBox]::Show("Chave salva.`nPlano: $($r.tier)`nCaracteres disponíveis: $resta", 'Pronto') | Out-Null
  Write-Host "Chave salva. Plano: $($r.tier). Caracteres disponíveis: $resta."
  $f.Close()
})
[void]$f.ShowDialog()

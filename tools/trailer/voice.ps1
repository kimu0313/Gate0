$out = (Join-Path $PSScriptRoot '..\..\trailers\_work\audio')
New-Item -ItemType Directory -Force $out | Out-Null
Add-Type -AssemblyName System.Speech
$t = Get-Content -Raw -Encoding UTF8 "$PSScriptRoot\voice.txt"
foreach ($line in ($t -split "`r?`n")) {
  if ($line -notmatch '^(\w+)\|(-?\d+)\|(.+)$') { continue }
  $id = $Matches[1]; $rate = [int]$Matches[2]; $text = $Matches[3]
  $s = New-Object System.Speech.Synthesis.SpeechSynthesizer
  $s.SelectVoice('Microsoft Heami Desktop'); $s.Rate = $rate
  $f = New-Object System.Speech.AudioFormat.SpeechAudioFormatInfo(44100, [System.Speech.AudioFormat.AudioBitsPerSample]::Sixteen, [System.Speech.AudioFormat.AudioChannel]::Mono)
  $s.SetOutputToWaveFile("$out\$id.wav", $f); $s.Speak($text); $s.Dispose()
  "$id $([math]::Round(((Get-Item "$out\$id.wav").Length - 44) / 88200, 2)) s"
}

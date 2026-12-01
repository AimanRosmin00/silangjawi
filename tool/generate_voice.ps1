# Jana klip suara mentah dengan suara TTS Windows (Hoda ar-EG, Zira en-US).
param([string]$OutDir = (Join-Path $PSScriptRoot "audio_src"))
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Runtime.WindowsRuntime
$null = [Windows.Media.SpeechSynthesis.SpeechSynthesizer, Windows.Media.SpeechSynthesis, ContentType = WindowsRuntime]
$null = [Windows.Storage.Streams.DataReader, Windows.Storage.Streams, ContentType = WindowsRuntime]
$asTask = ([System.WindowsRuntimeSystemExtensions].GetMethods() | ? { $_.Name -eq 'AsTask' -and $_.GetParameters().Count -eq 1 -and $_.GetParameters()[0].ParameterType.Name -eq 'IAsyncOperation`1' })[0]
function Await($op, [Type]$t) { $task = $asTask.MakeGenericMethod($t).Invoke($null, @($op)); $task.Wait(); $task.Result }
$synth = New-Object Windows.Media.SpeechSynthesis.SpeechSynthesizer
[Windows.Media.SpeechSynthesis.SpeechSynthesizer]::AllVoices | % { Write-Output ("voice: " + $_.DisplayName + " " + $_.Language) }
function Save($voiceName, $ssml, $file) {
  $synth.Voice = [Windows.Media.SpeechSynthesis.SpeechSynthesizer]::AllVoices | ? { $_.DisplayName -like "*$voiceName*" } | select -First 1
  $stream = Await ($synth.SynthesizeSsmlToStreamAsync($ssml)) ([Windows.Media.SpeechSynthesis.SpeechSynthesisStream])
  $reader = New-Object Windows.Storage.Streams.DataReader($stream.GetInputStreamAt(0))
  $n = [uint32]$stream.Size
  $null = Await ($reader.LoadAsync($n)) ([uint32])
  $bytes = New-Object byte[] $n
  $reader.ReadBytes($bytes)
  [IO.File]::WriteAllBytes((Join-Path $OutDir $file), $bytes)
  Write-Output "$file $n bytes"
}
$ar = '<speak version="1.0" xmlns="http://www.w3.org/2001/10/synthesis" xml:lang="ar-EG"><prosody rate="-10%" pitch="+5%">الحَمْدُ لِلّٰه</prosody></speak>'
Save 'Hoda' $ar 'alhamdulillah_raw.wav'
$cl = '<speak version="1.0" xmlns="http://www.w3.org/2001/10/synthesis" xml:lang="en-US"><prosody rate="-15%" pitch="+8%"><phoneme alphabet="ipa" ph="ˈtʃuːbə ˈlɑːɡi">Cuba lagi</phoneme>!</prosody></speak>'
Save 'Zira' $cl 'cuba_lagi_raw.wav'

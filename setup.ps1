$ErrorActionPreference = 'Stop'
Set-Location $PSScriptRoot
if (-not (Get-Command flutter -ErrorAction SilentlyContinue)) { throw 'Flutter SDK tidak ditemui. Tambah folder flutter\bin ke PATH dan buka semula VS Code.' }
# Platform files are generated using YOUR installed Flutter SDK.
# Existing lib/, assets/, pubspec.yaml and our tests are preserved by flutter create.
flutter create --empty --platforms=android,web --org my.edu --project-name silangjawi .
if ($LASTEXITCODE -ne 0) { throw 'flutter create gagal. Selesaikan ralat SDK dahulu.' }
$native = 'android/app/src/main/kotlin/my/edu/silangjawi'
New-Item -ItemType Directory -Force -Path $native | Out-Null
Copy-Item 'platform_overrides/MainActivity.kt' "$native/MainActivity.kt" -Force
Copy-Item 'platform_overrides/index.html' 'web/index.html' -Force
Copy-Item 'platform_overrides/silangjawi.js' 'web/silangjawi.js' -Force
$manifest = 'android/app/src/main/AndroidManifest.xml'
$text = Get-Content $manifest -Raw
$text = $text.Replace('android:label="silangjawi"', 'android:label="SilangJawi"')
if (-not $text.Contains('android.intent.action.TTS_SERVICE')) {
  $query = '<intent><action android:name="android.intent.action.TTS_SERVICE" /></intent>'
  if ($text.Contains('</queries>')) { $text = $text.Replace('</queries>', "$query</queries>") }
  else { $text = $text.Replace('</manifest>', "<queries>$query</queries></manifest>") }
}
[IO.File]::WriteAllText((Join-Path $PSScriptRoot $manifest), $text, [Text.UTF8Encoding]::new($false))
flutter pub get
if ($LASTEXITCODE -ne 0) { throw 'flutter pub get gagal.' }
Write-Host 'Siap. Jalankan flutter analyze, flutter test, kemudian flutter run -d chrome atau flutter run untuk telefon.' -ForegroundColor Green

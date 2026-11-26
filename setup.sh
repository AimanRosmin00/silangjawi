#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
command -v flutter >/dev/null || { echo 'Flutter SDK tidak ditemui dalam PATH.'; exit 1; }
flutter create --empty --platforms=android,web --org my.edu --project-name silangjawi .
mkdir -p android/app/src/main/kotlin/my/edu/silangjawi
cp platform_overrides/MainActivity.kt android/app/src/main/kotlin/my/edu/silangjawi/MainActivity.kt
cp platform_overrides/index.html web/index.html
cp platform_overrides/silangjawi.js web/silangjawi.js
python3 - <<'PY'
from pathlib import Path
p=Path('android/app/src/main/AndroidManifest.xml')
s=p.read_text().replace('android:label="silangjawi"','android:label="SilangJawi"')
q='<intent><action android:name="android.intent.action.TTS_SERVICE" /></intent>'
if 'android.intent.action.TTS_SERVICE' not in s:
 s=s.replace('</queries>', q+'</queries>') if '</queries>' in s else s.replace('</manifest>','<queries>'+q+'</queries></manifest>')
p.write_text(s)
PY
flutter pub get
printf 'Siap. Jalankan flutter analyze && flutter test, kemudian flutter run -d chrome.\n'

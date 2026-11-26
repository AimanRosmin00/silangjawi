# SilangJawi — Projek Flutter untuk VS Code

Permainan silang kata Jawi berdasarkan konsep SilangJawi: pulau tropika, penjelajah cilik, panel krim, butang emas/teal, maklum balas betul/salah, dan pertarungan zombi.

## Mula di Windows

1. Ekstrak seluruh ZIP ke folder biasa, contohnya `C:\projek\silangjawi`. Jangan jalankan terus di dalam ZIP.
2. Buka **folder silangjawi** dalam VS Code. Folder yang betul mengandungi `pubspec.yaml` dan `setup.ps1`.
3. Buka **Terminal > New Terminal** dan jalankan:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\setup.ps1
```

Arahan ini menggunakan Flutter SDK anda untuk menjana folder `android/` dan `web/`, memasang saluran audio/simpanan aplikasi, kemudian mendapatkan pakej Flutter. `ExecutionPolicy Bypass` hanya untuk proses PowerShell ini; ia tidak menukar polisi komputer secara kekal. Semak kandungan skrip dahulu jika dikehendaki. Jalankan skrip pada salinan projek ini, bukan di dalam projek lain.

4. Semak projek:

```powershell
flutter analyze
flutter test
```

5. Cuba paling mudah melalui Chrome:

```powershell
flutter run -d chrome
```

6. Untuk telefon Android: hidupkan Developer Options dan USB debugging, sambungkan kabel data, benarkan dialog USB debugging, kemudian:

```powershell
flutter devices
flutter run -d ID_PERANTI
```

Gantikan `ID_PERANTI` dengan ID yang dipaparkan. Jika hanya satu peranti dipilih, gunakan `flutter run`. Anda juga boleh pilih peranti di penjuru bawah VS Code dan tekan F5.

### Syarat persekitaran

- Flutter SDK stable yang menyokong Dart 3.5 atau lebih baharu; Flutter 3.24+ diperlukan untuk API widget yang digunakan. Flutter stable semasa disyorkan.
- Extension Dart dan Flutter dalam VS Code. Extension sahaja tidak menggantikan pemasangan Flutter SDK.
- Chrome untuk percubaan web. Untuk Android: Android SDK, JDK dan lesen SDK yang sesuai dengan Flutter anda.
- Internet untuk persediaan pertama. Imej, fon, muzik dan bank perkataan dibundel dalam aplikasi.
- Android dan web disokong. Sokongan iOS/Windows desktop tidak disediakan dalam pakej ini.

Dokumentasi rasmi pemasangan: https://docs.flutter.dev/install/quick

### macOS / Linux

Pasang Flutter dan Python 3, kemudian di folder projek:

```bash
bash setup.sh
flutter analyze
flutter test
flutter run -d chrome
```

## Kandungan permainan

- **132 perkataan:** 110 serapan Arab dan 22 serapan Inggeris.
- Tiga bab, setiap satu lima tahap silang kata dan satu bos: **18 tahap**.
- Tahap 1–2 menggunakan tiga perkataan; tahap 3–4 empat perkataan; tahap 5 lima perkataan. Susunan baharu apabila diulang.
- Perkataan benar-benar bersilang. Satu huruf pada satu petak, arah mendatar kanan ke kiri dan menegak atas ke bawah.
- Klik nombor petunjuk atau petak untuk memilih perkataan. Klik petak yang sudah diisi untuk membetulkan huruf. Huruf persilangan daripada jawapan yang sudah betul dikunci.
- Setiap jawapan betul memberi 10 mata. Tiga bantuan huruf disediakan bagi satu silang kata. Jawapan salah boleh dicuba semula.
- Bank Perkataan boleh dicari mengikut Rumi atau Jawi, ditapis mengikut asal bahasa, dan setiap entri boleh dimainkan dalam Latihan Ejaan.
- Maklum balas betul/salah, muzik, kesan bunyi, saiz tulisan, audio sebutan, jeda dan skrin pencapaian.
- Kemajuan dan tetapan disimpan menggunakan SharedPreferences Android atau localStorage pelayar. Percubaan tahap yang belum selesai tidak dipulihkan selepas aplikasi ditutup.
- Menukar tab/aplikasi menjeda permainan. Tekan Sambung untuk meneruskan pemasa.

## Bos zombi

| Bab | HP | Fasa dan masa setiap perkataan | Perkataan |
|---|---:|---|---|
| 1 | 240 | 38 / 32 / 26 saat | Serapan Arab |
| 2 | 240 | 38 / 32 / 26 saat | Serapan Inggeris |
| 3 | 600 | 28 / 22 / 16 saat | Arab dan Inggeris berselang-seli |

- Pemain mempunyai enam hati. Salah ejaan atau kehabisan masa menyebabkan kehilangan satu hati.
- Serangan betul bermula pada 25 HP. Jawapan betul berturut-turut meningkatkan serangan sehingga 45 HP.
- Bos memulihkan 5 HP (Bab 1–2) atau 10 HP (Bab 3) selepas kesilapan, tanpa melebihi HP asalnya.
- Fasa meningkat apabila HP turun melepasi 2/3 dan 1/3; masa menjawab dipendekkan.
- Dua bantuan huruf sahaja sepanjang pertarungan; penggunaan bantuan memutuskan kombo.
- Bab campuran terbuka selepas kedua-dua bos awal dikalahkan. Bos akhir memerlukan sekurang-kurangnya **15 jawapan betul** untuk permainan sempurna.
- Bank huruf boleh digunakan berulang kali, misalnya untuk huruf yang muncul dua kali dalam sesuatu perkataan.

## Audio, ejaan dan reka bentuk

Audio sebutan membaca **perkataan Rumi dalam Bahasa Melayu**, bukan nama setiap huruf Jawi. Ia menggunakan suara TTS peranti. Jika tiada suara ms-MY, aplikasi memaklumkan hal itu dan masih boleh dimainkan. Pasang suara Melayu melalui tetapan Text-to-Speech Android jika diperlukan. Sokongan suara di Chrome bergantung pada sistem operasi/pelayar. Suara yang memerlukan rangkaian mungkin tidak berfungsi tanpa internet.

Perkataan diambil daripada petikan *Pedoman Umum Ejaan Jawi Bahasa Melayu Dewan*, halaman bercetak 86–102 yang diberikan pengguna. Perkataan Parsi dan ungkapan Latin tidak dicampurkan. Bentuk Unicode kaf/ya yang setara dinormalisasi semasa semakan. Kawalan sambungan Unicode bagi `teks`, `sains`, dan `kobalt` dikekalkan dalam paparan perkataan penuh tetapi tidak dikira sebagai huruf petak.

Visual mengikuti tema dan susun atur storyboard/Canva. Aset ilustrasi baharu digunakan supaya latar dan butang menjadi komponen permainan yang berfungsi; ia bukan eksport piksel demi piksel bagi setiap ilustrasi Canva. Skrin akan menyesuaikan susunan pada telefon menegak, telefon melintang dan paparan komputer.

## Susunan kod

- `lib/main.dart`: semua skrin, navigasi, pemasa dan interaksi pemain.
- `lib/ui/widgets.dart`: panel, butang, petak, bar HP dan gaya visual.
- `lib/data/words.dart`: bank perkataan, petunjuk dan normalisasi Jawi.
- `lib/game/engine.dart`: penjana silang kata, sesi teka-teki, skor dan bos.
- `lib/services/`: simpanan kemajuan dan sambungan audio Android/web.
- `platform_overrides/`: kod Kotlin Android serta JavaScript web; dipasang oleh setup.
- `assets/`: ilustrasi, audio asal dan fon berlesen OFL.
- `tool/verify_engine.dart`: ujian logik tulen, boleh dijalankan dengan `dart tool/verify_engine.dart`.
- `test/`: ujian Flutter untuk logik dan aliran skrin.
- `QA_REPORT.md`: bukti pemeriksaan dan batas ujian.

## Menambah perkataan

Tambah satu `JawiWord` dalam `lib/data/words.dart`:

```dart
JawiWord('nama Rumi', 'ايجان جاوي', 'Petunjuk yang mudah.', a),
```

Gunakan `a` untuk Arab atau `e` untuk Inggeris. Semak ejaan menggunakan sumber yang sahih. Elakkan frasa, tanda sempang atau ruang dalam jawapan silang kata. Jalankan ujian selepas menukar data.

## Membina APK sendiri

Selepas aplikasi berjaya dijalankan dan ujian di atas lulus:

```powershell
flutter build apk --debug
```

APK percubaan berada di `build\app\outputs\flutter-apk\app-debug.apk`. Untuk penerbitan rasmi, konfigurasi penandatanganan release sendiri. Pakej ini tidak mengandungi APK prabina.

## Jika ada masalah persediaan

- `flutter is not recognized`: pasang Flutter SDK dan tambah `flutter\bin` ke PATH, kemudian buka semula VS Code.
- Peranti tidak muncul: semak `flutter devices`, kabel data dan kebenaran USB debugging.
- Ralat lesen Android: jalankan `flutter doctor --android-licenses` pada komputer sendiri.
- Ralat SDK/NDK/Gradle: semak `flutter doctor -v` dan komponen SDK yang diminta oleh ralat sebenar. Skrip tidak memaksa versi NDK asing; ia menggunakan projek yang dijana oleh SDK anda.
- Selepas menukar kod Kotlin, hentikan aplikasi dan jalankan semula. Hot reload sahaja tidak memuatkan semula kod native.
- Audio/simpanan tidak aktif: pastikan setup telah selesai dan `platform_overrides` telah disalin. Untuk web, buka melalui `flutter run`, bukan klik fail HTML terus.
- Ujian lama projek lain merujuk `MyApp`: gunakan folder baharu daripada ZIP ini dan jangan campurkan dengan projek contoh lama.

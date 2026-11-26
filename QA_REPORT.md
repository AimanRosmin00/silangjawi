# Laporan pemeriksaan SilangJawi

## Pemeriksaan yang benar-benar dijalankan

| Pemeriksaan | Hasil |
|---|---|
| Parsing dan format 11 fail Dart | Lulus |
| Analisis statik `lib/` dan `tool/` | **No issues found** |
| Pengkompilan aplikasi web menggunakan pengkompil Dart dan SDK web Flutter rasmi | Lulus; menghasilkan `main.dart.js` |
| Pemeriksaan logik tulen | **7,890 semakan lulus** |
| Penjana silang kata | 150 seed diuji; jumlah perkataan, persilangan, sambungan grid, sempadan grid, arah huruf dan input diuji |
| Data | 132 perkataan unik; semua menggunakan huruf Jawi yang sah; kawalan sambungan tidak menjadi petak |
| Pemarkahan | Tidak memberi mata berganda apabila jawapan yang sudah selesai disemak semula |
| Bos | Menang ketiga-tiga bos, tiga fasa, campuran Arab/Inggeris, kalah selepas enam kesilapan, kehabisan masa dan had dua bantuan diuji |
| Skrip web `silangjawi.js` | Pemeriksaan sintaks JavaScript lulus |
| `setup.sh` | Pemeriksaan sintaks Bash lulus |

Persekitaran pemeriksaan: Dart **3.13.5**, sumber Flutter stable **3.47.7**, engine `deb287481e3ce9468f3434937ced4240a70539ca`. Sumber rasmi framework dan pakej framework digunakan untuk analisis; konfigurasi laluan SDK sementara tidak dimasukkan dalam ZIP.

Pengkompil mengeluarkan satu hint pengoptimuman dalam fail **framework Flutter** `widget_state.dart`; tiada ralat kompilasi aplikasi. Kod pengguna tidak mengubah framework untuk menghilangkan hint tersebut.

## Batas yang belum diuji

- `flutter test` dan binaan APK standard **belum dijalankan** dalam persekitaran ini.
- Arahan Flutter awal disekat oleh semakan kelulusan automatik apabila cuba mengakses endpoint metadata mesin awan. Arahan tersebut tidak dijalankan semula. Analisis dan ujian di atas menggunakan pengkompil/alat Dart berasingan tanpa akses metadata itu.
- Ujian widget dalam `test/app_test.dart` disediakan untuk paparan 1280×800, 390×844 dan 844×390, tetapi belum dilaksanakan dengan runner Flutter.
- Pelayar ujian setempat tidak dapat dipasang kerana arkib muat turun tidak sah/terpotong. Oleh itu, tiada dakwaan pemeriksaan visual runtime atau tangkapan skrin aplikasi sebenar.
- Kod Kotlin, keluaran audio/TTS, pemasangan APK, USB debugging dan simpanan merentas pelancaran perlu diuji pada Android sebenar. Kod JavaScript untuk audio/simpanan juga memerlukan ujian pada pelayar sebenar.
- Skrip PowerShell perlu dijalankan pada Windows; sintaksnya telah disemak secara manual, bukan melalui runtime PowerShell di sini.
- Kesepadanan visual ialah tema/susun atur yang mengikuti storyboard, dengan ilustrasi baharu dan susunan responsif; bukan salinan piksel tepat Canva.

## Pengesahan pada komputer anda

Selepas setup berjaya:

```powershell
flutter analyze
flutter test
flutter run -d chrome
flutter run -d ID_PERANTI
```

Uji aliran: Home → Bab → Tahap → Jawapan Betul/Salah → Tetapan → Zombi → Destinasi Akhir. Pastikan muzik boleh dilaraskan, tutup/buka semula aplikasi untuk memeriksa kemajuan, dan tukar aplikasi ketika melawan zombi untuk memastikan pemasa dijeda.

Lulus analisis dan ujian logik tidak menjamin tiada pepijat pada semua peranti. Rekod ralat sebenar jika terdapat perbezaan SDK/NDK atau isu peranti.

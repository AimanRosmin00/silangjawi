# Aset SilangJawi

- `island.png` dan `boss.png`: ilustrasi yang dijana untuk projek ini.
- `music.wav`: muzik latar asal yang tenang (pad, kalimba, pentatonik F major), disintesis oleh `tool/generate_audio.dart`.
- `alhamdulillah.m4a` / `astaghfirullah.m4a`: rakaman yang dibekalkan oleh pemilik projek; dimainkan apabila jawapan betul / salah.
- `correct.wav` / `wrong.wav` (tidak lagi dimainkan): bunyi loceng asal + suara "Alhamdulillah" / "Cuba lagi". Suara dijana dengan TTS Windows (Microsoft Hoda dan Zira) melalui `tool/generate_voice.ps1`; sumber mentah dalam `tool/audio_src/`. Untuk menggunakan rakaman suara sendiri, gantikan fail dalam `tool/audio_src/` (WAV PCM 16-bit mono) dan jalankan `dart run tool/generate_audio.dart`.
- Nunito dan Noto Sans Arabic: SIL Open Font License 1.1. Teks lesen penuh disertakan dalam `assets/fonts/`.
- Ikon antaramuka: Material Icons yang dibekalkan oleh Flutter SDK; tidak disalin daripada Canva.
- Rujukan konsep visual: reka bentuk SilangJawi pengguna, https://canva.link/hm9yyqgr0vgxt75

import 'package:flutter/widgets.dart';

// Viewports into original slides. Original JPEG bytes are never changed.
class ImbuhanBeat {
  const ImbuhanBeat(this.section, this.title, this.speech, this.focus);
  final int section;
  final String title, speech;
  final Rect focus;
  String get image => 'assets/art/imbuhan_slide_$section.jpeg';
}
const imbuhanTutorialBeats = <ImbuhanBeat>[
  ImbuhanBeat(1, "Kenali imbuhan", "Awalan ditambah di depan perkataan.", Rect.fromLTWH(38, 226, 310, 142)),
  ImbuhanBeat(1, "Kenali imbuhan", "Kata dasar ialah perkataan asal, sebelum ditambah imbuhan.", Rect.fromLTWH(396, 226, 291, 142)),
  ImbuhanBeat(1, "Kenali imbuhan", "Akhiran ditambah di belakang perkataan.", Rect.fromLTWH(735, 225, 310, 143)),
  ImbuhanBeat(1, "Kenali imbuhan", "Apitan ditambah di depan dan di belakang kata dasar.", Rect.fromLTWH(180, 55, 718, 460)),
  ImbuhanBeat(2, "Tanda hamzah", "Lihat tanda hamzah merah pada ejaan “di atas”.", Rect.fromLTWH(140, 300, 800, 64)),
  ImbuhanBeat(2, "Tanda hamzah", "Lihat pula tanda hamzah merah pada ejaan “ke atas”.", Rect.fromLTWH(140, 365, 800, 64)),
  ImbuhanBeat(2, "Tanda hamzah", "Ini ejaan “seekor”. Cari tanda hamzah merah.", Rect.fromLTWH(140, 430, 800, 64)),
  ImbuhanBeat(3, "Contoh awalan", "ber- + syukur menjadi bersyukur.", Rect.fromLTWH(76, 99, 345, 124)),
  ImbuhanBeat(3, "Contoh awalan", "ter- + lalu menjadi terlalu.", Rect.fromLTWH(665, 99, 342, 124)),
  ImbuhanBeat(3, "Contoh awalan", "mem- + buat menjadi membuat.", Rect.fromLTWH(32, 266, 340, 124)),
  ImbuhanBeat(3, "Contoh awalan", "meng- + hias menjadi menghias.", Rect.fromLTWH(709, 267, 345, 124)),
  ImbuhanBeat(3, "Contoh awalan", "per- + hiasan menjadi perhiasan.", Rect.fromLTWH(73, 432, 342, 126)),
  ImbuhanBeat(3, "Contoh awalan", "pen- + didik menjadi pendidik.", Rect.fromLTWH(665, 432, 342, 126)),
  ImbuhanBeat(4, "Baca perkataan", "Baca contoh ini: rawat menjadi perawat atau merawat.", Rect.fromLTWH(53, 122, 976, 133)),
  ImbuhanBeat(4, "Baca perkataan", "Baca contoh ini: buru menjadi pemburu atau memburu.", Rect.fromLTWH(53, 259, 976, 127)),
  ImbuhanBeat(4, "Baca perkataan", "Baca contoh ini: tadbir menjadi pentadbir atau mentadbir.", Rect.fromLTWH(53, 389, 976, 125)),
  ImbuhanBeat(5, "Akhiran -an", "Jika huruf akhir ialah wau, lihat contoh tuju menjadi tujuan.", Rect.fromLTWH(49, 228, 321, 320)),
  ImbuhanBeat(5, "Akhiran -an", "Jika huruf akhir ialah alif, lihat contoh baca menjadi bacaan.", Rect.fromLTWH(380, 228, 321, 320)),
  ImbuhanBeat(5, "Akhiran -an", "Untuk huruf lain, lihat contoh tulis menjadi tulisan.", Rect.fromLTWH(712, 228, 321, 320)),
  ImbuhanBeat(6, "Akhiran -i", "Lihat contoh ini: dahulu menjadi dahului, suka menjadi sukai.", Rect.fromLTWH(35, 264, 497, 313)),
  ImbuhanBeat(6, "Akhiran -i", "Lihat contoh ini: dekat menjadi dekati, contoh menjadi contohi.", Rect.fromLTWH(548, 264, 497, 313)),
  ImbuhanBeat(7, "Apitan seperti sandwich", "Bayangkan sandwich. Kata dasar di tengah, diapit oleh awalan dan akhiran.", Rect.fromLTWH(49, 154, 489, 313)),
  ImbuhanBeat(7, "Apitan seperti sandwich", "Gabungkan bahagian tadi. Hasilnya: membasuhkan.", Rect.fromLTWH(730, 241, 290, 180)),
  ImbuhanBeat(8, "Contoh apitan", "Lihat imbuhan di depan dan belakang. Hasilnya: didahului.", Rect.fromLTWH(53, 88, 480, 165)),
  ImbuhanBeat(8, "Contoh apitan", "Contoh seterusnya: bertujuan.", Rect.fromLTWH(548, 88, 480, 165)),
  ImbuhanBeat(8, "Contoh apitan", "Contoh seterusnya: membasuhkan.", Rect.fromLTWH(53, 263, 480, 156)),
  ImbuhanBeat(8, "Contoh apitan", "Contoh seterusnya: menggunakan.", Rect.fromLTWH(548, 263, 480, 156)),
  ImbuhanBeat(8, "Contoh apitan", "Contoh seterusnya: permulaan.", Rect.fromLTWH(53, 426, 480, 152)),
  ImbuhanBeat(8, "Contoh apitan", "Contoh terakhir: kecederaan. Jom mulakan pengembaraan!", Rect.fromLTWH(548, 426, 480, 152)),
];

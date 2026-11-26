/// Nota Topik 1 diringkaskan daripada Peta Minda Imbuhan Jawi.pdf.
/// Nota Topik 2 diringkaskan daripada PDF Peta Minda Ejaan Jawi Tahun 3.
/// Nota Topik 3 diringkaskan daripada Panduan Ejaan Jawi Kata Serapan.pdf.
/// Contoh hamzah disemak dengan PRPM/DBP; lihat BACA_DAHULU_TUTORIAL.md.
class NoteExample {
  const NoteExample(this.rumi, this.jawi, this.hint);
  final String rumi, jawi, hint;
}

class TopicNote {
  const TopicNote({
    required this.section,
    required this.title,
    required this.explanation,
    required this.remember,
    this.examples = const [],
    this.comingSoon = false,
  });
  final String section, title, explanation, remember;
  final List<NoteExample> examples;
  final bool comingSoon;
}

const topicNoteTitles = [
  'Misi Kata Imbuhan',
  'Misi Pulau Bunyi',
  'Misi Kata Serapan',
];

const topicNotes = <List<TopicNote>>[
  [
    TopicNote(
      // PDF halaman 2: hubungan kata dasar, awalan, akhiran dan apitan.
      section: 'Kenali topik',
      title: 'Jom kenali kata berimbuhan!',
      explanation:
          'Kata dasar ialah perkataan yang belum menerima imbuhan. Imbuhan ialah tambahan pada kata dasar untuk membentuk perkataan baharu. Dalam misi ini, kita belajar tiga jenis imbuhan.',
      remember:
          'Kenal pasti kata dasar dahulu, kemudian lihat tempat imbuhan ditambah.',
      examples: [
        NoteExample('Awalan', '', 'Di hadapan kata dasar'),
        NoteExample('Akhiran', '', 'Di hujung kata dasar'),
        NoteExample('Apitan', '', 'Di hadapan dan di hujung secara serentak'),
      ],
    ),
    TopicNote(
      // PDF halaman 4; contoh turut dipadankan dengan bank permainan.
      section: 'Imbuhan awalan',
      title: 'Tambah di hadapan kata',
      explanation:
          'Awalan hadir sebelum kata dasar. Contohnya, ber- ditambah pada temu menjadi bertemu. Baca perkataan penuh dan perhatikan bahagian awal ejaan Jawinya.',
      remember:
          'Awalan boleh mempunyai bentuk ber-, ter-, pem-, men-, meng- dan bentuk lain. Lihat contoh setiap perkataan.',
      examples: [
        NoteExample('Bertemu', 'برتمو', 'ber- + temu'),
        NoteExample('Terlalu', 'ترلالو', 'ter- + lalu'),
        NoteExample('Pemburu', 'ڤمبورو', 'pem- + buru'),
      ],
    ),
    TopicNote(
      // PDF halaman 3; gunakan awalan sebenar, bukan kata sendi di/ke.
      section: 'Awalan dan hamzah',
      title: 'Hamzah di atas alif',
      explanation:
          'Apabila awalan se-, ke- atau di- bertemu kata dasar yang bermula dengan alif, hamzah diletakkan di atas alif. Dalam contoh seekor, awalan se- bergabung dengan ekor.',
      remember:
          'Perhatikan tanda hamzah di atas alif. Baca ejaan penuh, bukan huruf awalan sahaja.',
      examples: [
        NoteExample('Seekor', 'سأيکور', 'se- + ekor'),
        NoteExample('Seimbang', 'سأيمبڠ', 'se- + imbang'),
      ],
    ),
    TopicNote(
      // PDF halaman 5: idea perubahan kata dasar; label gugur dibetulkan.
      section: 'Perubahan kata dasar',
      title: 'Ada huruf yang berubah',
      explanation:
          'Apabila menerima awalan tertentu, huruf pertama sesetengah kata dasar boleh gugur. Dalam pilih menjadi memilih, p gugur. Dalam sapu menjadi penyapu, s gugur.',
      remember:
          'Bukan semua huruf pertama gugur. Huruf b dalam buru masih ada dalam pemburu.',
      examples: [
        NoteExample('Memilih', 'مميليه', 'pilih → memilih • p gugur'),
        NoteExample('Penyapu', 'ڤڽاڤو', 'sapu → penyapu • s gugur'),
        NoteExample('Pemburu', 'ڤمبورو', 'buru → pemburu • b kekal'),
      ],
    ),
    TopicNote(
      // PDF halaman 6; alif dalam bacaan dinyatakan dengan jelas.
      section: 'Imbuhan akhiran -an',
      title: 'Lihat hujung kata dasar',
      explanation:
          'Akhiran -an ditambah di hujung kata dasar. Dalam Jawi, bentuk tambahannya bergantung pada huruf dan bunyi akhir kata dasar. Bandingkan tiga contoh ini.',
      remember:
          'Baca berakhir dengan bunyi a. Dalam bacaan, alif ditulis sebelum hamzah dan nun.',
      examples: [
        NoteExample('Bacaan', 'باچاءن', 'baca + -an • ada alif dan hamzah'),
        NoteExample('Bantuan', 'بنتوان', 'bantu + -an • tambah alif dan nun'),
        NoteExample('Masakan', 'ماسقن', 'masak + -an • tambah nun'),
      ],
    ),
    TopicNote(
      // PDF halaman 7; fokus pada contoh alif/hamzah dan huruf nun.
      section: 'Imbuhan akhiran -i',
      title: 'Kenali tambahan di hujung',
      explanation:
          'Akhiran -i juga hadir selepas kata dasar. Sukai dan warnai mempunyai alif, hamzah dan ya di hujung. Dalam hujani, ya ditambah selepas huruf nun.',
      remember:
          'Sebut kata dasar, sebut kata berimbuhan, kemudian bandingkan ejaan Jawinya.',
      examples: [
        NoteExample('Sukai', 'سوکاءي', 'suka + -i • ada hamzah'),
        NoteExample('Warnai', 'ورناءي', 'warna + -i • ada hamzah'),
        NoteExample('Hujani', 'هوجني', 'hujan + -i • ya selepas nun'),
      ],
    ),
    TopicNote(
      // PDF halaman 8–9: konsep sandwic dan contoh apitan -kan.
      section: 'Imbuhan apitan',
      title: 'Kata dasar di tengah',
      explanation:
          'Apitan ditambah di hadapan dan di hujung kata dasar secara serentak. Bayangkan kata dasar sebagai inti sandwic, dengan imbuhan di kedua-dua belahnya.',
      remember:
          'Cari kata dasar dahulu: basuh dalam membasuhkan dan guna dalam menggunakan.',
      examples: [
        NoteExample('Membasuhkan', 'ممباسوهکن', 'mem- + basuh + -kan'),
        NoteExample('Menggunakan', 'مڠڬوناکن', 'meng- + guna + -kan'),
      ],
    ),
    TopicNote(
      // PDF halaman 9: contoh per-...-an dan ke-...-an.
      section: 'Apitan yang lain',
      title: 'Kenali per-...-an dan ke-...-an',
      explanation:
          'Apitan juga boleh berakhir dengan -an. Perhatikan bahagian awal dan akhir perkataan. Ejaan bahagian akhir tetap perlu diperhatikan, termasuk penggunaan hamzah.',
      remember:
          'Dalam permulaan, kata dasarnya mula. Dalam kecederaan, kata dasarnya cedera.',
      examples: [
        NoteExample('Permulaan', 'ڤرمولاءن', 'per- + mula + -an'),
        NoteExample('Kecederaan', 'کچدراءن', 'ke- + cedera + -an'),
        NoteExample('Kebakaran', 'کباکرن', 'ke- + bakar + -an'),
      ],
    ),
    TopicNote(
      // PDF halaman 10: rumusan, diikuti panduan permainan sebenar.
      section: 'Sedia mengembara',
      title: 'Jom mulakan misi imbuhan!',
      explanation:
          'Ingat kedudukan awalan, akhiran dan apitan. Selepas ini, pilih tahap pada peta. Baca petunjuk, tekan petak dan isi satu huruf Jawi setiap petak.',
      remember:
          'Mendatar: kanan ke kiri. Menegak: atas ke bawah. Tekan Semak selepas siap. Bank Perkataan dan Latihan Perkataan boleh membantu kamu.',
      examples: [
        NoteExample('Awalan', 'برتمو', 'Bertemu • kata dasar temu'),
        NoteExample('Akhiran', 'بنتوان', 'Bantuan • kata dasar bantu'),
        NoteExample('Apitan', 'کباکرن', 'Kebakaran • kata dasar bakar'),
      ],
    ),
  ],
  [
    TopicNote(
      section: 'Kenali topik',
      title: 'Tiga pulau, tiga misi!',
      explanation:
          'Dalam pengembaraan ini, kita akan belajar diftong, kata ganda dan vokal berganding. Mari kenali bunyi dan cara mengejanya dahulu.',
      remember:
          'Dengar bunyi vokal dan lihat bahagian perkataan yang berulang.',
      examples: [
        NoteExample('Diftong', '', 'Dua vokal dalam satu suku kata'),
        NoteExample('Kata ganda', '', 'Perkataan atau bahagian kata diulang'),
        NoteExample(
            'Vokal berganding', '', 'Dua vokal dalam suku kata berasingan'),
      ],
    ),
    TopicNote(
      section: 'Diftong',
      title: 'Dua vokal, satu suku kata',
      explanation:
          'Diftong ai, au dan oi disebut dalam satu suku kata. Dalam su-rau, bunyi au berada bersama dalam suku kata rau.',
      remember: 'Sebut bunyi diftong secara bergabung: ai, au, oi.',
      examples: [
        NoteExample('Surau', 'سوراو', 'su-rau • diftong au'),
        NoteExample('Serai', 'سراي', 'se-rai • diftong ai'),
        NoteExample('Dodoi', 'دودوي', 'do-doi • diftong oi'),
      ],
    ),
    TopicNote(
      section: 'Diftong dan hamzah',
      title: 'Perhatikan kedudukannya',
      explanation:
          'Diftong di awal perkataan menggunakan hamzah, seperti audit. Dalam contoh diftong di tengah atau akhir perkataan, hamzah itu tidak diperlukan.',
      remember: 'Lihat kedudukan diftong dan ejaan seluruh perkataan.',
      examples: [
        NoteExample('Audit', 'اءوديت', 'Diftong au di awal • ada hamzah'),
        NoteExample('Surau', 'سوراو', 'Diftong au di akhir • tiada hamzah'),
        NoteExample('Serai', 'سراي', 'Diftong ai di akhir • tiada hamzah'),
      ],
    ),
    TopicNote(
      section: 'Vokal berganding',
      title: 'Sebutan yang terpisah',
      explanation:
          'Vokal berganding ialah dua huruf vokal bersebelahan yang disebut dalam dua suku kata berlainan. Contohnya, bu-ah dan ri-uh.',
      remember:
          'Diftong bergabung dalam satu suku kata. Vokal berganding terpisah antara dua suku kata.',
      examples: [
        NoteExample('Buah', 'بواه', 'bu-ah • vokal ua'),
        NoteExample('Biar', 'بيار', 'bi-ar • vokal ia'),
        NoteExample('Riuh', 'ريوه', 'ri-uh • vokal iu'),
      ],
    ),
    TopicNote(
      section: 'Vokal berganding dan hamzah',
      title: 'Kenali hamzah pembeza',
      explanation:
          'Sesetengah gandingan vokal memerlukan hamzah pembeza, seperti jauh dan baik. Gandingan ua, ia dan iu dalam contoh tadi tidak memerlukannya.',
      remember:
          'Jangan tambah atau buang hamzah sesuka hati. Perhatikan contoh ejaan yang betul.',
      examples: [
        NoteExample('Jauh', 'جاءوه', 'ja-uh • ada hamzah'),
        NoteExample('Baik', 'باءيق', 'ba-ik • ada hamzah'),
        NoteExample('Buah', 'بواه', 'bu-ah • tiada hamzah'),
      ],
    ),
    TopicNote(
      section: 'Kata ganda penuh',
      title: 'Ulang seluruh perkataan',
      explanation:
          'Kata ganda penuh mengulang seluruh kata. Dalam ejaan Jawi, angka dua Arab (٢) di hujung kata menunjukkan pengulangan.',
      remember:
          'Dalam silang kata ini, kata ganda ditulis penuh untuk latihan huruf. Isi huruf sahaja; sempang tidak perlu diisi.',
      examples: [
        NoteExample('Rumah-rumah', 'رومه٢', 'Dibaca rumah-rumah'),
        NoteExample('Murid-murid', 'موريد٢', 'Dibaca murid-murid'),
        NoteExample('Buku-buku', 'بوکو٢', 'Dibaca buku-buku'),
      ],
    ),
    TopicNote(
      section: 'Kata ganda bertanda sempang',
      title: 'Kenali bahagian berulang',
      explanation:
          'Bagi contoh kata ganda berimbuhan ini, kedua-dua bahagian ditulis dan dipisahkan dengan tanda sempang. Lihat bahagian kata yang diulang.',
      remember:
          'Baca ejaan penuh dalam nota dan bank. Dalam petak permainan, isi huruf tanpa sempang.',
      examples: [
        NoteExample('Bersama-sama', 'برسام-سام', 'Bahagian sama diulang'),
        NoteExample('Berlari-lari', 'برلاري-لاري', 'Bahagian lari diulang'),
      ],
    ),
    TopicNote(
      section: 'Sedia mengembara',
      title: 'Jom jelajah pulau!',
      explanation:
          'Ingat tiga perkara ini. Kemudian pilih tahap pada peta, baca petunjuk dan lengkapkan silang kata untuk membuka laluan seterusnya.',
      remember:
          'Isi mendatar dari kanan ke kiri dan menegak dari atas ke bawah. Tekan Semak. Gunakan Bank Perkataan jika perlukan bantuan.',
      examples: [
        NoteExample('Diftong', '', 'Bunyi bergabung: su-rau'),
        NoteExample('Kata ganda', '', 'Perkataan berulang: buku-buku'),
        NoteExample('Vokal berganding', '', 'Bunyi terpisah: bu-ah'),
      ],
    ),
  ],
  [
    TopicNote(
      // PDF halaman 1–2: pengenalan dua sumber kata serapan.
      section: 'Kenali topik',
      title: 'Jom kenali kata serapan!',
      explanation:
          'Kata serapan ialah perkataan daripada bahasa lain yang digunakan dalam bahasa Melayu. Dalam topik ini, kita akan belajar kata serapan Arab dan Inggeris.',
      remember: 'Kenali asal perkataan, kemudian perhatikan ejaan Jawinya.',
      examples: [
        NoteExample('Serapan Arab', 'مسجد', 'Contoh: masjid'),
        NoteExample('Serapan Inggeris', 'کيک', 'Contoh: kek'),
      ],
    ),
    TopicNote(
      // PDF halaman 2, 3 dan 5; pengekalan tidak dimutlakkan untuk semua kata.
      section: 'Serapan Arab',
      title: 'Kenali bentuk ejaan asal',
      explanation:
          'Banyak kata serapan Arab, terutama istilah agama, mengekalkan ejaan asalnya. Kita perlu melihat contoh ejaan, bukan menambah huruf vokal mengikut bunyi Rumi sahaja.',
      remember:
          'Perhatikan susunan huruf. Ada perkataan yang tidak memerlukan alif, wau atau ya bagi setiap bunyi vokal.',
      examples: [
        NoteExample('Masjid', 'مسجد', 'Tempat umat Islam bersolat'),
        NoteExample('Ramadan', 'رمضان', 'Bulan umat Islam berpuasa'),
        NoteExample('Syariat', 'شريعة', 'Peraturan agama Islam'),
      ],
    ),
    TopicNote(
      // PDF halaman 3: huruf khas; contoh dipadankan dengan bank permainan.
      section: 'Huruf dalam serapan Arab',
      title: 'Lihat huruf dengan teliti',
      explanation:
          'Antara huruf yang digunakan dalam kata serapan Arab ialah ain, sad dan ghain. Huruf ini dikekalkan dalam contoh di bawah. Lihat bentuk dan kedudukan titiknya.',
      remember:
          'Jangan tukar huruf hanya kerana bunyinya hampir sama. Contohnya, sad berbeza daripada sin.',
      examples: [
        NoteExample('Asar', 'عصر', 'Bermula dengan ain'),
        NoteExample('Subuh', 'صبح', 'Bermula dengan sad'),
        NoteExample('Maghrib', 'مغرب', 'Ada huruf ghain di tengah'),
      ],
    ),
    TopicNote(
      // PDF halaman 4; contoh yang tidak sepadan diganti dengan ejaan PRPM.
      section: 'Ta terbuka dan ta marbutah',
      title: 'Bunyi t, bentuk berbeza',
      explanation:
          'Ta terbuka dan ta marbutah ialah dua bentuk huruf yang berbeza. Dalam kata serapan Arab, perkataan yang berbunyi t di hujung tidak semuanya menggunakan bentuk huruf yang sama.',
      remember:
          'Rujuk ejaan setiap perkataan. Kiblat berakhir dengan ta marbutah, manakala nikmat berakhir dengan ta terbuka.',
      examples: [
        NoteExample('Kiblat', 'قبلة', 'Huruf akhir: ta marbutah'),
        NoteExample('Nikmat', 'نعمت', 'Huruf akhir: ta terbuka'),
      ],
    ),
    TopicNote(
      // PDF halaman 6–7: contoh perkataan satu suku kata.
      section: 'Serapan Inggeris · Satu suku kata',
      title: 'Sebut, kemudian lihat ejaan',
      explanation:
          'Untuk contoh kata serapan Inggeris yang mempunyai satu suku kata ini, sebut perkataan mengikut sebutan bahasa Melayu. Kemudian padankan bunyi itu dengan ejaan Jawinya.',
      remember:
          'Kek, jus dan sos disebut dalam satu suku kata. Baca contoh Jawi dari kanan ke kiri.',
      examples: [
        NoteExample('Kek', 'کيک', 'Satu suku kata'),
        NoteExample('Jus', 'جوس', 'Satu suku kata'),
        NoteExample('Sos', 'سوس', 'Satu suku kata'),
      ],
    ),
    TopicNote(
      // PDF halaman 6–7; contoh tambahan menggunakan bank serapan sedia ada.
      section: 'Serapan Inggeris · Dua suku kata atau lebih',
      title: 'Kenali suku kata dan padanan',
      explanation:
          'Baca perkataan dalam ejaan Rumi bahasa Melayu dan kenali suku katanya. Kemudian lihat padanan Jawi yang betul. Contohnya, teksi disebut tek-si dan klinik disebut kli-nik.',
      remember:
          'Gunakan sebutan baku dan ejaan bahasa Melayu. Padanan Jawi tetap mengikut kaedahnya, bukan menukar setiap huruf Inggeris secara terus.',
      examples: [
        NoteExample('Teksi', 'تيکسي', 'tek-si'),
        NoteExample('Klinik', 'کلينيک', 'kli-nik'),
        NoteExample('Subjek', 'سوبجيک', 'sub-jek'),
      ],
    ),
    TopicNote(
      // PDF halaman 8: perbandingan ringkas kedua-dua sumber.
      section: 'Ingat semula',
      title: 'Dua sumber, kenali ejaannya',
      explanation:
          'Untuk serapan Arab, perhatikan bentuk asal dan huruf khasnya. Untuk serapan Inggeris, kenali sebutan bahasa Melayu, suku kata dan padanan Jawinya.',
      remember:
          'Jika ragu-ragu, lihat Bank Perkataan. Baca contoh beberapa kali sebelum mengeja sendiri.',
      examples: [
        NoteExample('Serapan Arab', 'مسجد', 'Masjid: perhatikan ejaan asal'),
        NoteExample(
            'Serapan Inggeris', 'کلينيک', 'Klinik: kenali sebutan dan padanan'),
      ],
    ),
    TopicNote(
      section: 'Sedia mengembara',
      title: 'Jom mulakan misi serapan!',
      explanation:
          'Pilih bab dan tahap pada halaman seterusnya. Baca petunjuk, tekan petak dan isi satu huruf Jawi setiap petak. Tekan Semak apabila jawapan sudah lengkap.',
      remember:
          'Mendatar: kanan ke kiri. Menegak: atas ke bawah. Bank Perkataan dan Latihan Perkataan boleh membantu kamu.',
      examples: [
        NoteExample('Selesaikan silang kata', '',
            'Kumpulkan bintang dan kepingan puzzle.'),
        NoteExample('Hadapi bos', '', 'Eja dengan betul untuk menyerang.'),
      ],
    ),
  ],
];

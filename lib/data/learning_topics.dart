/// Susunan berdasarkan halaman kandungan yang dibekalkan pengguna.
/// Isi aktiviti baharu belum ditambah. ID ini stabil untuk sambungan kelak.
class LearningUnit {
  const LearningUnit(
    this.id,
    this.title,
    this.lesson,
    this.pages, {
    this.opensSilangJawi = false,
  });
  final String id, title, lesson, pages;
  final bool opensSilangJawi;
}

class LearningTopic {
  const LearningTopic(this.title, this.shortTitle, this.units);
  final String title, shortTitle;
  final List<LearningUnit> units;
}

const learningTopics = <LearningTopic>[
  LearningTopic('PERKATAAN BERIMBUHAN', 'Perkataan Berimbuhan', [
    LearningUnit('imbuhan-1', 'Perkataan Berimbuhan', 'Pelajaran 1', '1–8'),
  ]),
  LearningTopic(
    'DIFTONG, VOKAL BERGANDING DAN KATA GANDA',
    'Diftong, Vokal Berganding dan Kata Ganda',
    [
      LearningUnit(
        'diftong-baca-perkataan',
        'Baca Perkataan',
        'Pelajaran 2',
        '9–13',
      ),
      LearningUnit(
        'diftong-baca-ayat',
        'Baca Frasa dan Ayat',
        'Pelajaran 3',
        '14–21',
      ),
      LearningUnit(
        'diftong-tulis-perkataan',
        'Tulis Perkataan',
        'Pelajaran 4',
        '22–25',
      ),
      LearningUnit(
        'diftong-tulis-ayat',
        'Tulis Frasa dan Ayat',
        'Pelajaran 5',
        '26–29',
      ),
    ],
  ),
  LearningTopic(
    'KATA SERAPAN BAHASA ARAB DAN BAHASA INGGERIS',
    'Kata Serapan Bahasa Arab dan Bahasa Inggeris',
    [
      LearningUnit('serapan-baca', 'Baca Kata Serapan', 'Pelajaran 6', '30–33'),
      LearningUnit(
        'serapan-tulis',
        'Tulis Kata Serapan',
        'Pelajaran 7',
        '34–38',
        opensSilangJawi: true,
      ),
    ],
  ),
];

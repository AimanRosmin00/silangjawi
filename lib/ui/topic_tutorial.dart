import 'package:flutter/material.dart';

import '../data/topic_notes.dart';
import 'game_viewport.dart';
import 'widgets.dart';

/// A controlled page: the parent retains the page on rotation/settings changes.
class TopicTutorial extends StatelessWidget {
  const TopicTutorial({
    super.key,
    required this.topic,
    required this.page,
    required this.hero,
    required this.playerName,
    required this.onBack,
    required this.onNext,
    required this.onSkip,
  });

  final int topic, page;
  final String hero, playerName;
  final VoidCallback onBack, onNext, onSkip;

  @override
  Widget build(BuildContext context) {
    final notes = topicNotes[topic];
    final note = notes[page];
    final last = page == notes.length - 1;
    return ReadableGamePanel(
        child: LayoutBuilder(builder: (context, constraints) {
      final wide = constraints.maxWidth >= 660 ||
          (constraints.maxWidth >= 480 &&
              constraints.maxWidth > constraints.maxHeight);
      final tight = constraints.maxHeight < 580;
      final gap = wide || tight ? 8.0 : 14.0;
      final heroImage = Image.asset(
        hero == 'girl'
            ? 'assets/art/tutorial_hero_girl.png'
            : 'assets/art/tutorial_hero_boy.png',
        key: ValueKey('tutorialHero$hero'),
        fit: BoxFit.contain,
        alignment: Alignment.bottomCenter,
        semanticLabel:
            'Hero ${hero == 'girl' ? 'perempuan' : 'lelaki'} menerangkan nota',
      );

      Widget guide({required bool small}) => Container(
            padding: EdgeInsets.all(small ? 10 : 16),
            decoration: BoxDecoration(
              color: const Color(0xffe2f5ef),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: const Color(0xff8dc9bd), width: 2),
            ),
            child: Text(
              note.comingSoon
                  ? 'Hai, $playerName! Nota topik ini akan datang. Jom teruskan permainan!'
                  : page == 0
                      ? 'Hai, $playerName! Jom belajar sekejap sebelum kita mengembara.'
                      : last
                          ? 'Bagus! Sudah bersedia? Jom mulakan pengembaraan kita!'
                          : 'Mari lihat contoh ini. Baca perlahan-lahan, kamu pasti boleh!',
              style: TextStyle(
                color: ink,
                fontSize: small ? 14 : 17,
                height: 1.35,
                fontWeight: FontWeight.w800,
              ),
            ),
          );

      final noteCard = Container(
        key: const ValueKey('tutorialNoteCard'),
        decoration: BoxDecoration(
          color: const Color(0xfffff9e9),
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: const Color(0xffe3c57c), width: 2),
          boxShadow: const [
            BoxShadow(
                color: Color(0x2500333d), blurRadius: 15, offset: Offset(0, 6))
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: _NoteScroller(
          key: ValueKey('tutorialScroll${topic}_$page'),
          child: Padding(
            padding: EdgeInsets.all(wide ? 20 : 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (note.examples.isEmpty) ...[
                  const Icon(Icons.auto_stories_rounded, color: teal, size: 44),
                  const SizedBox(height: 12),
                ],
                Text(note.section.toUpperCase(),
                    style: const TextStyle(
                        color: teal,
                        fontWeight: FontWeight.w900,
                        fontSize: 12,
                        letterSpacing: 1)),
                const SizedBox(height: 5),
                Semantics(
                  header: true,
                  child: Text(note.title,
                      style: TextStyle(
                          color: ink,
                          fontSize: wide ? 27 : 23,
                          height: 1.15,
                          fontWeight: FontWeight.w900)),
                ),
                const SizedBox(height: 12),
                Text(note.explanation,
                    style:
                        const TextStyle(fontSize: 16, height: 1.5, color: ink)),
                const SizedBox(height: 16),
                LayoutBuilder(builder: (_, box) {
                  if (note.examples.isEmpty) return const SizedBox.shrink();
                  final columns =
                      box.maxWidth >= 450 ? note.examples.length : 1;
                  final width = (box.maxWidth - (columns - 1) * 10) / columns;
                  return Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      for (final example in note.examples)
                        SizedBox(
                            width: width,
                            child: _ExampleCard(example: example)),
                    ],
                  );
                }),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                      color: const Color(0xffe6f3ed),
                      borderRadius: BorderRadius.circular(12)),
                  child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(Icons.lightbulb_outline_rounded,
                            color: teal, size: 22),
                        const SizedBox(width: 10),
                        Expanded(
                            child: Text(note.remember,
                                style: const TextStyle(
                                    color: ink,
                                    fontSize: 14,
                                    height: 1.4,
                                    fontWeight: FontWeight.w700))),
                      ]),
                ),
              ],
            ),
          ),
        ),
      );

      final footer = Padding(
        padding: const EdgeInsets.only(bottom: 5, top: 4),
        child: Row(children: [
          Expanded(
              child: GameButton('Back',
                  key: const ValueKey('tutorialBack'),
                  compact: true,
                  color: cream,
                  icon: Icons.arrow_back_rounded,
                  onTap: page > 0 ? onBack : null)),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: Semantics(
              liveRegion: true,
              label: 'Halaman ${page + 1} daripada ${notes.length}',
              child: Text('${page + 1} / ${notes.length}',
                  key: const ValueKey('tutorialPageCount'),
                  style: const TextStyle(
                      color: ink, fontWeight: FontWeight.w900, fontSize: 17)),
            ),
          ),
          Expanded(
              child: GameButton(last ? 'Mula Main' : 'Next',
                  key: const ValueKey('tutorialNext'),
                  compact: true,
                  icon: last
                      ? Icons.play_arrow_rounded
                      : Icons.arrow_forward_rounded,
                  onTap: onNext)),
        ]),
      );

      return Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1160),
          child: Column(children: [
            Row(children: [
              Expanded(
                  child: Text(
                      'NOTA TOPIK ${topic + 1}  ·  ${topicNoteTitles[topic]}',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 15,
                          fontWeight: FontWeight.w900,
                          shadows: [
                            Shadow(color: Color(0xff174955), blurRadius: 3)
                          ]))),
              const SizedBox(width: 8),
              Tooltip(
                message: 'Sudah tahu? Terus ke peringkat permainan',
                child: TextButton.icon(
                  key: const ValueKey('tutorialSkip'),
                  onPressed: onSkip,
                  icon: const Icon(Icons.skip_next_rounded, size: 20),
                  label: const Text('Skip'),
                  style: TextButton.styleFrom(
                      backgroundColor: const Color(0xffe5f6ed),
                      foregroundColor: ink,
                      minimumSize: const Size(80, 44),
                      textStyle: const TextStyle(
                          fontFamily: 'Nunito', fontWeight: FontWeight.w900)),
                ),
              ),
            ]),
            SizedBox(height: gap),
            Expanded(
              child: wide
                  ? Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                          SizedBox(
                              width:
                                  (constraints.maxWidth * .26).clamp(170, 285),
                              child: Column(children: [
                                if (constraints.maxHeight >= 380) ...[
                                  guide(small: false),
                                  const SizedBox(height: 6)
                                ],
                                Expanded(child: heroImage),
                              ])),
                          SizedBox(width: gap),
                          Expanded(
                              child: Column(children: [
                            Expanded(child: noteCard),
                            SizedBox(height: gap),
                            _FooterSurface(child: footer)
                          ])),
                        ])
                  : Column(children: [
                      SizedBox(
                          height: tight ? 110 : 165,
                          child: Row(children: [
                            SizedBox(width: tight ? 92 : 125, child: heroImage),
                            const SizedBox(width: 10),
                            Expanded(child: guide(small: true)),
                          ])),
                      SizedBox(height: gap),
                      Expanded(child: noteCard),
                      SizedBox(height: gap),
                      _FooterSurface(child: footer),
                    ]),
            ),
          ]),
        ),
      );
    }));
  }
}

class _FooterSurface extends StatelessWidget {
  const _FooterSurface({required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.fromLTRB(8, 3, 8, 4),
        decoration: BoxDecoration(
            color: const Color(0xfff8f0d8),
            borderRadius: BorderRadius.circular(18)),
        child: child,
      );
}

class _ExampleCard extends StatelessWidget {
  const _ExampleCard({required this.example});
  final NoteExample example;
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xffb9d9d3))),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          if (example.jawi.isNotEmpty) ...[
            JawiText(example.jawi, size: 30),
            const SizedBox(height: 3)
          ],
          Text(example.rumi,
              textAlign: TextAlign.center,
              style: const TextStyle(
                  fontSize: 16, color: ink, fontWeight: FontWeight.w900)),
          const SizedBox(height: 5),
          Text(example.hint,
              textAlign: TextAlign.center,
              style: const TextStyle(
                  fontSize: 13, color: Color(0xff4f7074), height: 1.3)),
        ]),
      );
}

class _NoteScroller extends StatefulWidget {
  const _NoteScroller({super.key, required this.child});
  final Widget child;
  @override
  State<_NoteScroller> createState() => _NoteScrollerState();
}

class _NoteScrollerState extends State<_NoteScroller> {
  final controller = ScrollController();
  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scrollbar(
        controller: controller,
        thumbVisibility: true,
        child: SingleChildScrollView(
          controller: controller,
          child: widget.child,
        ),
      );
}

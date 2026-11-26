import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../data/learning_topics.dart';
import 'widgets.dart';

const topicIcons = [
  Icons.extension_rounded,
  Icons.auto_stories_rounded,
  Icons.public_rounded,
];
const topicColors = [Color(0xff087d88), Color(0xff7851ac), Color(0xffb97812)];

/// Separate artwork for each orientation avoids cropping the garden frame.
class LearningHomeBackdrop extends StatelessWidget {
  const LearningHomeBackdrop({super.key});

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
        child: LayoutBuilder(builder: (context, constraints) {
          final portrait = constraints.maxHeight > constraints.maxWidth;
          return Stack(fit: StackFit.expand, children: [
            Image.asset(
              portrait
                  ? 'assets/art/home_garden_portrait.png'
                  : 'assets/art/home_garden_landscape.png',
              fit: BoxFit.cover,
              gaplessPlayback: true,
              errorBuilder: (_, error, trace) =>
                  const ColoredBox(color: Color(0xffe7f5ef)),
            ),
            const DecoratedBox(
                decoration: BoxDecoration(
              gradient: RadialGradient(
                center: Alignment(0, -.25),
                radius: .85,
                colors: [Color(0x65fffbed), Color(0x10fffbed)],
              ),
            )),
          ]);
        }),
      );
}

class TopicLogo extends StatelessWidget {
  const TopicLogo(this.index, {super.key, this.size = 52});
  final int index;
  final double size;
  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: topicColors[index].withValues(alpha: .12),
          borderRadius: BorderRadius.circular(size * .3),
        ),
        child: Icon(topicIcons[index],
            color: topicColors[index], size: size * .55),
      );
}

class StudyChildren extends StatefulWidget {
  const StudyChildren({super.key});
  @override
  State<StudyChildren> createState() => _StudyChildrenState();
}

class _StudyChildrenState extends State<StudyChildren>
    with SingleTickerProviderStateMixin {
  late final AnimationController motion = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 4),
  );
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      motion.stop();
      motion.value = 0;
    } else if (!motion.isAnimating) {
      motion.repeat();
    }
  }

  @override
  void dispose() {
    motion.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: motion,
        child: Image.asset(
          'assets/art/study_children.png',
          fit: BoxFit.contain,
          semanticLabel: 'Murid lelaki dan perempuan duduk belajar bersama',
        ),
        builder: (_, child) {
          final wave = math.sin(motion.value * math.pi * 2);
          return Transform.translate(
            offset: Offset(0, wave * 4),
            child: Transform.rotate(angle: wave * .007, child: child),
          );
        },
      );
}

/// Fitted composition keeps the home menu visible in both phone orientations.
class LearningHome extends StatelessWidget {
  const LearningHome({
    super.key,
    required this.onTopic,
    required this.onScoreboard,
    required this.onSettings,
    required this.onHelp,
    required this.playerName,
  });
  final ValueChanged<int> onTopic;
  final VoidCallback onScoreboard, onSettings, onHelp;
  final String playerName;
  @override
  Widget build(BuildContext context) => LayoutBuilder(
        builder: (context, c) {
          final portrait = c.maxWidth < 700;
          final width = portrait ? 390.0 : 1060.0;
          final height = portrait ? 720.0 : 530.0;
          final selector = PopupMenuButton<int>(
            key: const ValueKey('topicDropdown'),
            tooltip: 'Pilih topik pelajaran',
            position: PopupMenuPosition.under,
            constraints: BoxConstraints(
              minWidth: math.min(300, c.maxWidth),
              maxWidth: math.min(520, c.maxWidth),
            ),
            onSelected: onTopic,
            itemBuilder: (_) => List.generate(
              learningTopics.length,
              (i) => PopupMenuItem<int>(
                value: i,
                height: 90,
                key: ValueKey('topicOption$i'),
                child: Row(
                  children: [
                    TopicLogo(i, size: 44),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'TOPIK ${i + 1}',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w900,
                              color: topicColors[i],
                            ),
                          ),
                          Text(
                            learningTopics[i].shortTitle,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Icon(Icons.chevron_right_rounded, color: teal),
                  ],
                ),
              ),
            ),
            child: Semantics(
              button: true,
              label: 'Pilih topik pelajaran',
              child: Container(
                padding: const EdgeInsets.all(19),
                decoration: BoxDecoration(
                  color: teal,
                  borderRadius: BorderRadius.circular(22),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x22087d88),
                      offset: Offset(0, 6),
                      blurRadius: 16,
                    ),
                  ],
                ),
                child: const Row(
                  children: [
                    Icon(Icons.menu_book_rounded, color: Colors.white),
                    SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Pilih topik pelajaran',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 19,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                    Icon(Icons.expand_more_rounded, color: Colors.white),
                  ],
                ),
              ),
            ),
          );
          final intro = Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment:
                portrait ? CrossAxisAlignment.center : CrossAxisAlignment.start,
            children: [
              Text(
                'BELAJAR • BERMAIN • BERJAYA',
                style: TextStyle(
                  color: teal,
                  fontSize: portrait ? 12 : 13,
                  letterSpacing: 1.5,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'MARI BELAJAR\nJAWI',
                textAlign: portrait ? TextAlign.center : TextAlign.left,
                style: TextStyle(
                  fontSize: portrait ? 40 : 54,
                  height: 1.04,
                  fontWeight: FontWeight.w900,
                  color: ink,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Tahun 3',
                style: TextStyle(
                  fontSize: 30,
                  color: Color(0xffb97812),
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                playerName.isEmpty
                    ? 'Jom terokai dunia Jawi bersama!'
                    : 'Selamat kembali, $playerName!',
                textAlign: portrait ? TextAlign.center : TextAlign.left,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 17, color: ink),
              ),
            ],
          );
          final actions = Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _HomeAction(
                'Scoreboard',
                Icons.emoji_events_rounded,
                onScoreboard,
                const ValueKey('homeScoreboardButton'),
              ),
              const SizedBox(width: 12),
              _HomeAction('Panduan', Icons.help_outline_rounded, onHelp, null),
              const SizedBox(width: 12),
              _HomeAction(
                'Tetapan',
                Icons.settings_rounded,
                onSettings,
                const ValueKey('homeSettingsButton'),
              ),
            ],
          );
          return Center(
            child: FittedBox(
              fit: BoxFit.contain,
              child: SizedBox(
                width: width,
                height: height,
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: portrait
                      ? Column(
                          children: [
                            intro,
                            const Expanded(child: StudyChildren()),
                            selector,
                            const SizedBox(height: 16),
                            actions,
                            const SizedBox(height: 12),
                            const _LessonCount(),
                          ],
                        )
                      : Row(
                          children: [
                            Expanded(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  intro,
                                  const SizedBox(height: 26),
                                  selector,
                                  const SizedBox(height: 20),
                                  actions,
                                  const SizedBox(height: 20),
                                  const _LessonCount(),
                                ],
                              ),
                            ),
                            const SizedBox(width: 24),
                            const Expanded(child: StudyChildren()),
                          ],
                        ),
                ),
              ),
            ),
          );
        },
      );
}

class _HomeAction extends StatelessWidget {
  const _HomeAction(this.label, this.icon, this.onTap, Key? key)
      : super(key: key);
  final String label;
  final IconData icon;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton.filledTonal(
            tooltip: label,
            onPressed: onTap,
            style: IconButton.styleFrom(
              backgroundColor: const Color(0xffe3eeea),
              foregroundColor: teal,
              fixedSize: const Size(50, 50),
            ),
            icon: Icon(icon),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800),
          ),
        ],
      );
}

class TopicUnits extends StatelessWidget {
  const TopicUnits({super.key, required this.topicIndex, required this.onUnit});
  final int topicIndex;
  final ValueChanged<LearningUnit> onUnit;
  @override
  Widget build(BuildContext context) {
    final topic = learningTopics[topicIndex];
    return Paper(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              TopicLogo(topicIndex),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'TOPIK ${topicIndex + 1}',
                      style: TextStyle(
                        color: topicColors[topicIndex],
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    Text(
                      topic.shortTitle,
                      style: const TextStyle(
                        fontSize: 25,
                        height: 1.15,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Text('Pilih unit pembelajaran', style: TextStyle(fontSize: 16)),
          const SizedBox(height: 14),
          ...List.generate(topic.units.length, (i) {
            final unit = topic.units[i];
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Material(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  key: ValueKey(unit.id),
                  onTap: () => onUnit(unit),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        CircleAvatar(
                          backgroundColor: topicColors[topicIndex],
                          foregroundColor: Colors.white,
                          child: Text('${i + 1}'),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                unit.title,
                                style: const TextStyle(
                                  fontSize: 19,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                              Text(
                                '${unit.lesson} • m/s ${unit.pages}',
                                style: const TextStyle(fontSize: 13),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                unit.opensSilangJawi
                                    ? 'Main SilangJawi • 18 tahap'
                                    : 'Lihat ruang tahap • Akan datang',
                                style: TextStyle(
                                  color: unit.opensSilangJawi
                                      ? teal
                                      : Colors.blueGrey,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Icon(Icons.chevron_right_rounded, color: teal),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}

class UnitStagePlaceholder extends StatelessWidget {
  const UnitStagePlaceholder({super.key, required this.unit});
  final LearningUnit unit;
  @override
  Widget build(BuildContext context) => Paper(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.auto_stories_rounded, size: 64, color: teal),
            const SizedBox(height: 12),
            Text(
              unit.title,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w900),
            ),
            Text('${unit.lesson} • m/s ${unit.pages}'),
            const SizedBox(height: 22),
            const Text(
              'Ruang pilihan tahap',
              style: TextStyle(fontSize: 21, fontWeight: FontWeight.w900),
            ),
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: const Color(0xffe8efeb),
                borderRadius: BorderRadius.circular(18),
              ),
              child: const Column(
                children: [
                  Icon(
                    Icons.hourglass_empty_rounded,
                    size: 35,
                    color: Colors.blueGrey,
                  ),
                  SizedBox(height: 12),
                  Text(
                    'Akan datang',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Tahap dan aktiviti permainan untuk unit ini akan ditambah kemudian.',
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ],
        ),
      );
}

class _LessonCount extends StatelessWidget {
  const _LessonCount();
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
            color: const Color(0xe6fff7df),
            borderRadius: BorderRadius.circular(8)),
        child: const Text('3 topik • 7 unit pelajaran',
            style: TextStyle(color: teal, fontWeight: FontWeight.w700)),
      );
}

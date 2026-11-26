import 'package:flutter/material.dart';
import 'widgets.dart';

const rewardImages = [
  'assets/art/reward_kaabah.png',
  'assets/art/reward_tower_bridge.png',
  'assets/art/reward_treasure.png',
];
const rewardNames = ['Kaabah', 'Tower Bridge', 'Harta Karun'];

/// Six stage-specific tiles reveal one continuous illustration per chapter.
class RewardPuzzle extends StatelessWidget {
  const RewardPuzzle(
      {super.key,
      required this.chapter,
      required this.pieces,
      this.newPiece,
      this.compact = false});
  final int chapter;
  final Set<int> pieces;
  final int? newPiece;
  final bool compact;
  @override
  Widget build(BuildContext context) => Semantics(
        label:
            'Puzzle ${pieces.length == 6 ? rewardNames[chapter] : 'misteri'}, ${pieces.length} daripada 6 kepingan',
        child: ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: AspectRatio(
            aspectRatio: 1.5,
            child: LayoutBuilder(
                builder: (_, c) => Stack(
                      fit: StackFit.expand,
                      children: [
                        Image.asset(rewardImages[chapter],
                            fit: BoxFit.cover, excludeFromSemantics: true),
                        for (var tile = 0; tile < 6; tile++)
                          Positioned(
                              left: (tile % 3) * c.maxWidth / 3,
                              top: (tile ~/ 3) * c.maxHeight / 2,
                              width: c.maxWidth / 3,
                              height: c.maxHeight / 2,
                              child: _tile(tile)),
                      ],
                    )),
          ),
        ),
      );
  Widget _tile(int tile) {
    final earned = pieces.contains(tile);
    final cover = Container(
      decoration: BoxDecoration(
          color: const Color(0xff175461),
          border: Border.all(color: const Color(0xff70a8ad), width: 1)),
      child: Center(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
        Icon(Icons.extension_rounded,
            color: const Color(0xff89c5c8), size: compact ? 20 : 32),
        Text('${tile + 1}',
            style: TextStyle(
                color: Colors.white,
                fontSize: compact ? 11 : 17,
                fontWeight: FontWeight.w900)),
      ])),
    );
    if (!earned)
      return Semantics(
          label: 'Kepingan ${tile + 1} belum diperoleh', child: cover);
    if (tile == newPiece) {
      return TweenAnimationBuilder<double>(
          key: ValueKey('reveal-$chapter-$tile'),
          tween: Tween(begin: 1, end: 0),
          duration: const Duration(milliseconds: 1000),
          child: cover,
          builder: (_, value, child) => Opacity(opacity: value, child: child));
    }
    return ExcludeSemantics(
        child: DecoratedBox(
            decoration: BoxDecoration(
                border: pieces.length == 6
                    ? null
                    : Border.all(color: cream.withAlpha(160), width: .7))));
  }
}

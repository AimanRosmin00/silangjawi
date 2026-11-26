import 'dart:math' as math;
import 'package:flutter/material.dart' hide Badge;
import 'widgets.dart';
import 'hero_scene.dart';

const _unusedPlaces = ['Taman Awalan', 'Desa Akhiran', 'Kota Apitan'];
const _colors = [Color(0xff3f8660), Color(0xffb88834), Color(0xff71639d)];
const _landmarks = [
  Icons.park_rounded,
  Icons.cottage_rounded,
  Icons.castle_rounded
];

// Give the longer Vokal Berganding heading room above its island. In
// portrait, reserve the same space after island two so the heading stays clear.
double _regionTop(int region, bool vertical, double labelLift) => vertical
    ? region * 310.0 + (region == 2 ? labelLift : 0)
    : (region == 1 ? 0.0 : 100.0);

/// The same island backdrop stays behind this original connected stage map.
/// Portrait stacks the regions; landscape shows one continuous three-island route.
class BunyiIslandsMap extends StatelessWidget {
  const BunyiIslandsMap(
      {super.key,
      required this.stars,
      required this.hero,
      required this.player,
      required this.isOpen,
      required this.onStage,
      required this.onPractice,
      required this.onRead,
      required this.onBank,
      this.bunyi = true});
  final bool bunyi;
  List<String> get places => bunyi
      ? const ['Pulau Diftong', 'Pulau Kata Ganda', 'Pulau Vokal Berganding']
      : _unusedPlaces;
  List<Color> get colors => bunyi
      ? const [Color(0xff268c98), Color(0xffc47157), Color(0xff557caf)]
      : _colors;
  List<IconData> get landmarks => bunyi
      ? const [Icons.waves_rounded, Icons.forest_rounded, Icons.water_rounded]
      : _landmarks;
  final Map<String, int> stars;
  final String hero, player;
  final bool Function(int) isOpen;
  final ValueChanged<int> onStage;
  final VoidCallback onPractice, onRead, onBank;

  int _completed(int region) => List.generate(6, (i) => i)
      .where((i) => stars.containsKey('$region-$i'))
      .length;

  String _subtitle(int region) => '${_completed(region)}/6 tahap • ${bunyi ? [
      'Bunyi ai, au dan oi',
      'Perkataan berulang',
      'Dua vokal berasingan'
    ][region] : region == 2 ? 'Bos campuran imbuhan' : region == 0 ? 'Imbuhan di awal kata' : 'Imbuhan di akhir kata'}';

  double _headingLift(BuildContext context, double width) {
    if (!bunyi) return 0;
    double textHeight(String text, TextStyle style) {
      final painter = TextPainter(
          text: TextSpan(
              text: text,
              style: DefaultTextStyle.of(context).style.merge(style)),
          textScaler: MediaQuery.textScalerOf(context),
          textDirection: Directionality.of(context))
        // Card margins, padding, border, icon and icon gap.
        ..layout(maxWidth: width - 105);
      final height = painter.height;
      painter.dispose();
      return height;
    }

    final textHeightTotal = textHeight(places[2],
            const TextStyle(fontSize: 22, fontWeight: FontWeight.w900)) +
        textHeight(_subtitle(2), const TextStyle(fontSize: 11));
    final cardHeight = math.max(35.0, textHeightTotal) + 22;
    // End the card above the island and the hero on its highest stage.
    return math.max(40.0, cardHeight - 60);
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: (context, c) {
        final vertical = c.maxWidth < 700;
        final width = vertical ? math.min(420.0, c.maxWidth) : 1080.0;
        final labelLift = _headingLift(context, vertical ? width : 360);
        final boardHeight = vertical ? 940.0 + labelLift : 465.0;
        final current = List.generate(18, (i) => i).firstWhere(
            (i) => !stars.containsKey('${i ~/ 6}-${i % 6}'),
            orElse: () => 17);
        final content = SizedBox(
            width: width,
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Text(
                  bunyi
                      ? 'Jelajah Jawi: Misi Pulau Bunyi'
                      : 'Jelajah Jawi: Misi Kata Imbuhan',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                      shadows: [Shadow(color: ink, blurRadius: 5)])),
              const SizedBox(height: 5),
              Badge(
                  '$player • ${stars.length}/18 tahap • ${stars.values.fold<int>(0, (a, b) => a + b)}/54',
                  icon: Icons.star),
              const SizedBox(height: 10),
              Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 10,
                  runSpacing: 8,
                  children: [
                    GameButton('Bank Perkataan',
                        compact: true, icon: Icons.menu_book, onTap: onBank),
                    GameButton('Latihan Perkataan',
                        compact: true,
                        icon: Icons.auto_stories,
                        onTap: onRead,
                        color: gold),
                  ]),
              const SizedBox(height: 12),
              SizedBox(
                  height: boardHeight,
                  child: Stack(children: [
                    Positioned.fill(
                        child: CustomPaint(
                            painter: _MapPainter(vertical, bunyi, labelLift))),
                    for (var region = 0; region < 3; region++)
                      Positioned(
                          left: vertical ? 0 : region * 360.0,
                          top: _regionTop(region, vertical, labelLift),
                          width: vertical ? width : 360,
                          height: 310,
                          child: _region(region, vertical ? width : 360,
                              current, labelLift)),
                  ])),
              const SizedBox(height: 4),
              const Text(
                  'Jelajah laluan laut • Selesaikan setiap pulau untuk membuka pulau seterusnya',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                      color: Colors.white, fontWeight: FontWeight.w800)),
            ]));
        return vertical
            ? SingleChildScrollView(child: Center(child: content))
            : Center(child: FittedBox(fit: BoxFit.contain, child: content));
      });

  Widget _region(int region, double width, int current, double labelLift) {
    return Stack(clipBehavior: Clip.none, children: [
      Positioned(
        top: 5 - (region == 2 ? labelLift : 0),
        left: 18,
        right: 18,
        child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
                color: gold,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: gold, width: 3),
                boxShadow: const [
                  BoxShadow(color: Color(0x33000000), blurRadius: 8)
                ]),
            child: Row(children: [
              Icon(landmarks[region], color: colors[region], size: 35),
              const SizedBox(width: 8),
              Expanded(
                  child: Column(children: [
                Text(places[region],
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                        fontSize: 22, fontWeight: FontWeight.w900)),
                Text(_subtitle(region), style: const TextStyle(fontSize: 11)),
              ]))
            ])),
      ),
      for (var local = 0; local < 6; local++)
        Positioned(
            left: _point(local, width, bunyi).dx - 29,
            top: _point(local, width, bunyi).dy - 29,
            width: 58,
            height: 79,
            child: _node(region * 6 + local)),
      if (current ~/ 6 == region)
        Positioned(
            left: _point(current % 6, width, bunyi).dx - 18,
            top: _point(current % 6, width, bunyi).dy - 58,
            width: 36,
            height: 46,
            child: IgnorePointer(child: HeroAvatar(hero: hero, active: false))),
    ]);
  }

  Widget _node(int index) {
    final open = isOpen(index),
        count = stars['${index ~/ 6}-${index % 6}'] ?? 0;
    final boss = index % 6 == 5;
    return Column(children: [
      Tooltip(
          message:
              '${places[index ~/ 6]} • ${boss ? 'Bos' : 'Tahap ${index % 6 + 1}'}${open ? '' : ' • Terkunci'}',
          child: Semantics(
              label: 'Tahap ${index + 1}${open ? '' : ', terkunci'}',
              button: true,
              child: Material(
                  color: count > 0
                      ? green
                      : open
                          ? gold
                          : const Color(0xff637b7b),
                  shape: const CircleBorder(
                      side: BorderSide(color: gold, width: 3)),
                  elevation: 5,
                  child: InkWell(
                      key: ValueKey('bunyiStage$index'),
                      customBorder: const CircleBorder(),
                      onTap: open ? () => onStage(index) : null,
                      child: SizedBox(
                          width: 58,
                          height: 58,
                          child: Center(
                              child: !open
                                  ? const Icon(Icons.lock_rounded,
                                      color: Colors.white)
                                  : boss
                                      ? const Icon(Icons.shield_rounded,
                                          color: ink, size: 30)
                                      : Text('${index + 1}',
                                          style: const TextStyle(
                                              fontSize: 23,
                                              fontWeight: FontWeight.w900,
                                              color: ink)))))))),
      const SizedBox(height: 2),
      if (count > 0)
        StarRow(count, size: 15)
      else
        Text(boss ? 'BOS' : '${index + 1}',
            style: const TextStyle(
                fontSize: 11,
                color: Colors.white,
                fontWeight: FontWeight.w900)),
    ]);
  }
}

Offset _point(int index, double width, [bool bunyi = true]) => Offset(
    width * [0.15, 0.38, 0.76, 0.85, 0.55, 0.20][index],
    [175.0, 132.0, 150.0, 225.0, 265.0, 245.0][index]);

class _MapPainter extends CustomPainter {
  const _MapPainter(this.vertical, this.bunyi, this.labelLift);
  final bool vertical, bunyi;
  final double labelLift;
  @override
  void paint(Canvas canvas, Size size) {
    final w = vertical ? size.width : size.width / 3;
    Offset origin(int region) => Offset(
        vertical ? 0 : region * w, _regionTop(region, vertical, labelLift));
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    // Bridges connect the exit of each island to the start of the next.
    for (var r = 0; r < 2; r++) {
      final start = origin(r) + _point(5, w, bunyi),
          end = origin(r + 1) + _point(0, w, bunyi);
      final bridge = Path()..moveTo(start.dx, start.dy);
      if (vertical) {
        bridge.lineTo(end.dx, end.dy);
      } else {
        bridge.cubicTo(start.dx + 80, start.dy + 60, end.dx - 65, end.dy + 80,
            end.dx - 45, end.dy);
        bridge.lineTo(end.dx, end.dy);
      }
      for (final metric in bridge.computeMetrics()) {
        for (double distance = 0; distance < metric.length; distance += 17) {
          canvas.drawPath(
              metric.extractPath(
                  distance, math.min(distance + 8, metric.length)),
              Paint()
                ..style = PaintingStyle.stroke
                ..strokeWidth = 5
                ..strokeCap = StrokeCap.round
                ..color = cream);
        }
      }
    }
    for (var r = 0; r < 3; r++) {
      final o = origin(r);
      final shape = Path()
        ..moveTo(o.dx + w * .1, o.dy + 160)
        ..cubicTo(o.dx + w * .02, o.dy + 95, o.dx + w * .5, o.dy + 75,
            o.dx + w * .72, o.dy + 105)
        ..cubicTo(o.dx + w * .98, o.dy + 115, o.dx + w, o.dy + 220,
            o.dx + w * .9, o.dy + 270)
        ..cubicTo(o.dx + w * .72, o.dy + 320, o.dx + w * .28, o.dy + 310,
            o.dx + w * .1, o.dy + 275)
        ..cubicTo(o.dx - w * .04, o.dy + 240, o.dx + w * .03, o.dy + 190,
            o.dx + w * .1, o.dy + 160)
        ..close();
      canvas.drawPath(shape.shift(const Offset(0, 10)),
          Paint()..color = const Color(0xff685847));
      canvas.drawPath(shape, Paint()..color = const Color(0xffedcf8c));
      canvas.drawPath(
          shape,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 10
            ..color = const Color(0x998be8e8));
      canvas.save();
      canvas.translate(o.dx + w / 2, o.dy + 200);
      canvas.scale(.88, .87);
      canvas.translate(-o.dx - w / 2, -o.dy - 200);
      canvas.drawPath(
          shape,
          Paint()
            ..color = const [
              Color(0xff4d9b77),
              Color(0xff80974d),
              Color(0xff528b9a)
            ][r]);
      canvas.restore();
      // Lagoon and tiny decorative trees in the center of each island.
      canvas.drawOval(
          Rect.fromCenter(
              center: o + Offset(w * .53, 207), width: 58, height: 27),
          Paint()..color = const Color(0xff8ddadd));
      for (final dx in [.32, .66]) {
        canvas.drawRect(Rect.fromLTWH(o.dx + w * dx - 2, o.dy + 185, 5, 18),
            Paint()..color = const Color(0xff8c6740));
        canvas.drawCircle(o + Offset(w * dx, 180), 12,
            Paint()..color = const Color(0xff276a48));
        canvas.drawCircle(o + Offset(w * dx - 7, 182), 8,
            Paint()..color = const Color(0xff38825c));
      }
      final path = Path()
        ..moveTo((o + _point(0, w, bunyi)).dx, (o + _point(0, w, bunyi)).dy);
      for (var i = 1; i < 6; i++) {
        final p = o + _point(i, w, bunyi);
        path.lineTo(p.dx, p.dy);
      }
      canvas.drawPath(
          path,
          line
            ..color = const Color(0xffe0ba7a)
            ..strokeWidth = 14);
      canvas.drawPath(
          path,
          line
            ..color = cream
            ..strokeWidth = 5);
    }
  }

  @override
  bool shouldRepaint(covariant _MapPainter oldDelegate) =>
      vertical != oldDelegate.vertical ||
      bunyi != oldDelegate.bunyi ||
      labelLift != oldDelegate.labelLift;
}

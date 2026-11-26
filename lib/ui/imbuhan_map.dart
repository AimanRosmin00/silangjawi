import 'dart:math' as math;
import 'package:flutter/material.dart' hide Badge;
import 'widgets.dart';
import 'hero_scene.dart';

const imbuhanPlaces = ['Taman Awalan', 'Desa Akhiran', 'Kota Apitan'];
const _colors = [Color(0xff3f8660), Color(0xffb88834), Color(0xff71639d)];
const _landmarks = [
  Icons.park_rounded,
  Icons.cottage_rounded,
  Icons.castle_rounded
];

/// The same island backdrop stays behind this original connected stage map.
/// Portrait stacks the regions; landscape shows one continuous three-island route.
class ImbuhanMap extends StatelessWidget {
  const ImbuhanMap(
      {super.key,
      required this.stars,
      required this.hero,
      required this.player,
      required this.isOpen,
      required this.onStage,
      required this.onPractice,
      required this.onRead,
      required this.onBank,
      this.bunyi = false});
  final bool bunyi;
  List<String> get places => bunyi
      ? const ['Pulau Diftong', 'Pulau Kata Ganda', 'Pulau Vokal Berganding']
      : imbuhanPlaces;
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

  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: (context, c) {
        final vertical = c.maxWidth < 700;
        final width = vertical ? math.min(420.0, c.maxWidth) : 1080.0;
        final boardHeight = vertical ? 940.0 : 365.0;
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
                        child:
                            CustomPaint(painter: _MapPainter(vertical, bunyi))),
                    for (var region = 0; region < 3; region++)
                      Positioned(
                          left: vertical ? 0 : region * 360.0,
                          top: vertical ? region * 310.0 : 0,
                          width: vertical ? width : 360,
                          height: 310,
                          child:
                              _region(region, vertical ? width : 360, current)),
                  ])),
              const SizedBox(height: 4),
              const Text(
                  'Selesaikan tahap untuk membuka laluan seterusnya. Nod berperisai ialah bos.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                      color: Colors.white, fontWeight: FontWeight.w800)),
            ]));
        return vertical
            ? SingleChildScrollView(child: Center(child: content))
            : Center(child: FittedBox(fit: BoxFit.contain, child: content));
      });

  Widget _region(int region, double width, int current) {
    final completed = List.generate(6, (i) => i)
        .where((i) => stars.containsKey('$region-$i'))
        .length;
    return Stack(children: [
      Positioned(
        top: 5,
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
                Text(
                    '$completed/6 tahap • ${bunyi ? [
                        'Bunyi ai, au dan oi',
                        'Perkataan berulang',
                        'Dua vokal berasingan'
                      ][region] : region == 2 ? 'Bos campuran imbuhan' : region == 0 ? 'Imbuhan di awal kata' : 'Imbuhan di akhir kata'}',
                    style: const TextStyle(fontSize: 11)),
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
            left: _point(current % 6, width, bunyi).dx - 30,
            top: _point(current % 6, width, bunyi).dy - 99,
            width: 60,
            height: 65,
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
                      key:
                          ValueKey('${bunyi ? 'bunyi' : 'imbuhan'}Stage$index'),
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

Offset _point(int index, double width, [bool bunyi = false]) => Offset(
    width *
        (bunyi
            ? [0.16, 0.16, 0.5, 0.5, 0.84, 0.84]
            : [0.16, 0.5, 0.84, 0.84, 0.5, 0.16])[index],
    bunyi
        ? [155.0, 255.0, 255.0, 155.0, 155.0, 255.0][index]
        : index < 3
            ? 155
            : 255);

class _MapPainter extends CustomPainter {
  const _MapPainter(this.vertical, this.bunyi);
  final bool vertical, bunyi;
  @override
  void paint(Canvas canvas, Size size) {
    final w = vertical ? size.width : size.width / 3;
    Offset origin(int region) =>
        vertical ? Offset(0, region * 310.0) : Offset(region * w, 0);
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
        bridge.cubicTo(start.dx, 355, end.dx - 45, 355, end.dx - 45, end.dy);
        bridge.lineTo(end.dx, end.dy);
      }
      canvas.drawPath(
          bridge,
          line
            ..color = const Color(0xff634524)
            ..strokeWidth = 22);
      canvas.drawPath(
          bridge,
          line
            ..color = gold
            ..strokeWidth = 13);
    }
    for (var r = 0; r < 3; r++) {
      final o = origin(r);
      final land = Rect.fromLTWH(o.dx + 8, o.dy + 93, w - 16, 214);
      canvas.drawRRect(
          RRect.fromRectAndRadius(
              land.shift(const Offset(0, 9)), const Radius.circular(65)),
          Paint()..color = const Color(0xff626b45));
      canvas.drawRRect(
          RRect.fromRectAndRadius(land, const Radius.circular(65)),
          Paint()
            ..color = (bunyi
                    ? const [
                        Color(0xff268c98),
                        Color(0xffc47157),
                        Color(0xff557caf)
                      ][r]
                    : _colors[r])
                .withValues(alpha: .95));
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
      vertical != oldDelegate.vertical || bunyi != oldDelegate.bunyi;
}

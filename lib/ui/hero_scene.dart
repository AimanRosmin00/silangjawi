import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'widgets.dart';

String heroAsset(String hero) =>
    'assets/art/hero_${hero == 'girl' ? 'girl' : 'boy'}.png';

/// Small breathing, swaying and floating motion; no continuously flashing light.
class HeroAvatar extends StatefulWidget {
  const HeroAvatar({super.key, required this.hero, this.active = true});
  final String hero;
  final bool active;
  @override
  State<HeroAvatar> createState() => _HeroAvatarState();
}

class _HeroAvatarState extends State<HeroAvatar>
    with SingleTickerProviderStateMixin {
  late final AnimationController idle = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 3200));
  bool reducedMotion = false;
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    reducedMotion = MediaQuery.disableAnimationsOf(context);
    syncMotion();
  }

  @override
  void didUpdateWidget(covariant HeroAvatar oldWidget) {
    super.didUpdateWidget(oldWidget);
    syncMotion();
  }

  void syncMotion() {
    if (widget.active && !reducedMotion) {
      if (!idle.isAnimating) idle.repeat();
    } else {
      idle.stop();
    }
  }

  @override
  void dispose() {
    idle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Semantics(
        image: true,
        label: widget.hero == 'girl'
            ? 'Avatar hero perempuan'
            : 'Avatar hero lelaki',
        child: RepaintBoundary(
            child: AnimatedBuilder(
          animation: idle,
          child: Image.asset(heroAsset(widget.hero),
              fit: BoxFit.contain,
              alignment: Alignment.bottomCenter,
              gaplessPlayback: true),
          builder: (_, child) {
            final wave =
                reducedMotion ? 0.0 : math.sin(idle.value * math.pi * 2);
            return Transform.translate(
                offset: Offset(0, wave * 4),
                child: Transform.rotate(
                    angle: wave * .018,
                    alignment: Alignment.bottomCenter,
                    child:
                        Transform.scale(scale: 1 + wave * .012, child: child)));
          },
        )),
      );
}

/// Owns the attack timeline. Completion, rather than an arbitrary delay in the
/// game state, determines when a winning attack may open the results screen.
class BattleArena extends StatefulWidget {
  const BattleArena(
      {super.key,
      required this.hero,
      required this.attackSerial,
      required this.attacking,
      required this.word,
      required this.damage,
      required this.onAttackComplete});
  final String hero, word;
  final int attackSerial, damage;
  final bool attacking;
  final ValueChanged<int> onAttackComplete;
  @override
  State<BattleArena> createState() => _BattleArenaState();
}

class _BattleArenaState extends State<BattleArena>
    with SingleTickerProviderStateMixin {
  late final AnimationController attack = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 1250))
    ..addStatusListener((status) {
      if (status == AnimationStatus.completed && widget.attacking) {
        widget.onAttackComplete(widget.attackSerial);
      }
    });
  @override
  void initState() {
    super.initState();
    if (widget.attacking) attack.forward(from: 0);
  }

  @override
  void didUpdateWidget(covariant BattleArena oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.attacking &&
        (!oldWidget.attacking ||
            oldWidget.attackSerial != widget.attackSerial)) {
      attack.forward(from: 0);
    }
  }

  @override
  void dispose() {
    attack.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduced = MediaQuery.disableAnimationsOf(context);
    return RepaintBoundary(
        child: ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: DecoratedBox(
        decoration: const BoxDecoration(
            gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xffd6f2f2), Color(0xfff9eac4)])),
        child: LayoutBuilder(
            builder: (_, c) => AnimatedBuilder(
                  animation: attack,
                  builder: (_, __) {
                    final t = attack.value;
                    final firing = widget.attacking;
                    final flight = ((t - .2) / .45).clamp(0.0, 1.0);
                    final impact = ((t - .65) / .35).clamp(0.0, 1.0);
                    final lunge = firing && !reduced
                        ? math.sin(t * math.pi) * c.maxWidth * .055
                        : 0.0;
                    final shake = firing && t > .65 && !reduced
                        ? math.sin(impact * math.pi * 7) * (1 - impact) * 7
                        : 0.0;
                    return Stack(fit: StackFit.expand, children: [
                      Positioned(
                          left: 12,
                          right: 12,
                          bottom: 5,
                          child: Container(
                              height: 9,
                              decoration: BoxDecoration(
                                  color: teal.withAlpha(26),
                                  borderRadius: BorderRadius.circular(100)))),
                      Positioned(
                          left: c.maxWidth * .02 + lunge,
                          bottom: 0,
                          width: c.maxWidth * .38,
                          height: c.maxHeight * .95,
                          child:
                              HeroAvatar(hero: widget.hero, active: !firing)),
                      Positioned(
                          right: c.maxWidth * .01 + shake,
                          bottom: 0,
                          width: c.maxWidth * .42,
                          height: c.maxHeight * .98,
                          child: Image.asset('assets/art/boss.png',
                              fit: BoxFit.contain)),
                      if (firing)
                        Positioned.fill(
                            child: IgnorePointer(
                                child: CustomPaint(
                                    painter: _SpellPainter(
                                        progress: t, reducedMotion: reduced)))),
                      if (firing && t >= .15 && t < .86)
                        Positioned(
                            left: c.maxWidth *
                                (reduced ? .29 : .16 + flight * .40),
                            top: c.maxHeight * .22,
                            width: c.maxWidth * .42,
                            child: Semantics(
                                liveRegion: true,
                                label: 'Serangan ejaan ${widget.word}',
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 9, vertical: 4),
                                  decoration: BoxDecoration(
                                      color: cream,
                                      borderRadius: BorderRadius.circular(14),
                                      border: Border.all(color: gold, width: 2),
                                      boxShadow: const [
                                        BoxShadow(
                                            color: Color(0x88ffce45),
                                            blurRadius: 15)
                                      ]),
                                  child: FittedBox(
                                      fit: BoxFit.scaleDown,
                                      child: JawiText(widget.word, size: 31)),
                                ))),
                      if (firing && t > .65)
                        Positioned(
                            right: 12,
                            top: 8,
                            child: Opacity(
                                opacity: (1 - impact * .65).clamp(0.0, 1.0),
                                child: Text('−${widget.damage}',
                                    style: const TextStyle(
                                        color: red,
                                        fontSize: 28,
                                        fontWeight: FontWeight.w900)))),
                    ]);
                  },
                )),
      ),
    ));
  }
}

class _SpellPainter extends CustomPainter {
  const _SpellPainter({required this.progress, required this.reducedMotion});
  final double progress;
  final bool reducedMotion;
  @override
  void paint(Canvas canvas, Size size) {
    if (progress < .15 || progress > .94) return;
    final flight = ((progress - .2) / .45).clamp(0.0, 1.0);
    final start = Offset(size.width * .28, size.height * .52);
    final end = Offset(size.width * (.30 + .48 * flight), size.height * .47);
    final path = Path()..moveTo(start.dx, start.dy);
    for (var i = 1; i <= 10; i++) {
      final p = Offset.lerp(start, end, i / 10)!;
      final jag = i == 10 || reducedMotion ? 0.0 : (i.isEven ? 8.0 : -8.0);
      path.lineTo(p.dx, p.dy + jag);
    }
    final glow = Paint()
      ..color = gold.withAlpha(140)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 9
      ..strokeCap = StrokeCap.round;
    canvas.drawPath(path, glow);
    canvas.drawPath(
        path,
        Paint()
          ..color = const Color(0xfffffff0)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3
          ..strokeCap = StrokeCap.round);
    if (progress >= .65) {
      final burst = ((progress - .65) / .29).clamp(0.0, 1.0);
      final radius = reducedMotion ? 18.0 : 8 + burst * 40;
      final paint = Paint()
        ..color = gold.withAlpha(((1 - burst) * 255).round())
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3;
      canvas.drawCircle(end, radius, paint);
      for (var i = 0; i < 8; i++) {
        final angle = i * math.pi / 4;
        final direction = Offset(math.cos(angle), math.sin(angle));
        canvas.drawLine(
            end + direction * radius, end + direction * (radius + 10), paint);
      }
    } else {
      canvas.drawCircle(end, 7, Paint()..color = gold);
      canvas.drawCircle(end, 3, Paint()..color = Colors.white);
    }
  }

  @override
  bool shouldRepaint(covariant _SpellPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.reducedMotion != reducedMotion;
}

/// Crops the existing full-body hero asset to a circular head portrait.
class HeroFace extends StatelessWidget {
  const HeroFace({super.key, required this.hero, this.size = 42});
  final String hero;
  final double size;
  @override
  Widget build(BuildContext context) => ClipOval(
      child: SizedBox(
          width: size,
          height: size,
          child: ColoredBox(
              color: const Color(0xffd6efeb),
              child: Stack(children: [
                Positioned(
                    left: -size * .7,
                    top: -size * .12,
                    width: size * 2.4,
                    child: Image.asset(heroAsset(hero), fit: BoxFit.fitWidth)),
              ]))));
}

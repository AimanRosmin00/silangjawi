import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'widgets.dart';
import 'imbuhan_tutorial_data.dart';

/// Silent, player-controlled prologue. No audio, network, timers for game play,
/// score mutations or persistent tutorial flags. Finish/skip share one exit.
class ImbuhanTutorial extends StatefulWidget {
  const ImbuhanTutorial({super.key, required this.onFinished, required this.onExit});
  final VoidCallback onFinished, onExit;
  @override
  State<ImbuhanTutorial> createState() => _ImbuhanTutorialState();
}

class _ImbuhanTutorialState extends State<ImbuhanTutorial>
    with SingleTickerProviderStateMixin {
  int step = 0;
  int shown = 0;
  bool leaving = false;
  bool reduced = false;
  Timer? typing;
  final scroll = ScrollController();
  late final AnimationController idle = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 3000));
  ImbuhanBeat get beat => imbuhanTutorialBeats[step];
  bool get last => step == imbuhanTutorialBeats.length - 1;
  bool get complete => shown >= beat.speech.runes.length;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    reduced = MediaQuery.disableAnimationsOf(context) ||
        MediaQuery.of(context).accessibleNavigation;
    if (reduced) { idle.stop(); } else if (!idle.isAnimating) { idle.repeat(); }
    _type();
  }

  void _type() {
    typing?.cancel();
    shown = beat.speech.runes.length;
  }

  void reveal() {
    typing?.cancel();
    setState(() => shown = beat.speech.runes.length);
  }

  void change(int target) {
    if (target < 0 || target >= imbuhanTutorialBeats.length || leaving) return;
    setState(() { step = target; _type(); });
    if (scroll.hasClients) scroll.jumpTo(0);
  }

  void next() {
    if (!complete) { reveal(); return; }
    if (last) { finish(); } else { change(step + 1); }
  }

  void finish() {
    if (leaving) return;
    leaving = true;
    typing?.cancel();
    widget.onFinished();
  }

  @override
  void dispose() { typing?.cancel(); idle.dispose(); scroll.dispose(); super.dispose(); }

  Color get accent => beat.section >= 7 ? green : beat.section >= 5
      ? const Color(0xffbd7038) : teal;

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: false,
    onPopInvokedWithResult: (didPop, result) { if (!didPop) widget.onExit(); },
    child: Scaffold(body: Stack(fit: StackFit.expand, children: [
      Image.asset('assets/art/island_clear.png', fit: BoxFit.cover,
          errorBuilder: (_, error, trace) => const ColoredBox(color: Color(0xff539b8b))),
      const DecoratedBox(decoration: BoxDecoration(gradient: LinearGradient(
          begin: Alignment.topCenter, end: Alignment.bottomCenter,
          colors: [Color(0x55203d36), Color(0x99203d36), Color(0xee142e2c)]))),
      SafeArea(child: LayoutBuilder(builder: (context, c) {
        final compact = c.maxWidth < 640;
        final tight = c.maxHeight < 500;
        return Padding(padding: EdgeInsets.all(compact || tight ? 10 : 22),
          child: Column(children: [
            Row(children: [
              IconButton(key: const ValueKey('tutorialExit'), onPressed: widget.onExit,
                tooltip: 'Kembali ke Home', icon: const Icon(Icons.close, color: Colors.white)),
              const SizedBox(width: 4),
              Expanded(child: Text('SEBELUM PENGEMBARAAN\nKATA IMBUHAN · ${beat.section}/8',
                style: TextStyle(color: cream, fontSize: compact ? 12 : 15,
                  fontWeight: FontWeight.w900, letterSpacing: 1))),
              TextButton(key: const ValueKey('skipImbuhanTutorial'), onPressed: finish,
                style: TextButton.styleFrom(foregroundColor: cream,
                  backgroundColor: const Color(0x7733473f)),
                child: const Text('Skip / Langkau »')),
            ]),
            const SizedBox(height: 8),
            Expanded(child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
              if (!compact) SizedBox(width: math.min(c.maxWidth * .28, 300),
                child: _hero()),
              Expanded(child: _lesson(compact)),
            ])),
            const SizedBox(height: 12),
            _dialogue(compact, tight),
          ]));
      })),
    ])),
  );

  Widget _hero() => AnimatedBuilder(animation: idle,
    child: Image.asset('assets/art/imbuhan_narrator.png', fit: BoxFit.contain,
      alignment: Alignment.bottomCenter,
      semanticLabel: 'Karakter pengembara membimbing tutorial imbuhan'),
    builder: (_, child) => Transform.translate(
      offset: Offset(0, reduced ? 0 : math.sin(idle.value * math.pi * 2) * 4), child: child));

  void showFullSlide() {
    showDialog<void>(context: context, builder: (dialogContext) => Dialog(
      insetPadding: const EdgeInsets.all(12),
      child: Column(children: [
        Row(children: [
          const SizedBox(width: 16),
          Expanded(child: Text('Slide ${beat.section} — Cubit untuk zum')),
          IconButton(tooltip: 'Tutup slide',
            onPressed: () => Navigator.of(dialogContext).pop(),
            icon: const Icon(Icons.close)),
        ]),
        Expanded(child: InteractiveViewer(minScale: 1, maxScale: 5,
          child: Center(child: Image.asset(beat.image, fit: BoxFit.contain)))),
      ])));
  }

  Widget _lesson(bool compact) => Container(
    padding: EdgeInsets.all(compact ? 10 : 18),
    decoration: BoxDecoration(color: const Color(0xfff7f5eb),
      borderRadius: BorderRadius.circular(16)),
    child: Column(children: [
      Text(beat.title, textAlign: TextAlign.center,
        style: TextStyle(fontSize: compact ? 18 : 24,
          fontWeight: FontWeight.w800, color: ink)),
      const SizedBox(height: 10),
      Expanded(child: LayoutBuilder(builder: (_, constraints) {
        final r = beat.focus;
        final scale = math.min(constraints.maxWidth / r.width,
            constraints.maxHeight / r.height);
        // Crop only the viewport, not the image. Text and art stay original.
        return Center(child: InteractiveViewer(
          key: ValueKey(step), minScale: 1, maxScale: 4,
          child: SizedBox(width: r.width * scale, height: r.height * scale,
            child: ClipRect(child: Stack(children: [
              Positioned(left: -r.left * scale, top: -r.top * scale,
                width: 1080 * scale,
                child: Image.asset(beat.image, fit: BoxFit.fitWidth,
                  semanticLabel: beat.speech)),
            ])))));
      })),
      TextButton(key: const ValueKey('tutorialFullSlide'),
        onPressed: showFullSlide, child: const Text('Lihat slide penuh')),
    ]));

  Widget _dialogue(bool compact, bool tight) {
    final text = String.fromCharCodes(beat.speech.runes.take(shown));
    return Container(padding: EdgeInsets.all(compact || tight ? 12 : 20),
      decoration: BoxDecoration(color: const Color(0xfffcf0d1),
        borderRadius: BorderRadius.circular(20), border: Border.all(color: gold, width: 3),
        boxShadow: const [BoxShadow(color: Color(0x66000000), blurRadius: 16)]),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          if (compact) ...[
            SizedBox(width: 68, height: 100, child: _hero()),
            const SizedBox(width: 10),
          ],
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('PEMBIMBING PENGEMBARA', style: TextStyle(
              color: teal, fontWeight: FontWeight.w900, fontSize: 12, letterSpacing: 1)),
            const SizedBox(height: 6),
            Semantics(label: beat.speech, liveRegion: true,
              child: ExcludeSemantics(child: GestureDetector(onTap: reveal,
                child: ConstrainedBox(constraints: BoxConstraints(maxHeight: tight ? 68 : 125),
                  child: SingleChildScrollView(child: Text(text,
                    key: const ValueKey('tutorialDialogue'),
                    style: TextStyle(fontSize: compact || tight ? 15 : 19, height: 1.45, color: ink))))))),
          ])),
        ]),
        const SizedBox(height: 12),
        Row(children: [
          IconButton(key: const ValueKey('tutorialPrevious'), tooltip: 'Penerangan sebelumnya',
            onPressed: step == 0 ? null : () => change(step - 1),
            icon: const Icon(Icons.arrow_back_rounded)),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Bahagian ${beat.section} daripada 8',
              style: const TextStyle(fontSize: 11, color: ink)),
            const SizedBox(height: 5),
            LinearProgressIndicator(value: (step + 1) / imbuhanTutorialBeats.length,
              color: teal, backgroundColor: const Color(0xffd8d3b8)),
          ])),
          const SizedBox(width: 12),
          FilledButton(key: const ValueKey('tutorialNext'), onPressed: next,
            style: FilledButton.styleFrom(backgroundColor: teal, foregroundColor: cream),
            child: Text(!complete ? 'Papar semua' : last ? 'Mula bermain ▶' : 'Next ▶')),
        ]),
      ]));
  }
}

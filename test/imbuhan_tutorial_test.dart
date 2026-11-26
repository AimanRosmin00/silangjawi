import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import '../lib/ui/imbuhan_tutorial.dart';
import '../lib/ui/imbuhan_tutorial_data.dart';

void main() {
  test('Covers the eight slides in order', () {
    final sections = imbuhanTutorialBeats.map((e) => e.section).toSet().toList();
    expect(sections, [1, 2, 3, 4, 5, 6, 7, 8]);
    expect(imbuhanTutorialBeats.every((e) => e.speech.isNotEmpty), isTrue);
  });
  testWidgets('Skip exits immediately', (tester) async {
    var finished = 0;
    await tester.pumpWidget(MaterialApp(home: ImbuhanTutorial(
      onFinished: () => finished++, onExit: () {})));
    await tester.tap(find.byKey(const ValueKey('skipImbuhanTutorial')));
    expect(finished, 1);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 1));
    expect(tester.takeException(), isNull);
  });
  testWidgets('No automatic advance; all steps can finish once', (tester) async {
    var finished = 0;
    await tester.pumpWidget(MaterialApp(home: MediaQuery(
      data: const MediaQueryData(size: Size(800, 600), disableAnimations: true),
      child: ImbuhanTutorial(onFinished: () => finished++, onExit: () {}))));
    await tester.pump(const Duration(minutes: 1));
    expect(find.text('Bahagian 1 daripada 8'), findsOneWidget);
    for (var i = 0; i < imbuhanTutorialBeats.length; i++) {
      await tester.tap(find.byKey(const ValueKey('tutorialNext')));
      await tester.pump();
    }
    expect(finished, 1);
    await tester.tap(find.byKey(const ValueKey('tutorialNext')));
    expect(finished, 1);
    await tester.pumpWidget(const SizedBox.shrink());
  });
}

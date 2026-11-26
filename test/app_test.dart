import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:silangjawi/main.dart';
import 'package:silangjawi/services/platform.dart';
import 'package:silangjawi/services/progress.dart';

void main() {
  for (final size in [
    const Size(1280, 800),
    const Size(390, 844),
    const Size(844, 390)
  ]) {
    testWidgets('Home, chapters, grid and settings fit $size', (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final progress = Progress(PlatformBridge());
      await tester.pumpWidget(SilangJawiApp(progress: progress));
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.byKey(const ValueKey('homeLoginButton')), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.ensureVisible(find.byKey(const ValueKey('homeLoginButton')));
      await tester.tap(find.byKey(const ValueKey('homeLoginButton')));
      await tester.pump(const Duration(milliseconds: 500));
      await tester.enterText(
          find.byKey(const ValueKey('playerNameField')), 'Pemain Ujian');
      await tester.ensureVisible(find.byKey(const ValueKey('confirmHero')));
      await tester.tap(find.byKey(const ValueKey('confirmHero')));
      await tester.pump(const Duration(milliseconds: 500));
      await tester.tap(find.byKey(const ValueKey('homeTopicMenu')));
      await tester.pump(const Duration(milliseconds: 400));
      await tester.tap(find.byKey(const ValueKey('homeTopicOption2')));
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.byKey(const ValueKey('tutorialPageCount')), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('tutorialSkip')));
      await tester.pump(const Duration(milliseconds: 400));
      await tester.ensureVisible(find.text('Jelajah').first);
      await tester.tap(find.text('Jelajah').first);
      await tester.pump(const Duration(milliseconds: 500));
      await tester.ensureVisible(find.text('Mula').first);
      await tester.tap(find.text('Mula').first);
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.text('Petunjuk'), findsWidgets);
      expect(tester.takeException(), isNull);
      await tester.tap(find.byTooltip('Tetapan'));
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.text('Saiz Tulisan'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
    });
  }
  test('Final chapter unlock conditions', () {
    final p = Progress(PlatformBridge());
    expect(p.chapterOpen(2), isFalse);
    p.stars['0-5'] = 2;
    expect(p.chapterOpen(2), isFalse);
    p.stars['1-5'] = 1;
    expect(p.chapterOpen(2), isTrue);
    expect(p.levelOpen(2, 1), isFalse);
    p.stars['2-0'] = 1;
    expect(p.levelOpen(2, 1), isTrue);
  });
}

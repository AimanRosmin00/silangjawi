import 'dart:math' as math;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

bool get isAndroidGame =>
    !kIsWeb && defaultTargetPlatform == TargetPlatform.android;
bool usesLandscapeGameLayout(BuildContext context) =>
    isAndroidGame &&
    MediaQuery.sizeOf(context).width > MediaQuery.sizeOf(context).height;

Future<void> configureGameOrientation() async {
  if (!isAndroidGame) return;
  await SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      systemNavigationBarColor: Colors.transparent,
      systemNavigationBarDividerColor: Colors.transparent));
  await SystemChrome.setPreferredOrientations(const [
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ]);
}

/// Preserve the viewport aspect ratio exactly: no letterboxing or outer SafeArea.
/// The screen paints edge-to-edge; controls retain their own safe inset.
class GameViewport extends StatelessWidget {
  const GameViewport({super.key, required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) {
    if (!isAndroidGame) return child;
    final media = MediaQuery.of(context);
    return LayoutBuilder(builder: (_, c) {
      if (c.maxWidth <= 0 || c.maxHeight <= 0) return const SizedBox.shrink();
      final landscape = c.maxWidth > c.maxHeight;
      final scale = landscape ? c.maxHeight / 650.0 : 1.0;
      final size = Size(c.maxWidth / scale, c.maxHeight / scale);
      return SizedBox.expand(
          child: FittedBox(
              fit: BoxFit.fill,
              child: SizedBox(
                  width: size.width,
                  height: size.height,
                  child: MediaQuery(
                      data: media.copyWith(
                          size: size,
                          padding: media.padding / scale,
                          viewPadding: media.viewPadding / scale,
                          viewInsets: media.viewInsets / scale,
                          textScaler: TextScaler.noScaling),
                      child: _GameScale(scale: scale, child: child)))));
    });
  }
}

class _GameScale extends InheritedWidget {
  const _GameScale({required this.scale, required super.child});
  final double scale;
  @override
  bool updateShouldNotify(_GameScale oldWidget) => scale != oldWidget.scale;
}

/// Notes use physical-sized text and touch controls inside the scaled game.
/// The crossword layout keeps its existing scale.
class ReadableGamePanel extends StatelessWidget {
  const ReadableGamePanel({super.key, required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) {
    final scale =
        context.dependOnInheritedWidgetOfExactType<_GameScale>()?.scale ?? 1;
    if (scale == 1) return child;
    return LayoutBuilder(
        builder: (_, constraints) => FittedBox(
              fit: BoxFit.fill,
              child: SizedBox(
                width: constraints.maxWidth * scale,
                height: constraints.maxHeight * scale,
                child: child,
              ),
            ));
  }
}

/// Lays out a whole control panel first, then shrinks it only if needed.
/// The board/arena and all action buttons stay visible at the same time.
class FitGamePanel extends StatelessWidget {
  const FitGamePanel(
      {super.key, required this.child, this.maxWidth = double.infinity});
  final Widget child;
  final double maxWidth;
  @override
  Widget build(BuildContext context) => LayoutBuilder(
      builder: (_, constraints) => Center(
          child: FittedBox(
              fit: BoxFit.scaleDown,
              child: SizedBox(
                  width: math.min(maxWidth, constraints.maxWidth),
                  child: child))));
}

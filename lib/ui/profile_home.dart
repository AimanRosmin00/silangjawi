import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'home_topic_dropdown.dart';
import 'hero_scene.dart';
import 'widgets.dart';

class ProfileHome extends StatelessWidget {
  const ProfileHome(
      {super.key,
      required this.loggedIn,
      required this.selectedTopic,
      required this.onTopic,
      required this.onLogin,
      required this.onSettings,
      required this.onScoreboard});
  final bool loggedIn;
  final int selectedTopic;
  final ValueChanged<int> onTopic;
  final VoidCallback onLogin, onSettings, onScoreboard;
  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: (_, c) {
        final wide = c.maxWidth >= 700;
        final width = c.maxWidth;
        final menuWidth = wide ? 400.0 : math.min(360.0, width - 16);
        final center = SizedBox(
            width: menuWidth,
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Stack(children: [
                for (final stroke in [true, false])
                  Text('MARI BELAJAR JAWI\nTAHUN 3',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                          fontSize: wide ? 40 : 32,
                          height: 1.1,
                          fontWeight: FontWeight.w900,
                          foreground: stroke
                              ? (Paint()
                                ..style = PaintingStyle.stroke
                                ..strokeWidth = 5
                                ..color = ink)
                              : null,
                          color: stroke ? null : gold)),
              ]),
              const SizedBox(height: 18),
              GameButton(
                  loggedIn ? 'Profil & Pilih Hero' : 'Log In & Pilih Hero',
                  compact: true,
                  key: const ValueKey('homeLoginButton'),
                  icon: Icons.person_rounded,
                  onTap: onLogin),
              const SizedBox(height: 12),
              HomeTopicDropdown(selected: selectedTopic, onSelected: onTopic),
              const SizedBox(height: 10),
              Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 10,
                  runSpacing: 8,
                  children: [
                    GameButton('Tetapan',
                        key: const ValueKey('homeSettingsButton'),
                        icon: Icons.settings_rounded,
                        compact: true,
                        color: cream,
                        onTap: onSettings),
                    GameButton('Scoreboard',
                        key: const ValueKey('homeScoreboardButton'),
                        icon: Icons.leaderboard_rounded,
                        compact: true,
                        color: cream,
                        onTap: onScoreboard),
                  ]),
            ]));
        return Stack(children: [
          Positioned(
              left: wide ? width * .03 : -8,
              bottom: 0,
              width: wide ? width * .25 : width * .56,
              height: c.maxHeight * (wide ? .88 : .49),
              child: const HeroAvatar(
                  key: ValueKey('homeBoy'), hero: 'boy', active: false)),
          Positioned(
              right: wide ? width * .03 : -8,
              bottom: 0,
              width: wide ? width * .25 : width * .56,
              height: c.maxHeight * (wide ? .88 : .49),
              child: Transform.flip(
                  flipX: true,
                  child: const HeroAvatar(
                      key: ValueKey('homeGirl'), hero: 'girl', active: false))),
          Positioned(
              top: wide ? c.maxHeight * .06 : 0,
              left: (width - menuWidth) / 2,
              width: menuWidth,
              height: c.maxHeight * (wide ? .83 : .61),
              child: Align(
                  alignment: Alignment.topCenter,
                  child: FittedBox(fit: BoxFit.scaleDown, child: center))),
        ]);
      });
}

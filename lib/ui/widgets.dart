import 'dart:math';

import 'package:flutter/material.dart';

const ink = Color(0xff123d48);
const teal = Color(0xff087d88);
const gold = Color(0xffffc44f);
const cream = Color(0xfffff7df);
const green = Color(0xff2d9b64);
const red = Color(0xffbe5144);

class JawiText extends StatelessWidget {
  const JawiText(this.text, {super.key, this.size = 30, this.color = ink});
  final String text;
  final double size;
  final Color color;
  @override
  Widget build(BuildContext context) => Text(
        text,
        textDirection: TextDirection.rtl,
        textAlign: TextAlign.center,
        style: TextStyle(
          fontFamily: 'Jawi',
          fontSize: size,
          height: 1.55,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      );
}

class Paper extends StatelessWidget {
  const Paper({
    super.key,
    required this.child,
    this.padding = 20,
    this.color = cream,
  });
  final Widget child;
  final double padding;
  final Color color;
  @override
  Widget build(BuildContext context) => Container(
        padding: EdgeInsets.all(padding),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(6),
          border: const Border(left: BorderSide(color: teal, width: 4)),
        ),
        child: child,
      );
}

class GameButton extends StatelessWidget {
  const GameButton(
    this.label, {
    super.key,
    required this.onTap,
    this.icon,
    this.color = gold,
    this.compact = false,
  });
  final String label;
  final VoidCallback? onTap;
  final IconData? icon;
  final Color color;
  final bool compact;
  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        label: label,
        enabled: onTap != null,
        child: Opacity(
          opacity: onTap == null ? .5 : 1,
          child: Material(
            color: Colors.transparent,
            child: Ink(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color.lerp(color, Colors.white, .25)!, color],
                ),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: Color.lerp(color, Colors.black, .24)!,
                  width: 2,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Color.lerp(color, Colors.black, .4)!,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: onTap,
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: compact ? 12 : 23,
                    vertical: compact ? 10 : 14,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (icon != null) ...[
                        Icon(
                          icon,
                          color: color == gold || color == cream
                              ? ink
                              : Colors.white,
                          size: compact ? 20 : 25,
                        ),
                        const SizedBox(width: 8),
                      ],
                      Flexible(
                        child: Text(
                          label,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: compact ? 14 : 18,
                            fontWeight: FontWeight.w900,
                            color: color == gold || color == cream
                                ? ink
                                : Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      );
}

class Badge extends StatelessWidget {
  const Badge(this.text, {super.key, this.icon, this.color = teal});
  final String text;
  final IconData? icon;
  final Color color;
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(3),
          border: const Border(left: BorderSide(color: gold, width: 3)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 17, color: gold),
              const SizedBox(width: 6),
            ],
            Flexible(
              child: Text(
                text,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                  fontSize: 13,
                ),
              ),
            ),
          ],
        ),
      );
}

class StarRow extends StatelessWidget {
  const StarRow(this.count, {super.key, this.size = 28});
  final int count;
  final double size;
  @override
  Widget build(BuildContext context) => Row(
        mainAxisSize: MainAxisSize.min,
        children: List.generate(
          3,
          (i) => Icon(
            i < count ? Icons.star_rounded : Icons.star_outline_rounded,
            size: size,
            color:
                i < count ? const Color(0xffefa91d) : const Color(0xff9aabac),
          ),
        ),
      );
}

class HealthBar extends StatelessWidget {
  const HealthBar({
    super.key,
    required this.label,
    required this.value,
    required this.maximum,
    this.color = red,
  });
  final String label;
  final int value, maximum;
  final Color color;
  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  style: const TextStyle(fontWeight: FontWeight.w900),
                ),
              ),
              Text(
                '$value / $maximum',
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: TweenAnimationBuilder<double>(
              duration: const Duration(milliseconds: 350),
              tween: Tween(end: (value / maximum).clamp(0, 1)),
              builder: (_, amount, child) => LinearProgressIndicator(
                value: amount,
                minHeight: 14,
                backgroundColor: const Color(0xffd8d5c6),
                valueColor: AlwaysStoppedAnimation(color),
              ),
            ),
          ),
        ],
      );
}

class LetterBank extends StatelessWidget {
  const LetterBank({
    super.key,
    required this.letters,
    required this.onTap,
    this.enabled = true,
  });
  final List<String> letters;
  final void Function(String) onTap;
  final bool enabled;
  @override
  Widget build(BuildContext context) => Wrap(
        alignment: WrapAlignment.center,
        spacing: 7,
        runSpacing: 8,
        children: letters
            .map(
              (letter) => Semantics(
                label: 'حرف $letter',
                button: true,
                child: Material(
                  color: enabled ? Colors.white : const Color(0xffe3e1d4),
                  borderRadius: BorderRadius.circular(12),
                  child: InkWell(
                    onTap: enabled ? () => onTap(letter) : null,
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      width: 44,
                      height: 48,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: const Color(0xffc3a976),
                          width: 1.5,
                        ),
                      ),
                      child: JawiText(letter, size: 24),
                    ),
                  ),
                ),
              ),
            )
            .toList(),
      );
}

class SpellingSlots extends StatelessWidget {
  const SpellingSlots({super.key, required this.input, required this.length});
  final List<String> input;
  final int length;
  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: (context, c) {
        final singleWidth = min(52.0, (c.maxWidth - (length - 1) * 5) / length);
        final wrap = singleWidth < 28;
        final width = wrap ? min(42.0, c.maxWidth) : singleWidth;
        final slots = List.generate(
            length,
            (i) => Container(
                width: width,
                height: 58,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                    color: i == input.length
                        ? const Color(0xffffe69d)
                        : Colors.white,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                        color:
                            i == input.length ? teal : const Color(0xffc3a976),
                        width: 2)),
                child: JawiText(i < input.length ? input[i] : '',
                    size: min(29, width * .65))));
        return Wrap(
            textDirection: TextDirection.rtl,
            alignment: WrapAlignment.center,
            spacing: 5,
            runSpacing: 6,
            children: slots);
      });
}

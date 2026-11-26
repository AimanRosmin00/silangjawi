import 'package:flutter/material.dart';
import 'widgets.dart';

const homeTopicTitles = [
  'Perkataan Berimbuhan',
  'Diftong, Vokal Berganding dan Kata Ganda',
  'Kata Serapan Bahasa Arab dan Bahasa Inggeris',
];
const _topicIcons = [
  Icons.extension_rounded,
  Icons.auto_stories_rounded,
  Icons.public_rounded
];

class HomeTopicDropdown extends StatefulWidget {
  const HomeTopicDropdown(
      {super.key, required this.selected, required this.onSelected});
  final int selected;
  final ValueChanged<int> onSelected;
  @override
  State<HomeTopicDropdown> createState() => _HomeTopicDropdownState();
}

class _HomeTopicDropdownState extends State<HomeTopicDropdown>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeMetrics() {
    if (opened && mounted) Navigator.of(context).pop();
  }

  final anchor = GlobalKey();
  bool opened = false;
  Future<void> openMenu() async {
    if (opened) return;
    opened = true;
    final overlay =
        Overlay.of(context).context.findRenderObject()! as RenderBox;
    Rect anchorRect() {
      final box = anchor.currentContext!.findRenderObject()! as RenderBox;
      return Rect.fromPoints(
          box.localToGlobal(Offset.zero, ancestor: overlay),
          box.localToGlobal(box.size.bottomRight(Offset.zero),
              ancestor: overlay));
    }

    final rect = anchorRect();
    final selection = await showMenu<int>(
      context: context,
      constraints: BoxConstraints.tightFor(width: rect.width),
      positionBuilder: (_, constraints) {
        final r = anchorRect();
        return RelativeRect.fromRect(
            Rect.fromLTWH(r.left, r.bottom + 4, r.width, 0),
            Offset.zero & overlay.size);
      },
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      color: cream,
      items: List.generate(
          3,
          (i) => PopupMenuItem<int>(
              key: ValueKey('homeTopicOption$i'),
              value: i,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              child: Row(children: [
                CircleAvatar(
                    backgroundColor: const Color(0xffd6efeb),
                    child: Icon(_topicIcons[i], color: teal)),
                const SizedBox(width: 10),
                Expanded(
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                      Text('TOPIK ${i + 1}',
                          style: const TextStyle(
                              color: teal,
                              fontSize: 12,
                              fontWeight: FontWeight.w900)),
                      Text(homeTopicTitles[i],
                          style: const TextStyle(
                              fontSize: 14, fontWeight: FontWeight.w800)),
                    ])),
                const Icon(Icons.chevron_right_rounded, color: teal),
              ]))),
    );
    opened = false;
    if (mounted && selection != null) widget.onSelected(selection);
  }

  @override
  Widget build(BuildContext context) => Semantics(
      button: true,
      label: 'Pilih topik pelajaran',
      child: Material(
          key: anchor,
          color: teal,
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: const BorderSide(color: Color(0xffb7e6e2), width: 2)),
          child: InkWell(
              key: const ValueKey('homeTopicMenu'),
              borderRadius: BorderRadius.circular(16),
              onTap: openMenu,
              child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
                  child: Row(children: [
                    Icon(_topicIcons[widget.selected],
                        color: const Color(0xffd6efeb)),
                    const SizedBox(width: 10),
                    Expanded(
                        child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                          const Text('Pilih topik pelajaran',
                              style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w900)),
                          Text(
                              'Topik ${widget.selected + 1}: ${homeTopicTitles[widget.selected]}',
                              style: const TextStyle(
                                  color: Color(0xffd6efeb), fontSize: 12)),
                        ])),
                    const Icon(Icons.expand_more_rounded, color: Colors.white),
                  ])))));
}

class TopicComingSoon extends StatelessWidget {
  const TopicComingSoon({super.key, required this.topic});
  final int topic;
  @override
  Widget build(BuildContext context) => Paper(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
        Icon(_topicIcons[topic], size: 64, color: teal),
        const SizedBox(height: 14),
        Text('TOPIK ${topic + 1}',
            style: const TextStyle(color: teal, fontWeight: FontWeight.w900)),
        const SizedBox(height: 8),
        Text(homeTopicTitles[topic],
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 27, fontWeight: FontWeight.w900)),
        const SizedBox(height: 24),
        const Icon(Icons.hourglass_empty_rounded, size: 34, color: teal),
        const SizedBox(height: 10),
        const Text('Akan datang',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900)),
        const SizedBox(height: 12),
        const Text('Permainan untuk topik ini akan ditambah kemudian.',
            textAlign: TextAlign.center),
      ]));
}

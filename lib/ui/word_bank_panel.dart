import 'package:flutter/material.dart';
import '../data/words.dart';
import 'widgets.dart';

/// Shared by the full bank page and the reference popup.
/// A popup never navigates away from the current game.
class WordBankPanel extends StatefulWidget {
  const WordBankPanel({
    super.key,
    required this.learned,
    required this.onSpeak,
    this.onPractice,
    this.onClose,
    this.initialFilter = 2,
    this.onFilterChanged,
    this.source = words,
    this.filterLabels = const ['Arab', 'Inggeris', 'Semua'],
    this.originOffset = 0,
    this.title = 'Bank Perkataan',
  });
  final List<JawiWord> source;
  final List<String> filterLabels;
  final int originOffset;
  final String title;
  final Set<String> learned;
  final Future<void> Function(JawiWord) onSpeak;
  final void Function(JawiWord)? onPractice;
  final VoidCallback? onClose;
  final int initialFilter;
  final ValueChanged<int>? onFilterChanged;
  @override
  State<WordBankPanel> createState() => _WordBankPanelState();
}

class _WordBankPanelState extends State<WordBankPanel> {
  late int filter;
  String query = '';
  @override
  void initState() {
    super.initState();
    filter = widget.initialFilter;
  }

  @override
  Widget build(BuildContext context) {
    final search = query.trim().toLowerCase();
    final visible = widget.source
        .where((word) =>
            (filter == widget.filterLabels.length - 1 ||
                word.origin.index - widget.originOffset == filter) &&
            (word.rumi.toLowerCase().contains(search) ||
                normalizeJawi(word.jawi).contains(normalizeJawi(search))))
        .toList();
    return LayoutBuilder(builder: (context, constraints) {
      final short = constraints.maxHeight < 420;
      final panel =
          Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [
          Expanded(
              child: Text(widget.title,
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900))),
          if (widget.onClose != null)
            IconButton.filled(
                key: const ValueKey('closeWordBank'),
                tooltip: 'Tutup Bank Perkataan',
                onPressed: widget.onClose,
                icon: const Icon(Icons.close),
                style: IconButton.styleFrom(
                    backgroundColor: teal, foregroundColor: Colors.white)),
        ]),
        Text(
            '${visible.length} daripada ${widget.source.length} perkataan • ${widget.source.where((w) => widget.learned.contains(w.rumi)).length} dikuasai',
            key: const ValueKey('wordBankCount'),
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
        SizedBox(height: short ? 5 : 10),
        TextField(
            key: const ValueKey('wordBankSearch'),
            onChanged: (text) => setState(() {
                  query = text;
                }),
            decoration: const InputDecoration(
                isDense: true,
                hintText: 'Cari Rumi atau Jawi',
                prefixIcon: Icon(Icons.search),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder())),
        SizedBox(height: short ? 3 : 7),
        SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
                children: List.generate(
                    widget.filterLabels.length,
                    (i) => Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          key: ValueKey('wordFilter$i'),
                          label: Text(widget.filterLabels[i]),
                          selected: filter == i,
                          onSelected: (_) {
                            setState(() {
                              filter = i;
                            });
                            widget.onFilterChanged?.call(i);
                          },
                        ))))),
        if (!short)
          const Padding(
              padding: EdgeInsets.only(bottom: 6),
              child: Text('Nombor mengikut senarai yang dipaparkan.',
                  style: TextStyle(fontSize: 11))),
        Expanded(
            child: visible.isEmpty
                ? const Center(
                    child: Text('Tiada padanan. Cuba perkataan lain.'))
                : ListView.separated(
                    key: const ValueKey('wordBankList'),
                    padding: EdgeInsets.zero,
                    itemCount: visible.length,
                    separatorBuilder: (_, index) => const Divider(height: 1),
                    itemBuilder: (context, index) {
                      final word = visible[index];
                      return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                SizedBox(
                                    width: 38,
                                    child: Text('${index + 1}.',
                                        key: ValueKey('wordNumber${index + 1}'),
                                        style: const TextStyle(
                                            fontSize: 17,
                                            fontWeight: FontWeight.w900,
                                            color: teal))),
                                Expanded(
                                    child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                      Wrap(
                                          crossAxisAlignment:
                                              WrapCrossAlignment.center,
                                          spacing: 12,
                                          runSpacing: 2,
                                          children: [
                                            Text(
                                                word.rumi.isEmpty
                                                    ? ''
                                                    : '${word.rumi[0].toUpperCase()}${word.rumi.substring(1)}',
                                                style: const TextStyle(
                                                    fontSize: 17,
                                                    fontWeight:
                                                        FontWeight.w900)),
                                            JawiText(word.jawi, size: 25),
                                            if (widget.learned
                                                .contains(word.rumi))
                                              const Icon(Icons.check_circle,
                                                  color: green, size: 18),
                                          ]),
                                      Text(word.category,
                                          style: const TextStyle(
                                              fontSize: 12, color: teal)),
                                      Text(word.clue,
                                          style: const TextStyle(fontSize: 13)),
                                      if (widget.onPractice != null)
                                        Padding(
                                            padding:
                                                const EdgeInsets.only(top: 8),
                                            child: GameButton('Latih Ejaan',
                                                compact: true,
                                                color: gold,
                                                icon: Icons.play_arrow,
                                                onTap: () =>
                                                    widget.onPractice!(word))),
                                    ])),
                                IconButton.filledTonal(
                                    tooltip: 'Dengar ${word.rumi}',
                                    onPressed: () async {
                                      await widget.onSpeak(word);
                                    },
                                    icon:
                                        const Icon(Icons.volume_up, size: 21)),
                              ]));
                    })),
        if (widget.onClose != null && !short)
          const Padding(
              padding: EdgeInsets.only(top: 6),
              child: Text(
                  'Tutup untuk sambung permainan. Pemasa bos dijeda semasa rujukan dibuka.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 11))),
      ]);
      return constraints.maxHeight < 280
          ? SingleChildScrollView(child: SizedBox(height: 360, child: panel))
          : panel;
    });
  }
}

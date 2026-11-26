import 'package:flutter/material.dart';
import '../services/progress.dart';
import 'widgets.dart';

class ScoreboardPanel extends StatelessWidget {
  const ScoreboardPanel({super.key, required this.progress});
  final Progress progress;
  @override
  Widget build(BuildContext context) {
    final players = progress.leaderboard;
    return Paper(
        padding: 16,
        child:
            Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          const Text('Scoreboard',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 30, fontWeight: FontWeight.w900)),
          const Text('Papan Kedudukan • Peranti / pelayar ini',
              textAlign: TextAlign.center,
              style: TextStyle(color: teal, fontSize: 12)),
          const SizedBox(height: 10),
          if (progress.hasPlayer)
            Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                    color: const Color(0xffdbefe7),
                    borderRadius: BorderRadius.circular(8)),
                child: Text(
                    '${progress.playerName} • Kedudukan #${progress.rankOf(progress.current)} • ${progress.totalScore} mata',
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontWeight: FontWeight.w900))),
          const SizedBox(height: 10),
          Expanded(
              child: players.isEmpty
                  ? const Center(
                      child: Text(
                          'Belum ada pemain.\nTekan Log In & Pilih Hero di Home dan tulis nama kamu!',
                          textAlign: TextAlign.center))
                  : ListView.separated(
                      key: const ValueKey('scoreboardList'),
                      itemCount: players.length,
                      separatorBuilder: (_, i) => const SizedBox(height: 8),
                      itemBuilder: (_, i) {
                        final p = players[i];
                        final rank = progress.rankOf(p);
                        final selected =
                            playerKey(p.name) == playerKey(progress.playerName);
                        return Container(
                            key: ValueKey('score-${playerKey(p.name)}'),
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                                color: selected
                                    ? const Color(0xffd8efed)
                                    : Colors.white,
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                    color: selected
                                        ? teal
                                        : const Color(0xffddd5c0),
                                    width: selected ? 2 : 1)),
                            child: Row(children: [
                              SizedBox(
                                  width: 40,
                                  child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                            rank <= 3
                                                ? Icons.emoji_events_rounded
                                                : Icons.person_rounded,
                                            size: 24,
                                            color: rank == 1
                                                ? const Color(0xffc49015)
                                                : rank == 2
                                                    ? const Color(0xff7d8993)
                                                    : rank == 3
                                                        ? const Color(
                                                            0xffa96a38)
                                                        : teal),
                                        Text('#$rank',
                                            style: const TextStyle(
                                                fontWeight: FontWeight.w900)),
                                      ])),
                              const SizedBox(width: 10),
                              Expanded(
                                  child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                    Text(p.name,
                                        style: const TextStyle(
                                            fontSize: 18,
                                            fontWeight: FontWeight.w900)),
                                    Text(
                                        '${p.completedStages} tahap • ${p.totalStars} bintang',
                                        style: const TextStyle(
                                            fontSize: 12, color: teal)),
                                    if (selected)
                                      const Text('Pemain semasa',
                                          style: TextStyle(
                                              fontSize: 11, color: teal)),
                                  ])),
                              const SizedBox(width: 8),
                              Column(mainAxisSize: MainAxisSize.min, children: [
                                Text('${p.totalScore}',
                                    style: const TextStyle(
                                        fontSize: 23,
                                        fontWeight: FontWeight.w900,
                                        color: teal)),
                                const Text('mata',
                                    style: TextStyle(fontSize: 11)),
                              ]),
                            ]));
                      })),
          const SizedBox(height: 10),
          const Text(
              'Jumlah semua permainan = markah terbaik setiap tahap selesai. Ulang tahap untuk memperbaiki rekod!',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 11)),
          if (!progress.storageAvailable)
            const Text('Simpanan tidak tersedia: rekod hanya untuk sesi ini.',
                textAlign: TextAlign.center,
                style: TextStyle(color: red, fontSize: 11)),
        ]));
  }
}

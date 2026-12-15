import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';

import '../../core/app_state.dart';
import '../../core/scoring.dart';
import '../../core/util.dart';
import '../../data/battery.dart';
import '../widgets.dart';
import 'mcq_runner.dart';

class MemoryRunner extends StatefulWidget {
  final Subtest t;
  final void Function(SubtestOutcome) onDone;
  const MemoryRunner({super.key, required this.t, required this.onDone});
  @override
  State<MemoryRunner> createState() => _MemoryRunnerState();
}

class _MemoryRunnerState extends State<MemoryRunner> {
  final r = Random();
  int round = 0;
  String phase = 'ready'; // ready | show | recall
  List<String> shown = [];
  List<String> grid = [];
  final picked = <int>{};
  int countdown = 0;
  Timer? timer;
  int score = 0, maxScore = 0;
  bool done = false;
  final sw = Stopwatch()..start();

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  void _start() {
    final t = widget.t;
    final count = min(t.memoryCount, 10);
    shown = sample(r, t.memoryPool, count);
    final rest = t.memoryPool.where((e) => !shown.contains(e)).toList();
    grid = [...shown, ...sample(r, rest, 12 - count)]..shuffle(r);
    picked.clear();
    countdown = t.memoryShowSec;
    setState(() => phase = 'show');
    timer?.cancel();
    timer = Timer.periodic(const Duration(seconds: 1), (tm) {
      if (!mounted) return;
      setState(() => countdown--);
      if (countdown <= 0) {
        tm.cancel();
        setState(() => phase = 'recall');
      }
    });
  }

  void _submit() {
    int hits = 0;
    for (final k in picked) {
      if (shown.contains(grid[k])) hits++;
    }
    final fa = picked.length - hits;
    score += max(0, hits - fa);
    maxScore += shown.length;
    round++;
    if (round >= widget.t.memoryRounds) {
      if (done) return;
      done = true;
      final o = SubtestOutcome(widget.t.id)
        ..correct = score
        ..total = maxScore
        ..answered = maxScore
        ..secondsUsed = sw.elapsed.inSeconds;
      widget.onDone(o);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Ronde selesai: benar $hits dari ${shown.length}')));
      setState(() => phase = 'ready');
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.t;
    final st = AppScope.of(context).settings;
    final tablet = isTabletLayout(context, st.layout);
    final tile = tablet ? 110.0 : 78.0;
    Widget body;
    if (phase == 'ready') {
      body = Column(children: [
        const SizedBox(height: 30),
        Text('Ronde ${round + 1} dari ${t.memoryRounds}', style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800)),
        const SizedBox(height: 12),
        Text('Hafalkan ${min(t.memoryCount, 10)} gambar dalam ${t.memoryShowSec} detik.', textAlign: TextAlign.center, style: const TextStyle(fontSize: 17)),
        const SizedBox(height: 28),
        FilledButton.icon(
          onPressed: _start,
          icon: const Icon(Icons.play_arrow_rounded),
          label: const Text('Mulai'),
          style: FilledButton.styleFrom(backgroundColor: t.color, padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 16)),
        ),
      ]);
    } else if (phase == 'show') {
      body = Column(children: [
        const SizedBox(height: 10),
        Text('Hafalkan!', style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800, color: t.color)),
        const SizedBox(height: 6),
        CircleAvatar(radius: 26, backgroundColor: t.color, child: Text('$countdown', style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w800))),
        const SizedBox(height: 20),
        Wrap(alignment: WrapAlignment.center, spacing: 12, runSpacing: 12, children: [
          for (final e in shown)
            Container(
              width: tile,
              height: tile,
              alignment: Alignment.center,
              decoration: BoxDecoration(color: fade(t.color, 0.12), borderRadius: BorderRadius.circular(st.radius)),
              child: Text(e, style: TextStyle(fontSize: tile * 0.5)),
            ),
        ]),
      ]);
    } else {
      body = Column(children: [
        const SizedBox(height: 10),
        Text('Pilih ${shown.length} gambar yang tadi muncul', textAlign: TextAlign.center, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
        const SizedBox(height: 4),
        Text('Dipilih: ${picked.length}/${shown.length}'),
        const SizedBox(height: 16),
        Wrap(alignment: WrapAlignment.center, spacing: 10, runSpacing: 10, children: [
          for (int k = 0; k < grid.length; k++)
            Material(
              color: picked.contains(k) ? fade(t.color, 0.3) : Theme.of(context).colorScheme.surface,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(st.radius),
                side: BorderSide(color: picked.contains(k) ? t.color : fade(t.color, 0.3), width: picked.contains(k) ? 3 : 1.5),
              ),
              child: InkWell(
                borderRadius: BorderRadius.circular(st.radius),
                onTap: () {
                  buzz(context);
                  setState(() {
                    if (picked.contains(k)) {
                      picked.remove(k);
                    } else if (picked.length < shown.length) {
                      picked.add(k);
                    }
                  });
                },
                child: SizedBox(width: tile, height: tile, child: Center(child: Text(grid[k], style: TextStyle(fontSize: tile * 0.5)))),
              ),
            ),
        ]),
        const SizedBox(height: 22),
        FilledButton.icon(
          onPressed: picked.isEmpty ? null : _submit,
          icon: const Icon(Icons.check),
          label: const Text('Kirim Jawaban'),
          style: FilledButton.styleFrom(backgroundColor: t.color, padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 14)),
        ),
      ]);
    }
    return Column(children: [
      RunnerBar(
        title: '${t.icon} ${t.title}',
        color: t.color,
        info: 'Ronde ${min(round + 1, t.memoryRounds)}/${t.memoryRounds}',
        progress: t.memoryRounds == 0 ? 0 : round / t.memoryRounds,
      ),
      Expanded(child: SingleChildScrollView(padding: const EdgeInsets.all(16), child: ContentBox(max: tablet ? 900 : 640, child: body))),
    ]);
  }
}

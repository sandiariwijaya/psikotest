import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';

import '../../core/app_state.dart';
import '../../core/scoring.dart';
import '../../core/util.dart';
import '../../data/battery.dart';
import '../widgets.dart';
import 'mcq_runner.dart';

class KraepelinRunner extends StatefulWidget {
  final Subtest t;
  final void Function(SubtestOutcome) onDone;
  const KraepelinRunner({super.key, required this.t, required this.onDone});
  @override
  State<KraepelinRunner> createState() => _KraepelinRunnerState();
}

class _KraepelinRunnerState extends State<KraepelinRunner> {
  final r = Random();
  late List<List<int>> cols;
  late List<int> counts;
  int col = 0, pos = 0, errors = 0;
  String phase = 'ready'; // ready | run
  Timer? ticker;
  final colSw = Stopwatch();
  bool done = false;
  int? lastKey;

  @override
  void initState() {
    super.initState();
    final t = widget.t;
    final len = t.kSec * 3 + 2; // cukup panjang agar tidak habis sebelum waktu
    cols = [
      for (int c = 0; c < t.kCols; c++) [for (int i = 0; i < len; i++) 1 + r.nextInt(max(1, t.kMaxDigit))]
    ];
    counts = List.filled(t.kCols, 0);
  }

  @override
  void dispose() {
    ticker?.cancel();
    super.dispose();
  }

  void _start() {
    setState(() => phase = 'run');
    colSw
      ..reset()
      ..start();
    ticker = Timer.periodic(const Duration(milliseconds: 100), (_) {
      if (!mounted || done) return;
      if (colSw.elapsedMilliseconds >= widget.t.kSec * 1000) {
        _nextCol();
      } else {
        setState(() {});
      }
    });
  }

  void _nextCol() {
    buzz(context, heavy: true);
    if (col + 1 >= cols.length) {
      _finish();
      return;
    }
    setState(() {
      col++;
      pos = 0;
      lastKey = null;
    });
    colSw
      ..reset()
      ..start();
  }

  void _finish() {
    if (done) return;
    done = true;
    ticker?.cancel();
    colSw.stop();
    final total = counts.fold<int>(0, (a, b) => a + b);
    final o = SubtestOutcome(widget.t.id)
      ..kCounts = List<int>.of(counts)
      ..kErrors = errors
      ..total = total
      ..answered = total
      ..correct = total - errors
      ..secondsUsed = widget.t.kCols * widget.t.kSec;
    widget.onDone(o);
  }

  void _press(int d) {
    if (phase != 'run' || done) return;
    final c = cols[col];
    if (pos >= c.length - 1) return;
    final benar = (c[pos] + c[pos + 1]) % 10;
    // Untuk anak kecil (angka 1-4) hasil maksimal 8, jadi angka satuan = hasil penjumlahan.
    if (d != benar) errors++;
    counts[col]++;
    setState(() {
      pos++;
      lastKey = d;
    });
    buzz(context);
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.t;
    final st = AppScope.of(context).settings;
    final tablet = isTabletLayout(context, st.layout);
    final cs = Theme.of(context).colorScheme;
    if (phase == 'ready') {
      return Column(children: [
        RunnerBar(title: '${t.icon} ${t.title}', color: t.color, info: '${t.kCols} lajur', progress: 0),
        Expanded(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                const Text('Siap?', style: TextStyle(fontSize: 30, fontWeight: FontWeight.w900)),
                const SizedBox(height: 10),
                Text('${t.kCols} lajur × ${t.kSec} detik. Ketik jawaban secepat mungkin menggunakan tombol angka.',
                    textAlign: TextAlign.center, style: const TextStyle(fontSize: 16)),
                const SizedBox(height: 26),
                FilledButton.icon(
                  onPressed: _start,
                  icon: const Icon(Icons.play_arrow_rounded),
                  label: const Text('Mulai Sekarang'),
                  style: FilledButton.styleFrom(backgroundColor: t.color, padding: const EdgeInsets.symmetric(horizontal: 36, vertical: 16)),
                ),
              ]),
            ),
          ),
        ),
      ]);
    }
    final c = cols[col];
    final left = max(0, t.kSec - colSw.elapsed.inSeconds);
    final atEnd = pos >= c.length - 1;
    final digitSize = tablet ? 72.0 : 56.0;

    Widget key(int d) => Padding(
          padding: const EdgeInsets.all(5),
          child: Material(
            color: lastKey == d ? fade(t.color, 0.35) : fade(t.color, 0.12),
            borderRadius: BorderRadius.circular(st.radius),
            child: InkWell(
              borderRadius: BorderRadius.circular(st.radius),
              onTap: () => _press(d),
              child: SizedBox(
                height: tablet ? 78 : 62,
                child: Center(child: Text('$d', style: TextStyle(fontSize: tablet ? 34 : 28, fontWeight: FontWeight.w800, color: t.color))),
              ),
            ),
          ),
        );

    final keypad = ContentBox(
      max: 420,
      child: Column(children: [
        for (final row in const [
          [7, 8, 9],
          [4, 5, 6],
          [1, 2, 3],
        ])
          Row(children: [for (final d in row) Expanded(child: key(d))]),
        Row(children: [const Expanded(child: SizedBox()), Expanded(child: key(0)), const Expanded(child: SizedBox())]),
      ]),
    );

    final digits = Column(mainAxisSize: MainAxisSize.min, children: [
      if (pos + 2 < c.length)
        Text('${c[pos + 2]}', style: TextStyle(fontSize: digitSize * 0.5, color: fade(cs.onSurface, 0.3), fontWeight: FontWeight.w700)),
      if (!atEnd) ...[
        Text('${c[pos + 1]}', style: TextStyle(fontSize: digitSize, fontWeight: FontWeight.w900)),
        Text('+', style: TextStyle(fontSize: digitSize * 0.45, color: t.color, fontWeight: FontWeight.w900)),
        Text('${c[pos]}', style: TextStyle(fontSize: digitSize, fontWeight: FontWeight.w900)),
      ] else
        const Padding(padding: EdgeInsets.all(20), child: Text('Lajur selesai, tunggu lajur berikutnya…', textAlign: TextAlign.center)),
    ]);

    return Column(children: [
      RunnerBar(
        title: '${t.icon} ${t.title}',
        color: t.color,
        info: 'Lajur ${col + 1}/${t.kCols}',
        progress: (col + colSw.elapsedMilliseconds / (t.kSec * 1000)) / t.kCols,
        remaining: left,
      ),
      LinearProgressIndicator(
        value: (colSw.elapsedMilliseconds / (t.kSec * 1000)).clamp(0.0, 1.0),
        minHeight: 6,
        color: left <= 3 ? Colors.red : t.color,
        backgroundColor: fade(t.color, 0.15),
      ),
      Expanded(
        child: tablet && MediaQuery.sizeOf(context).width > MediaQuery.sizeOf(context).height
            ? Row(children: [
                Expanded(child: Center(child: digits)),
                Expanded(child: Center(child: SingleChildScrollView(child: keypad))),
              ])
            : Column(children: [
                Expanded(child: Center(child: FittedBox(child: digits))),
                Padding(padding: const EdgeInsets.fromLTRB(12, 0, 12, 12), child: SafeArea(top: false, child: keypad)),
              ]),
      ),
    ]);
  }
}

import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/app_state.dart';
import '../../core/scoring.dart';
import '../../core/util.dart';
import '../../data/battery.dart';
import '../widgets.dart';

const _letters = 'ABCDEFGH';

/// Tampilan satu soal pilihan ganda (dipakai juga untuk contoh soal).
class QuestionView extends StatelessWidget {
  final Question q;
  final int? selected;
  final Color color;
  final bool tablet;
  final ValueChanged<int> onSelect;
  final int? reveal; // tampilkan jawaban benar (contoh soal)
  const QuestionView({
    super.key,
    required this.q,
    required this.selected,
    required this.color,
    required this.tablet,
    required this.onSelect,
    this.reveal,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final s = AppScope.of(context).settings;
    final stemStyle = q.bigStem
        ? TextStyle(
            fontSize: q.mono ? 30 : (q.stem != null && q.stem!.length > 40 ? 22 : 30),
            fontWeight: FontWeight.w700,
            fontFamily: q.mono ? 'monospace' : null,
            letterSpacing: q.mono ? 4 : 0,
            height: 1.5)
        : const TextStyle(fontSize: 17, height: 1.5, fontWeight: FontWeight.w500);

    Widget option(int i) {
      final sel = selected == i;
      final isRight = reveal != null && reveal == i;
      final isWrong = reveal != null && sel && reveal != i;
      final bg = isRight
          ? fade(Colors.green, 0.2)
          : isWrong
              ? fade(Colors.red, 0.18)
              : sel
                  ? fade(color, 0.18)
                  : cs.surface;
      final bd = isRight ? Colors.green : (isWrong ? Colors.red : (sel ? color : fade(cs.outline, 0.4)));
      if (q.bigOptions) {
        return Material(
          color: bg,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(s.radius), side: BorderSide(color: bd, width: sel ? 3 : 1.5)),
          child: InkWell(
            borderRadius: BorderRadius.circular(s.radius),
            onTap: () => onSelect(i),
            child: SizedBox(
              width: tablet ? 104 : 76,
              height: tablet ? 104 : 76,
              child: Center(child: Text(q.options[i], style: TextStyle(fontSize: tablet ? 50 : 38))),
            ),
          ),
        );
      }
      return Material(
        color: bg,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(s.radius), side: BorderSide(color: bd, width: sel ? 2.5 : 1.2)),
        child: InkWell(
          borderRadius: BorderRadius.circular(s.radius),
          onTap: () => onSelect(i),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            child: Row(children: [
              CircleAvatar(
                radius: 16,
                backgroundColor: sel ? color : fade(color, 0.15),
                child: Text(_letters[i % _letters.length],
                    style: TextStyle(color: sel ? Colors.white : color, fontWeight: FontWeight.w800)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(q.options[i],
                    style: TextStyle(fontSize: q.options[i].runes.length <= 6 ? 22 : 16, fontWeight: FontWeight.w600)),
              ),
              if (isRight) const Icon(Icons.check_circle, color: Colors.green),
              if (isWrong) const Icon(Icons.cancel, color: Colors.red),
            ]),
          ),
        ),
      );
    }

    final n = q.options.length;
    Widget options;
    if (q.bigOptions) {
      options = Wrap(alignment: WrapAlignment.center, spacing: 12, runSpacing: 12, children: [for (int i = 0; i < n; i++) option(i)]);
    } else if (tablet || (n == 2)) {
      options = LayoutBuilder(builder: (ctx, c) {
        final w = (c.maxWidth - 12) / 2;
        return Wrap(spacing: 12, runSpacing: 10, children: [for (int i = 0; i < n; i++) SizedBox(width: w, child: option(i))]);
      });
    } else {
      options = Column(children: [for (int i = 0; i < n; i++) Padding(padding: const EdgeInsets.only(bottom: 10), child: option(i))]);
    }

    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Text(q.prompt, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
      const SizedBox(height: 12),
      if (q.stem != null)
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
          decoration: BoxDecoration(
            color: fade(color, 0.08),
            borderRadius: BorderRadius.circular(s.radius),
            border: Border.all(color: fade(color, 0.35)),
          ),
          child: Text(q.stem!, textAlign: q.bigStem ? TextAlign.center : TextAlign.start, style: stemStyle),
        ),
      const SizedBox(height: 16),
      options,
    ]);
  }
}

class McqRunner extends StatefulWidget {
  final Subtest t;
  final void Function(SubtestOutcome) onDone;
  const McqRunner({super.key, required this.t, required this.onDone});
  @override
  State<McqRunner> createState() => _McqRunnerState();
}

class _McqRunnerState extends State<McqRunner> {
  late List<int> ans;
  int i = 0;
  late int remaining;
  Timer? timer;
  bool done = false;
  final sw = Stopwatch();

  @override
  void initState() {
    super.initState();
    ans = List.filled(widget.t.questions.length, -1);
    remaining = widget.t.seconds;
    sw.start();
    if (widget.t.seconds > 0) {
      timer = Timer.periodic(const Duration(seconds: 1), (_) {
        if (!mounted || done) return;
        setState(() => remaining--);
        if (remaining <= 0) _finish(timeUp: true);
      });
    }
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  void _select(int k) {
    if (done) return;
    buzz(context);
    setState(() => ans[i] = k);
    final auto = AppScope.read(context).settings.autoNext;
    if (auto && i < ans.length - 1) {
      final cur = i;
      Future.delayed(const Duration(milliseconds: 230), () {
        if (mounted && !done && i == cur) setState(() => i++);
      });
    }
  }

  void _finish({bool timeUp = false}) {
    if (done) return;
    done = true;
    timer?.cancel();
    sw.stop();
    final o = SubtestOutcome(widget.t.id);
    final qs = widget.t.questions;
    o.total = qs.length;
    o.secondsUsed = sw.elapsed.inSeconds;
    int wrongShown = 0;
    for (int k = 0; k < qs.length; k++) {
      if (ans[k] >= 0) o.answered++;
      if (ans[k] == qs[k].answer) {
        o.correct++;
      } else if (wrongShown < 15 && !qs[k].bigOptions) {
        wrongShown++;
        o.review.add({
          's': widget.t.title,
          'q': '${qs[k].prompt}${qs[k].stem != null ? '\n${qs[k].stem}' : ''}',
          'a': ans[k] >= 0 ? qs[k].options[ans[k]] : '(tidak dijawab)',
          'k': qs[k].options[qs[k].answer],
        });
      }
    }
    if (timeUp) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('⏰ Waktu habis! Lanjut ke tes berikutnya.')));
    }
    widget.onDone(o);
  }

  Future<void> _askFinish() async {
    final kosong = ans.where((e) => e < 0).length;
    final ok = await confirm(
      context,
      'Selesaikan tes ini?',
      kosong > 0 ? 'Masih ada $kosong soal yang belum dijawab. Yakin ingin selesai?' : 'Semua soal sudah dijawab. Lanjutkan?',
      yes: 'Selesai',
    );
    if (ok && mounted) _finish();
  }

  void _grid() {
    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: Wrap(spacing: 8, runSpacing: 8, children: [
            for (int k = 0; k < ans.length; k++)
              InkWell(
                onTap: () {
                  Navigator.pop(ctx);
                  setState(() => i = k);
                },
                child: Container(
                  width: 44,
                  height: 44,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: ans[k] >= 0 ? widget.t.color : Colors.transparent,
                    border: Border.all(color: k == i ? Colors.black54 : widget.t.color, width: k == i ? 3 : 1.5),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text('${k + 1}', style: TextStyle(fontWeight: FontWeight.w700, color: ans[k] >= 0 ? Colors.white : null)),
                ),
              ),
          ]),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.t;
    final st = AppScope.of(context).settings;
    final tablet = isTabletLayout(context, st.layout);
    final n = t.questions.length;
    final answered = ans.where((e) => e >= 0).length;
    final last = i == n - 1;
    return Column(children: [
      RunnerBar(
        title: '${t.icon} ${t.title}',
        color: t.color,
        info: 'Soal ${i + 1}/$n',
        progress: n == 0 ? 0 : answered / n,
        remaining: t.seconds > 0 ? remaining : null,
      ),
      Expanded(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: ContentBox(
            max: tablet ? 900 : 640,
            child: n == 0
                ? const Text('Tidak ada soal.')
                : QuestionView(
                    key: ValueKey(i),
                    q: t.questions[i],
                    selected: ans[i] >= 0 ? ans[i] : null,
                    color: t.color,
                    tablet: tablet,
                    onSelect: _select,
                  ),
          ),
        ),
      ),
      SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 4, 12, 10),
          child: Row(children: [
            IconButton.filledTonal(onPressed: i > 0 ? () => setState(() => i--) : null, icon: const Icon(Icons.chevron_left)),
            const SizedBox(width: 6),
            OutlinedButton.icon(onPressed: _grid, icon: const Icon(Icons.grid_view_rounded, size: 18), label: Text('$answered/$n')),
            const Spacer(),
            if (!last)
              FilledButton.icon(
                onPressed: () => setState(() => i++),
                icon: const Icon(Icons.chevron_right),
                label: const Text('Berikutnya'),
                style: FilledButton.styleFrom(backgroundColor: t.color),
              )
            else
              FilledButton.icon(
                onPressed: _askFinish,
                icon: const Icon(Icons.flag_rounded),
                label: const Text('Selesai'),
                style: FilledButton.styleFrom(backgroundColor: Colors.green),
              ),
          ]),
        ),
      ),
    ]);
  }
}

/// Bilah atas saat tes berjalan: judul, info, sisa waktu & progres.
class RunnerBar extends StatelessWidget {
  final String title;
  final Color color;
  final String info;
  final double progress;
  final int? remaining;
  const RunnerBar({super.key, required this.title, required this.color, required this.info, required this.progress, this.remaining});
  @override
  Widget build(BuildContext context) {
    final low = remaining != null && remaining! <= 30;
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
      decoration: BoxDecoration(gradient: LinearGradient(colors: [color, Color.lerp(color, Colors.black, 0.2)!])),
      child: SafeArea(
        bottom: false,
        child: Column(children: [
          Row(children: [
            Expanded(
              child: Text(title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w800)),
            ),
            Text(info, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
            if (remaining != null) ...[
              const SizedBox(width: 10),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(color: low ? Colors.red : Colors.white, borderRadius: BorderRadius.circular(20)),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  Icon(Icons.timer_outlined, size: 16, color: low ? Colors.white : color),
                  const SizedBox(width: 4),
                  Text(timerText(remaining!),
                      style: TextStyle(fontWeight: FontWeight.w800, color: low ? Colors.white : color, fontFeatures: const [])),
                ]),
              ),
            ],
          ]),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(value: progress.clamp(0.0, 1.0), minHeight: 6, color: Colors.white, backgroundColor: Colors.white24),
          ),
        ]),
      ),
    );
  }
}

import 'package:flutter/material.dart';

import '../../core/app_state.dart';
import '../../core/scoring.dart';
import '../../core/util.dart';
import '../../data/battery.dart';
import '../widgets.dart';
import 'mcq_runner.dart';

class LikertRunner extends StatefulWidget {
  final Subtest t;
  final void Function(SubtestOutcome) onDone;
  const LikertRunner({super.key, required this.t, required this.onDone});
  @override
  State<LikertRunner> createState() => _LikertRunnerState();
}

class _LikertRunnerState extends State<LikertRunner> {
  late List<int> ans;
  int i = 0;
  bool done = false;
  final sw = Stopwatch()..start();

  @override
  void initState() {
    super.initState();
    ans = List.filled(widget.t.likert.length, -1);
  }

  static const _warna5 = [Color(0xFFE53935), Color(0xFFFB8C00), Color(0xFF9E9E9E), Color(0xFF7CB342), Color(0xFF2E7D32)];
  static const _warna3 = [Color(0xFFE53935), Color(0xFFFFA000), Color(0xFF43A047)];

  void _select(int k) {
    if (done) return;
    buzz(context);
    setState(() => ans[i] = k);
    if (i < ans.length - 1) {
      final cur = i;
      Future.delayed(const Duration(milliseconds: 220), () {
        if (mounted && !done && i == cur) setState(() => i++);
      });
    }
  }

  void _finish() {
    if (done) return;
    done = true;
    final o = SubtestOutcome(widget.t.id);
    o.total = ans.length;
    o.answered = ans.where((e) => e >= 0).length;
    o.secondsUsed = sw.elapsed.inSeconds;
    o.scale = scoreLikert(widget.t.likert, ans, widget.t.scale.length);
    widget.onDone(o);
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.t;
    final st = AppScope.of(context).settings;
    final tablet = isTabletLayout(context, st.layout);
    final n = t.likert.length;
    final answered = ans.where((e) => e >= 0).length;
    final allDone = answered == n;
    final colors = t.scale.length == 3 ? _warna3 : _warna5;
    final cs = Theme.of(context).colorScheme;
    return Column(children: [
      RunnerBar(title: '${t.icon} ${t.title}', color: t.color, info: '${i + 1}/$n', progress: n == 0 ? 0 : answered / n),
      Expanded(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: ContentBox(
            max: tablet ? 820 : 640,
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              const SizedBox(height: 8),
              Container(
                key: ValueKey(i),
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  gradient: LinearGradient(colors: [fade(t.color, 0.16), fade(t.color, 0.05)]),
                  borderRadius: BorderRadius.circular(st.radius + 4),
                  border: Border.all(color: fade(t.color, 0.4)),
                ),
                child: Text(n == 0 ? '-' : t.likert[i].text,
                    textAlign: TextAlign.center, style: TextStyle(fontSize: tablet ? 24 : 20, fontWeight: FontWeight.w700, height: 1.4)),
              ),
              const SizedBox(height: 22),
              for (int k = 0; k < t.scale.length; k++)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Material(
                    color: ans[i] == k ? colors[k] : cs.surface,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(st.radius),
                      side: BorderSide(color: colors[k], width: 2),
                    ),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(st.radius),
                      onTap: () => _select(k),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
                        child: Text(t.scale[k],
                            textAlign: TextAlign.center,
                            style: TextStyle(
                                fontSize: 17, fontWeight: FontWeight.w700, color: ans[i] == k ? Colors.white : colors[k])),
                      ),
                    ),
                  ),
                ),
            ]),
          ),
        ),
      ),
      SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 4, 12, 10),
          child: Row(children: [
            IconButton.filledTonal(onPressed: i > 0 ? () => setState(() => i--) : null, icon: const Icon(Icons.chevron_left)),
            const Spacer(),
            if (i < n - 1)
              FilledButton(
                onPressed: ans[i] >= 0 ? () => setState(() => i++) : null,
                style: FilledButton.styleFrom(backgroundColor: t.color),
                child: const Text('Berikutnya'),
              )
            else
              FilledButton.icon(
                onPressed: allDone ? _finish : null,
                icon: const Icon(Icons.flag_rounded),
                label: Text(allDone ? 'Selesai' : 'Jawab semua dulu ($answered/$n)'),
                style: FilledButton.styleFrom(backgroundColor: Colors.green),
              ),
          ]),
        ),
      ),
    ]);
  }
}

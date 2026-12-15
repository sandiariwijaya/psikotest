import 'package:flutter/material.dart';

import '../core/app_state.dart';
import '../core/models.dart';
import '../core/scoring.dart';
import '../core/util.dart';
import '../data/battery.dart';
import 'result_screen.dart';
import 'runners/kraepelin_runner.dart';
import 'runners/likert_runner.dart';
import 'runners/mcq_runner.dart';
import 'runners/memory_runner.dart';
import 'widgets.dart';

class TestSessionScreen extends StatefulWidget {
  final Participant participant;
  final AppSettings settings;
  final bool practice;
  const TestSessionScreen({super.key, required this.participant, required this.settings, this.practice = false});
  @override
  State<TestSessionScreen> createState() => _TestSessionScreenState();
}

class _TestSessionScreenState extends State<TestSessionScreen> {
  late final List<Subtest> battery;
  int idx = 0;
  String phase = 'prep'; // prep | intro | run | rest
  final outcomes = <SubtestOutcome>[];
  bool finishing = false;

  @override
  void initState() {
    super.initState();
    battery = buildBattery(widget.participant.module, widget.participant.ageYears, widget.settings, practice: widget.practice);
  }

  Subtest get cur => battery[idx];

  void _onDone(SubtestOutcome o) {
    if (finishing) return;
    outcomes.add(o);
    if (idx >= battery.length - 1) {
      _complete();
      return;
    }
    setState(() {
      idx++;
      phase = widget.settings.breakBetween ? 'rest' : 'intro';
    });
  }

  Future<void> _complete() async {
    setState(() => finishing = true);
    final res = buildResult(widget.participant, battery, outcomes, widget.practice);
    final st = AppScope.read(context);
    if (!widget.practice) await st.addResult(res);
    if (!mounted) return;
    if (st.settings.hideResult && !widget.practice) {
      Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => const _FinishedHidden()));
    } else {
      Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => ResultScreen(result: res, justFinished: true)));
    }
  }

  Future<bool> _confirmExit() => confirm(
        context,
        'Keluar dari tes?',
        widget.practice ? 'Latihan akan dihentikan.' : 'Tes belum selesai. Jawaban yang sudah dikerjakan TIDAK akan disimpan.',
        yes: 'Keluar',
        danger: true,
      );

  @override
  Widget build(BuildContext context) {
    Widget body;
    switch (phase) {
      case 'prep':
        body = _Prep(
          battery: battery,
          participant: widget.participant,
          practice: widget.practice,
          onStart: () => setState(() => phase = 'intro'),
        );
        break;
      case 'intro':
        body = _Intro(key: ValueKey('intro-$idx'), t: cur, index: idx, total: battery.length, onStart: () => setState(() => phase = 'run'));
        break;
      case 'rest':
        body = _Rest(next: cur, done: idx, total: battery.length, onNext: () => setState(() => phase = 'intro'));
        break;
      default:
        final k = ValueKey('${cur.id}-$idx');
        switch (cur.kind) {
          case SubtestKind.mcq:
            body = McqRunner(key: k, t: cur, onDone: _onDone);
            break;
          case SubtestKind.likert:
            body = LikertRunner(key: k, t: cur, onDone: _onDone);
            break;
          case SubtestKind.memory:
            body = MemoryRunner(key: k, t: cur, onDone: _onDone);
            break;
          case SubtestKind.kraepelin:
            body = KraepelinRunner(key: k, t: cur, onDone: _onDone);
            break;
        }
    }
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        final ok = await _confirmExit();
        if (ok && context.mounted) Navigator.of(context).pop();
      },
      child: Scaffold(body: finishing ? const Center(child: CircularProgressIndicator()) : body),
    );
  }
}

class _Prep extends StatelessWidget {
  final List<Subtest> battery;
  final Participant participant;
  final bool practice;
  final VoidCallback onStart;
  const _Prep({required this.battery, required this.participant, required this.practice, required this.onStart});

  @override
  Widget build(BuildContext context) {
    final st = AppScope.of(context).settings;
    final tablet = isTabletLayout(context, st.layout);
    final total = battery.fold<int>(0, (a, b) => a + b.estSeconds);
    final anak = participant.module == 'anak';
    return SafeArea(
      child: ListView(padding: const EdgeInsets.all(16), children: [
        ContentBox(
          max: tablet ? 900 : 640,
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Row(children: [
              IconButton(onPressed: () => Navigator.maybePop(context), icon: const Icon(Icons.close)),
              Expanded(
                child: Text(practice ? 'Mode Latihan' : 'Persiapan Psikotest',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
              ),
            ]),
            const SizedBox(height: 8),
            GradHeader(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(participant.name, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
                const SizedBox(height: 4),
                Text('${anak ? 'Modul Anak (Masa Sekolah)' : 'Modul Dewasa (Pencari Kerja)'} • ${participant.ageYears} tahun'),
                const SizedBox(height: 8),
                Text('${battery.length} subtes • perkiraan ± ${(total / 60).ceil()} menit',
                    style: const TextStyle(fontWeight: FontWeight.w700)),
                if (practice) const Text('Latihan: 3 soal per subtes, tanpa batas waktu, hasil tidak disimpan.'),
              ]),
            ),
            const SectionTitle('Petunjuk Umum', icon: '📋'),
            SoftCard(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                for (final s in [
                  'Kerjakan di tempat yang tenang dan terang, jauhkan gangguan.',
                  'Pastikan baterai cukup dan jangan keluar dari aplikasi selama tes.',
                  'Setiap subtes diawali instruksi dan CONTOH SOAL. Baca dengan teliti.',
                  'Beberapa subtes memiliki batas waktu. Kerjakan yang mudah terlebih dahulu.',
                  if (anak) 'Untuk anak usia 6–8 tahun, soal boleh dibacakan orang tua/guru tanpa memberi tahu jawaban.',
                  'Pada tes kepribadian/minat tidak ada jawaban benar-salah. Jawablah dengan jujur.',
                ])
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      const Text('✅  '),
                      Expanded(child: Text(s)),
                    ]),
                  ),
              ]),
            ),
            const SectionTitle('Urutan Tes', icon: '🗂️'),
            Wrap(spacing: 10, runSpacing: 10, children: [
              for (int i = 0; i < battery.length; i++)
                SizedBox(
                  width: tablet ? 280 : double.infinity,
                  child: SoftCard(
                    padding: const EdgeInsets.all(12),
                    child: Row(children: [
                      CircleAvatar(backgroundColor: fade(battery[i].color, 0.2), child: Text(battery[i].icon)),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text('${i + 1}. ${battery[i].title}', style: const TextStyle(fontWeight: FontWeight.w700)),
                          Text('${battery[i].itemLabel} • ${battery[i].kind == SubtestKind.mcq ? durasi(battery[i].seconds) : 'mengikuti alur'}',
                              style: const TextStyle(fontSize: 12.5)),
                        ]),
                      ),
                    ]),
                  ),
                ),
            ]),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: onStart,
              icon: const Icon(Icons.play_arrow_rounded),
              label: const Text('Saya Siap, Mulai'),
              style: FilledButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 18), textStyle: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
            ),
            const SizedBox(height: 20),
          ]),
        ),
      ]),
    );
  }
}

class _Intro extends StatefulWidget {
  final Subtest t;
  final int index, total;
  final VoidCallback onStart;
  const _Intro({super.key, required this.t, required this.index, required this.total, required this.onStart});
  @override
  State<_Intro> createState() => _IntroState();
}

class _IntroState extends State<_Intro> {
  int? pickEx;

  @override
  Widget build(BuildContext context) {
    final t = widget.t;
    final st = AppScope.of(context).settings;
    final tablet = isTabletLayout(context, st.layout);
    return SafeArea(
      child: ListView(padding: const EdgeInsets.all(16), children: [
        ContentBox(
          max: tablet ? 900 : 640,
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            GradHeader(
              colors: [t.color, Color.lerp(t.color, Colors.black, 0.25)!],
              child: Row(children: [
                Text(t.icon, style: const TextStyle(fontSize: 46)),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('Subtes ${widget.index + 1} dari ${widget.total}', style: const TextStyle(fontWeight: FontWeight.w600)),
                    Text(t.title, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900)),
                    Text('${t.itemLabel}${t.kind == SubtestKind.mcq ? ' • ${durasi(t.seconds)}' : ''}'),
                  ]),
                ),
              ]),
            ),
            const SectionTitle('Instruksi', icon: '📌'),
            SoftCard(child: Text(t.instruction, style: const TextStyle(fontSize: 16, height: 1.5))),
            if (t.example != null) ...[
              const SectionTitle('Contoh Soal (coba jawab)', icon: '✏️'),
              SoftCard(
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  QuestionView(
                    q: t.example!,
                    selected: pickEx,
                    color: t.color,
                    tablet: tablet,
                    reveal: pickEx == null ? null : t.example!.answer,
                    onSelect: (k) => setState(() => pickEx = k),
                  ),
                  if (pickEx != null) ...[
                    const SizedBox(height: 12),
                    Text(pickEx == t.example!.answer ? '👍 Benar!' : '🙂 Belum tepat.',
                        style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16, color: pickEx == t.example!.answer ? Colors.green : Colors.orange)),
                    if (t.exampleExplain != null) Text(t.exampleExplain!),
                  ],
                ]),
              ),
            ],
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: widget.onStart,
              icon: const Icon(Icons.play_arrow_rounded),
              label: Text(t.kind == SubtestKind.mcq && t.seconds > 0 ? 'Mulai (waktu berjalan)' : 'Mulai'),
              style: FilledButton.styleFrom(
                backgroundColor: t.color,
                padding: const EdgeInsets.symmetric(vertical: 18),
                textStyle: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
              ),
            ),
          ]),
        ),
      ]),
    );
  }
}

class _Rest extends StatelessWidget {
  final Subtest next;
  final int done, total;
  final VoidCallback onNext;
  const _Rest({required this.next, required this.done, required this.total, required this.onNext});
  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ContentBox(
            max: 520,
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              const Text('🎉', style: TextStyle(fontSize: 70)),
              Text('Bagus! $done dari $total subtes selesai', textAlign: TextAlign.center, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
              const SizedBox(height: 10),
              const Text('Tarik napas sejenak, minum air bila perlu, lalu lanjutkan.', textAlign: TextAlign.center),
              const SizedBox(height: 18),
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: LinearProgressIndicator(value: done / total, minHeight: 12),
              ),
              const SizedBox(height: 22),
              Text('Berikutnya: ${next.icon} ${next.title}', style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
              const SizedBox(height: 14),
              FilledButton.icon(
                onPressed: onNext,
                icon: const Icon(Icons.arrow_forward_rounded),
                label: const Text('Lanjutkan'),
                style: FilledButton.styleFrom(backgroundColor: next.color, padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 16)),
              ),
            ]),
          ),
        ),
      ),
    );
  }
}

class _FinishedHidden extends StatelessWidget {
  const _FinishedHidden();
  @override
  Widget build(BuildContext context) => Scaffold(
        body: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(28),
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                const Text('✅', style: TextStyle(fontSize: 72)),
                Text('Psikotest Selesai', style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w900)),
                const SizedBox(height: 10),
                const Text('Terima kasih. Hasil telah tersimpan dan dapat dilihat oleh pengawas melalui menu Riwayat.', textAlign: TextAlign.center),
                const SizedBox(height: 24),
                FilledButton(onPressed: () => Navigator.pop(context), child: const Text('Kembali ke Beranda')),
              ]),
            ),
          ),
        ),
      );
}

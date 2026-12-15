import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/app_state.dart';
import '../core/util.dart';
import 'widgets.dart';

class _Op {
  final String id, label, sym, icon;
  final Color color;
  const _Op(this.id, this.label, this.sym, this.icon, this.color);
}

const _ops = [
  _Op('tambah', 'Penjumlahan', '+', '➕', Color(0xFF43A047)),
  _Op('kurang', 'Pengurangan', '−', '➖', Color(0xFF1E88E5)),
  _Op('kali', 'Perkalian', '×', '✖️', Color(0xFFF4511E)),
  _Op('bagi', 'Pembagian', ':', '➗', Color(0xFF8E24AA)),
  _Op('campur', 'Campuran', '±', '🔀', Color(0xFFE91E63)),
];
const _levels = ['Mudah', 'Sedang', 'Sulit'];

class _Soal {
  final int a, b, ans;
  final String sym;
  int? jawab;
  _Soal(this.a, this.b, this.ans, this.sym);
  String get teks => '$a $sym $b';
  bool get benar => jawab == ans;
}

_Soal _buat(Random r, String op, int level) {
  int rng(int lo, int hi) => lo + r.nextInt(hi - lo + 1);
  if (op == 'campur') op = pick(r, ['tambah', 'kurang', 'kali', 'bagi']);
  switch (op) {
    case 'kurang':
      final a = level == 0 ? rng(2, 20) : (level == 1 ? rng(20, 99) : rng(100, 999));
      final b = rng(1, a);
      return _Soal(a, b, a - b, '−');
    case 'kali':
      final a = level == 0 ? rng(1, 5) : (level == 1 ? rng(2, 10) : rng(11, 30));
      final b = level == 0 ? rng(1, 10) : (level == 1 ? rng(2, 10) : rng(2, 12));
      return _Soal(a, b, a * b, '×');
    case 'bagi':
      final b = level == 0 ? rng(1, 5) : (level == 1 ? rng(2, 10) : rng(3, 15));
      final q = level == 0 ? rng(1, 10) : (level == 1 ? rng(2, 10) : rng(5, 30));
      return _Soal(b * q, b, q, ':');
    default:
      final a = level == 0 ? rng(1, 10) : (level == 1 ? rng(10, 99) : rng(100, 999));
      final b = level == 0 ? rng(1, 10) : (level == 1 ? rng(10, 99) : rng(100, 999));
      return _Soal(a, b, a + b, '+');
  }
}

class LatihanHitungScreen extends StatefulWidget {
  const LatihanHitungScreen({super.key});
  @override
  State<LatihanHitungScreen> createState() => _LatihanHitungScreenState();
}

class _LatihanHitungScreenState extends State<LatihanHitungScreen> {
  final r = Random();
  String phase = 'setup'; // setup | play | done
  int opIdx = 0, level = 0, jumlah = 10, waktu = 0; // waktu per soal (detik), 0 = bebas
  bool pilihan = false;
  List<_Soal> soal = [];
  int i = 0, streak = 0, bestStreak = 0;
  String input = '';
  String? flash; // 'ok' | 'no'
  bool locked = false;
  Timer? timer;
  int sisa = 0;
  final sw = Stopwatch();
  List<int> opsi = [];
  Map<String, dynamic> best = {};
  bool rekorBaru = false;

  _Op get op => _ops[opIdx];
  String get bestKey => '${op.id}_$level';

  @override
  void initState() {
    super.initState();
    _loadBest();
  }

  Future<void> _loadBest() async {
    try {
      final p = await SharedPreferences.getInstance();
      final s = p.getString('latihan_best');
      if (s != null && mounted) setState(() => best = Map<String, dynamic>.from(jsonDecode(s) as Map));
    } catch (_) {}
  }

  Future<void> _saveBest() async {
    try {
      final p = await SharedPreferences.getInstance();
      await p.setString('latihan_best', jsonEncode(best));
    } catch (_) {}
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  void _mulai() {
    soal = [for (int k = 0; k < jumlah; k++) _buat(r, op.id, level)];
    i = 0;
    streak = 0;
    bestStreak = 0;
    input = '';
    flash = null;
    locked = false;
    rekorBaru = false;
    sw
      ..reset()
      ..start();
    setState(() => phase = 'play');
    _siapSoal();
  }

  void _siapSoal() {
    final s = soal[i];
    final set = <int>{s.ans};
    final step = max(1, (s.ans.abs() / 10).round());
    var k = 1;
    while (set.length < 4) {
      final v = s.ans + (r.nextBool() ? k : -k) * (r.nextBool() ? 1 : step);
      if (v >= 0) set.add(v);
      k++;
    }
    opsi = set.toList()..shuffle(r);
    timer?.cancel();
    if (waktu > 0) {
      sisa = waktu;
      timer = Timer.periodic(const Duration(seconds: 1), (t) {
        if (!mounted || locked) return;
        setState(() => sisa--);
        if (sisa <= 0) {
          t.cancel();
          _jawab(null);
        }
      });
    }
  }

  void _jawab(int? v) {
    if (locked || phase != 'play') return;
    locked = true;
    timer?.cancel();
    final s = soal[i];
    s.jawab = v;
    final ok = s.benar;
    if (ok) {
      streak++;
      bestStreak = max(bestStreak, streak);
    } else {
      streak = 0;
    }
    buzz(context, heavy: !ok);
    setState(() => flash = ok ? 'ok' : 'no');
    Future.delayed(Duration(milliseconds: ok ? 450 : 1100), () {
      if (!mounted || phase != 'play') return;
      if (i >= soal.length - 1) {
        _selesai();
      } else {
        setState(() {
          i++;
          input = '';
          flash = null;
          locked = false;
        });
        _siapSoal();
      }
    });
  }

  void _selesai() {
    sw.stop();
    timer?.cancel();
    final benar = soal.where((e) => e.benar).length;
    final b = best[bestKey];
    final prev = b is Map ? (b['benar'] as num?)?.toInt() ?? 0 : 0;
    final prevTotal = b is Map ? (b['total'] as num?)?.toInt() ?? 1 : 1;
    final pct = benar / soal.length;
    if (b is! Map || pct > prev / max(1, prevTotal)) {
      best[bestKey] = {'benar': benar, 'total': soal.length, 'detik': sw.elapsed.inSeconds, 'tgl': DateTime.now().toIso8601String()};
      rekorBaru = b is Map;
      _saveBest();
    }
    setState(() => phase = 'done');
  }

  void _key(String k) {
    if (locked) return;
    setState(() {
      if (k == '⌫') {
        if (input.isNotEmpty) input = input.substring(0, input.length - 1);
      } else if (input.length < 6) {
        input += k;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final st = AppScope.of(context).settings;
    final tablet = isTabletLayout(context, st.layout);
    return PopScope(
      canPop: phase != 'play',
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        final ok = await confirm(context, 'Hentikan latihan?', 'Latihan yang sedang berjalan akan dihentikan.', yes: 'Hentikan');
        if (ok && mounted) {
          timer?.cancel();
          setState(() => phase = 'setup');
        }
      },
      child: Scaffold(
        appBar: AppBar(title: const Text('Latihan Hitungan')),
        body: SafeArea(
          child: phase == 'setup'
              ? _setup(tablet)
              : phase == 'play'
                  ? _play(tablet, st.radius)
                  : _done(tablet),
        ),
      ),
    );
  }

  Widget _setup(bool tablet) {
    final b = best[bestKey];
    return ListView(padding: const EdgeInsets.all(16), children: [
      ContentBox(
        max: tablet ? 900 : 640,
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          GradHeader(
            colors: [op.color, Color.lerp(op.color, Colors.black, 0.25)!],
            child: Row(children: [
              Text(op.icon, style: const TextStyle(fontSize: 44)),
              const SizedBox(width: 14),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(op.label, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900)),
                  Text('Level ${_levels[level]} • $jumlah soal'),
                  if (b is Map) Text('🏆 Rekor: ${b['benar']}/${b['total']} benar • ${durasi((b['detik'] as num).toInt())}'),
                ]),
              ),
            ]),
          ),
          const SectionTitle('Jenis hitungan', icon: '🧮'),
          GridView(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: tablet ? 5 : 3, mainAxisSpacing: 10, crossAxisSpacing: 10, mainAxisExtent: 96),
            children: [
              for (int k = 0; k < _ops.length; k++)
                Material(
                  color: k == opIdx ? _ops[k].color : fade(_ops[k].color, 0.12),
                  borderRadius: BorderRadius.circular(16),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: () => setState(() => opIdx = k),
                    child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                      Text(_ops[k].icon, style: const TextStyle(fontSize: 28)),
                      const SizedBox(height: 4),
                      Text(_ops[k].label,
                          textAlign: TextAlign.center,
                          style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13, color: k == opIdx ? Colors.white : Color.lerp(_ops[k].color, Colors.black, 0.3))),
                    ]),
                  ),
                ),
            ],
          ),
          const SectionTitle('Tingkat kesulitan', icon: '📶'),
          SegmentedButton<int>(
            segments: [for (int k = 0; k < 3; k++) ButtonSegment(value: k, label: Text(_levels[k]))],
            selected: {level},
            onSelectionChanged: (v) => setState(() => level = v.first),
          ),
          const SectionTitle('Jumlah soal', icon: '🔟'),
          SegmentedButton<int>(
            segments: const [ButtonSegment(value: 10, label: Text('10')), ButtonSegment(value: 20, label: Text('20')), ButtonSegment(value: 30, label: Text('30'))],
            selected: {jumlah},
            onSelectionChanged: (v) => setState(() => jumlah = v.first),
          ),
          const SectionTitle('Waktu per soal', icon: '⏱️'),
          SegmentedButton<int>(
            segments: const [
              ButtonSegment(value: 0, label: Text('Bebas')),
              ButtonSegment(value: 20, label: Text('20 dtk')),
              ButtonSegment(value: 10, label: Text('10 dtk')),
              ButtonSegment(value: 5, label: Text('5 dtk')),
            ],
            selected: {waktu},
            onSelectionChanged: (v) => setState(() => waktu = v.first),
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Mode pilihan ganda'),
            subtitle: const Text('Cocok untuk anak kecil. Bila mati, jawaban diketik.'),
            value: pilihan,
            onChanged: (v) => setState(() => pilihan = v),
          ),
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: _mulai,
            icon: const Icon(Icons.play_arrow_rounded),
            label: const Text('Mulai Latihan'),
            style: FilledButton.styleFrom(backgroundColor: op.color, padding: const EdgeInsets.symmetric(vertical: 16), textStyle: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
          ),
        ]),
      ),
    ]);
  }

  Widget _play(bool tablet, double radius) {
    final s = soal[i];
    final cs = Theme.of(context).colorScheme;
    final fc = flash == 'ok' ? Colors.green : (flash == 'no' ? Colors.red : op.color);
    final soalBox = AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      padding: const EdgeInsets.symmetric(vertical: 22, horizontal: 16),
      decoration: BoxDecoration(
        color: fade(fc, flash == null ? 0.08 : 0.2),
        borderRadius: BorderRadius.circular(radius + 4),
        border: Border.all(color: fc, width: 2),
      ),
      child: Column(children: [
        FittedBox(child: Text('${s.teks} = ${pilihan ? '?' : (input.isEmpty ? '?' : input)}', style: TextStyle(fontSize: tablet ? 54 : 42, fontWeight: FontWeight.w900))),
        if (flash == 'ok') const Text('✅ Benar!', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: Colors.green)),
        if (flash == 'no') Text('❌ Jawaban benar: ${s.ans}', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: Colors.red)),
      ]),
    );

    Widget tombol(String k, {Color? color, VoidCallback? onTap}) => Padding(
          padding: const EdgeInsets.all(5),
          child: Material(
            color: color ?? fade(op.color, 0.12),
            borderRadius: BorderRadius.circular(radius),
            child: InkWell(
              borderRadius: BorderRadius.circular(radius),
              onTap: onTap ?? () => _key(k),
              child: SizedBox(
                height: tablet ? 72 : 58,
                child: Center(
                  child: Text(k, style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800, color: color != null ? Colors.white : Color.lerp(op.color, cs.onSurface, 0.3))),
                ),
              ),
            ),
          ),
        );

    final input0 = pilihan
        ? Wrap(spacing: 12, runSpacing: 12, alignment: WrapAlignment.center, children: [
            for (final v in opsi)
              SizedBox(
                width: tablet ? 180 : 140,
                child: FilledButton(
                  onPressed: () => _jawab(v),
                  style: FilledButton.styleFrom(backgroundColor: op.color, padding: const EdgeInsets.symmetric(vertical: 18)),
                  child: Text('$v', style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w900)),
                ),
              ),
          ])
        : ContentBox(
            max: 420,
            child: Column(children: [
              for (final row in const [
                ['7', '8', '9'],
                ['4', '5', '6'],
                ['1', '2', '3'],
              ])
                Row(children: [for (final k in row) Expanded(child: tombol(k))]),
              Row(children: [
                Expanded(child: tombol('⌫', color: Colors.blueGrey)),
                Expanded(child: tombol('0')),
                Expanded(
                  child: tombol('OK', color: Colors.green, onTap: () {
                    if (input.isEmpty) return;
                    _jawab(int.tryParse(input));
                  }),
                ),
              ]),
            ]),
          );

    final benar = soal.take(i + (flash != null ? 1 : 0)).where((e) => e.benar).length;
    return Column(children: [
      Container(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
        color: fade(op.color, 0.1),
        child: Row(children: [
          Text('Soal ${i + 1}/${soal.length}', style: const TextStyle(fontWeight: FontWeight.w800)),
          const Spacer(),
          Text('✅ $benar   🔥 $streak'),
          if (waktu > 0) ...[
            const SizedBox(width: 12),
            Pill('⏱ $sisa', color: sisa <= 3 ? Colors.red : op.color, solid: true),
          ],
        ]),
      ),
      LinearProgressIndicator(value: (i + (flash != null ? 1 : 0)) / soal.length, color: op.color, backgroundColor: fade(op.color, 0.15), minHeight: 6),
      Expanded(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: ContentBox(
            max: tablet ? 760 : 560,
            child: Column(children: [
              const SizedBox(height: 10),
              soalBox,
              const SizedBox(height: 22),
              input0,
            ]),
          ),
        ),
      ),
    ]);
  }

  Widget _done(bool tablet) {
    final benar = soal.where((e) => e.benar).length;
    final pct = soal.isEmpty ? 0 : benar / soal.length;
    final bintang = pct >= 0.9 ? 3 : (pct >= 0.7 ? 2 : (pct >= 0.5 ? 1 : 0));
    final salah = soal.where((e) => !e.benar).toList();
    final det = sw.elapsed.inSeconds;
    return ListView(padding: const EdgeInsets.all(16), children: [
      ContentBox(
        max: tablet ? 820 : 600,
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          GradHeader(
            colors: [op.color, const Color(0xFFFFA726)],
            child: Column(children: [
              Text('⭐' * bintang + '☆' * (3 - bintang), style: const TextStyle(fontSize: 40)),
              const SizedBox(height: 6),
              Text('$benar / ${soal.length} benar', style: const TextStyle(fontSize: 30, fontWeight: FontWeight.w900)),
              Text('${(pct * 100).round()}% • waktu ${durasi(det)} • rata-rata ${(det / max(1, soal.length)).toStringAsFixed(1)} dtk/soal'),
              Text('Rentetan benar terpanjang: $bestStreak 🔥'),
              if (rekorBaru) const Padding(padding: EdgeInsets.only(top: 6), child: Text('🏆 REKOR BARU!', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900))),
              const SizedBox(height: 6),
              Text(bintang == 3
                  ? 'Luar biasa! Coba naik level.'
                  : bintang == 2
                      ? 'Bagus! Sedikit lagi sempurna.'
                      : bintang == 1
                          ? 'Cukup, terus berlatih ya!'
                          : 'Jangan menyerah, ulangi lagi pelan-pelan.'),
            ]),
          ),
          if (salah.isNotEmpty) ...[
            const SectionTitle('Yang perlu diperbaiki', icon: '📝'),
            SoftCard(
              child: Column(children: [
                for (final s in salah)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Row(children: [
                      Expanded(child: Text('${s.teks} = ${s.ans}', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 17))),
                      Text(s.jawab == null ? 'waktu habis' : 'jawabanmu ${s.jawab}', style: const TextStyle(color: Colors.red)),
                    ]),
                  ),
              ]),
            ),
          ],
          const SizedBox(height: 18),
          FilledButton.icon(
            onPressed: _mulai,
            icon: const Icon(Icons.replay),
            label: const Text('Ulangi (soal baru)'),
            style: FilledButton.styleFrom(backgroundColor: op.color, padding: const EdgeInsets.symmetric(vertical: 15)),
          ),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: () => setState(() => phase = 'setup'),
            icon: const Icon(Icons.tune),
            label: const Text('Ubah pengaturan'),
            style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 15)),
          ),
        ]),
      ),
    ]);
  }
}

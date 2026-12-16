import 'package:flutter/material.dart';

import '../core/app_state.dart';
import '../core/models.dart';
import '../core/scoring.dart';
import '../core/util.dart';
import '../core/weton.dart';
import '../pdf/report_pdf.dart';
import 'widgets.dart';

class ResultScreen extends StatelessWidget {
  final TestResult result;
  final bool justFinished;
  const ResultScreen({super.key, required this.result, this.justFinished = false});

  @override
  Widget build(BuildContext context) {
    final st = AppScope.of(context).settings;
    final rep = Report(result);
    final showReview = st.showReview && rep.review.isNotEmpty;
    final tabs = <Tab>[
      const Tab(text: '🧠 Psikologi'),
      const Tab(text: '🗓️ Weton Jawa'),
      const Tab(text: '⚖️ VS'),
      if (showReview) const Tab(text: '📝 Pembahasan'),
    ];
    return DefaultTabController(
      length: tabs.length,
      child: Scaffold(
        appBar: AppBar(
          title: Text(rep.practice ? 'Hasil Latihan' : 'Hasil Psikotest'),
          actions: [
            IconButton(
              tooltip: 'Bagikan PDF',
              icon: const Icon(Icons.share_rounded),
              onPressed: () => sharePdf(context, result),
            ),
            IconButton(
              tooltip: 'Ekspor JPG',
              icon: const Icon(Icons.image_rounded),
              onPressed: () => askShareJpg(context, result),
            ),
            IconButton(
              tooltip: 'Cetak',
              icon: const Icon(Icons.print_rounded),
              onPressed: () => printPdf(context, result),
            ),
          ],
          bottom: TabBar(isScrollable: true, tabAlignment: TabAlignment.start, tabs: tabs),
        ),
        body: TabBarView(children: [
          _PsikologiTab(rep: rep),
          _WetonTab(rep: rep),
          _VsTab(rep: rep),
          if (showReview) _ReviewTab(rep: rep),
        ]),
      ),
    );
  }
}

Widget _page(BuildContext context, List<Widget> children) {
  final st = AppScope.of(context).settings;
  final tablet = isTabletLayout(context, st.layout);
  return ListView(padding: const EdgeInsets.fromLTRB(16, 16, 16, 40), children: [
    ContentBox(max: tablet ? 980 : 680, child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [...children, const PembuatFooter()])),
  ]);
}

Widget _identitas(BuildContext context, Report rep) {
  final r = rep.r;
  return GradHeader(
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(r.name, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
      const SizedBox(height: 4),
      Text('${r.genderLabel} • ${rep.age} tahun • lahir ${tgl(r.birthDate)}'),
      Text('${r.moduleLabel} • tes ${tglJam(r.date)}'),
      const SizedBox(height: 6),
      Text('Weton: ${rep.weton.nama} (neptu ${rep.weton.neptu})', style: const TextStyle(fontWeight: FontWeight.w700)),
      if (rep.practice) const Padding(padding: EdgeInsets.only(top: 6), child: Text('⚠️ Mode latihan — hasil hanya gambaran.')),
    ]),
  );
}

Widget _bullets(List<String> l, {String mark = '•'}) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final s in l)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 3),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('$mark  '), Expanded(child: Text(s, style: const TextStyle(height: 1.4)))]),
          ),
      ],
    );

class _PsikologiTab extends StatelessWidget {
  final Report rep;
  const _PsikologiTab({required this.rep});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final st = AppScope.of(context).settings;
    final tablet = isTabletLayout(context, st.layout);
    final iq = rep.iq;
    final kr = rep.kraepelin;
    final kes = rep.kesimpulan;
    final kesColor = kes.label.contains('PERLU') || kes.label.contains('Pendampingan')
        ? Colors.orange
        : (kes.label.contains('DIPERTIMBANGKAN') || kes.label == 'Baik' ? Colors.blue : Colors.green);

    final iqCard = iq == null
        ? const SizedBox()
        : SoftCard(
            child: Row(children: [
              Container(
                width: 104,
                height: 104,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(colors: headerColors(context, st)),
                ),
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  const Text('IQ*', style: TextStyle(color: Colors.white70, fontWeight: FontWeight.w700)),
                  Text('$iq', style: const TextStyle(color: Colors.white, fontSize: 36, fontWeight: FontWeight.w900)),
                ]),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(kategoriIQ(iq).label, style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: cs.primary)),
                  const SizedBox(height: 4),
                  Text(kategoriIQ(iq).desc),
                  const SizedBox(height: 4),
                  Text('Rata-rata benar ${rep.cogPercent.round()}% • *estimasi', style: const TextStyle(fontSize: 12)),
                ]),
              ),
            ]),
          );

    final aspek = SoftCard(
      child: Column(children: [
        for (int i = 0; i < rep.subtests.length; i++)
          ScoreBar(
            label: '${rep.subtests[i]['aspect']} (${rep.subtests[i]['correct']}/${rep.subtests[i]['total']})',
            value: (rep.subtests[i]['percent'] as num).toDouble(),
            color: rainbow[i % rainbow.length],
            trailing: '${(rep.subtests[i]['percent'] as num).round()}% • ${levelPct((rep.subtests[i]['percent'] as num).toDouble())}',
          ),
      ]),
    );

    final kraepCard = kr == null
        ? null
        : SoftCard(
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              for (final row in kr.rows())
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(children: [
                    Expanded(flex: 5, child: Text(row[0], style: const TextStyle(fontWeight: FontWeight.w600))),
                    Expanded(flex: 4, child: Text(row[1], style: const TextStyle(fontSize: 13))),
                    Pill(row[2], color: _warnaLevel(row[2])),
                  ]),
                ),
              const SizedBox(height: 12),
              const Text('Grafik jumlah jawaban per lajur', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600)),
              const SizedBox(height: 6),
              LineChartBox(values: kr.counts, color: rainbow[5]),
              const SizedBox(height: 10),
              Text(kr.ringkas, style: const TextStyle(height: 1.4)),
            ]),
          );

    final children = <Widget>[
      _identitas(context, rep),
      const SizedBox(height: 14),
      SoftCard(
        border: kesColor,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(rep.anak ? 'KESIMPULAN' : 'KESIMPULAN / REKOMENDASI', style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12.5)),
          const SizedBox(height: 4),
          Text(kes.label, style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: kesColor)),
          const SizedBox(height: 4),
          Text(kes.desc),
          const SizedBox(height: 8),
          Text(rep.ringkasPsikologi, style: const TextStyle(fontStyle: FontStyle.italic)),
        ]),
      ),
      if (iq != null) ...[const SectionTitle('Estimasi Kecerdasan', icon: '💡'), iqCard],
      if (rep.subtests.isNotEmpty) ...[const SectionTitle('Aspek Kemampuan', icon: '📊'), aspek],
      if (kraepCard != null) ...[SectionTitle(rep.anak ? 'Konsentrasi (Kraepelin)' : 'Sikap Kerja (Kraepelin)', icon: '📝'), kraepCard],
    ];

    if (!rep.anak) {
      final b5 = rep.bigFive;
      if (b5.isNotEmpty) {
        final named = {for (final e in b5.entries) bigFiveNames[e.key] ?? e.key: e.value};
        final radar = RadarChart(values: named, color: cs.primary, size: tablet ? 320 : 270);
        final list = Column(children: [
          for (final e in b5.entries) ...[
            ScoreBar(label: bigFiveNames[e.key] ?? e.key, value: e.value, color: cs.primary, trailing: '${e.value.round()}% • ${levelPct(e.value)}'),
            Padding(padding: const EdgeInsets.only(bottom: 6), child: Text(teksBigFive(e.key, e.value), style: const TextStyle(fontSize: 13.5, height: 1.35))),
          ],
        ]);
        children.addAll([
          const SectionTitle('Profil Kepribadian', icon: '🧠'),
          SoftCard(
            child: Column(children: [
              tablet ? Row(crossAxisAlignment: CrossAxisAlignment.start, children: [radar, const SizedBox(width: 16), Expanded(child: list)]) : Column(children: [radar, list]),
              if ((rep.lie ?? 0) >= 75)
                Container(
                  margin: const EdgeInsets.only(top: 8),
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(color: fade(Colors.orange, 0.15), borderRadius: BorderRadius.circular(10)),
                  child: const Text('⚠️ Skala kejujuran tinggi: jawaban cenderung ingin terlihat sempurna (faking good). '
                      'Profil kepribadian perlu ditafsirkan dengan hati-hati.'),
                ),
            ]),
          ),
        ]);
      }
      final ri = rep.riasec;
      if (ri.isNotEmpty) {
        final top = rep.topRiasec;
        children.addAll([
          const SectionTitle('Minat Kerja (RIASEC)', icon: '💼'),
          SoftCard(
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Text('Kode minat: ${top.join()}', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: cs.primary)),
              const SizedBox(height: 6),
              for (final e in sortedDesc(ri)) ScoreBar(label: riasecNames[e.key] ?? e.key, value: e.value, color: rainbow[(e.key.codeUnitAt(0)) % rainbow.length]),
              const SizedBox(height: 8),
              const Text('Pekerjaan yang sesuai minat:', style: TextStyle(fontWeight: FontWeight.w700)),
              const SizedBox(height: 6),
              Wrap(spacing: 6, runSpacing: 6, children: [
                for (final k in top.take(2))
                  for (final j in riasecJobs[k] ?? const <String>[]) Pill(j, color: cs.primary),
              ]),
            ]),
          ),
        ]);
      }
    } else {
      final vak = rep.vak;
      if (vak.isNotEmpty) {
        final top = rep.topVak!;
        children.addAll([
          const SectionTitle('Gaya Belajar', icon: '🎒'),
          SoftCard(
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Text('Dominan: ${vakNames[top]}', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: cs.primary)),
              for (final e in sortedDesc(vak)) ScoreBar(label: vakNames[e.key] ?? e.key, value: e.value, color: rainbow[(e.key.codeUnitAt(0) + 2) % rainbow.length]),
              const SizedBox(height: 6),
              Text('💡 ${vakTips[top]}'),
            ]),
          ),
        ]);
      }
      final mi = rep.mi;
      if (mi.isNotEmpty) {
        final sorted = sortedDesc(mi);
        children.addAll([
          const SectionTitle('Minat & Bakat (Kecerdasan Majemuk)', icon: '🌟'),
          SoftCard(
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              if (mi.length >= 3) Center(child: RadarChart(values: mi, color: cs.primary, size: tablet ? 320 : 280)),
              for (int i = 0; i < sorted.length; i++) ScoreBar(label: sorted[i].key, value: sorted[i].value, color: rainbow[i % rainbow.length]),
              const SizedBox(height: 8),
              const Text('Bakat paling menonjol:', style: TextStyle(fontWeight: FontWeight.w800)),
              for (final k in rep.topMi)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text('⭐ $k — ${miInfo[k]?[0] ?? ''}\n    Kegiatan: ${miInfo[k]?[1] ?? ''}', style: const TextStyle(height: 1.4)),
                ),
            ]),
          ),
        ]);
      }
      final so = rep.sosial;
      if (so.isNotEmpty) {
        children.addAll([
          const SectionTitle('Sosial & Emosi', icon: '🤝'),
          SoftCard(
            child: Column(children: [
              for (final e in so.entries)
                ScoreBar(label: sosialNames[e.key] ?? e.key, value: e.value, color: Colors.teal, trailing: '${e.value.round()}% • ${levelPct(e.value)}'),
            ]),
          ),
        ]);
      }
      if (rep.age <= 7) {
        children.addAll([const SectionTitle('Kesiapan Sekolah', icon: '🏫'), SoftCard(child: Text(rep.kesiapanSekolah))]);
      }
      if (rep.age >= 12) {
        children.addAll([
          const SectionTitle('Arah Minat Jurusan', icon: '🎓'),
          SoftCard(child: _bullets(rep.arahJurusan, mark: '🎯')),
        ]);
      }
    }

    final kuat = rep.kekuatan, kembang = rep.pengembangan;
    if (kuat.isNotEmpty) children.addAll([const SectionTitle('Kekuatan', icon: '💪'), SoftCard(child: _bullets(kuat, mark: '✅'))]);
    if (kembang.isNotEmpty) {
      children.addAll([const SectionTitle('Saran Pengembangan', icon: '🌱'), SoftCard(child: _bullets(kembang, mark: '👉'))]);
    }
    children.addAll([
      const SizedBox(height: 16),
      Text(disclaimerPsikologi, style: TextStyle(fontSize: 12, color: fade(cs.onSurface, 0.6))),
    ]);
    return _page(context, children);
  }
}

Color _warnaLevel(String l) {
  if (['Tinggi', 'Sangat teliti', 'Stabil', 'Baik'].contains(l)) return Colors.green;
  if (['Sedang', 'Teliti', 'Cukup stabil', 'Cukup'].contains(l)) return Colors.blue;
  return Colors.orange;
}

class _WetonTab extends StatelessWidget {
  final Report rep;
  const _WetonTab({required this.rep});
  @override
  Widget build(BuildContext context) {
    final w = rep.weton;
    final lk = lakuning(w.neptu);
    final cs = Theme.of(context).colorScheme;
    final jw = rep.traitJawaMap;
    final names = rep.anak ? sosialNames : bigFiveNames;
    return _page(context, [
      GradHeader(
        colors: const [Color(0xFF6D4C41), Color(0xFFB8860B), Color(0xFFE6B422)],
        child: Column(children: [
          const Text('🌙  WETON JAWA', style: TextStyle(fontWeight: FontWeight.w700, letterSpacing: 1)),
          const SizedBox(height: 8),
          Text(w.nama, style: const TextStyle(fontSize: 34, fontWeight: FontWeight.w900)),
          Text('${hariJawa[w.hari]} • ${tglPanjang(w.date)}'),
          const SizedBox(height: 14),
          Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            _neptuBox(w.hari, w.nHari),
            const Text('  +  ', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
            _neptuBox(w.pasaran, w.nPasaran),
            const Text('  =  ', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
            _neptuBox('Neptu', w.neptu),
          ]),
        ]),
      ),
      const SectionTitle('Lakuning Neptu', icon: '🌄'),
      SoftCard(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(lk.nama, style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: cs.primary)),
          const SizedBox(height: 4),
          Text(lk.arti),
        ]),
      ),
      const SectionTitle('Hasil Psikotest Versi Jawa', icon: '📜'),
      SoftCard(
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text(rep.narasiJawa, style: const TextStyle(height: 1.5, fontStyle: FontStyle.italic)),
          const SizedBox(height: 12),
          const Text('Profil watak versi Jawa', style: TextStyle(fontWeight: FontWeight.w800)),
          for (final e in names.entries)
            if (jw[e.key] != null)
              ScoreBar(
                label: e.value,
                value: (jw[e.key]! - 1) / 4 * 100,
                color: const Color(0xFFB8860B),
                trailing: level5(jw[e.key]!),
              ),
        ]),
      ),
      const SectionTitle('Watak Hari & Pasaran', icon: '🗓️'),
      SoftCard(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Dina ${w.hari} (neptu ${w.nHari})', style: const TextStyle(fontWeight: FontWeight.w800)),
          Text(watakHari[w.hari]!.ringkas),
          const SizedBox(height: 10),
          Text('Pasaran ${w.pasaran} (neptu ${w.nPasaran})', style: const TextStyle(fontWeight: FontWeight.w800)),
          Text(watakPasaran[w.pasaran]!.ringkas),
        ]),
      ),
      const SectionTitle('Keluwihan (Kelebihan)', icon: '🌟'),
      SoftCard(child: Wrap(spacing: 6, runSpacing: 6, children: [for (final s in rep.keluwihanJawa) Pill(s, color: Colors.green)])),
      const SectionTitle('Kekirangan (Kekurangan)', icon: '⚠️'),
      SoftCard(child: Wrap(spacing: 6, runSpacing: 6, children: [for (final s in rep.kekiranganJawa) Pill(s, color: Colors.deepOrange)])),
      SectionTitle(rep.anak ? 'Bakat Menurut Primbon' : 'Pekerjaan Menurut Primbon', icon: '🧭'),
      SoftCard(
        child: Wrap(spacing: 6, runSpacing: 6, children: [
          for (final s in (rep.anak ? miJawa(w) : pekerjaanJawa(w))) Pill(s, color: const Color(0xFF8D6E63)),
        ]),
      ),
      SectionTitle(rep.anak ? 'Pitutur (Cara Mendidik)' : 'Pitutur (Nasihat)', icon: '🙏'),
      SoftCard(child: _bullets(rep.pitutur, mark: '🌿')),
      const SizedBox(height: 16),
      Text(disclaimerWeton, style: TextStyle(fontSize: 12, color: fade(cs.onSurface, 0.6))),
    ]);
  }

  Widget _neptuBox(String l, int v) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(12)),
        child: Column(children: [
          Text('$v', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
          Text(l, style: const TextStyle(fontSize: 12)),
        ]),
      );
}

class _VsTab extends StatelessWidget {
  final Report rep;
  const _VsTab({required this.rep});
  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final rows = rep.vsRows;
    final pct = rep.kecocokan;
    final psy = rep.anak ? rep.sosial : rep.bigFive;
    final jw = rep.traitJawaMap;
    final names = rep.anak ? sosialNames : bigFiveNames;
    final psyNamed = <String, double>{};
    final jwNamed = <String, double>{};
    names.forEach((k, v) {
      if (psy[k] != null && jw[k] != null) {
        psyNamed[v] = psy[k]!;
        jwNamed[v] = (jw[k]! - 1) / 4 * 100;
      }
    });
    final st = AppScope.of(context).settings;
    final tablet = isTabletLayout(context, st.layout);
    return _page(context, [
      GradHeader(
        colors: [cs.primary, const Color(0xFFB8860B)],
        child: Column(children: [
          const Text('PSIKOLOGI  VS  WETON JAWA', style: TextStyle(fontWeight: FontWeight.w800, letterSpacing: 1)),
          const SizedBox(height: 8),
          Text('${pct.round()}%', style: const TextStyle(fontSize: 46, fontWeight: FontWeight.w900)),
          Text(pct >= 70 ? 'Banyak kecocokan' : (pct >= 45 ? 'Sebagian cocok' : 'Banyak perbedaan')),
        ]),
      ),
      if (psyNamed.length >= 3) ...[
        const SectionTitle('Grafik Perbandingan Watak', icon: '📈'),
        SoftCard(
          child: Column(children: [
            RadarChart(values: psyNamed, compare: jwNamed, color: cs.primary, compareColor: const Color(0xFFB8860B), size: tablet ? 330 : 280),
            Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              Pill('■ Psikologi', color: cs.primary),
              const SizedBox(width: 8),
              const Pill('■ Weton Jawa', color: Color(0xFFB8860B)),
            ]),
          ]),
        ),
      ],
      const SectionTitle('Tabel Perbandingan', icon: '⚖️'),
      SoftCard(
        padding: const EdgeInsets.all(8),
        child: Table(
          columnWidths: const {0: FlexColumnWidth(3), 1: FlexColumnWidth(2), 2: FlexColumnWidth(2), 3: FlexColumnWidth(1.2)},
          defaultVerticalAlignment: TableCellVerticalAlignment.middle,
          children: [
            TableRow(
              decoration: BoxDecoration(color: fade(cs.primary, 0.12)),
              children: const [
                _Cell('Aspek', bold: true),
                _Cell('Psikologi', bold: true),
                _Cell('Jawa', bold: true),
                _Cell('Cocok', bold: true),
              ],
            ),
            for (final r in rows)
              TableRow(children: [
                _Cell(r.label),
                _Cell(r.psikologi),
                _Cell(r.jawa),
                _Cell(r.match == 1 ? '✅' : (r.match == 0.5 ? '🟡' : '❌')),
              ]),
            TableRow(children: [
              _Cell(rep.anak ? 'Bakat menonjol' : 'Minat kerja'),
              _Cell(rep.bakatPsikologi.take(2).join(', ')),
              _Cell(rep.bakatJawa.join(', ')),
              _Cell(rep.bakatSama.isNotEmpty ? '✅' : '❌'),
            ]),
          ],
        ),
      ),
      const SectionTitle('Kesimpulan Perbandingan', icon: '🧾'),
      SoftCard(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Menurut ilmu psikologi: ${rep.ringkasPsikologi}', style: const TextStyle(height: 1.45)),
          const SizedBox(height: 8),
          Text('Menurut weton Jawa (${rep.weton.nama}): ${lakuning(rep.weton.neptu).nama} — ${lakuning(rep.weton.neptu).arti}',
              style: const TextStyle(height: 1.45)),
          const SizedBox(height: 8),
          Text(rep.bakatSama.isNotEmpty
              ? 'Kedua sudut pandang sama-sama menunjukkan kecenderungan: ${rep.bakatSama.join(', ')}.'
              : 'Arah minat/bakat menurut psikologi dan weton berbeda. Utamakan hasil psikologi karena berdasarkan jawaban nyata.'),
        ]),
      ),
      const SectionTitle('Perbedaan Dasar', icon: '🔬'),
      SoftCard(
        child: Table(
          columnWidths: const {0: FlexColumnWidth(2), 1: FlexColumnWidth(3), 2: FlexColumnWidth(3)},
          children: const [
            TableRow(children: [_Cell('', bold: true), _Cell('Psikologi', bold: true), _Cell('Weton Jawa', bold: true)]),
            TableRow(children: [_Cell('Dasar'), _Cell('Jawaban & kinerja nyata saat tes'), _Cell('Tanggal lahir (hari + pasaran)')]),
            TableRow(children: [_Cell('Metode'), _Cell('Ilmiah, terukur, dapat diuji ulang'), _Cell('Primbon, ilmu titen turun-temurun')]),
            TableRow(children: [_Cell('Hasil'), _Cell('Bisa berubah dengan latihan'), _Cell('Tetap seumur hidup')]),
            TableRow(children: [_Cell('Kegunaan'), _Cell('Seleksi, penjurusan, pengembangan diri'), _Cell('Budaya, refleksi diri, hiburan')]),
          ],
        ),
      ),
      const SizedBox(height: 16),
      Text(disclaimerWeton, style: TextStyle(fontSize: 12, color: fade(cs.onSurface, 0.6))),
    ]);
  }
}

class _Cell extends StatelessWidget {
  final String text;
  final bool bold;
  const _Cell(this.text, {this.bold = false});
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
        child: Text(text, style: TextStyle(fontWeight: bold ? FontWeight.w800 : FontWeight.w500, fontSize: 13.5)),
      );
}

class _ReviewTab extends StatelessWidget {
  final Report rep;
  const _ReviewTab({required this.rep});
  @override
  Widget build(BuildContext context) {
    final items = rep.review;
    return _page(context, [
      Text('Soal yang belum tepat (${items.length})', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
      const SizedBox(height: 10),
      for (final m in items)
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: SoftCard(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('${m['s'] ?? ''}', style: TextStyle(fontSize: 12, color: Theme.of(context).colorScheme.primary, fontWeight: FontWeight.w700)),
              const SizedBox(height: 4),
              Text('${m['q'] ?? ''}', style: const TextStyle(fontWeight: FontWeight.w600)),
              const SizedBox(height: 6),
              Text('❌ Jawaban: ${m['a'] ?? ''}', style: const TextStyle(color: Colors.red)),
              Text('✅ Benar: ${m['k'] ?? ''}', style: const TextStyle(color: Colors.green, fontWeight: FontWeight.w700)),
            ]),
          ),
        ),
    ]);
  }
}

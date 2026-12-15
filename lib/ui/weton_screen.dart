import 'package:flutter/material.dart';

import '../core/app_state.dart';
import '../core/util.dart';
import '../core/weton.dart';
import 'widgets.dart';

class WetonScreen extends StatefulWidget {
  const WetonScreen({super.key});
  @override
  State<WetonScreen> createState() => _WetonScreenState();
}

class _WetonScreenState extends State<WetonScreen> {
  DateTime? date;
  DateTime? date2;

  @override
  Widget build(BuildContext context) {
    final st = AppScope.of(context);
    final tablet = isTabletLayout(context, st.settings.layout);
    final d = date ?? st.active?.birthDate ?? DateTime.now();
    final w = hitungWeton(d);
    final lk = lakuning(w.neptu);
    final today = hitungWeton(DateTime.now());
    return Scaffold(
      appBar: AppBar(title: const Text('Kalkulator Weton')),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        ContentBox(
          max: tablet ? 900 : 640,
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            SoftCard(
              child: Row(children: [
                const Text('📅', style: TextStyle(fontSize: 26)),
                const SizedBox(width: 10),
                Expanded(child: Text('Hari ini: ${tglPanjang(DateTime.now())}\n${today.nama}', style: const TextStyle(fontWeight: FontWeight.w700))),
              ]),
            ),
            const SizedBox(height: 12),
            SoftCard(
              onTap: () async {
                final r = await showDatePicker(context: context, initialDate: d, firstDate: DateTime(1900), lastDate: DateTime(2100), locale: const Locale('id'));
                if (r != null && mounted) setState(() => date = r);
              },
              child: Row(children: [
                const Icon(Icons.calendar_month),
                const SizedBox(width: 10),
                Expanded(child: Text('Tanggal: ${tglPanjang(d)}', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700))),
                const Text('Ubah'),
              ]),
            ),
            const SizedBox(height: 12),
            GradHeader(
              colors: const [Color(0xFF6D4C41), Color(0xFFB8860B), Color(0xFFE6B422)],
              child: Column(children: [
                Text(w.nama, style: const TextStyle(fontSize: 34, fontWeight: FontWeight.w900)),
                Text('${hariJawa[w.hari]} • neptu ${w.nHari} + ${w.nPasaran} = ${w.neptu}', style: const TextStyle(fontWeight: FontWeight.w600)),
                const SizedBox(height: 6),
                Text(lk.nama, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
                Text(lk.arti, textAlign: TextAlign.center),
              ]),
            ),
            const SectionTitle('Watak', icon: '🌿'),
            SoftCard(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Hari ${w.hari}: ${watakHari[w.hari]!.ringkas}'),
                const SizedBox(height: 6),
                Text('Pasaran ${w.pasaran}: ${watakPasaran[w.pasaran]!.ringkas}'),
              ]),
            ),
            const SectionTitle('Cek Kecocokan Dua Weton (Jumlah Neptu)', icon: '💞'),
            SoftCard(
              onTap: () async {
                final r = await showDatePicker(context: context, initialDate: date2 ?? DateTime(2000), firstDate: DateTime(1900), lastDate: DateTime(2100), locale: const Locale('id'));
                if (r != null && mounted) setState(() => date2 = r);
              },
              child: Row(children: [
                const Icon(Icons.people_alt_outlined),
                const SizedBox(width: 10),
                Expanded(child: Text(date2 == null ? 'Pilih tanggal lahir orang kedua' : 'Orang kedua: ${tglPanjang(date2!)} (${hitungWeton(date2!).nama})')),
              ]),
            ),
            if (date2 != null) ...[
              const SizedBox(height: 10),
              _kecocokan(w, hitungWeton(date2!)),
            ],
            const SectionTitle('Tabel Neptu', icon: '📋'),
            SoftCard(
              child: Column(children: [
                for (final h in neptuHari.entries) _row(h.key, h.value),
                const Divider(),
                for (final p in neptuPasaran.entries) _row(p.key, p.value),
              ]),
            ),
            const SizedBox(height: 14),
            Text(disclaimerWeton, style: const TextStyle(fontSize: 12)),
          ]),
        ),
      ]),
    );
  }

  Widget _row(String a, int b) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 3),
        child: Row(children: [Expanded(child: Text(a)), Text('$b', style: const TextStyle(fontWeight: FontWeight.w800))]),
      );

  /// Sisa bagi 9 dari jumlah neptu (salah satu metode primbon "Pegat, Ratu, Jodoh, ...").
  Widget _kecocokan(Weton a, Weton b) {
    const arti = [
      ['Pesthi', 'Rukun, tenteram dan damai sampai tua.'],
      ['Pegat', 'Sering menghadapi masalah; perlu banyak saling memahami.'],
      ['Ratu', 'Dihargai dan disegani lingkungan.'],
      ['Jodoh', 'Cocok dan saling menerima kekurangan.'],
      ['Topo', 'Awalnya penuh perjuangan, kemudian bahagia.'],
      ['Tinari', 'Mudah mendapat rezeki dan kebahagiaan.'],
      ['Padu', 'Sering berselisih kecil namun tidak sampai berpisah.'],
      ['Sujanan', 'Perlu menjaga kesetiaan dan kepercayaan.'],
      ['Pesthi', 'Rukun, tenteram dan damai sampai tua.'],
    ];
    final total = a.neptu + b.neptu;
    final sisa = total % 9;
    final r = arti[sisa];
    return GradHeader(
      colors: const [Color(0xFFEC407A), Color(0xFFB8860B)],
      child: Column(children: [
        Text('${a.nama} (${a.neptu}) + ${b.nama} (${b.neptu}) = $total', textAlign: TextAlign.center),
        const SizedBox(height: 6),
        Text(r[0], style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w900)),
        Text(r[1], textAlign: TextAlign.center),
        const SizedBox(height: 4),
        const Text('(sisa bagi 9 — salah satu versi primbon)', style: TextStyle(fontSize: 11)),
      ]),
    );
  }
}

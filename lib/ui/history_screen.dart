import 'package:flutter/material.dart';

import '../core/app_state.dart';
import '../core/scoring.dart';
import '../core/util.dart';
import '../pdf/report_pdf.dart';
import 'result_screen.dart';
import 'widgets.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});
  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  bool onlyActive = false;
  String q = '';

  @override
  Widget build(BuildContext context) {
    final st = AppScope.of(context);
    final tablet = isTabletLayout(context, st.settings.layout);
    var list = st.results;
    if (onlyActive && st.active != null) list = list.where((r) => r.participantId == st.active!.id).toList();
    if (q.isNotEmpty) list = list.where((r) => r.name.toLowerCase().contains(q.toLowerCase())).toList();
    return Scaffold(
      appBar: AppBar(title: const Text('Riwayat Hasil')),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        ContentBox(
          max: tablet ? 980 : 640,
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            TextField(
              decoration: const InputDecoration(prefixIcon: Icon(Icons.search), hintText: 'Cari nama peserta'),
              onChanged: (v) => setState(() => q = v.trim()),
            ),
            const SizedBox(height: 8),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text('Hanya peserta aktif${st.active != null ? ' (${st.active!.name})' : ''}'),
              value: onlyActive,
              onChanged: (v) => setState(() => onlyActive = v),
            ),
            if (list.isEmpty)
              const Padding(
                padding: EdgeInsets.all(40),
                child: Column(children: [
                  Text('📭', style: TextStyle(fontSize: 60)),
                  SizedBox(height: 8),
                  Text('Belum ada hasil psikotest', textAlign: TextAlign.center),
                ]),
              ),
            for (final r in list)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: SoftCard(
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ResultScreen(result: r))),
                  child: Row(children: [
                    CircleAvatar(
                      radius: 26,
                      backgroundColor: fade(r.module == 'anak' ? Colors.teal : Colors.deepPurple, 0.18),
                      child: Text(r.module == 'anak' ? '🎒' : '💼', style: const TextStyle(fontSize: 24)),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(r.name, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                        Text('${tglJam(r.date)} • ${r.age} th', style: const TextStyle(fontSize: 12.5)),
                        const SizedBox(height: 4),
                        Wrap(spacing: 6, runSpacing: 4, children: [
                          if (r.data['iq'] != null) Pill('IQ* ${r.data['iq']}', color: Colors.indigo),
                          Pill(Report(r).kesimpulan.label, color: Colors.teal),
                        ]),
                      ]),
                    ),
                    PopupMenuButton<String>(
                      onSelected: (v) async {
                        if (v == 'pdf') {
                          await sharePdf(context, r);
                        } else if (v == 'jpg') {
                          await askShareJpg(context, r);
                        } else if (v == 'print') {
                          await printPdf(context, r);
                        } else if (v == 'del') {
                          final ok = await confirm(context, 'Hapus hasil?', 'Hasil tes ${r.name} (${tglJam(r.date)}) akan dihapus permanen.', yes: 'Hapus', danger: true);
                          if (ok) await st.deleteResult(r.id);
                        }
                      },
                      itemBuilder: (_) => const [
                        PopupMenuItem(value: 'pdf', child: Text('Bagikan PDF')),
                        PopupMenuItem(value: 'jpg', child: Text('Ekspor JPG')),
                        PopupMenuItem(value: 'print', child: Text('Cetak')),
                        PopupMenuItem(value: 'del', child: Text('Hapus', style: TextStyle(color: Colors.red))),
                      ],
                    ),
                  ]),
                ),
              ),
          ]),
        ),
      ]),
    );
  }
}

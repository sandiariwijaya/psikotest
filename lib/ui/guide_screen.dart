import 'package:flutter/material.dart';

import '../core/app_state.dart';
import '../core/scoring.dart';
import '../core/util.dart';
import '../core/weton.dart';
import 'widgets.dart';

class GuideScreen extends StatelessWidget {
  const GuideScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final st = AppScope.of(context);
    final tablet = isTabletLayout(context, st.settings.layout);
    final items = <List<String>>[
      ['🧭', 'Apa itu psikotes?', 'Psikotes adalah rangkaian tes untuk mengukur kemampuan berpikir, sikap kerja, kepribadian, dan minat seseorang. '
          'Dipakai untuk seleksi kerja, penjurusan sekolah, dan pengembangan diri.'],
      ['📖', 'Tes Verbal', 'Sinonim, antonim, dan analogi kata. Tips: perbanyak membaca dan kenali kata serapan.'],
      ['🔢', 'Tes Numerik', 'Deret angka dan hitungan sehari-hari. Tips: cari pola selisih/perkalian; latihan di menu Latihan Hitungan.'],
      ['🧩', 'Penalaran Logis', 'Menarik kesimpulan yang PASTI benar dari pernyataan. Jangan memakai pendapat pribadi.'],
      ['🔷', 'Tes Figural', 'Mencari pola gambar: putaran, jumlah, bentuk, dan isi.'],
      ['🔍', 'Tes Ketelitian', 'Membandingkan kode secara cepat. Fokus pada huruf/angka yang mirip (1–7, 3–8, M–N).'],
      ['📝', 'Tes Kraepelin/Pauli (Koran)', 'Menjumlahkan angka berdekatan secara terus-menerus. Mengukur kecepatan (Panker), ketelitian (Tianker), '
          'keajegan (Janker), dan ketahanan kerja (Hanker). Tips: jaga ritme stabil, jangan berhenti terlalu lama.'],
      ['🧠', 'Tes Kepribadian', 'Model Big Five: Ekstraversi, Keramahan, Kedisiplinan, Stabilitas Emosi, Keterbukaan. Jawab jujur, bukan yang ideal.'],
      ['💼', 'Minat Kerja (RIASEC)', 'Realistis, Investigatif, Artistik, Sosial, Enterprising, Konvensional — membantu memilih bidang kerja yang cocok.'],
      ['🎒', 'Modul Anak', 'Pengamatan, bahasa, berhitung, pola, daya ingat, konsentrasi, gaya belajar (VAK), kecerdasan majemuk, serta sosial-emosi.'],
      ['😴', 'Persiapan', 'Tidur cukup, sarapan, datang tepat waktu, bawa alat tulis, dan tetap tenang. Kerjakan soal mudah lebih dahulu.'],
      ['🗓️', 'Weton Jawa', 'Weton = hari lahir + pasaran (Legi, Pahing, Pon, Wage, Kliwon). Neptu = nilai hari + nilai pasaran (7–18). '
          'Tafsirnya berasal dari primbon. $disclaimerWeton'],
      ['⚖️', 'Psikologi VS Weton', 'Tab VS membandingkan profil watak dari jawaban tes (psikologi) dengan tafsir weton (budaya). '
          'Utamakan hasil psikologi untuk keputusan penting.'],
      ['ℹ️', 'Catatan', disclaimerPsikologi],
    ];
    return Scaffold(
      appBar: AppBar(title: const Text('Panduan Psikotest')),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        ContentBox(
          max: tablet ? 900 : 640,
          child: Column(children: [
            for (int i = 0; i < items.length; i++)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: SoftCard(
                  color: st.settings.colorful ? fade(rainbow[i % rainbow.length], 0.1) : null,
                  padding: EdgeInsets.zero,
                  child: ExpansionTile(
                    shape: const Border(),
                    collapsedShape: const Border(),
                    leading: Text(items[i][0], style: const TextStyle(fontSize: 26)),
                    title: Text(items[i][1], style: const TextStyle(fontWeight: FontWeight.w800)),
                    childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                    children: [Align(alignment: Alignment.centerLeft, child: Text(items[i][2], style: const TextStyle(height: 1.5)))],
                  ),
                ),
              ),
          ]),
        ),
      ]),
    );
  }
}

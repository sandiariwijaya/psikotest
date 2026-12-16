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
      ['🧮', 'Rumus: Skor Kemampuan & IQ',
          '• Skor subtes (%) = jumlah benar ÷ jumlah soal × 100. Soal tidak dijawab dihitung salah.\n'
          '• Daya ingat (anak): skor per ronde = benar − salah pilih (minimal 0).\n'
          '• Rata-rata kognitif (P) = rata-rata % subtes kognitif.\n'
          '   Dewasa: Verbal, Numerik, Logika, Figural. Anak: Pengamatan, Bahasa, Berhitung, Pola, Daya Ingat.\n'
          '• Estimasi IQ = 100 + 15 × (P − μ) ÷ 17, dengan μ = 55 (dewasa) atau 60 (anak); dibatasi 60–145.\n'
          '• Kategori: ≥130 Sangat Superior • 120–129 Superior • 110–119 Di Atas Rata-rata • 90–109 Rata-rata • '
          '80–89 Di Bawah Rata-rata • 70–79 Batas Bawah • <70 Rendah.\n'
          '• Tingkat per aspek: ≥66% Tinggi • 40–65% Sedang • <40% Rendah.'],
      ['📝', 'Rumus: Kraepelin / Pauli',
          '• Panker (kecepatan) = rata-rata jumlah jawaban per lajur. Laju = Panker ÷ detik per lajur.\n'
          '   Dewasa: ≥1,0 Tinggi • ≥0,7 Sedang • lainnya Rendah. Anak <9 th: ≥0,5 / ≥0,3. Anak ≥9 th: ≥0,7 / ≥0,45.\n'
          '• Tianker (ketelitian) = jumlah salah ÷ jumlah jawaban. ≤3% Sangat teliti • ≤8% Teliti • >8% Kurang teliti.\n'
          '• Janker (keajegan) = lajur terbanyak − lajur tersedikit. Janker ÷ Panker ≤0,25 Stabil • ≤0,5 Cukup stabil • >0,5 Kurang stabil.\n'
          '• Hanker (ketahanan) = kemiringan garis regresi jawaban per lajur × (jumlah lajur − 1) ÷ Panker. '
          '≥ −5% Baik • ≥ −20% Cukup • < −20% Mudah lelah.'],
      ['📏', 'Rumus: Kepribadian, Minat & Gaya Belajar',
          '• Jawaban skala diberi nilai 1 s.d. m (m = 5 untuk dewasa, 3 untuk anak).\n'
          '• Pernyataan terbalik (negatif) dibalik: nilai = m + 1 − jawaban.\n'
          '• Skor dimensi (%) = Σ(nilai − 1) ÷ (jumlah pernyataan × (m − 1)) × 100.\n'
          '• ≥66% Tinggi • 40–65% Sedang • <40% Rendah. Minat/bakat/gaya belajar teratas = skor tertinggi.\n'
          '• Skala kejujuran ≥75% → jawaban cenderung ingin terlihat sempurna (faking good).'],
      ['🏁', 'Rumus: Kesimpulan Akhir',
          'Sistem poin:\n'
          '• IQ ≥110: +2 • IQ 90–109: +1 • IQ <80: −1\n'
          '• Kraepelin: kecepatan Tinggi +1 • tidak "kurang teliti" +1 • "mudah lelah" −1\n'
          '• Dewasa: Kedisiplinan & Stabilitas Emosi masing-masing Tinggi +1 / Rendah −1.\n'
          '   Total ≥5 DISARANKAN • 3–4 DIPERTIMBANGKAN • ≤2 PERLU PENGEMBANGAN.\n'
          '• Anak: tiap aspek sosial-emosi Tinggi +1 / Rendah −1.\n'
          '   Total ≥4 Sangat Baik • 2–3 Baik • ≤1 Perlu Pendampingan.'],
      ['🗓️', 'Rumus: Weton & VS',
          '• Pasaran = (selisih hari dari 17 Agustus 1945 [Jumat Legi]) mod 5 → Legi, Pahing, Pon, Wage, Kliwon.\n'
          '• Neptu hari: Minggu 5, Senin 4, Selasa 3, Rabu 7, Kamis 8, Jumat 6, Sabtu 9.\n'
          '• Neptu pasaran: Legi 5, Pahing 9, Pon 7, Wage 4, Kliwon 8. Neptu weton = neptu hari + neptu pasaran (7–18).\n'
          '• Watak versi Jawa: nilai awal 3 per aspek, ditambah/dikurangi sesuai watak hari & pasaran (skala 1–5). '
          '<2,6 Rendah • 2,6–3,4 Sedang • >3,4 Tinggi.\n'
          '• VS: tingkat sama = 1, beda satu tingkat = 0,5, berlawanan = 0; minat/bakat ada yang sama = 1. '
          'Kecocokan (%) = rata-rata nilai × 100.\n'
          '• Kecocokan dua weton = (neptu A + neptu B) mod 9 → Pegat, Ratu, Jodoh, Topo, Tinari, Padu, Sujanan, Pesthi.'],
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
            const PembuatFooter(),
          ]),
        ),
      ]),
    );
  }
}

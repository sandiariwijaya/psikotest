import 'dart:math';

import '../data/banks.dart';
import '../data/battery.dart';
import 'models.dart';
import 'util.dart';
import 'weton.dart';

class SubtestOutcome {
  final String id;
  int correct = 0;
  int total = 0;
  int answered = 0;
  int secondsUsed = 0;
  Map<String, double>? scale;
  List<int>? kCounts;
  int kErrors = 0;
  List<Map<String, String>> review = [];
  SubtestOutcome(this.id);
}

Map<String, double> scoreLikert(List<ScaleItem> items, List<int> answers, int m) {
  final sums = <String, double>{};
  final counts = <String, int>{};
  for (int i = 0; i < items.length && i < answers.length; i++) {
    if (answers[i] < 0) continue;
    final v = answers[i] + 1;
    final s = items[i].reverse ? (m + 1 - v) : v;
    sums[items[i].dim] = (sums[items[i].dim] ?? 0) + (s - 1);
    counts[items[i].dim] = (counts[items[i].dim] ?? 0) + 1;
  }
  final out = <String, double>{};
  sums.forEach((k, v) {
    final c = counts[k]!;
    out[k] = m <= 1 || c == 0 ? 0 : (v / (c * (m - 1)) * 100);
  });
  return out;
}

TestResult buildResult(Participant p, List<Subtest> battery, List<SubtestOutcome> outs, bool practice) {
  final subs = <Map<String, dynamic>>[];
  final scales = <String, dynamic>{};
  final review = <Map<String, String>>[];
  Map<String, dynamic>? kraep;
  final cogPcts = <double>[];
  for (int i = 0; i < battery.length && i < outs.length; i++) {
    final t = battery[i], o = outs[i];
    if (t.kind == SubtestKind.likert) {
      scales[t.scaleId] = o.scale ?? <String, double>{};
      continue;
    }
    if (t.kind == SubtestKind.kraepelin) {
      kraep = {'counts': o.kCounts ?? <int>[], 'errors': o.kErrors, 'sec': t.kSec, 'maxDigit': t.kMaxDigit};
      continue;
    }
    final pct = o.total == 0 ? 0.0 : o.correct / o.total * 100;
    if (t.cognitive) cogPcts.add(pct);
    subs.add({
      'id': t.id,
      'title': t.title,
      'aspect': t.aspect,
      'cognitive': t.cognitive,
      'correct': o.correct,
      'total': o.total,
      'answered': o.answered,
      'percent': double.parse(pct.toStringAsFixed(1)),
      'seconds': o.secondsUsed,
    });
    review.addAll(o.review);
  }
  final cog = cogPcts.isEmpty ? 0.0 : cogPcts.reduce((a, b) => a + b) / cogPcts.length;
  final data = <String, dynamic>{
    'practice': practice,
    'subtests': subs,
    'cogPercent': double.parse(cog.toStringAsFixed(1)),
    'iq': cogPcts.isEmpty ? null : estimasiIQ(cog, p.module),
    'scales': scales.map((k, v) => MapEntry(k, (v as Map<String, double>).map((a, b) => MapEntry(a, double.parse(b.toStringAsFixed(1)))))),
    'kraepelin': kraep,
    'review': review.take(80).toList(),
  };
  return TestResult(
    id: newId(),
    participantId: p.id,
    name: p.name,
    gender: p.gender,
    birthDate: p.birthDate,
    module: p.module,
    date: DateTime.now(),
    data: data,
  );
}

/// Estimasi IQ dari persentase benar subtes kognitif (bukan tes IQ resmi terstandar).
int estimasiIQ(double pct, String module) {
  final mean = module == 'anak' ? 60.0 : 55.0;
  const sd = 17.0;
  final z = (pct - mean) / sd;
  return (100 + 15 * z).round().clamp(60, 145);
}

class Kategori {
  final String label;
  final String desc;
  const Kategori(this.label, this.desc);
}

Kategori kategoriIQ(int iq) {
  if (iq >= 130) return const Kategori('Sangat Superior', 'Kemampuan berpikir sangat tinggi, cepat menangkap konsep rumit.');
  if (iq >= 120) return const Kategori('Superior', 'Kemampuan berpikir tinggi, mampu memecahkan masalah kompleks.');
  if (iq >= 110) return const Kategori('Di Atas Rata-rata', 'Kemampuan berpikir baik, cepat belajar hal baru.');
  if (iq >= 90) return const Kategori('Rata-rata', 'Kemampuan berpikir setara kebanyakan orang seusianya.');
  if (iq >= 80) return const Kategori('Di Bawah Rata-rata', 'Perlu waktu dan latihan lebih untuk memahami hal baru.');
  if (iq >= 70) return const Kategori('Batas Bawah', 'Membutuhkan pendampingan dan metode belajar yang sesuai.');
  return const Kategori('Rendah', 'Disarankan pemeriksaan lanjutan oleh psikolog untuk hasil yang akurat.');
}

String levelPct(double p) => p >= 66 ? 'Tinggi' : (p >= 40 ? 'Sedang' : 'Rendah');

// ============================ KRAEPELIN ============================

class KraepelinInfo {
  final List<int> counts;
  final int errors;
  final int sec;
  final int age;
  final bool anak;
  KraepelinInfo(this.counts, this.errors, this.sec, this.age, this.anak);

  int get total => counts.fold(0, (a, b) => a + b);
  double get panker => counts.isEmpty ? 0 : total / counts.length;
  double get rate => sec == 0 ? 0 : panker / sec;
  double get errorRate => total == 0 ? 0 : errors / total;
  int get janker => counts.isEmpty ? 0 : counts.reduce(max) - counts.reduce(min);
  double get slope {
    final n = counts.length;
    if (n < 2) return 0;
    final mx = (n - 1) / 2;
    final my = panker;
    double sxy = 0, sxx = 0;
    for (int i = 0; i < n; i++) {
      sxy += (i - mx) * (counts[i] - my);
      sxx += (i - mx) * (i - mx);
    }
    return sxx == 0 ? 0 : sxy / sxx;
  }

  double get relSlope => panker == 0 ? 0 : slope * (counts.length - 1) / panker;

  String get kecepatan {
    final hi = anak ? (age < 9 ? 0.5 : 0.7) : 1.0;
    final mid = anak ? (age < 9 ? 0.3 : 0.45) : 0.7;
    return rate >= hi ? 'Tinggi' : (rate >= mid ? 'Sedang' : 'Rendah');
  }

  String get ketelitian => total == 0 ? '-' : (errorRate <= 0.03 ? 'Sangat teliti' : (errorRate <= 0.08 ? 'Teliti' : 'Kurang teliti'));
  String get keajegan {
    if (panker == 0) return '-';
    final r = janker / panker;
    return r <= 0.25 ? 'Stabil' : (r <= 0.5 ? 'Cukup stabil' : 'Kurang stabil');
  }

  String get ketahanan => relSlope >= -0.05 ? 'Baik' : (relSlope >= -0.2 ? 'Cukup' : 'Mudah lelah');

  List<List<String>> rows() => [
        ['Kecepatan kerja (Panker)', '${panker.toStringAsFixed(1)} /lajur', kecepatan],
        ['Ketelitian (Tianker)', '$errors salah (${(errorRate * 100).toStringAsFixed(1)}%)', ketelitian],
        ['Keajegan (Janker)', 'rentang $janker', keajegan],
        ['Ketahanan (Hanker)', '${relSlope >= 0 ? '+' : ''}${(relSlope * 100).toStringAsFixed(0)}%', ketahanan],
      ];

  String get ringkas {
    final b = StringBuffer();
    b.write(kecepatan == 'Tinggi'
        ? 'Tempo kerja cepat. '
        : kecepatan == 'Sedang'
            ? 'Tempo kerja cukup baik. '
            : 'Tempo kerja masih lambat. ');
    b.write(ketelitian == 'Kurang teliti' ? 'Ketelitian perlu ditingkatkan. ' : 'Hasil kerja cukup teliti. ');
    b.write(keajegan == 'Kurang stabil' ? 'Irama kerja naik-turun (konsentrasi belum stabil). ' : 'Irama kerja relatif stabil. ');
    b.write(ketahanan == 'Mudah lelah' ? 'Performa menurun di akhir tes, daya tahan perlu dilatih.' : 'Daya tahan kerja baik hingga akhir.');
    return b.toString();
  }
}

// ============================ TEKS INTERPRETASI ============================

const bigFiveNames = {
  'E': 'Ekstraversi',
  'A': 'Keramahan',
  'C': 'Kedisiplinan',
  'S': 'Stabilitas Emosi',
  'O': 'Keterbukaan',
};

const _bigFiveText = {
  'E': [
    'Energik, mudah bergaul, nyaman tampil dan bekerja bersama banyak orang.',
    'Seimbang antara bergaul dan bekerja mandiri; mampu menyesuaikan diri dengan situasi.',
    'Tenang dan reflektif; lebih nyaman bekerja mandiri atau dalam kelompok kecil.'
  ],
  'A': [
    'Kooperatif, peduli, dan mudah dipercaya; menjaga keharmonisan tim.',
    'Cukup kooperatif namun tetap bisa bersikap tegas bila diperlukan.',
    'Lugas, kritis, dan kompetitif; perlu memperhatikan cara menyampaikan pendapat.'
  ],
  'C': [
    'Teratur, disiplin, bertanggung jawab, dan berorientasi pada target.',
    'Cukup teratur; sesekali perlu pengingat untuk menjaga konsistensi.',
    'Spontan dan fleksibel, namun perlu melatih perencanaan dan ketepatan waktu.'
  ],
  'S': [
    'Tenang, tahan tekanan, dan mampu mengelola emosi dengan baik.',
    'Cukup stabil; dalam tekanan tinggi kadang cemas namun dapat pulih.',
    'Peka terhadap tekanan dan mudah cemas; disarankan melatih manajemen stres.'
  ],
  'O': [
    'Kreatif, ingin tahu, dan terbuka terhadap ide serta cara kerja baru.',
    'Terbuka pada hal baru sambil tetap menghargai cara yang sudah terbukti.',
    'Praktis dan konvensional; nyaman dengan prosedur yang sudah jelas.'
  ],
};

String teksBigFive(String dim, double pct) {
  final l = levelPct(pct);
  final t = _bigFiveText[dim];
  if (t == null) return '';
  return t[l == 'Tinggi' ? 0 : (l == 'Sedang' ? 1 : 2)];
}

const riasecNames = {
  'R': 'Realistis (praktis/teknik)',
  'I': 'Investigatif (analitis)',
  'A': 'Artistik (kreatif)',
  'S': 'Sosial (melayani)',
  'E': 'Enterprising (memimpin/usaha)',
  'C': 'Konvensional (administratif)',
};

const riasecJobs = {
  'R': ['Teknisi', 'Mekanik', 'Operator produksi', 'Drafter', 'Logistik/ekspedisi'],
  'I': ['Analis data', 'Programmer', 'Laboran', 'Quality control', 'Peneliti'],
  'A': ['Desainer grafis', 'Content creator', 'Penulis', 'Fotografer/videografer', 'Arsitek'],
  'S': ['Guru/pelatih', 'Perawat', 'Customer service', 'Staf HRD', 'Konselor'],
  'E': ['Sales/marketing', 'Supervisor', 'Wirausaha', 'Kepala toko', 'Public relations'],
  'C': ['Staf administrasi', 'Akuntan/kasir', 'Staf gudang/inventori', 'Sekretaris', 'Staf pajak'],
};

const vakNames = {'V': 'Visual', 'A': 'Auditori', 'K': 'Kinestetik'};
const vakTips = {
  'V': 'Gunakan gambar, peta pikiran, warna, video, dan kartu bergambar saat belajar.',
  'A': 'Bacakan materi, ajak berdiskusi, gunakan lagu/rekaman, dan minta anak menjelaskan ulang dengan suara.',
  'K': 'Belajar sambil praktik, percobaan, permainan peran, dan beri jeda gerak setiap 15–20 menit.',
};

const miInfo = {
  'Linguistik': ['Cerdas kata: suka membaca, menulis, bercerita.', 'Lomba bercerita, menulis diari, klub buku.'],
  'Logis-Matematis': ['Cerdas angka & logika: suka berhitung dan bertanya sebab-akibat.', 'Teka-teki, catur, percobaan sains, coding anak.'],
  'Visual-Spasial': ['Cerdas gambar: kuat membayangkan bentuk, warna, dan ruang.', 'Menggambar, lego/puzzle, origami, desain.'],
  'Kinestetik': ['Cerdas gerak: terampil menggunakan tubuh dan tangan.', 'Olahraga, tari, prakarya, bela diri.'],
  'Musikal': ['Cerdas musik: peka nada dan irama.', 'Les musik, paduan suara, hafalan lewat lagu.'],
  'Interpersonal': ['Cerdas bergaul: mudah memahami dan bekerja sama dengan orang lain.', 'Kegiatan kelompok, pramuka, organisasi kelas.'],
  'Intrapersonal': ['Cerdas diri: mengenal perasaan dan keinginannya sendiri.', 'Menulis jurnal, menetapkan target pribadi, refleksi.'],
  'Naturalis': ['Cerdas alam: peka pada hewan, tumbuhan, dan lingkungan.', 'Berkebun, memelihara hewan, wisata alam, klub sains.'],
};

const sosialNames = {
  'Mandiri': 'Kemandirian',
  'Sosial': 'Sosial & Kerja Sama',
  'Emosi': 'Pengendalian Emosi',
  'Tekun': 'Ketekunan',
};

const sosialTips = {
  'Mandiri': 'Beri tugas rutin sederhana (menyiapkan tas, merapikan mainan) dan pujilah usahanya.',
  'Sosial': 'Ajak bermain bersama teman, latih berbagi dan bergiliran.',
  'Emosi': 'Ajari mengenali nama perasaan, teknik tarik napas, dan dampingi saat ia kecewa.',
  'Tekun': 'Pecah tugas menjadi langkah kecil dan beri apresiasi saat ia tidak menyerah.',
};

List<MapEntry<String, double>> sortedDesc(Map<String, double> m) {
  final l = m.entries.toList();
  l.sort((a, b) => b.value.compareTo(a.value));
  return l;
}

// ============================ LAPORAN ============================

class VsRow {
  final String label;
  final String psikologi;
  final String jawa;
  final double match;
  const VsRow(this.label, this.psikologi, this.jawa, this.match);
}

class Report {
  final TestResult r;
  Report(this.r);

  Map<String, dynamic> get d => r.data;
  bool get anak => r.module == 'anak';
  bool get practice => d['practice'] == true;
  int get age => r.age;
  Weton get weton => hitungWeton(r.birthDate);

  List<Map<String, dynamic>> get subtests =>
      ((d['subtests'] as List?) ?? const []).map((e) => Map<String, dynamic>.from(e as Map)).toList();
  List<Map<String, dynamic>> get cognitive => subtests.where((s) => s['cognitive'] == true).toList();
  List<Map<String, dynamic>> get review =>
      ((d['review'] as List?) ?? const []).map((e) => Map<String, dynamic>.from(e as Map)).toList();

  int? get iq => (d['iq'] as num?)?.toInt();
  double get cogPercent => ((d['cogPercent'] as num?) ?? 0).toDouble();

  Map<String, double> scale(String id) {
    final m = (d['scales'] as Map?)?[id];
    if (m is! Map) return {};
    return m.map<String, double>((k, v) => MapEntry(k.toString(), (v as num).toDouble()));
  }

  Map<String, double> get bigFive {
    final m = scale('bigfive');
    m.remove('L');
    return m;
  }

  double? get lie => scale('bigfive')['L'];
  Map<String, double> get riasec => scale('riasec');
  Map<String, double> get vak => scale('vak');
  Map<String, double> get mi => scale('mi');
  Map<String, double> get sosial => scale('sosial');

  KraepelinInfo? get kraepelin {
    final k = d['kraepelin'];
    if (k is! Map) return null;
    final counts = ((k['counts'] as List?) ?? const []).map((e) => (e as num).toInt()).toList();
    if (counts.isEmpty) return null;
    return KraepelinInfo(counts, ((k['errors'] as num?) ?? 0).toInt(), ((k['sec'] as num?) ?? 15).toInt(), age, anak);
  }

  double? subPct(String id) {
    for (final s in subtests) {
      if (s['id'] == id) return (s['percent'] as num).toDouble();
    }
    return null;
  }

  List<String> get topRiasec => sortedDesc(riasec).take(3).map((e) => e.key).toList();
  List<String> get topMi => sortedDesc(mi).take(3).map((e) => e.key).toList();
  String? get topVak => vak.isEmpty ? null : sortedDesc(vak).first.key;

  List<String> get kekuatan {
    final l = <String>[];
    for (final s in subtests) {
      if ((s['percent'] as num) >= 70) l.add('${s['aspect']} baik (${(s['percent'] as num).round()}%)');
    }
    bigFive.forEach((k, v) {
      if (v >= 66) l.add('${bigFiveNames[k]} tinggi');
    });
    sosial.forEach((k, v) {
      if (v >= 66) l.add('${sosialNames[k]} baik');
    });
    final kr = kraepelin;
    if (kr != null && kr.kecepatan == 'Tinggi') l.add('Tempo kerja cepat');
    if (kr != null && kr.ketelitian == 'Sangat teliti') l.add('Sangat teliti dalam bekerja');
    return l;
  }

  List<String> get pengembangan {
    final l = <String>[];
    const tips = {
      'verbal': 'Perbanyak membaca artikel/berita dan latihan sinonim-antonim.',
      'numerik': 'Latihan hitung cepat tanpa kalkulator dan soal deret angka.',
      'logika': 'Latihan soal silogisme dan teka-teki logika.',
      'figural': 'Latihan soal pola gambar, puzzle, dan rotasi bentuk.',
      'ketelitian': 'Latih kecermatan: periksa ulang pekerjaan, latihan mencocokkan data.',
      'pengamatan': 'Bermain mencari perbedaan gambar dan permainan konsentrasi.',
      'bahasa': 'Membacakan buku cerita setiap hari dan mengenalkan kosakata baru.',
      'berhitung': 'Latihan berhitung lewat permainan (menu Latihan Hitungan) dan benda nyata.',
      'pola': 'Bermain menyusun pola manik-manik, balok, dan puzzle.',
      'ingatan': 'Permainan memori (kartu berpasangan) dan menghafal lagu/ayat pendek.',
    };
    for (final s in subtests) {
      if ((s['percent'] as num) < 45) {
        l.add('${s['aspect']}: ${tips[s['id']] ?? 'perlu latihan lebih.'}');
      }
    }
    bigFive.forEach((k, v) {
      if (v < 40 && (k == 'C' || k == 'S')) l.add('${bigFiveNames[k]}: ${teksBigFive(k, v)}');
    });
    sosial.forEach((k, v) {
      if (v < 40) l.add('${sosialNames[k]}: ${sosialTips[k]}');
    });
    final kr = kraepelin;
    if (kr != null && kr.ketelitian == 'Kurang teliti') l.add('Ketelitian kerja: biasakan memeriksa ulang hasil kerja.');
    if (kr != null && kr.ketahanan == 'Mudah lelah') l.add('Daya tahan: atur istirahat cukup dan latih konsentrasi bertahap.');
    return l;
  }

  /// Kesimpulan akhir: label & penjelasan.
  Kategori get kesimpulan {
    int poin = 0;
    final q = iq ?? 100;
    if (q >= 110) {
      poin += 2;
    } else if (q >= 90) {
      poin += 1;
    } else if (q < 80) {
      poin -= 1;
    }
    final kr = kraepelin;
    if (kr != null) {
      if (kr.kecepatan == 'Tinggi') poin++;
      if (kr.ketelitian != 'Kurang teliti') poin++;
      if (kr.ketahanan == 'Mudah lelah') poin--;
    }
    if (anak) {
      final s = sosial;
      for (final v in s.values) {
        if (v >= 66) poin++;
        if (v < 40) poin--;
      }
      if (poin >= 4) {
        return const Kategori('Sangat Baik', 'Potensi belajar sangat baik. Pertahankan dengan stimulasi yang menantang dan menyenangkan.');
      }
      if (poin >= 2) {
        return const Kategori('Baik', 'Potensi belajar baik. Dukung sesuai gaya belajar dan bakat dominannya.');
      }
      return const Kategori('Perlu Pendampingan', 'Anak membutuhkan pendampingan belajar yang lebih intensif dan sabar. Konsultasikan dengan guru/psikolog bila perlu.');
    }
    final b = bigFive;
    if ((b['C'] ?? 50) >= 66) poin++;
    if ((b['S'] ?? 50) >= 66) poin++;
    if ((b['C'] ?? 50) < 40) poin--;
    if ((b['S'] ?? 50) < 40) poin--;
    if (poin >= 5) {
      return const Kategori('DISARANKAN', 'Potensi kerja sangat baik: kemampuan berpikir, sikap kerja, dan kepribadian mendukung.');
    }
    if (poin >= 3) {
      return const Kategori('DIPERTIMBANGKAN', 'Potensi kerja cukup baik dengan beberapa aspek yang masih dapat dikembangkan.');
    }
    return const Kategori('PERLU PENGEMBANGAN', 'Beberapa aspek penting masih perlu dikembangkan sebelum menghadapi seleksi kerja.');
  }

  String get kesiapanSekolah {
    final q = iq ?? 100;
    final s = sosial;
    final ok = q >= 90 && (s['Mandiri'] ?? 50) >= 40 && (s['Emosi'] ?? 50) >= 40;
    return ok
        ? 'Secara umum anak SIAP mengikuti pembelajaran di sekolah dasar.'
        : 'Anak masih MEMBUTUHKAN PENDAMPINGAN dalam kesiapan belajar/kemandirian di sekolah.';
  }

  List<String> get arahJurusan {
    final l = <String>[];
    final top = topMi;
    final hitung = subPct('berhitung') ?? 0, bhs = subPct('bahasa') ?? 0;
    if (hitung >= 60 || top.contains('Logis-Matematis') || top.contains('Naturalis')) l.add('IPA / Sains & Teknologi (MIPA)');
    if (top.contains('Interpersonal') || top.contains('Intrapersonal') || bhs >= 60) l.add('IPS / Sosial-Humaniora');
    if (top.contains('Linguistik')) l.add('Bahasa & Budaya');
    if (top.contains('Visual-Spasial') || top.contains('Kinestetik')) l.add('SMK: Desain/Teknik/Multimedia');
    if (top.contains('Musikal')) l.add('Seni & Musik');
    if (l.isEmpty) l.add('Belum menonjol — eksplorasi berbagai kegiatan dahulu');
    return l.toSet().toList();
  }

  String get ringkasPsikologi {
    final b = StringBuffer();
    final q = iq;
    if (q != null) b.write('Estimasi kecerdasan $q (${kategoriIQ(q).label}). ');
    if (anak) {
      if (topVak != null) b.write('Gaya belajar dominan ${vakNames[topVak]}. ');
      if (topMi.isNotEmpty) b.write('Bakat menonjol: ${topMi.take(2).join(' & ')}. ');
    } else {
      final top = sortedDesc(bigFive);
      if (top.isNotEmpty) b.write('Ciri kepribadian menonjol: ${bigFiveNames[top.first.key]}. ');
      if (topRiasec.isNotEmpty) b.write('Minat kerja: ${topRiasec.take(2).map((e) => riasecNames[e]).join(' & ')}. ');
    }
    final kr = kraepelin;
    if (kr != null) b.write('Sikap kerja: ${kr.kecepatan.toLowerCase()} dalam tempo, ${kr.ketelitian.toLowerCase()}.');
    return b.toString();
  }

  // ---------------- versi Jawa ----------------

  String get narasiJawa {
    final w = weton;
    final h = watakHari[w.hari]!, p = watakPasaran[w.pasaran]!;
    final lk = lakuning(w.neptu);
    final sebut = anak ? 'Si anak' : 'Panjenengan';
    return '$sebut lair ing dina ${hariJawa[w.hari]} ${w.pasaran}, neptu ${w.neptu}. '
        'Miturut primbon, ${lk.nama.toLowerCase()} — ${lk.arti} '
        'Watak dina ${w.hari}: ${h.ringkas.toLowerCase()} Watak pasaran ${w.pasaran}: ${p.ringkas.toLowerCase()}';
  }

  List<String> get keluwihanJawa {
    final w = weton;
    return <String>{...watakHari[w.hari]!.keluwihan, ...watakPasaran[w.pasaran]!.keluwihan}.toList();
  }

  List<String> get kekiranganJawa {
    final w = weton;
    return <String>{...watakHari[w.hari]!.kekirangan, ...watakPasaran[w.pasaran]!.kekirangan}.toList();
  }

  List<String> get pitutur {
    final w = weton;
    return [watakHari[w.hari]!.pitutur, watakPasaran[w.pasaran]!.pitutur];
  }

  Map<String, double> get traitJawaMap => anak ? traitJawaAnak(weton) : traitJawa(weton);

  /// Baris perbandingan dimensi watak: psikologi vs Jawa.
  List<VsRow> get vsRows {
    final psy = anak ? sosial : bigFive;
    final jw = traitJawaMap;
    final names = anak ? sosialNames : bigFiveNames;
    const order = ['Rendah', 'Sedang', 'Tinggi'];
    final rows = <VsRow>[];
    names.forEach((k, label) {
      final pv = psy[k];
      final jv = jw[k];
      if (pv == null || jv == null) return;
      final a = levelPct(pv), b = level5(jv);
      final diff = (order.indexOf(a) - order.indexOf(b)).abs();
      rows.add(VsRow(label, a, b, diff == 0 ? 1 : (diff == 1 ? 0.5 : 0)));
    });
    return rows;
  }

  /// Kecocokan bakat/minat: psikologi vs Jawa.
  List<String> get bakatPsikologi => anak ? topMi : topRiasec.map((e) => riasecNames[e]!).toList();
  List<String> get bakatJawa => anak ? miJawa(weton) : riasecJawa(weton).map((e) => riasecNames[e]!).toList();
  List<String> get bakatSama => bakatPsikologi.where((e) => bakatJawa.contains(e)).toList();

  double get kecocokan {
    final rows = vsRows;
    double s = rows.fold(0.0, (a, b) => a + b.match);
    int n = rows.length;
    if (bakatPsikologi.isNotEmpty) {
      s += bakatSama.isNotEmpty ? 1 : 0;
      n += 1;
    }
    return n == 0 ? 0 : s / n * 100;
  }
}

const disclaimerPsikologi =
    'Hasil ini merupakan hasil skrining mandiri menggunakan aplikasi. Skor kecerdasan adalah ESTIMASI '
    '(bukan tes IQ resmi terstandar). Untuk keperluan resmi (seleksi kerja, penjurusan, diagnosis), '
    'lakukan pemeriksaan bersama psikolog berlisensi.';

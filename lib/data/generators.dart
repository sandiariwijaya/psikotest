import 'dart:math';

import '../core/util.dart';
import 'banks.dart';

class Question {
  final String prompt;
  final String? stem;
  final List<String> options;
  final int answer;
  final bool bigStem;
  final bool mono;
  final bool bigOptions;
  const Question({
    required this.prompt,
    this.stem,
    required this.options,
    required this.answer,
    this.bigStem = false,
    this.mono = false,
    this.bigOptions = false,
  });
}

Question qBank(Random r, String prompt, BankItem b, {bool bigStem = true}) =>
    qOptions(r, prompt, b.stem, b.options, bigStem: bigStem);

/// [correctFirst]: opsi pertama adalah jawaban benar.
Question qOptions(Random r, String prompt, String? stem, List<String> correctFirst,
    {bool bigStem = true, bool bigOptions = false}) {
  final correct = correctFirst.first;
  final opts = List<String>.of(correctFirst)..shuffle(r);
  return Question(
      prompt: prompt, stem: stem, options: opts, answer: opts.indexOf(correct), bigStem: bigStem, bigOptions: bigOptions);
}

num _clean(num v) => v is int ? v : double.parse(v.toStringAsFixed(2));

num _autoStep(num ans) {
  if (ans != ans.roundToDouble()) return 0.5;
  final a = ans.abs();
  if (a < 10) return 1;
  if (a < 50) return 2;
  if (a < 200) return 5;
  if (a < 1000) return 10;
  if (a < 10000) return 100;
  if (a < 100000) return 1000;
  return 5000;
}

/// Soal jawaban angka dengan 4 pengecoh yang dekat dengan jawaban.
Question qNum(Random r, String prompt, String? stem, num ans,
    {String Function(num)? fmt, num? step, bool bigStem = true, int count = 5}) {
  final f = fmt ?? fmtNum;
  final st = step ?? _autoStep(ans);
  final vals = <num>[_clean(ans)];
  bool has(num v) => vals.any((e) => (e - v).abs() < 1e-9);
  final ks = [-3, -2, -1, 1, 2, 3]..shuffle(r);
  for (final k in ks) {
    if (vals.length >= count) break;
    final v = _clean(ans + k * st);
    if (v < 0 && ans >= 0) continue;
    if (!has(v)) vals.add(v);
  }
  int extra = 4;
  while (vals.length < count) {
    final v = _clean(ans + extra * st);
    if (!has(v)) vals.add(v);
    extra++;
  }
  final correct = vals.first;
  vals.shuffle(r);
  return Question(
    prompt: prompt,
    stem: stem,
    options: vals.map(f).toList(),
    answer: vals.indexOf(correct),
    bigStem: bigStem,
  );
}

// ===================== DERET ANGKA =====================

Question deretAngka(Random r, {int level = 2}) {
  final types = level >= 2 ? 7 : (level == 1 ? 3 : 1);
  final t = r.nextInt(types);
  List<int> s;
  int ans;
  switch (t) {
    case 1: // selisih bertambah
      final a = 1 + r.nextInt(10), d = 1 + r.nextInt(4), inc = 1 + r.nextInt(3);
      s = [a];
      for (int i = 0; i < 5; i++) {
        s.add(s.last + d + i * inc);
      }
      ans = s.removeLast();
      break;
    case 2: // dua deret berselang-seling
      final a1 = 1 + r.nextInt(10), d1 = 2 + r.nextInt(4);
      final a2 = 20 + r.nextInt(15), d2 = -(1 + r.nextInt(3));
      s = [];
      for (int i = 0; i < 8; i++) {
        s.add(i.isEven ? a1 + (i ~/ 2) * d1 : a2 + (i ~/ 2) * d2);
      }
      ans = s.removeLast();
      break;
    case 3: // geometri
      final a = 1 + r.nextInt(4), q = 2 + r.nextInt(2);
      s = [a];
      for (int i = 0; i < 5; i++) {
        s.add(s.last * q);
      }
      ans = s.removeLast();
      break;
    case 4: // bilangan kuadrat
      final k = 1 + r.nextInt(6), c = r.nextInt(3);
      s = [for (int i = 0; i < 6; i++) (k + i) * (k + i) + c];
      ans = s.removeLast();
      break;
    case 5: // ×2 lalu ± c
      final c = pick(r, [-1, 1, 2]);
      final a = 2 + r.nextInt(5);
      s = [a];
      for (int i = 0; i < 5; i++) {
        s.add(s.last * 2 + c);
      }
      ans = s.removeLast();
      break;
    case 6: // fibonacci
      final a = 1 + r.nextInt(5), b = 1 + r.nextInt(6);
      s = [a, b];
      while (s.length < 7) {
        s.add(s[s.length - 1] + s[s.length - 2]);
      }
      ans = s.removeLast();
      break;
    default: // aritmetika
      final neg = level >= 2 && r.nextBool();
      final d = 2 + r.nextInt(level >= 1 ? 8 : 3);
      final a = neg ? 60 + r.nextInt(40) : 1 + r.nextInt(level >= 1 ? 20 : 10);
      s = [for (int i = 0; i < 6; i++) a + (neg ? -d : d) * i];
      ans = s.removeLast();
  }
  return qNum(r, 'Lanjutkan deret angka berikut:', '${s.join(',  ')},  ?', ans, step: max(1, _autoStep(ans)));
}

// ===================== ARITMATIKA DEWASA =====================

List<Question> aritmatikaDewasa(Random r, int n) {
  final makers = <Question Function()>[
    () {
      final harga = (80 + r.nextInt(43) * 10) * 1000;
      final disc = pick(r, [10, 15, 20, 25, 30, 40]);
      final ans = harga * (100 - disc) ~/ 100;
      return qNum(r, 'Hitunglah:', 'Harga sebuah tas ${rupiah(harga)} mendapat diskon $disc%. Berapa harga yang harus dibayar?',
          ans, fmt: rupiah, step: 5000, bigStem: false);
    },
    () {
      final orang = 4 + r.nextInt(9), hari = 6 + r.nextInt(15);
      final total = orang * hari;
      final cand = [for (int m = 2; m <= 40; m++) if (total % m == 0 && m != orang) m];
      final m = cand.isEmpty ? orang * 2 : pick(r, cand);
      final ans = total ~/ m;
      return qNum(r, 'Hitunglah:', 'Sebuah pekerjaan selesai oleh $orang orang dalam $hari hari. Jika dikerjakan $m orang, berapa hari selesai?',
          ans, fmt: (v) => '${fmtNum(v)} hari', bigStem: false);
    },
    () {
      final v = pick(r, [40, 50, 60, 75, 80]);
      final t = pick(r, [1.5, 2.0, 2.5, 3.0, 4.0]);
      final jarak = (v * t).round();
      return qNum(r, 'Hitunglah:', 'Sebuah mobil melaju $v km/jam. Berapa lama waktu untuk menempuh $jarak km?', t,
          fmt: (x) => '${fmtNum(x)} jam', step: 0.5, bigStem: false);
    },
    () {
      final den = pick(r, [2, 4, 5, 8]);
      int pemb = 1 + r.nextInt(den - 1);
      while (pemb.gcd(den) != 1) {
        pemb = 1 + r.nextInt(den - 1);
      }
      final base = den * (5 + r.nextInt(30));
      return qNum(r, 'Hitunglah:', '$pemb/$den dari $base = ?', base * pemb ~/ den);
    },
    () {
      final x = 2 + r.nextInt(15), a = 2 + r.nextInt(7), b = 1 + r.nextInt(30);
      return qNum(r, 'Tentukan nilai x:', '${a}x + $b = ${a * x + b}', x);
    },
    () {
      final avg = 60 + r.nextInt(30);
      final a = avg + r.nextInt(10), b = avg - r.nextInt(10), c = avg + r.nextInt(6);
      final d = 4 * avg - a - b - c;
      return qNum(r, 'Hitunglah:', 'Nilai rata-rata dari $a, $b, $c, dan $d adalah ...', avg);
    },
    () {
      final q = 3 + r.nextInt(5), harga = (1 + r.nextInt(5)) * 1000 + pick(r, [0, 500]);
      final m = q + 1 + r.nextInt(6);
      return qNum(r, 'Hitunglah:', 'Harga $q buah pulpen ${rupiah(q * harga)}. Berapa harga $m buah pulpen?', m * harga,
          fmt: rupiah, step: 500, bigStem: false);
    },
    () {
      final a = 100 + r.nextInt(150), b = 2 + r.nextInt(8);
      final d = 2 + r.nextInt(8), c = d * (20 + r.nextInt(80));
      return qNum(r, 'Hitunglah:', '$a × $b − $c : $d = ?', a * b - c ~/ d);
    },
    () {
      final beli = (50 + r.nextInt(50)) * 1000;
      final pct = pick(r, [10, 20, 25, 30, 40, 50]);
      final jual = beli * (100 + pct) ~/ 100;
      return qNum(r, 'Hitunglah:', 'Barang dibeli ${rupiah(beli)} dan dijual ${rupiah(jual)}. Berapa persen keuntungannya?', pct,
          fmt: (v) => '${fmtNum(v)}%', step: 5, bigStem: false);
    },
    () {
      final pct = pick(r, [5, 10, 12, 15, 20, 25, 35, 45]);
      final base = pick(r, [80, 120, 160, 200, 240, 300, 400, 500, 640, 800]);
      final ans = base * pct / 100;
      return qNum(r, 'Hitunglah:', '$pct% dari $base = ?', ans == ans.roundToDouble() ? ans.round() : ans);
    },
  ];
  makers.shuffle(r);
  return [for (int i = 0; i < n; i++) makers[i % makers.length]()];
}

// ===================== KETELITIAN =====================

const _mirip = {
  '1': '7', '7': '1', '3': '8', '8': '3', '6': '9', '9': '6', '5': '6', '0': '8',
  'M': 'N', 'N': 'M', 'E': 'F', 'F': 'E', 'P': 'R', 'R': 'P', 'C': 'G', 'G': 'C',
  'U': 'V', 'V': 'U', 'O': 'Q', 'Q': 'O', 'B': 'D', 'D': 'B', 'K': 'X', 'X': 'K',
};

String _kode(Random r, int len) {
  const huruf = 'ABCDEFGKMNPRTUVX';
  const angka = '0135679';
  final b = StringBuffer();
  for (int i = 0; i < len; i++) {
    final useHuruf = r.nextInt(3) == 0;
    b.write(useHuruf ? huruf[r.nextInt(huruf.length)] : angka[r.nextInt(angka.length)]);
  }
  return b.toString();
}

List<Question> ketelitian(Random r, int n, {int minLen = 6, int maxLen = 9}) {
  final out = <Question>[];
  for (int i = 0; i < n; i++) {
    final a = _kode(r, minLen + r.nextInt(maxLen - minLen + 1));
    String b = a;
    final beda = r.nextBool();
    if (beda) {
      final chars = a.split('');
      final pos = r.nextInt(chars.length);
      final rep = _mirip[chars[pos]];
      if (rep != null) {
        chars[pos] = rep;
      } else {
        final j = pos < chars.length - 1 ? pos + 1 : pos - 1;
        if (chars[j] != chars[pos]) {
          final tmp = chars[pos];
          chars[pos] = chars[j];
          chars[j] = tmp;
        } else {
          chars[pos] = chars[pos] == '1' ? '7' : '1';
        }
      }
      b = chars.join();
    }
    final isBeda = a != b;
    out.add(Question(
      prompt: 'Apakah kedua kode ini SAMA persis?',
      stem: '$a\n$b',
      options: const ['Sama', 'Beda'],
      answer: isBeda ? 1 : 0,
      bigStem: true,
      mono: true,
    ));
  }
  return out;
}

// ===================== FIGURAL =====================

const _arah8 = ['↑', '↗', '→', '↘', '↓', '↙', '←', '↖'];
const _bentuk = [
  ['■', '□'], ['▲', '△'], ['●', '○'], ['◆', '◇'], ['★', '☆'],
];

List<String> _opsiSimbol(Random r, String ans, List<String> pool) {
  final others = pool.where((e) => e != ans).toList()..shuffle(r);
  return [ans, ...others.take(4)];
}

Question figural(Random r, {bool simple = false}) {
  final t = r.nextInt(simple ? 2 : 4);
  switch (t) {
    case 1: // jumlah bertambah
      final sym = pick(r, ['●', '■', '▲', '★', '◆']);
      final a = 1 + r.nextInt(2), d = simple ? 1 : 1 + r.nextInt(2);
      final seq = [for (int i = 0; i < 4; i++) sym * (a + i * d)];
      final ans = a + 4 * d;
      final opts = <String>[sym * ans];
      for (final k in [-2, -1, 1, 2]) {
        if (ans + k > 0) opts.add(sym * (ans + k));
      }
      final other = sym == '●' ? '■' : '●';
      if (opts.length < 5) opts.add(other * ans);
      return qOptions(r, 'Gambar apa yang tepat untuk tanda tanya?', '${seq.join('   ')}   ?', opts.take(5).toList());
    case 2: // bentuk & isi bergantian
      final sh = sample(r, _bentuk, 3);
      String g(int i) => sh[i % 3][i.isEven ? 0 : 1];
      final seq = [for (int i = 0; i < 7; i++) g(i)];
      final ans = g(7);
      final pool = [for (final s in sh) ...s];
      return qOptions(r, 'Gambar apa yang tepat untuk tanda tanya?', '${seq.join('  ')}  ?', _opsiSimbol(r, ans, pool));
    case 3: // analogi putaran
      final k = pick(r, [1, 2, 3, 4, 6]);
      final a = r.nextInt(8);
      int c = r.nextInt(8);
      if (c == a) c = (c + 3) % 8;
      final ans = _arah8[(c + k) % 8];
      return qOptions(r, 'Pasangan pertama berputar dengan pola tertentu. Tentukan pasangan kedua:',
          '${_arah8[a]} : ${_arah8[(a + k) % 8]}   =   ${_arah8[c]} : ?', _opsiSimbol(r, ans, _arah8));
    default: // panah berputar
      final step = pick(r, simple ? [2, -2] : [1, 2, 3, -1, -3]);
      final start = r.nextInt(8);
      final seq = [for (int i = 0; i < 4; i++) _arah8[(start + i * step) % 8]];
      final ans = _arah8[(start + 4 * step) % 8];
      return qOptions(r, 'Panah berputar dengan pola tetap. Panah apa berikutnya?', '${seq.join('   ')}   ?', _opsiSimbol(r, ans, _arah8));
  }
}

// ===================== ANAK =====================

Question bedaSendiri(Random r, int n) {
  final pair = pick(r, pasanganMiripAnak);
  final swap = r.nextBool();
  final main = swap ? pair[1] : pair[0], odd = swap ? pair[0] : pair[1];
  final pos = r.nextInt(n);
  final opts = [for (int i = 0; i < n; i++) i == pos ? odd : main];
  return Question(prompt: 'Ketuk gambar yang BERBEDA sendiri!', options: opts, answer: pos, bigOptions: true);
}

List<Question> bahasaAnak(Random r, int age, int n) {
  final out = <Question>[];
  final lawan = List<List<String>>.of(lawanKataAnak)..shuffle(r);
  final sama = List<List<String>>.of(persamaanAnak)..shuffle(r);
  final analogi = List<BankItem>.of(analogiAnak)..shuffle(r);
  final kategori = List<List<String>>.of(kategoriAnak)..shuffle(r);
  int il = 0, ip = 0, ia = 0, ik = 0;
  final types = age < 9 ? ['lawan', 'sama', 'kategori'] : ['lawan', 'sama', 'kategori', 'analogi'];
  for (int i = 0; i < n; i++) {
    final t = types[i % types.length];
    if (t == 'lawan' && il < lawan.length) {
      final p = lawan[il++];
      final others = lawanKataAnak.where((e) => e != p).map((e) => e[r.nextBool() ? 0 : 1]).toList()..shuffle(r);
      out.add(qOptions(r, 'Apa LAWAN kata dari:', p[0].toUpperCase(), [p[1], ...others.take(3)]));
    } else if (t == 'sama' && ip < sama.length) {
      final p = sama[ip++];
      final others = persamaanAnak.where((e) => e != p).map((e) => e[1]).toList()..shuffle(r);
      out.add(qOptions(r, 'Apa PERSAMAAN kata dari:', p[0].toUpperCase(), [p[1], ...others.take(3)]));
    } else if (t == 'analogi' && ia < analogi.length) {
      out.add(qBank(r, 'Lengkapi pasangan kata berikut:', analogi[ia++]));
    } else {
      final g = kategori[ik++ % kategori.length];
      final anggota = sample(r, g.sublist(0, 4), 3);
      out.add(qOptions(r, 'Kata mana yang TIDAK sekelompok?', null, [g[4], ...anggota]));
    }
  }
  return out;
}

List<Question> berhitungAnak(Random r, int age, int n) {
  final out = <Question>[];
  for (int i = 0; i < n; i++) {
    if (age < 9) {
      switch (i % 3) {
        case 0:
          final e = pick(r, emojiPola);
          final c = 3 + r.nextInt(age < 7 ? 6 : 10);
          out.add(qNum(r, 'Ada berapa gambar?', List.filled(c, e).join(' '), c, count: 4));
          break;
        case 1:
          final a = 1 + r.nextInt(10), b = 1 + r.nextInt(age < 7 ? 5 : 10);
          out.add(qNum(r, 'Berapa hasilnya?', '$a + $b = ?', a + b, step: 1, count: 4));
          break;
        default:
          final a = 5 + r.nextInt(age < 7 ? 6 : 15);
          final b = 1 + r.nextInt(a - 1);
          out.add(qNum(r, 'Berapa hasilnya?', '$a − $b = ?', a - b, step: 1, count: 4));
      }
    } else if (age < 12) {
      switch (i % 4) {
        case 0:
          final a = 2 + r.nextInt(9), b = 2 + r.nextInt(9);
          out.add(qNum(r, 'Berapa hasilnya?', '$a × $b = ?', a * b, step: 1, count: 4));
          break;
        case 1:
          final a = 2 + r.nextInt(9), b = 2 + r.nextInt(9);
          out.add(qNum(r, 'Berapa hasilnya?', '${a * b} : $b = ?', a, step: 1, count: 4));
          break;
        case 2:
          final a = 10 + r.nextInt(60), b = 10 + r.nextInt(40);
          out.add(qNum(r, 'Berapa hasilnya?', '$a + $b = ?', a + b, step: 1, count: 4));
          break;
        default:
          final q = 2 + r.nextInt(5), harga = pick(r, [500, 1000, 1500, 2000, 2500]);
          out.add(qNum(r, 'Soal cerita:', 'Ibu membeli $q bungkus permen. Harga 1 bungkus ${rupiah(harga)}. Berapa yang harus dibayar?',
              q * harga, fmt: rupiah, step: 500, bigStem: false));
      }
    } else {
      switch (i % 4) {
        case 0:
          final den = pick(r, [2, 3, 4, 5]);
          final base = den * (2 + r.nextInt(15));
          out.add(qNum(r, 'Berapa hasilnya?', '1/$den dari $base = ?', base ~/ den));
          break;
        case 1:
          final pct = pick(r, [10, 20, 25, 50]);
          final base = pick(r, [40, 60, 80, 100, 120, 200]);
          out.add(qNum(r, 'Berapa hasilnya?', '$pct% dari $base = ?', base * pct ~/ 100));
          break;
        case 2:
          final x = 2 + r.nextInt(10), a = 2 + r.nextInt(4), b = 1 + r.nextInt(10);
          out.add(qNum(r, 'Tentukan nilai x:', '${a}x + $b = ${a * x + b}', x));
          break;
        default:
          out.add(deretAngka(r, level: 1));
      }
    }
  }
  return out;
}

Question polaAnak(Random r, int age, int i) {
  if (age >= 10 && i % 3 == 2) return figural(r, simple: true);
  final em = sample(r, emojiPola, 3);
  final a = em[0], b = em[1], c = em[2];
  final t = age < 8 ? r.nextInt(3) : r.nextInt(5);
  List<String> seq;
  String ans;
  switch (t) {
    case 1: // ABC
      seq = [a, b, c, a, b];
      ans = c;
      break;
    case 2: // jumlah bertambah
      seq = [a, a * 2, a * 3];
      ans = a * 4;
      return qOptions(r, 'Apa yang tepat untuk tanda tanya?', '${seq.join('   ')}   ?', [ans, a * 3, a * 5, b * 4],
          bigOptions: false);
    case 3: // AAB
      seq = [a, a, b, a, a];
      ans = b;
      break;
    case 4: // ABB
      seq = [a, b, b, a, b];
      ans = b;
      break;
    default: // AB
      seq = [a, b, a, b, a];
      ans = b;
  }
  final opts = <String>{ans, a, b, c}.toList();
  final extra = emojiPola.where((e) => !opts.contains(e)).toList()..shuffle(r);
  while (opts.length < 4) {
    opts.add(extra.removeLast());
  }
  return qOptions(r, 'Apa yang tepat untuk tanda tanya?', '${seq.join('  ')}  ?', opts, bigOptions: true);
}

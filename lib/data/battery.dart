import 'dart:math';

import 'package:flutter/material.dart';

import '../core/models.dart';
import '../core/util.dart';
import 'banks.dart';
import 'generators.dart';

export 'generators.dart' show Question;

enum SubtestKind { mcq, likert, memory, kraepelin }

class Subtest {
  final String id;
  final String title;
  final String aspect;
  final String icon;
  final String instruction;
  final SubtestKind kind;
  final Color color;
  final bool cognitive;
  final int seconds;
  final List<Question> questions;
  final Question? example;
  final String? exampleExplain;
  // skala
  final List<ScaleItem> likert;
  final List<String> scale;
  final String scaleId;
  // daya ingat
  final List<String> memoryPool;
  final int memoryCount;
  final int memoryShowSec;
  final int memoryRounds;
  // kraepelin
  final int kCols;
  final int kSec;
  final int kMaxDigit;

  const Subtest({
    required this.id,
    required this.title,
    required this.aspect,
    required this.icon,
    required this.instruction,
    required this.kind,
    required this.color,
    this.cognitive = false,
    this.seconds = 0,
    this.questions = const [],
    this.example,
    this.exampleExplain,
    this.likert = const [],
    this.scale = const [],
    this.scaleId = '',
    this.memoryPool = const [],
    this.memoryCount = 0,
    this.memoryShowSec = 0,
    this.memoryRounds = 0,
    this.kCols = 0,
    this.kSec = 0,
    this.kMaxDigit = 9,
  });

  Subtest copyWith({
    List<Question>? questions,
    List<ScaleItem>? likert,
    int? seconds,
    int? kCols,
    int? kSec,
    int? memoryRounds,
  }) =>
      Subtest(
        id: id,
        title: title,
        aspect: aspect,
        icon: icon,
        instruction: instruction,
        kind: kind,
        color: color,
        cognitive: cognitive,
        seconds: seconds ?? this.seconds,
        questions: questions ?? this.questions,
        example: example,
        exampleExplain: exampleExplain,
        likert: likert ?? this.likert,
        scale: scale,
        scaleId: scaleId,
        memoryPool: memoryPool,
        memoryCount: memoryCount,
        memoryShowSec: memoryShowSec,
        memoryRounds: memoryRounds ?? this.memoryRounds,
        kCols: kCols ?? this.kCols,
        kSec: kSec ?? this.kSec,
        kMaxDigit: kMaxDigit,
      );

  int get itemCount {
    switch (kind) {
      case SubtestKind.mcq:
        return questions.length;
      case SubtestKind.likert:
        return likert.length;
      case SubtestKind.memory:
        return memoryRounds;
      case SubtestKind.kraepelin:
        return kCols;
    }
  }

  /// Perkiraan durasi (detik) untuk ditampilkan di beranda.
  int get estSeconds {
    switch (kind) {
      case SubtestKind.mcq:
        return seconds > 0 ? seconds : questions.length * 30;
      case SubtestKind.likert:
        return likert.length * 8;
      case SubtestKind.memory:
        return memoryRounds * (memoryShowSec + 25);
      case SubtestKind.kraepelin:
        return kCols * kSec;
    }
  }

  String get itemLabel {
    switch (kind) {
      case SubtestKind.mcq:
        return '${questions.length} soal';
      case SubtestKind.likert:
        return '${likert.length} pernyataan';
      case SubtestKind.memory:
        return '$memoryRounds ronde';
      case SubtestKind.kraepelin:
        return '$kCols lajur × $kSec dtk';
    }
  }
}

List<Subtest> buildBattery(String module, int age, AppSettings s, {bool practice = false, int? seed}) {
  final r = Random(seed ?? DateTime.now().millisecondsSinceEpoch);
  var list = module == 'anak' ? _anak(r, age, s) : _dewasa(r, s);
  if (practice) {
    list = list
        .map((t) => t.copyWith(
              questions: t.questions.take(3).toList(),
              likert: t.likert.take(5).toList(),
              seconds: 0,
              kCols: 2,
              kSec: 10,
              memoryRounds: 1,
            ))
        .toList();
  } else if (!s.timerOn) {
    list = list.map((t) => t.kind == SubtestKind.mcq ? t.copyWith(seconds: 0) : t).toList();
  }
  return list;
}

// ============================ DEWASA ============================

List<Subtest> _dewasa(Random r, AppSettings s) {
  final verbal = <Question>[
    ...sample(r, sinonimDewasa, 7).map((b) => qBank(r, 'Pilih PERSAMAAN kata (sinonim) dari:', b)),
    ...sample(r, antonimDewasa, 7).map((b) => qBank(r, 'Pilih LAWAN kata (antonim) dari:', b)),
    ...sample(r, analogiDewasa, 8).map((b) => qBank(r, 'Pilih jawaban yang tepat untuk melengkapi analogi:', b)),
  ];
  final numerik = <Question>[
    for (int i = 0; i < 10; i++) deretAngka(r, level: 2),
    ...aritmatikaDewasa(r, 10),
  ];
  final logika = sample(r, logikaDewasa, 14)
      .map((b) => qBank(r, 'Pilih kesimpulan yang PALING TEPAT:', b, bigStem: false))
      .toList();
  final fig = [for (int i = 0; i < 15; i++) figural(r)];

  return [
    Subtest(
      id: 'verbal',
      title: 'Tes Verbal',
      aspect: 'Kemampuan Verbal',
      icon: '📖',
      color: rainbow[0],
      kind: SubtestKind.mcq,
      cognitive: true,
      seconds: 8 * 60,
      questions: verbal,
      instruction: 'Tes ini mengukur pemahaman kata dan hubungan antarkata. Terdiri dari soal persamaan kata (sinonim), '
          'lawan kata (antonim), dan analogi. Pilih SATU jawaban yang paling tepat.',
      example: const Question(prompt: 'Contoh — persamaan kata dari:', stem: 'PANDAI', options: ['Pintar', 'Bodoh', 'Malas', 'Lambat', 'Ragu'], answer: 0, bigStem: true),
      exampleExplain: 'PANDAI artinya sama dengan PINTAR.',
    ),
    Subtest(
      id: 'numerik',
      title: 'Tes Numerik',
      aspect: 'Kemampuan Numerik',
      icon: '🔢',
      color: rainbow[1],
      kind: SubtestKind.mcq,
      cognitive: true,
      seconds: 12 * 60,
      questions: numerik,
      instruction: 'Tes ini mengukur kemampuan berhitung dan melihat pola angka: deret angka dan soal hitungan sehari-hari. '
          'Boleh menggunakan kertas buram, tetapi TIDAK boleh memakai kalkulator.',
      example: const Question(prompt: 'Contoh — lanjutkan deret:', stem: '2,  4,  6,  8,  ?', options: ['10', '9', '12', '11', '14'], answer: 0, bigStem: true),
      exampleExplain: 'Setiap angka bertambah 2, sehingga setelah 8 adalah 10.',
    ),
    Subtest(
      id: 'logika',
      title: 'Tes Penalaran Logis',
      aspect: 'Penalaran Logis',
      icon: '🧩',
      color: rainbow[2],
      kind: SubtestKind.mcq,
      cognitive: true,
      seconds: 10 * 60,
      questions: logika,
      instruction: 'Bacalah pernyataan dengan teliti, lalu pilih kesimpulan yang PASTI benar berdasarkan pernyataan tersebut '
          '(bukan berdasarkan pendapat pribadi).',
      example: const Question(
          prompt: 'Contoh — pilih kesimpulan yang tepat:',
          stem: 'Semua kucing berkaki empat. Si Belang adalah kucing.',
          options: ['Si Belang berkaki empat', 'Si Belang berkaki dua', 'Si Belang bukan kucing', 'Tidak dapat disimpulkan'],
          answer: 0),
      exampleExplain: 'Karena SEMUA kucing berkaki empat dan Si Belang kucing, pasti Si Belang berkaki empat.',
    ),
    Subtest(
      id: 'figural',
      title: 'Tes Figural (Gambar)',
      aspect: 'Penalaran Figural/Spasial',
      icon: '🔷',
      color: rainbow[3],
      kind: SubtestKind.mcq,
      cognitive: true,
      seconds: 6 * 60,
      questions: fig,
      instruction: 'Perhatikan rangkaian gambar/simbol. Temukan aturan perubahannya (putaran, jumlah, bentuk, atau isi), '
          'lalu pilih gambar yang tepat untuk menggantikan tanda tanya.',
      example: const Question(prompt: 'Contoh — gambar berikutnya:', stem: '●   ●●   ●●●   ?', options: ['●●●●', '●●', '■■■■', '●●●●●'], answer: 0, bigStem: true),
      exampleExplain: 'Jumlah bulatan bertambah satu setiap langkah, jadi berikutnya 4 bulatan.',
    ),
    Subtest(
      id: 'ketelitian',
      title: 'Tes Ketelitian',
      aspect: 'Ketelitian & Kecepatan Kerja',
      icon: '🔍',
      color: rainbow[4],
      kind: SubtestKind.mcq,
      seconds: 3 * 60,
      questions: ketelitian(r, 30),
      instruction: 'Bandingkan dua kode di setiap soal. Pilih SAMA bila kedua kode persis sama, pilih BEDA bila ada '
          'satu huruf/angka saja yang berbeda. Kerjakan secepat dan seteliti mungkin.',
      example: const Question(prompt: 'Contoh:', stem: 'KB4729XM\nKB4729XN', options: ['Sama', 'Beda'], answer: 1, bigStem: true, mono: true),
      exampleExplain: 'Huruf terakhir berbeda (M dan N), maka jawabannya BEDA.',
    ),
    Subtest(
      id: 'kraepelin',
      title: 'Tes Kraepelin (Koran)',
      aspect: 'Sikap Kerja',
      icon: '📝',
      color: rainbow[5],
      kind: SubtestKind.kraepelin,
      kCols: s.kraepelinCols,
      kSec: s.kraepelinSec,
      kMaxDigit: 9,
      instruction: 'Jumlahkan dua angka yang berdekatan, lalu ketik ANGKA SATUAN dari hasilnya '
          '(contoh: 7 + 8 = 15, ketik 5). Setiap lajur memiliki batas waktu. Saat waktu habis, '
          'aplikasi otomatis pindah ke lajur berikutnya — teruskan bekerja secepat dan seteliti mungkin.',
    ),
    Subtest(
      id: 'kepribadian',
      title: 'Tes Kepribadian',
      aspect: 'Kepribadian',
      icon: '🧠',
      color: rainbow[6],
      kind: SubtestKind.likert,
      likert: List<ScaleItem>.of(bigFiveItems),
      scale: skalaSetuju,
      scaleId: 'bigfive',
      instruction: 'Tidak ada jawaban benar atau salah. Pilih jawaban yang paling sesuai dengan diri Anda SEHARI-HARI, '
          'bukan yang dianggap ideal. Jawablah dengan jujur dan spontan.',
    ),
    Subtest(
      id: 'minat',
      title: 'Tes Minat Kerja',
      aspect: 'Minat Kerja',
      icon: '💼',
      color: rainbow[7],
      kind: SubtestKind.likert,
      likert: List<ScaleItem>.of(riasecItems)..shuffle(r),
      scale: skalaSuka,
      scaleId: 'riasec',
      instruction: 'Seberapa suka Anda melakukan kegiatan berikut? Jangan pikirkan gaji atau kemampuan — '
          'cukup seberapa Anda menyukai kegiatannya.',
    ),
  ];
}

// ============================ ANAK ============================

List<Subtest> _anak(Random r, int age, AppSettings s) {
  final nOdd = age < 9 ? 4 : (age < 12 ? 5 : 6);
  final memCount = age < 9 ? 5 : (age < 12 ? 6 : 8);
  final kCols = age < 9 ? 6 : 8;
  return [
    Subtest(
      id: 'pengamatan',
      title: 'Tes Pengamatan',
      aspect: 'Pengamatan Visual',
      icon: '👀',
      color: rainbow[0],
      kind: SubtestKind.mcq,
      cognitive: true,
      seconds: 4 * 60,
      questions: [for (int i = 0; i < 10; i++) bedaSendiri(r, nOdd)],
      instruction: 'Perhatikan gambar-gambar dengan teliti. Ada SATU gambar yang berbeda. Ketuk gambar yang berbeda itu!',
      example: const Question(prompt: 'Contoh — ketuk yang berbeda:', options: ['🍎', '🍎', '🍏', '🍎'], answer: 2, bigOptions: true),
      exampleExplain: 'Apel hijau berbeda dari apel merah lainnya.',
    ),
    Subtest(
      id: 'bahasa',
      title: 'Tes Bahasa',
      aspect: 'Kemampuan Bahasa',
      icon: '📖',
      color: rainbow[1],
      kind: SubtestKind.mcq,
      cognitive: true,
      seconds: 6 * 60,
      questions: bahasaAnak(r, age, 12),
      instruction: 'Pilih jawaban yang paling tepat: lawan kata, persamaan kata, atau kata yang tidak sekelompok. '
          'Untuk adik yang belum lancar membaca, soal boleh dibacakan oleh orang tua/guru.',
      example: const Question(prompt: 'Contoh — lawan kata dari:', stem: 'BESAR', options: ['Kecil', 'Tinggi', 'Luas', 'Gemuk'], answer: 0, bigStem: true),
      exampleExplain: 'Lawan kata BESAR adalah KECIL.',
    ),
    Subtest(
      id: 'berhitung',
      title: 'Tes Berhitung',
      aspect: 'Kemampuan Berhitung',
      icon: '🔢',
      color: rainbow[2],
      kind: SubtestKind.mcq,
      cognitive: true,
      seconds: 8 * 60,
      questions: berhitungAnak(r, age, 12),
      instruction: 'Hitunglah dengan teliti, lalu pilih jawaban yang benar. Boleh menggunakan kertas coretan.',
      example: const Question(prompt: 'Contoh:', stem: '2 + 3 = ?', options: ['5', '4', '6', '23'], answer: 0, bigStem: true),
      exampleExplain: '2 ditambah 3 sama dengan 5.',
    ),
    Subtest(
      id: 'pola',
      title: 'Tes Pola Gambar',
      aspect: 'Penalaran Pola',
      icon: '🧩',
      color: rainbow[3],
      kind: SubtestKind.mcq,
      cognitive: true,
      seconds: 5 * 60,
      questions: [for (int i = 0; i < 10; i++) polaAnak(r, age, i)],
      instruction: 'Perhatikan urutan gambar. Gambar-gambar itu membentuk pola. Pilih gambar yang tepat untuk tanda tanya.',
      example: const Question(prompt: 'Contoh:', stem: '🔴  🔵  🔴  🔵  ?', options: ['🔴', '🟢', '🔵', '🟡'], answer: 0, bigStem: true, bigOptions: true),
      exampleExplain: 'Polanya merah–biru berulang, jadi setelah biru adalah merah.',
    ),
    Subtest(
      id: 'ingatan',
      title: 'Tes Daya Ingat',
      aspect: 'Daya Ingat',
      icon: '🧠',
      color: rainbow[4],
      kind: SubtestKind.memory,
      cognitive: true,
      memoryPool: emojiIngatan,
      memoryCount: memCount,
      memoryShowSec: age < 9 ? 12 : 10,
      memoryRounds: 2,
      instruction: 'Akan muncul $memCount gambar selama beberapa detik. Hafalkan baik-baik! Setelah itu, '
          'pilih gambar-gambar yang tadi muncul.',
    ),
    Subtest(
      id: 'kraepelin',
      title: 'Tes Konsentrasi',
      aspect: 'Konsentrasi',
      icon: '📝',
      color: rainbow[5],
      kind: SubtestKind.kraepelin,
      kCols: kCols,
      kSec: 20,
      kMaxDigit: age < 9 ? 4 : 9,
      instruction: age < 9
          ? 'Jumlahkan dua angka yang terlihat, lalu ketik hasilnya. Kerjakan secepat dan seteliti mungkin. '
              'Saat waktu habis, aplikasi pindah ke lajur berikutnya.'
          : 'Jumlahkan dua angka yang berdekatan, lalu ketik ANGKA SATUAN dari hasilnya (contoh: 7 + 8 = 15, ketik 5). '
              'Saat waktu habis, aplikasi pindah ke lajur berikutnya.',
    ),
    Subtest(
      id: 'gayabelajar',
      title: 'Gaya Belajar',
      aspect: 'Gaya Belajar',
      icon: '🎒',
      color: rainbow[6],
      kind: SubtestKind.likert,
      likert: List<ScaleItem>.of(vakItems),
      scale: skalaAnak,
      scaleId: 'vak',
      instruction: 'Tidak ada jawaban benar atau salah. Pilih sesuai dirimu: Tidak, Kadang-kadang, atau Ya.',
    ),
    Subtest(
      id: 'bakat',
      title: 'Minat & Bakat',
      aspect: 'Kecerdasan Majemuk',
      icon: '🌟',
      color: rainbow[7],
      kind: SubtestKind.likert,
      likert: List<ScaleItem>.of(miItems),
      scale: skalaAnak,
      scaleId: 'mi',
      instruction: 'Pilih sesuai kesukaanmu. Jawab dengan jujur ya!',
    ),
    Subtest(
      id: 'sosial',
      title: 'Sosial & Emosi',
      aspect: 'Sosial-Emosi',
      icon: '🤝',
      color: rainbow[8],
      kind: SubtestKind.likert,
      likert: List<ScaleItem>.of(sosialItems),
      scale: skalaAnak,
      scaleId: 'sosial',
      instruction: 'Pilih yang paling sesuai dengan kebiasaanmu sehari-hari.',
    ),
  ];
}

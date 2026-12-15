// Perhitungan weton Jawa (hari + pasaran) dan tafsir watak menurut primbon
// (versi umum). Bersifat budaya/tradisi, bukan hasil ilmiah.

const hariNames = ['Senin', 'Selasa', 'Rabu', 'Kamis', 'Jumat', 'Sabtu', 'Minggu']; // DateTime.weekday 1..7
const neptuHari = {'Minggu': 5, 'Senin': 4, 'Selasa': 3, 'Rabu': 7, 'Kamis': 8, 'Jumat': 6, 'Sabtu': 9};
const pasaranNames = ['Legi', 'Pahing', 'Pon', 'Wage', 'Kliwon'];
const neptuPasaran = {'Legi': 5, 'Pahing': 9, 'Pon': 7, 'Wage': 4, 'Kliwon': 8};
const hariJawa = {
  'Minggu': 'Ahad (Radite)', 'Senin': 'Senen (Soma)', 'Selasa': 'Selasa (Anggara)', 'Rabu': 'Rebo (Buda)',
  'Kamis': 'Kemis (Respati)', 'Jumat': 'Jemuwah (Sukra)', 'Sabtu': 'Setu (Tumpak)'
};

class Weton {
  final DateTime date;
  final String hari;
  final String pasaran;
  const Weton(this.date, this.hari, this.pasaran);
  int get nHari => neptuHari[hari]!;
  int get nPasaran => neptuPasaran[pasaran]!;
  int get neptu => nHari + nPasaran;
  String get nama => '$hari $pasaran';
}

/// Acuan: 17 Agustus 1945 = Jumat Legi.
Weton hitungWeton(DateTime d) {
  final date = DateTime.utc(d.year, d.month, d.day);
  final diff = date.difference(DateTime.utc(1945, 8, 17)).inDays;
  final idx = diff % 5; // operator % di Dart selalu menghasilkan nilai >= 0
  return Weton(DateTime(d.year, d.month, d.day), hariNames[date.weekday - 1], pasaranNames[idx]);
}

class Watak {
  final String ringkas;
  final List<String> keluwihan; // kelebihan
  final List<String> kekirangan; // kekurangan
  final String pitutur; // nasihat
  const Watak(this.ringkas, this.keluwihan, this.kekirangan, this.pitutur);
}

const watakHari = <String, Watak>{
  'Minggu': Watak('Mandiri, berwibawa dan berjiwa pemimpin.', ['berjiwa pemimpin', 'percaya diri', 'mandiri'],
      ['kadang keras kepala', 'ingin menang sendiri'], 'Belajar mendengar pendapat orang lain.'),
  'Senin': Watak('Tenang, sabar dan penuh perhatian.', ['sabar', 'perhatian', 'mudah menyesuaikan diri'],
      ['suasana hati mudah berubah', 'kurang tegas'], 'Latih ketegasan dalam mengambil keputusan.'),
  'Selasa': Watak('Pemberani, bersemangat dan tegas.', ['berani', 'bersemangat', 'tegas'],
      ['mudah tersulut emosi', 'kurang sabar'], 'Redam amarah, pikir dahulu sebelum bertindak.'),
  'Rabu': Watak('Pandai bergaul dan pandai berbicara.', ['luwes bergaul', 'pandai bicara', 'cepat beradaptasi'],
      ['kadang plin-plan', 'mudah bosan'], 'Jaga konsistensi dan tepati janji.'),
  'Kamis': Watak('Bijaksana, sabar dan berpikir panjang.', ['bijaksana', 'berpikir matang', 'tenang'],
      ['lambat memutuskan', 'kadang terlalu serius'], 'Berani mengambil langkah tanpa menunggu sempurna.'),
  'Jumat': Watak('Halus budi, setia dan menyukai keindahan.', ['setia', 'santun', 'berjiwa seni'],
      ['mudah tersinggung', 'kadang kurang percaya diri'], 'Percaya pada kemampuan diri sendiri.'),
  'Sabtu': Watak('Tekun, ulet dan pekerja keras.', ['tekun', 'ulet', 'bertanggung jawab'],
      ['tertutup', 'sulit mengungkapkan perasaan'], 'Lebih terbuka dan luangkan waktu bersosialisasi.'),
};

const watakPasaran = <String, Watak>{
  'Legi': Watak('Pemurah, suka menolong dan menyenangkan.', ['murah hati', 'suka menolong', 'ramah'],
      ['kurang hati-hati', 'mudah percaya orang'], 'Diarahkan dengan kelembutan; ajari berhati-hati.'),
  'Pahing': Watak('Teguh pendirian, penuh perhitungan dan berkemauan keras.', ['teguh', 'cermat berhitung', 'ambisius'],
      ['mudah tersinggung', 'ingin menguasai'], 'Beri tanggung jawab nyata; ajari berbagi.'),
  'Pon': Watak('Bicaranya didengar orang, percaya diri dan betah di rumah.', ['berwibawa', 'percaya diri', 'tertata'],
      ['kadang sombong', 'enggan keluar zona nyaman'], 'Beri kepercayaan dan ajak mencoba hal baru.'),
  'Wage': Watak('Setia, tekun dan teguh hati namun pendiam.', ['setia', 'tekun', 'pekerja keras'],
      ['keras hati', 'pendiam dan menyimpan perasaan'], 'Dampingi dengan sabar, jangan dikerasi.'),
  'Kliwon': Watak('Pandai bicara, intuitif dan banyak teman.', ['pandai bicara', 'peka/intuitif', 'banyak teman'],
      ['kadang boros', 'mudah berubah pikiran'], 'Ajak berdialog dan hargai perasaannya.'),
};

class Lakuning {
  final String nama;
  final String arti;
  final List<String> pekerjaan;
  const Lakuning(this.nama, this.arti, this.pekerjaan);
}

/// Lakuning neptu (salah satu versi primbon; tiap daerah bisa berbeda).
Lakuning lakuning(int neptu) {
  switch (neptu) {
    case 7:
      return const Lakuning('Lebu Katiup Angin', 'Cita-cita sering berubah dan mudah berpindah-pindah; cocok di bidang yang dinamis.',
          ['perjalanan/ekspedisi', 'pemasaran lapangan', 'usaha keliling']);
    case 8:
      return const Lakuning('Lakuning Geni', 'Bersemangat seperti api, tegas dan berani, namun perlu mengendalikan amarah.',
          ['keamanan', 'teknik/mesin', 'olahraga']);
    case 9:
      return const Lakuning('Lakuning Angin', 'Luwes, mudah bergaul dan pandai menyesuaikan diri.',
          ['penjualan', 'pelayanan pelanggan', 'perdagangan']);
    case 10:
      return const Lakuning('Pandito Mbangun Teki', 'Tenang, bijak, suka merenung dan dihormati orang.',
          ['pendidik', 'penasihat', 'peneliti']);
    case 11:
      return const Lakuning('Aras Tuding', 'Sering dipercaya dan ditunjuk memegang tanggung jawab.',
          ['administrasi', 'pengawas', 'koordinator']);
    case 12:
      return const Lakuning('Aras Kembang', 'Disenangi banyak orang dan menarik perhatian.',
          ['public relations', 'seni pertunjukan', 'perhotelan']);
    case 13:
      return const Lakuning('Lakuning Lintang', 'Suka menyendiri namun menjadi panutan dan menyukai keindahan.',
          ['desain/seni', 'penulis', 'peneliti']);
    case 14:
      return const Lakuning('Lakuning Rembulan', 'Menenangkan dan menjadi penerang bagi sesama.',
          ['konselor', 'tenaga kesehatan', 'guru']);
    case 15:
      return const Lakuning('Lakuning Srengenge', 'Cerdas, memberi manfaat luas dan berjiwa pemimpin.',
          ['pemimpin/manajer', 'pemerintahan', 'wirausaha']);
    case 16:
      return const Lakuning('Lakuning Banyu', 'Sabar, mengalir dan mudah menerima keadaan.',
          ['pelayanan sosial', 'kesehatan', 'pertanian/perikanan']);
    case 17:
      return const Lakuning('Lakuning Bumi', 'Kokoh, pemurah dan menjadi tempat bersandar banyak orang.',
          ['pertanian', 'properti/bangunan', 'keuangan']);
    default:
      return const Lakuning('Lakuning Gunung', 'Tenang, kokoh dan berwibawa; teguh memegang prinsip.',
          ['pemimpin', 'hukum/pemerintahan', 'pengusaha']);
  }
}

/// Kode minat (RIASEC) yang dikaitkan dengan hari & pasaran untuk perbandingan.
const _riasecHari = {
  'Minggu': 'E', 'Senin': 'S', 'Selasa': 'R', 'Rabu': 'E', 'Kamis': 'I', 'Jumat': 'A', 'Sabtu': 'C'
};
const _riasecPasaran = {'Legi': 'S', 'Pahing': 'E', 'Pon': 'C', 'Wage': 'R', 'Kliwon': 'A'};

List<String> riasecJawa(Weton w) {
  final l = <String>[_riasecHari[w.hari]!, _riasecPasaran[w.pasaran]!];
  return l.toSet().toList();
}

/// Bakat (kecerdasan majemuk) yang dikaitkan dengan hari & pasaran (modul anak).
const _miHari = {
  'Minggu': 'Interpersonal', 'Senin': 'Intrapersonal', 'Selasa': 'Kinestetik', 'Rabu': 'Linguistik',
  'Kamis': 'Logis-Matematis', 'Jumat': 'Musikal', 'Sabtu': 'Naturalis'
};
const _miPasaran = {
  'Legi': 'Interpersonal', 'Pahing': 'Logis-Matematis', 'Pon': 'Linguistik', 'Wage': 'Kinestetik', 'Kliwon': 'Visual-Spasial'
};

List<String> miJawa(Weton w) => <String>{_miHari[w.hari]!, _miPasaran[w.pasaran]!}.toList();

const _pekerjaanPasaran = {
  'Legi': ['pelayanan', 'perdagangan kecil', 'kegiatan sosial'],
  'Pahing': ['wirausaha', 'keuangan', 'perdagangan'],
  'Pon': ['pemerintahan', 'administrasi', 'pendidikan'],
  'Wage': ['pertanian', 'teknik/pertukangan', 'produksi'],
  'Kliwon': ['seni', 'pendidik/penasihat', 'komunikasi'],
};

List<String> pekerjaanJawa(Weton w) =>
    <String>{...lakuning(w.neptu).pekerjaan, ..._pekerjaanPasaran[w.pasaran]!}.toList();

/// Skor watak versi Jawa 1..5 untuk dimensi kepribadian dewasa
/// (E=Ekstraversi, A=Keramahan, C=Kedisiplinan, S=Stabilitas emosi, O=Keterbukaan).
Map<String, double> traitJawa(Weton w) {
  final m = {'E': 3.0, 'A': 3.0, 'C': 3.0, 'S': 3.0, 'O': 3.0};
  void add(Map<String, double> x) => x.forEach((k, v) => m[k] = m[k]! + v);
  const hari = <String, Map<String, double>>{
    'Minggu': {'E': 1, 'C': 0.5, 'A': -0.5},
    'Senin': {'S': 0.5, 'A': 1, 'E': -0.5},
    'Selasa': {'E': 1, 'S': -1, 'C': 0.5},
    'Rabu': {'E': 1, 'O': 1, 'C': -0.5},
    'Kamis': {'S': 1, 'C': 1, 'O': 0.5},
    'Jumat': {'A': 1, 'O': 1, 'S': -0.5},
    'Sabtu': {'C': 1, 'E': -1, 'S': 0.5},
  };
  const pas = <String, Map<String, double>>{
    'Legi': {'A': 1, 'E': 0.5, 'C': -0.5},
    'Pahing': {'C': 1, 'S': -0.5, 'A': -0.5},
    'Pon': {'E': 0.5, 'S': 0.5, 'O': -0.5},
    'Wage': {'C': 1, 'E': -1, 'S': -0.5},
    'Kliwon': {'O': 1, 'E': 1, 'C': -0.5},
  };
  add(hari[w.hari]!);
  add(pas[w.pasaran]!);
  return m.map((k, v) => MapEntry(k, v.clamp(1.0, 5.0)));
}

/// Skor watak versi Jawa 1..5 untuk dimensi sosial-emosi anak.
Map<String, double> traitJawaAnak(Weton w) {
  final t = traitJawa(w);
  double avg(double a, double b) => (a + b) / 2;
  final mandiri = {'Minggu': 1.0, 'Sabtu': 0.5, 'Selasa': 0.5}[w.hari] ?? 0.0;
  final mandiriP = {'Pahing': 0.5, 'Wage': 0.5, 'Legi': -0.5}[w.pasaran] ?? 0.0;
  return {
    'Mandiri': (3.0 + mandiri + mandiriP).clamp(1.0, 5.0),
    'Sosial': avg(t['E']!, t['A']!),
    'Emosi': t['S']!,
    'Tekun': t['C']!,
  };
}

String level5(double v) => v < 2.6 ? 'Rendah' : (v > 3.4 ? 'Tinggi' : 'Sedang');

const disclaimerWeton =
    'Weton dan primbon adalah warisan budaya Jawa (ilmu titen/pengamatan turun-temurun). '
    'Tafsir ini ditampilkan untuk pelestarian budaya dan hiburan, tidak berdasar penelitian ilmiah, '
    'dan tidak boleh dipakai untuk menilai atau memutuskan nasib seseorang.';

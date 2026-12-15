// Bank soal statis. Untuk soal pilihan ganda, OPSI PERTAMA adalah jawaban benar
// (urutan diacak otomatis saat tes dibuat).

class BankItem {
  final String stem;
  final List<String> options;
  const BankItem(this.stem, this.options);
}

// ===================== DEWASA =====================

const sinonimDewasa = <BankItem>[
  BankItem('KONKLUSI', ['Kesimpulan', 'Pendahuluan', 'Pertanyaan', 'Hipotesis', 'Pembahasan']),
  BankItem('EFISIEN', ['Tepat guna', 'Boros', 'Lambat', 'Rumit', 'Mahal']),
  BankItem('ABSURD', ['Tidak masuk akal', 'Masuk akal', 'Nyata', 'Jelas', 'Wajar']),
  BankItem('KENDALA', ['Hambatan', 'Kemudahan', 'Peluang', 'Tujuan', 'Sarana']),
  BankItem('PREDIKSI', ['Perkiraan', 'Kenyataan', 'Keputusan', 'Kesimpulan', 'Ingatan']),
  BankItem('RELEVAN', ['Bersangkutan', 'Bertentangan', 'Usang', 'Asing', 'Terpisah']),
  BankItem('AMBIGU', ['Bermakna ganda', 'Jelas', 'Tunggal', 'Tegas', 'Pasti']),
  BankItem('INSENTIF', ['Imbalan tambahan', 'Potongan gaji', 'Denda', 'Pajak', 'Pinjaman']),
  BankItem('MUTAKHIR', ['Terbaru', 'Kuno', 'Lama', 'Usang', 'Biasa']),
  BankItem('KOMPETEN', ['Cakap', 'Ragu-ragu', 'Malas', 'Pemula', 'Lemah']),
  BankItem('EVALUASI', ['Penilaian', 'Perencanaan', 'Pelaksanaan', 'Pembukaan', 'Pengumpulan']),
  BankItem('INISIATIF', ['Prakarsa', 'Perintah', 'Larangan', 'Akhir', 'Hasil']),
  BankItem('KONTINU', ['Berkesinambungan', 'Terputus', 'Sesekali', 'Sebentar', 'Berhenti']),
  BankItem('VALID', ['Sahih', 'Palsu', 'Keliru', 'Lemah', 'Cacat']),
  BankItem('AFIRMASI', ['Penegasan', 'Penolakan', 'Keraguan', 'Pertanyaan', 'Sanggahan']),
  BankItem('RASIONAL', ['Masuk akal', 'Emosional', 'Mustahil', 'Khayal', 'Gaib']),
];

const antonimDewasa = <BankItem>[
  BankItem('OPTIMIS', ['Pesimis', 'Yakin', 'Semangat', 'Gembira', 'Percaya']),
  BankItem('STATIS', ['Dinamis', 'Diam', 'Tetap', 'Kaku', 'Stabil']),
  BankItem('MAYORITAS', ['Minoritas', 'Sebagian besar', 'Umum', 'Banyak', 'Mutlak']),
  BankItem('KONKRET', ['Abstrak', 'Nyata', 'Padat', 'Jelas', 'Berwujud']),
  BankItem('EKSPOR', ['Impor', 'Kirim', 'Jual', 'Produksi', 'Dagang']),
  BankItem('SUKARELA', ['Terpaksa', 'Ikhlas', 'Rela', 'Senang', 'Bebas']),
  BankItem('VERTIKAL', ['Horizontal', 'Tegak', 'Lurus', 'Tinggi', 'Curam']),
  BankItem('DEFISIT', ['Surplus', 'Rugi', 'Kurang', 'Utang', 'Minus']),
  BankItem('PERMANEN', ['Sementara', 'Tetap', 'Abadi', 'Kekal', 'Lama']),
  BankItem('HETEROGEN', ['Homogen', 'Beragam', 'Campuran', 'Majemuk', 'Aneka']),
  BankItem('PROGRESIF', ['Kolot', 'Maju', 'Modern', 'Cepat', 'Aktif']),
  BankItem('MAKRO', ['Mikro', 'Besar', 'Luas', 'Global', 'Umum']),
  BankItem('IMPLISIT', ['Eksplisit', 'Tersirat', 'Samar', 'Tersembunyi', 'Kabur']),
  BankItem('APATIS', ['Peduli', 'Acuh', 'Cuek', 'Masa bodoh', 'Diam']),
  BankItem('RIGID', ['Fleksibel', 'Kaku', 'Keras', 'Tegas', 'Ketat']),
];

const analogiDewasa = <BankItem>[
  BankItem('DOKTER : PASIEN = GURU : ...', ['Murid', 'Sekolah', 'Buku', 'Kelas', 'Pelajaran']),
  BankItem('PANAS : API = DINGIN : ...', ['Es', 'Matahari', 'Kayu', 'Batu', 'Lampu']),
  BankItem('KAKI : SEPATU = TANGAN : ...', ['Sarung tangan', 'Jari', 'Lengan', 'Kuku', 'Siku']),
  BankItem('PENULIS : PENA = PELUKIS : ...', ['Kuas', 'Galeri', 'Pameran', 'Museum', 'Bingkai']),
  BankItem('AIR : HAUS = MAKANAN : ...', ['Lapar', 'Kenyang', 'Minum', 'Piring', 'Dapur']),
  BankItem('MOBIL : BENSIN = MANUSIA : ...', ['Makanan', 'Rumah', 'Pakaian', 'Uang', 'Kerja']),
  BankItem('BUKU : PERPUSTAKAAN = UANG : ...', ['Bank', 'Pasar', 'Toko', 'Gaji', 'Belanja']),
  BankItem('PADI : PETANI = IKAN : ...', ['Nelayan', 'Laut', 'Kolam', 'Jala', 'Pedagang']),
  BankItem('KEPOMPONG : KUPU-KUPU = BERUDU : ...', ['Katak', 'Ikan', 'Kadal', 'Ular', 'Cacing']),
  BankItem('MATAHARI : SIANG = BULAN : ...', ['Malam', 'Bintang', 'Langit', 'Purnama', 'Awan']),
  BankItem('MELATI : BUNGA = MERPATI : ...', ['Burung', 'Sayap', 'Terbang', 'Sangkar', 'Bulu']),
  BankItem('TERMOMETER : SUHU = BAROMETER : ...', ['Tekanan udara', 'Kecepatan', 'Berat', 'Panjang', 'Kelembapan']),
  BankItem('RODA : SEPEDA = SAYAP : ...', ['Pesawat', 'Langit', 'Bandara', 'Pilot', 'Awan']),
  BankItem('LAPAR : MAKAN = LELAH : ...', ['Istirahat', 'Bekerja', 'Berlari', 'Lapar', 'Sakit']),
  BankItem('SEMEN : BANGUNAN = BENANG : ...', ['Kain', 'Jarum', 'Penjahit', 'Gunting', 'Mesin']),
];

const logikaDewasa = <BankItem>[
  BankItem('Semua karyawan wajib mengikuti apel pagi. Budi adalah karyawan.',
      ['Budi wajib mengikuti apel pagi', 'Budi tidak wajib mengikuti apel pagi', 'Budi kadang-kadang ikut apel pagi', 'Budi bukan karyawan tetap', 'Tidak dapat disimpulkan']),
  BankItem('Jika hujan turun, jalan menjadi basah. Hari ini jalan tidak basah.',
      ['Hari ini tidak hujan', 'Hari ini hujan', 'Hari ini mendung', 'Jalan selalu kering', 'Tidak dapat disimpulkan']),
  BankItem('Jika hujan turun, jalan menjadi basah. Hari ini jalan basah.',
      ['Belum tentu hujan turun', 'Pasti hujan turun', 'Pasti tidak hujan', 'Jalan selalu basah', 'Hujan turun kemarin']),
  BankItem('Semua peserta lulus tes tulis. Sebagian peserta lulus wawancara.',
      ['Sebagian peserta lulus tes tulis dan wawancara', 'Semua peserta lulus wawancara', 'Tidak ada peserta yang lulus wawancara', 'Sebagian peserta tidak lulus tes tulis', 'Semua peserta gagal']),
  BankItem('Tidak ada ikan yang hidup di darat. Lele adalah ikan.',
      ['Lele tidak hidup di darat', 'Lele hidup di darat', 'Sebagian lele hidup di darat', 'Lele bukan ikan', 'Tidak dapat disimpulkan']),
  BankItem('Andi lebih tinggi dari Budi. Budi lebih tinggi dari Cici.',
      ['Andi lebih tinggi dari Cici', 'Cici lebih tinggi dari Andi', 'Budi paling tinggi', 'Cici sama tinggi dengan Andi', 'Tidak dapat disimpulkan']),
  BankItem('Dina datang sebelum Eko. Fani datang setelah Eko. Siapa yang datang paling akhir?',
      ['Fani', 'Dina', 'Eko', 'Dina dan Eko', 'Tidak dapat ditentukan']),
  BankItem('Jika rajin belajar, maka seseorang lulus ujian. Rani tidak lulus ujian.',
      ['Rani tidak rajin belajar', 'Rani rajin belajar', 'Rani lulus ujian', 'Rani akan lulus tahun depan', 'Ujiannya terlalu sulit']),
  BankItem('Semua A adalah B. Semua B adalah C.',
      ['Semua A adalah C', 'Semua C adalah A', 'Sebagian A bukan C', 'Tidak ada A yang C', 'Semua C adalah B']),
  BankItem('Sebagian pegawai memakai kacamata. Semua orang yang memakai kacamata gemar membaca.',
      ['Sebagian pegawai gemar membaca', 'Semua pegawai gemar membaca', 'Semua pegawai memakai kacamata', 'Tidak ada pegawai yang gemar membaca', 'Semua yang gemar membaca adalah pegawai']),
  BankItem('Buku X lebih mahal dari buku Y. Buku Z lebih murah dari buku Y. Buku mana yang paling murah?',
      ['Buku Z', 'Buku X', 'Buku Y', 'Buku X dan Y', 'Tidak dapat ditentukan']),
  BankItem('Lima orang duduk berjajar. D paling kiri dan E paling kanan. A tepat di kiri B, dan C tepat di kanan B. Siapa yang duduk di tengah?',
      ['B', 'A', 'C', 'D', 'E']),
  BankItem('Jika toko buka, lampu menyala. Jika lampu menyala, ada penjaga di toko. Hari ini toko buka.',
      ['Ada penjaga di toko', 'Tidak ada penjaga di toko', 'Lampu tidak menyala', 'Toko tutup lebih awal', 'Tidak dapat disimpulkan']),
  BankItem('Pernyataan "Semua siswa memakai seragam" ternyata SALAH.',
      ['Ada siswa yang tidak memakai seragam', 'Semua siswa tidak memakai seragam', 'Tidak ada siswa yang memakai seragam', 'Semua siswa memakai seragam', 'Sebagian siswa adalah guru']),
  BankItem('Setiap hari Senin, Pak Ali rapat di kantor pusat. Hari ini Pak Ali tidak rapat di kantor pusat.',
      ['Hari ini bukan hari Senin', 'Hari ini hari Senin', 'Pak Ali sedang sakit', 'Kantor pusat libur', 'Pak Ali pindah kantor']),
  BankItem('Semua dokter adalah sarjana. Sebagian sarjana bekerja di bank.',
      ['Belum tentu ada dokter yang bekerja di bank', 'Semua dokter bekerja di bank', 'Sebagian dokter pasti bekerja di bank', 'Tidak ada dokter yang bekerja di bank', 'Semua pegawai bank adalah dokter']),
  BankItem('P = 3 × 4 + 2 dan Q = 2 × 7. Maka ...',
      ['P = Q', 'P > Q', 'P < Q', 'P = 2Q', 'Tidak dapat ditentukan']),
  BankItem('Rudi lebih tua dari Sari. Tono lebih muda dari Sari. Wati lebih tua dari Rudi. Siapa yang paling muda?',
      ['Tono', 'Sari', 'Rudi', 'Wati', 'Tidak dapat ditentukan']),
];

// ===================== ANAK =====================

const lawanKataAnak = <List<String>>[
  ['Besar', 'Kecil'], ['Panas', 'Dingin'], ['Tinggi', 'Rendah'], ['Siang', 'Malam'],
  ['Rajin', 'Malas'], ['Gelap', 'Terang'], ['Senang', 'Sedih'], ['Cepat', 'Lambat'],
  ['Berat', 'Ringan'], ['Kaya', 'Miskin'], ['Maju', 'Mundur'], ['Basah', 'Kering'],
  ['Atas', 'Bawah'], ['Buka', 'Tutup'],
];

const persamaanAnak = <List<String>>[
  ['Pandai', 'Pintar'], ['Gembira', 'Bahagia'], ['Murka', 'Marah'], ['Hening', 'Sunyi'],
  ['Lekas', 'Cepat'], ['Elok', 'Indah'], ['Bohong', 'Dusta'], ['Sahabat', 'Teman'],
  ['Ayah', 'Bapak'], ['Benar', 'Betul'], ['Sulit', 'Sukar'], ['Mulai', 'Awal'],
];

const analogiAnak = <BankItem>[
  BankItem('Burung : terbang = Ikan : ...', ['Berenang', 'Berjalan', 'Terbang', 'Melompat']),
  BankItem('Mata : melihat = Telinga : ...', ['Mendengar', 'Mencium', 'Berbicara', 'Memegang']),
  BankItem('Ayam : telur = Sapi : ...', ['Susu', 'Bulu', 'Rumput', 'Kandang']),
  BankItem('Pensil : menulis = Gunting : ...', ['Memotong', 'Menggambar', 'Menghapus', 'Melipat']),
  BankItem('Hujan : payung = Terik matahari : ...', ['Topi', 'Sepatu', 'Jas hujan', 'Selimut']),
  BankItem('Dokter : rumah sakit = Guru : ...', ['Sekolah', 'Pasar', 'Kantor polisi', 'Bengkel']),
  BankItem('Air : minum = Nasi : ...', ['Makan', 'Mandi', 'Tidur', 'Bermain']),
  BankItem('Kucing : mengeong = Anjing : ...', ['Menggonggong', 'Berkokok', 'Melenguh', 'Mengembik']),
  BankItem('Siang : matahari = Malam : ...', ['Bulan', 'Awan', 'Pelangi', 'Hujan']),
  BankItem('Sepatu : kaki = Topi : ...', ['Kepala', 'Tangan', 'Leher', 'Perut']),
  BankItem('Roti : tukang roti = Rumah : ...', ['Tukang bangunan', 'Tukang cukur', 'Petani', 'Nelayan']),
];

/// [anggota kelompok], kata yang berbeda
const kategoriAnak = <List<String>>[
  ['Apel', 'Jeruk', 'Mangga', 'Pisang', 'Wortel'],
  ['Kucing', 'Anjing', 'Kelinci', 'Sapi', 'Mawar'],
  ['Merah', 'Biru', 'Kuning', 'Hijau', 'Meja'],
  ['Mobil', 'Motor', 'Bus', 'Sepeda', 'Lemari'],
  ['Senin', 'Selasa', 'Rabu', 'Kamis', 'Januari'],
  ['Piring', 'Sendok', 'Gelas', 'Garpu', 'Sepatu'],
  ['Mata', 'Hidung', 'Telinga', 'Mulut', 'Pensil'],
  ['Elang', 'Merpati', 'Pipit', 'Kakatua', 'Kambing'],
  ['Gitar', 'Piano', 'Seruling', 'Drum', 'Payung'],
  ['Dokter', 'Guru', 'Polisi', 'Petani', 'Gunung'],
];

const pasanganMiripAnak = <List<String>>[
  ['🍎', '🍏'], ['🐶', '🐺'], ['⭐', '🌟'], ['🔴', '🟠'], ['😀', '😃'], ['🚗', '🚙'],
  ['🌕', '🌖'], ['🐟', '🐠'], ['⚽', '🏀'], ['🌷', '🌹'], ['🐥', '🐤'], ['🍊', '🍋'],
  ['🌲', '🌳'], ['👟', '👞'], ['🕐', '🕑'], ['📕', '📗'], ['🟦', '🟪'], ['😊', '🙂'],
];

const emojiPola = <String>[
  '🍎', '🍌', '🍇', '🍓', '🐶', '🐱', '🐰', '🐻', '⭐', '🌙', '🚗', '🚲', '🚀', '🔴', '🔵', '🟢', '🟡', '🎈'
];

const emojiIngatan = <String>[
  '🍎', '🍌', '🍇', '🍓', '🍉', '🥕', '🐶', '🐱', '🐰', '🐻', '🐸', '🐟',
  '⚽', '🎈', '🎁', '📚', '✏️', '⏰', '🚗', '🚲', '✈️', '⭐', '🌙', '🌈',
];

// ===================== SKALA (LIKERT) =====================

class ScaleItem {
  final String text;
  final String dim;
  final bool reverse;
  const ScaleItem(this.text, this.dim, [this.reverse = false]);
}

/// Kepribadian Big Five (disusun mengikuti model IPIP domain publik) + skala kejujuran (L).
const bigFiveItems = <ScaleItem>[
  ScaleItem('Saya mudah memulai percakapan dengan orang yang baru dikenal.', 'E'),
  ScaleItem('Saya peduli terhadap perasaan orang lain.', 'A'),
  ScaleItem('Saya menyelesaikan tugas tepat waktu.', 'C'),
  ScaleItem('Saya tetap tenang ketika bekerja di bawah tekanan.', 'S'),
  ScaleItem('Saya senang mempelajari hal-hal baru.', 'O'),
  ScaleItem('Saya merasa nyaman menjadi pusat perhatian.', 'E'),
  ScaleItem('Saya mudah memaafkan kesalahan orang lain.', 'A'),
  ScaleItem('Saya menyusun rencana sebelum mulai bekerja.', 'C'),
  ScaleItem('Saya mudah merasa cemas.', 'S', true),
  ScaleItem('Saya memiliki banyak ide kreatif.', 'O'),
  ScaleItem('Saya cenderung diam di lingkungan yang baru.', 'E', true),
  ScaleItem('Saya sering curiga terhadap niat orang lain.', 'A', true),
  ScaleItem('Saya sering menunda-nunda pekerjaan.', 'C', true),
  ScaleItem('Suasana hati saya mudah berubah-ubah.', 'S', true),
  ScaleItem('Saya lebih suka cara lama yang sudah biasa dilakukan.', 'O', true),
  ScaleItem('Saya tidak pernah berbohong sedikit pun seumur hidup saya.', 'L'),
  ScaleItem('Saya banyak bicara ketika berkumpul dengan teman.', 'E'),
  ScaleItem('Saya senang membantu rekan yang sedang kesulitan.', 'A'),
  ScaleItem('Saya memperhatikan detail dalam pekerjaan.', 'C'),
  ScaleItem('Saya jarang merasa sedih tanpa alasan yang jelas.', 'S'),
  ScaleItem('Saya tertarik pada seni dan budaya.', 'O'),
  ScaleItem('Saya lebih suka bekerja sendiri daripada di tengah keramaian.', 'E', true),
  ScaleItem('Kadang saya meremehkan pendapat orang lain.', 'A', true),
  ScaleItem('Barang-barang saya sering berantakan.', 'C', true),
  ScaleItem('Saya mudah tersinggung.', 'S', true),
  ScaleItem('Saya kurang tertarik membahas gagasan yang abstrak.', 'O', true),
  ScaleItem('Saya selalu menyukai setiap orang yang saya temui.', 'L'),
  ScaleItem('Saya bersemangat ketika bertemu banyak orang.', 'E'),
  ScaleItem('Saya berusaha menghindari pertengkaran.', 'A'),
  ScaleItem('Saya selalu menepati janji.', 'C'),
  ScaleItem('Saya dapat mengendalikan emosi ketika marah.', 'S'),
  ScaleItem('Saya suka mencoba cara baru dalam bekerja.', 'O'),
  ScaleItem('Saya tidak pernah sekalipun terlambat dalam hal apa pun.', 'L'),
];

/// Minat kerja (model RIASEC Holland).
const riasecItems = <ScaleItem>[
  ScaleItem('Memperbaiki mesin atau peralatan', 'R'),
  ScaleItem('Melakukan percobaan atau penelitian', 'I'),
  ScaleItem('Menggambar, mendesain, atau membuat konten', 'A'),
  ScaleItem('Mengajar atau melatih orang lain', 'S'),
  ScaleItem('Memimpin sebuah tim atau kelompok', 'E'),
  ScaleItem('Mengelola data dan arsip dengan rapi', 'C'),
  ScaleItem('Bekerja di luar ruangan menggunakan alat', 'R'),
  ScaleItem('Memecahkan soal matematika atau ilmiah', 'I'),
  ScaleItem('Menulis cerita, artikel, atau naskah', 'A'),
  ScaleItem('Membantu orang menyelesaikan masalahnya', 'S'),
  ScaleItem('Menjual produk atau meyakinkan orang', 'E'),
  ScaleItem('Membuat laporan keuangan atau pembukuan', 'C'),
  ScaleItem('Merakit atau membangun sesuatu', 'R'),
  ScaleItem('Menganalisis data untuk menemukan penyebab masalah', 'I'),
  ScaleItem('Bermain musik atau tampil di depan umum', 'A'),
  ScaleItem('Merawat orang yang sakit atau membutuhkan', 'S'),
  ScaleItem('Memulai dan mengelola usaha sendiri', 'E'),
  ScaleItem('Bekerja mengikuti prosedur yang jelas dan teratur', 'C'),
];

/// Gaya belajar anak (V = visual, A = auditori, K = kinestetik).
const vakItems = <ScaleItem>[
  ScaleItem('Aku lebih mudah paham kalau melihat gambar atau video.', 'V'),
  ScaleItem('Aku lebih mudah paham kalau mendengar penjelasan guru.', 'A'),
  ScaleItem('Aku lebih mudah paham kalau langsung mencoba sendiri.', 'K'),
  ScaleItem('Aku suka mencoret-coret atau menggambar saat belajar.', 'V'),
  ScaleItem('Aku suka belajar sambil membaca dengan suara keras.', 'A'),
  ScaleItem('Aku sulit duduk diam dalam waktu lama.', 'K'),
  ScaleItem('Aku lebih ingat wajah orang daripada namanya.', 'V'),
  ScaleItem('Aku mudah hafal lagu atau nada.', 'A'),
  ScaleItem('Aku suka membuat prakarya dengan tangan.', 'K'),
  ScaleItem('Aku suka buku yang banyak gambarnya.', 'V'),
  ScaleItem('Aku senang bercerita dan mengobrol.', 'A'),
  ScaleItem('Aku suka belajar sambil bergerak.', 'K'),
];

/// Kecerdasan majemuk (Gardner).
const miItems = <ScaleItem>[
  ScaleItem('Aku suka membaca buku cerita.', 'Linguistik'),
  ScaleItem('Aku suka berhitung dan teka-teki angka.', 'Logis-Matematis'),
  ScaleItem('Aku suka menggambar dan mewarnai.', 'Visual-Spasial'),
  ScaleItem('Aku suka olahraga dan bergerak.', 'Kinestetik'),
  ScaleItem('Aku suka bernyanyi atau bermain alat musik.', 'Musikal'),
  ScaleItem('Aku senang bermain bersama teman-teman.', 'Interpersonal'),
  ScaleItem('Aku tahu apa yang aku rasakan dan inginkan.', 'Intrapersonal'),
  ScaleItem('Aku suka hewan dan tumbuhan.', 'Naturalis'),
  ScaleItem('Aku senang menulis atau bercerita.', 'Linguistik'),
  ScaleItem('Aku sering bertanya "kenapa" dan "bagaimana".', 'Logis-Matematis'),
  ScaleItem('Aku mudah menyusun puzzle, lego, atau membaca peta.', 'Visual-Spasial'),
  ScaleItem('Aku pandai menirukan gerakan atau menari.', 'Kinestetik'),
  ScaleItem('Aku cepat hafal irama lagu.', 'Musikal'),
  ScaleItem('Teman-teman sering minta bantuanku.', 'Interpersonal'),
  ScaleItem('Aku senang punya waktu sendiri untuk berpikir.', 'Intrapersonal'),
  ScaleItem('Aku senang bermain di alam terbuka.', 'Naturalis'),
];

/// Sosial-emosi anak.
const sosialItems = <ScaleItem>[
  ScaleItem('Aku bisa menyiapkan perlengkapan sekolah sendiri.', 'Mandiri'),
  ScaleItem('Aku mudah berteman dengan anak baru.', 'Sosial'),
  ScaleItem('Aku tetap tenang walau kalah dalam permainan.', 'Emosi'),
  ScaleItem('Aku menyelesaikan tugas sampai selesai.', 'Tekun'),
  ScaleItem('Aku mengerjakan PR tanpa harus disuruh.', 'Mandiri'),
  ScaleItem('Aku mau berbagi mainan atau bekal dengan teman.', 'Sosial'),
  ScaleItem('Aku cepat marah kalau keinginanku tidak dituruti.', 'Emosi', true),
  ScaleItem('Aku cepat bosan dan berhenti kalau tugasnya sulit.', 'Tekun', true),
  ScaleItem('Aku sering minta dibantu walau sebenarnya bisa sendiri.', 'Mandiri', true),
  ScaleItem('Aku lebih suka bermain sendiri daripada bersama teman.', 'Sosial', true),
  ScaleItem('Kalau sedih, aku mau bercerita kepada orang tua atau guru.', 'Emosi'),
  ScaleItem('Aku tetap mencoba lagi walaupun pernah gagal.', 'Tekun'),
];

const skalaSetuju = ['Sangat tidak sesuai', 'Tidak sesuai', 'Netral', 'Sesuai', 'Sangat sesuai'];
const skalaSuka = ['Sangat tidak suka', 'Tidak suka', 'Biasa saja', 'Suka', 'Sangat suka'];
const skalaAnak = ['🙁 Tidak', '😐 Kadang-kadang', '🙂 Ya'];

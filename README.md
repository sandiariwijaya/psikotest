# Psikotest & Weton Jawa (Flutter, Android)

Aplikasi psikotes untuk HP & tablet:
- **Modul Anak (masa sekolah, 6–18 th):** pengamatan, bahasa, berhitung, pola gambar, daya ingat,
  konsentrasi (Kraepelin mini), gaya belajar (VAK), kecerdasan majemuk, sosial-emosi.
- **Modul Dewasa (pencari kerja):** verbal, numerik, penalaran logis, figural, ketelitian,
  Kraepelin/Pauli, kepribadian (Big Five + skala kejujuran), minat kerja (RIASEC).
- **Hasil:** estimasi IQ, aspek kemampuan, sikap kerja (Panker/Tianker/Janker/Hanker),
  kepribadian/bakat, saran, **Weton Jawa + hasil versi Jawa**, dan **VS** (psikologi vs weton).
- **Fitur lain:** Latihan Hitungan (+ − × :), mode latihan psikotes, banyak peserta, riwayat,
  PDF & JPG bagikan/cetak, rumus penilaian di Panduan, kalkulator weton & kecocokan, PIN pengawas, sembunyikan hasil dari peserta,
  pengaturan warna/tema gelap/layout HP-Tablet/ukuran huruf/sudut kartu, Kraepelin bisa diatur.

## Build APK lewat GitHub
1. Unggah isi zip ini ke repo GitHub (folder `lib`, `assets`, `.github`, `pubspec.yaml`, dst. di root repo).
2. Push ke branch `main` → tab **Actions** → workflow *Build APK Psikotest* berjalan otomatis
   (atau klik *Run workflow*).
3. Unduh APK dari bagian **Artifacts** (`psikotest-apk`).

Folder `android/` dibuat otomatis oleh workflow (Flutter 3.27.4), ikon dibuat dari `assets/icon/`.

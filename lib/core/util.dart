import 'dart:math';

import 'package:flutter/material.dart';

/// Warna dengan transparansi (aman untuk semua versi Flutter).
Color fade(Color c, double o) => c.withAlpha((o.clamp(0.0, 1.0) * 255).round());

const bulanSingkat = ['Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun', 'Jul', 'Agt', 'Sep', 'Okt', 'Nov', 'Des'];
const bulanPanjang = [
  'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
  'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember'
];

String two(int v) => v.toString().padLeft(2, '0');
String tgl(DateTime d) => '${d.day} ${bulanSingkat[d.month - 1]} ${d.year}';
String tglPanjang(DateTime d) => '${d.day} ${bulanPanjang[d.month - 1]} ${d.year}';
String tglJam(DateTime d) => '${tgl(d)} ${two(d.hour)}:${two(d.minute)}';

String ribuan(int v) {
  final s = v.abs().toString();
  final b = StringBuffer();
  for (int i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) b.write('.');
    b.write(s[i]);
  }
  return (v < 0 ? '-' : '') + b.toString();
}

String fmtNum(num v) {
  if (v == v.roundToDouble()) return ribuan(v.round());
  var s = v.toStringAsFixed(2);
  s = s.replaceAll(RegExp(r'0+$'), '');
  if (s.endsWith('.')) s = s.substring(0, s.length - 1);
  return s.replaceAll('.', ',');
}

String rupiah(num v) => 'Rp ${ribuan(v.round())}';

String durasi(int sec) {
  if (sec <= 0) return 'tanpa batas waktu';
  if (sec < 60) return '$sec detik';
  final m = sec ~/ 60, s = sec % 60;
  return s == 0 ? '$m menit' : '$m menit $s detik';
}

String timerText(int sec) => '${two(max(0, sec) ~/ 60)}:${two(max(0, sec) % 60)}';

T pick<T>(Random r, List<T> l) => l[r.nextInt(l.length)];

List<T> sample<T>(Random r, List<T> l, int n) {
  final c = List<T>.of(l)..shuffle(r);
  return c.take(min(n, c.length)).toList();
}

int ageOn(DateTime birth, DateTime now) {
  int a = now.year - birth.year;
  if (now.month < birth.month || (now.month == birth.month && now.day < birth.day)) a--;
  return a < 0 ? 0 : a;
}

/// Mode tata letak: 'auto' | 'hp' | 'tablet'
bool isTabletLayout(BuildContext c, String mode) {
  if (mode == 'tablet') return true;
  if (mode == 'hp') return false;
  return MediaQuery.sizeOf(c).shortestSide >= 600;
}

const seedPalette = <int>[
  0xFF7E57C2, 0xFF1E88E5, 0xFF00897B, 0xFF43A047, 0xFFF4511E,
  0xFFE91E63, 0xFFFFB300, 0xFF3949AB, 0xFF6D4C41, 0xFF546E7A,
];
const seedNames = <String>[
  'Ungu', 'Biru', 'Toska', 'Hijau', 'Oranye', 'Pink', 'Kuning', 'Indigo', 'Cokelat', 'Abu-abu'
];

const rainbow = <Color>[
  Color(0xFFEF5350), Color(0xFFFF7043), Color(0xFFFFA726), Color(0xFF66BB6A), Color(0xFF26A69A),
  Color(0xFF42A5F5), Color(0xFF5C6BC0), Color(0xFFAB47BC), Color(0xFFEC407A),
];

const pembuatApp = 'Pembuat : Warung Aplikasi Madiun - 081330209797';

String newId() => DateTime.now().microsecondsSinceEpoch.toString();

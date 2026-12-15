import 'package:flutter_test/flutter_test.dart';
import 'package:psikotest/core/weton.dart';

void main() {
  test('Weton 17 Agustus 1945 = Jumat Legi', () {
    final w = hitungWeton(DateTime(1945, 8, 17));
    expect(w.nama, 'Jumat Legi');
    expect(w.neptu, 11);
  });
  test('Weton 1 Januari 1900 = Senin Pahing', () {
    expect(hitungWeton(DateTime(1900, 1, 1)).nama, 'Senin Pahing');
  });
}

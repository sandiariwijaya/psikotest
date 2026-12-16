import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/app_state.dart';
import '../core/models.dart';
import '../core/util.dart';
import 'widgets.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final st = AppScope.of(context);
    final s = st.settings;
    final tablet = isTabletLayout(context, s.layout);
    void upd(void Function(AppSettings x) f) {
      final c = s.copy();
      f(c);
      st.saveSettings(c);
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Pengaturan')),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        ContentBox(
          max: tablet ? 900 : 640,
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            GradHeader(
              child: const Row(children: [
                Text('🎨', style: TextStyle(fontSize: 34)),
                SizedBox(width: 12),
                Expanded(child: Text('Pratinjau tampilan.\nPerubahan langsung diterapkan.', style: TextStyle(fontWeight: FontWeight.w700))),
              ]),
            ),
            const SectionTitle('Tampilan', icon: '🖌️'),
            SoftCard(
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                const Text('Tema', style: TextStyle(fontWeight: FontWeight.w700)),
                const SizedBox(height: 8),
                SegmentedButton<int>(
                  segments: const [
                    ButtonSegment(value: 0, label: Text('Sistem'), icon: Icon(Icons.brightness_auto)),
                    ButtonSegment(value: 1, label: Text('Terang'), icon: Icon(Icons.light_mode)),
                    ButtonSegment(value: 2, label: Text('Gelap'), icon: Icon(Icons.dark_mode)),
                  ],
                  selected: {s.themeMode},
                  onSelectionChanged: (v) => upd((x) => x.themeMode = v.first),
                ),
                const SizedBox(height: 16),
                const Text('Warna utama', style: TextStyle(fontWeight: FontWeight.w700)),
                const SizedBox(height: 10),
                Wrap(spacing: 10, runSpacing: 10, children: [
                  for (int i = 0; i < seedPalette.length; i++)
                    Tooltip(
                      message: seedNames[i],
                      child: InkWell(
                        customBorder: const CircleBorder(),
                        onTap: () => upd((x) => x.seed = seedPalette[i]),
                        child: CircleAvatar(
                          radius: 22,
                          backgroundColor: Color(seedPalette[i]),
                          child: s.seed == seedPalette[i] ? const Icon(Icons.check, color: Colors.white) : null,
                        ),
                      ),
                    ),
                ]),
                const SizedBox(height: 8),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Mode warna-warni (gradasi pelangi)'),
                  value: s.colorful,
                  onChanged: (v) => upd((x) => x.colorful = v),
                ),
                const SizedBox(height: 4),
                const Text('Tata letak', style: TextStyle(fontWeight: FontWeight.w700)),
                const SizedBox(height: 8),
                SegmentedButton<String>(
                  segments: const [
                    ButtonSegment(value: 'auto', label: Text('Otomatis'), icon: Icon(Icons.auto_awesome)),
                    ButtonSegment(value: 'hp', label: Text('HP'), icon: Icon(Icons.smartphone)),
                    ButtonSegment(value: 'tablet', label: Text('Tablet'), icon: Icon(Icons.tablet_android)),
                  ],
                  selected: {s.layout},
                  onSelectionChanged: (v) => upd((x) => x.layout = v.first),
                ),
                const SizedBox(height: 16),
                Text('Ukuran huruf: ${(s.fontScale * 100).round()}%', style: const TextStyle(fontWeight: FontWeight.w700)),
                Slider(
                  value: s.fontScale,
                  min: 0.8,
                  max: 1.4,
                  divisions: 12,
                  label: '${(s.fontScale * 100).round()}%',
                  onChanged: (v) => upd((x) => x.fontScale = double.parse(v.toStringAsFixed(2))),
                ),
                Text('Kelengkungan sudut: ${s.radius.round()}', style: const TextStyle(fontWeight: FontWeight.w700)),
                Slider(value: s.radius, min: 0, max: 32, divisions: 16, onChanged: (v) => upd((x) => x.radius = v)),
              ]),
            ),
            const SectionTitle('Pengaturan Tes', icon: '📝'),
            SoftCard(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Batas waktu per subtes'),
                  subtitle: const Text('Standar psikotes memakai batas waktu'),
                  value: s.timerOn,
                  onChanged: (v) => upd((x) => x.timerOn = v),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Otomatis ke soal berikutnya'),
                  value: s.autoNext,
                  onChanged: (v) => upd((x) => x.autoNext = v),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Layar istirahat antar subtes'),
                  value: s.breakBetween,
                  onChanged: (v) => upd((x) => x.breakBetween = v),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Tampilkan pembahasan soal di hasil'),
                  value: s.showReview,
                  onChanged: (v) => upd((x) => x.showReview = v),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Sembunyikan hasil dari peserta'),
                  subtitle: const Text('Setelah tes, peserta hanya melihat "Tes selesai". Hasil dibuka pengawas lewat Riwayat.'),
                  value: s.hideResult,
                  onChanged: (v) => upd((x) => x.hideResult = v),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Getar saat menekan tombol'),
                  value: s.haptic,
                  onChanged: (v) => upd((x) => x.haptic = v),
                ),
                const Divider(),
                Text('Kraepelin (modul dewasa): ${s.kraepelinCols} lajur × ${s.kraepelinSec} detik = ${durasi(s.kraepelinCols * s.kraepelinSec)}',
                    style: const TextStyle(fontWeight: FontWeight.w700)),
                const Text('Standar asli: 50 lajur × 15 detik. Bawaan aplikasi: 20 lajur.', style: TextStyle(fontSize: 12)),
                Slider(
                  value: s.kraepelinCols.toDouble(),
                  min: 4,
                  max: 50,
                  divisions: 46,
                  label: '${s.kraepelinCols} lajur',
                  onChanged: (v) => upd((x) => x.kraepelinCols = v.round()),
                ),
                Slider(
                  value: s.kraepelinSec.toDouble(),
                  min: 10,
                  max: 60,
                  divisions: 10,
                  label: '${s.kraepelinSec} detik',
                  onChanged: (v) => upd((x) => x.kraepelinSec = v.round()),
                ),
              ]),
            ),
            const SectionTitle('Keamanan', icon: '🔒'),
            SoftCard(
              child: Row(children: [
                Expanded(
                  child: Text(s.pin.isEmpty ? 'PIN pengawas belum diatur.\nRiwayat & pengaturan terbuka untuk semua.' : 'PIN pengawas aktif.\nRiwayat, pengaturan & hapus peserta dikunci.'),
                ),
                const SizedBox(width: 8),
                FilledButton.tonal(onPressed: () => _setPin(context, st), child: Text(s.pin.isEmpty ? 'Atur PIN' : 'Ubah/Hapus')),
              ]),
            ),
            const SectionTitle('Data', icon: '🗄️'),
            SoftCard(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              child: Column(children: [
                ListTile(
                  leading: const Icon(Icons.restart_alt),
                  title: const Text('Kembalikan pengaturan bawaan'),
                  onTap: () async {
                    if (await confirm(context, 'Pengaturan bawaan?', 'Semua pengaturan (kecuali PIN) dikembalikan ke bawaan.')) {
                      st.saveSettings(AppSettings(pin: st.settings.pin));
                    }
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.delete_sweep_outlined, color: Colors.orange),
                  title: const Text('Hapus semua riwayat hasil'),
                  onTap: () async {
                    if (await confirm(context, 'Hapus semua riwayat?', 'Seluruh hasil psikotest (${st.results.length}) dihapus permanen.', yes: 'Hapus', danger: true)) {
                      await st.clearResults();
                    }
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.warning_amber_rounded, color: Colors.red),
                  title: const Text('Reset aplikasi', style: TextStyle(color: Colors.red)),
                  subtitle: const Text('Hapus semua peserta, hasil & pengaturan'),
                  onTap: () async {
                    if (await confirm(context, 'Reset aplikasi?', 'SEMUA data akan dihapus dan tidak bisa dikembalikan.', yes: 'Reset', danger: true)) {
                      await st.resetAll();
                      if (context.mounted) Navigator.of(context).popUntil((r) => r.isFirst);
                    }
                  },
                ),
              ]),
            ),
            const SizedBox(height: 20),
            const Center(child: Text('Psikotest & Weton Jawa • versi 1.1.0', style: TextStyle(fontSize: 12))),
            const PembuatFooter(),
          ]),
        ),
      ]),
    );
  }

  Future<void> _setPin(BuildContext context, AppState st) async {
    final c = TextEditingController();
    final res = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('PIN Pengawas'),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          const Text('Isi 4–6 angka. Kosongkan lalu simpan untuk menghapus PIN.'),
          const SizedBox(height: 10),
          TextField(
            controller: c,
            keyboardType: TextInputType.number,
            obscureText: true,
            maxLength: 6,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            decoration: const InputDecoration(hintText: 'PIN baru'),
          ),
        ]),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
          FilledButton(onPressed: () => Navigator.pop(ctx, c.text.trim()), child: const Text('Simpan')),
        ],
      ),
    );
    if (res == null) return;
    if (res.isNotEmpty && res.length < 4) {
      if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('PIN minimal 4 angka')));
      return;
    }
    final x = st.settings.copy()..pin = res;
    await st.saveSettings(x);
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(res.isEmpty ? 'PIN dihapus' : 'PIN disimpan')));
    }
  }
}

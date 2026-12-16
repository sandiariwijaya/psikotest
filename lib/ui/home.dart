import 'package:flutter/material.dart';

import '../core/app_state.dart';
import '../core/models.dart';
import '../core/util.dart';
import '../core/weton.dart';
import '../data/battery.dart';
import 'guide_screen.dart';
import 'history_screen.dart';
import 'latihan_hitung.dart';
import 'participants_screen.dart';
import 'settings_screen.dart';
import 'test_session.dart';
import 'weton_screen.dart';
import 'widgets.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  Future<void> _start(BuildContext context, Participant p, {bool practice = false}) async {
    final age = p.ageYears;
    if (p.module == 'anak' && age < 6) {
      final ok = await confirm(context, 'Usia belum sesuai', 'Modul anak dirancang untuk usia minimal 6 tahun. Tetap mulai?');
      if (!ok) return;
    }
    if (p.module == 'dewasa' && age < 15) {
      if (!context.mounted) return;
      final ok = await confirm(context, 'Usia belum sesuai', 'Peserta berusia $age tahun. Disarankan memakai modul Anak. Tetap mulai modul Dewasa?');
      if (!ok) return;
    }
    if (!context.mounted) return;
    final s = AppScope.read(context).settings;
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => TestSessionScreen(participant: p, settings: s, practice: practice)));
  }

  Future<void> _open(BuildContext context, Widget page, {bool pin = false}) async {
    if (pin && !await checkPin(context)) return;
    if (!context.mounted) return;
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => page));
  }

  @override
  Widget build(BuildContext context) {
    final st = AppScope.of(context);
    final p = st.active!;
    final s = st.settings;
    final tablet = isTabletLayout(context, s.layout);
    final w = hitungWeton(p.birthDate);
    final battery = buildBattery(p.module, p.ageYears, s, seed: 7);
    final totalMin = (battery.fold<int>(0, (a, b) => a + b.estSeconds) / 60).ceil();
    final anak = p.module == 'anak';
    final avatar = anak ? (p.gender == 'P' ? '👧' : '👦') : (p.gender == 'P' ? '👩' : '👨');
    final lastResults = st.results.where((r) => r.participantId == p.id).toList();

    final menus = <_Menu>[
      _Menu('🧮', 'Latihan Hitungan', 'Tambah, kurang, kali, bagi', rainbow[3], () => _open(context, const LatihanHitungScreen())),
      _Menu('📊', 'Riwayat Hasil', '${st.results.length} hasil tersimpan', rainbow[5], () => _open(context, const HistoryScreen(), pin: true)),
      _Menu('👥', 'Peserta', '${st.participants.length} peserta', rainbow[1], () => _open(context, const ParticipantsScreen())),
      _Menu('🗓️', 'Kalkulator Weton', 'Cek weton & neptu', const Color(0xFFB8860B), () => _open(context, const WetonScreen())),
      _Menu('📘', 'Panduan', 'Tentang psikotes & tips', rainbow[6], () => _open(context, const GuideScreen())),
      _Menu('⚙️', 'Pengaturan', 'Warna, layout, tes', rainbow[7], () => _open(context, const SettingsScreen(), pin: true)),
    ];

    return Scaffold(
      body: SafeArea(
        child: ListView(padding: const EdgeInsets.fromLTRB(16, 12, 16, 30), children: [
          ContentBox(
            max: tablet ? 1100 : 640,
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Row(children: [
                ClipRRect(borderRadius: BorderRadius.circular(10), child: Image.asset('assets/icon/icon.png', width: 40, height: 40)),
                const SizedBox(width: 10),
                Expanded(child: Text('Psikotest & Weton Jawa', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900))),
                IconButton(
                  tooltip: 'Ganti peserta',
                  onPressed: () => _open(context, const ParticipantsScreen()),
                  icon: const Icon(Icons.switch_account_rounded),
                ),
              ]),
              const SizedBox(height: 10),
              GradHeader(
                child: Row(children: [
                  CircleAvatar(radius: 32, backgroundColor: Colors.white24, child: Text(avatar, style: const TextStyle(fontSize: 34))),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      const Text('Halo,', style: TextStyle(fontWeight: FontWeight.w600)),
                      Text(p.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
                      const SizedBox(height: 4),
                      Wrap(spacing: 6, runSpacing: 4, children: [
                        _chip('${p.ageYears} th'),
                        _chip(p.genderLabel),
                        _chip('🗓️ ${w.nama}'),
                      ]),
                    ]),
                  ),
                ]),
              ),
              const SizedBox(height: 14),
              SegmentedButton<String>(
                segments: const [
                  ButtonSegment(value: 'anak', label: Text('Anak (Sekolah)'), icon: Text('🎒')),
                  ButtonSegment(value: 'dewasa', label: Text('Dewasa (Kerja)'), icon: Text('💼')),
                ],
                selected: {p.module},
                onSelectionChanged: (v) {
                  p.module = v.first;
                  st.updateParticipant(p);
                },
              ),
              const SizedBox(height: 14),
              SoftCard(
                padding: EdgeInsets.zero,
                child: Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(colors: s.colorful ? const [Color(0xFF00BFA5), Color(0xFF2979FF)] : [Theme.of(context).colorScheme.primary, Theme.of(context).colorScheme.primary]),
                  ),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(anak ? 'Psikotest Anak' : 'Psikotest Kerja',
                        style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w900)),
                    const SizedBox(height: 4),
                    Text('${battery.length} subtes • ± $totalMin menit', style: const TextStyle(color: Colors.white)),
                    const SizedBox(height: 14),
                    Row(children: [
                      Expanded(
                        child: FilledButton.icon(
                          onPressed: () => _start(context, p),
                          icon: const Icon(Icons.play_arrow_rounded),
                          label: const Text('Mulai Psikotest'),
                          style: FilledButton.styleFrom(
                            backgroundColor: Colors.white,
                            foregroundColor: const Color(0xFF1565C0),
                            padding: const EdgeInsets.symmetric(vertical: 15),
                            textStyle: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      OutlinedButton(
                        onPressed: () => _start(context, p, practice: true),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.white,
                          side: const BorderSide(color: Colors.white, width: 1.5),
                          padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 16),
                        ),
                        child: const Text('Latihan'),
                      ),
                    ]),
                  ]),
                ),
              ),
              if (lastResults.isNotEmpty) ...[
                const SizedBox(height: 10),
                SoftCard(
                  onTap: () => _open(context, const HistoryScreen(), pin: true),
                  child: Row(children: [
                    const Text('🏅', style: TextStyle(fontSize: 26)),
                    const SizedBox(width: 10),
                    Expanded(child: Text('Tes terakhir: ${tglJam(lastResults.first.date)}${lastResults.first.data['iq'] != null ? ' • IQ* ${lastResults.first.data['iq']}' : ''}')),
                    const Icon(Icons.chevron_right),
                  ]),
                ),
              ],
              const SectionTitle('Menu', icon: '✨'),
              GridView(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: tablet ? 3 : 2,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  mainAxisExtent: 112 * s.fontScale,
                ),
                children: [for (final m in menus) _menuTile(context, m, s)],
              ),
              const SectionTitle('Susunan Tes', icon: '🗂️'),
              Wrap(spacing: 10, runSpacing: 10, children: [
                for (int i = 0; i < battery.length; i++)
                  SizedBox(
                    width: tablet ? 340 : double.infinity,
                    child: SoftCard(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                      child: Row(children: [
                        Container(
                          width: 42,
                          height: 42,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(color: fade(battery[i].color, 0.18), borderRadius: BorderRadius.circular(12)),
                          child: Text(battery[i].icon, style: const TextStyle(fontSize: 22)),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Text('${i + 1}. ${battery[i].title}', style: const TextStyle(fontWeight: FontWeight.w700)),
                            Text(battery[i].aspect, style: const TextStyle(fontSize: 12.5)),
                          ]),
                        ),
                        Pill(battery[i].itemLabel, color: battery[i].color),
                      ]),
                    ),
                  ),
              ]),
              const SizedBox(height: 10),
              const PembuatFooter(),
            ]),
          ),
        ]),
      ),
    );
  }

  Widget _chip(String t) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(20)),
        child: Text(t, style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600)),
      );

  Widget _menuTile(BuildContext context, _Menu m, AppSettings s) {
    return Material(
      color: s.colorful ? fade(m.color, 0.14) : Theme.of(context).colorScheme.surfaceContainerLow,
      borderRadius: BorderRadius.circular(s.radius),
      child: InkWell(
        borderRadius: BorderRadius.circular(s.radius),
        onTap: m.onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [
            Text(m.icon, style: const TextStyle(fontSize: 28)),
            const SizedBox(height: 4),
            Text(m.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontWeight: FontWeight.w800, color: s.colorful ? Color.lerp(m.color, Theme.of(context).brightness == Brightness.dark ? Colors.white : Colors.black, 0.35) : null)),
            Text(m.sub, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12)),
          ]),
        ),
      ),
    );
  }
}

class _Menu {
  final String icon, title, sub;
  final Color color;
  final VoidCallback onTap;
  _Menu(this.icon, this.title, this.sub, this.color, this.onTap);
}

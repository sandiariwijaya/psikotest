import 'package:flutter/material.dart';

import '../core/app_state.dart';
import '../core/util.dart';
import '../core/weton.dart';
import 'onboarding.dart';
import 'widgets.dart';

class ParticipantsScreen extends StatelessWidget {
  const ParticipantsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final st = AppScope.of(context);
    final tablet = isTabletLayout(context, st.settings.layout);
    final active = st.active;
    return Scaffold(
      appBar: AppBar(title: const Text('Peserta')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const OnboardingScreen())),
        icon: const Icon(Icons.person_add_alt_1),
        label: const Text('Peserta Baru'),
      ),
      body: ListView(padding: const EdgeInsets.fromLTRB(16, 16, 16, 90), children: [
        ContentBox(
          max: tablet ? 900 : 640,
          child: Column(children: [
            for (final p in st.participants)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: SoftCard(
                  border: p.id == active?.id ? Theme.of(context).colorScheme.primary : null,
                  onTap: () async {
                    await st.setActive(p.id);
                    if (context.mounted) Navigator.pop(context);
                  },
                  child: Row(children: [
                    CircleAvatar(
                      radius: 24,
                      child: Text(p.module == 'anak' ? (p.gender == 'P' ? '👧' : '👦') : (p.gender == 'P' ? '👩' : '👨'), style: const TextStyle(fontSize: 22)),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(p.name, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                        Text('${p.module == 'anak' ? 'Anak' : 'Dewasa'} • ${p.ageYears} th • ${hitungWeton(p.birthDate).nama}', style: const TextStyle(fontSize: 12.5)),
                        if (p.id == active?.id) const Text('✔ Aktif', style: TextStyle(color: Colors.green, fontWeight: FontWeight.w700, fontSize: 12)),
                      ]),
                    ),
                    IconButton(
                      tooltip: 'Ubah',
                      onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => OnboardingScreen(edit: p))),
                      icon: const Icon(Icons.edit_outlined),
                    ),
                    IconButton(
                      tooltip: 'Hapus',
                      onPressed: () async {
                        if (st.participants.length <= 1) {
                          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Minimal harus ada 1 peserta')));
                          return;
                        }
                        if (!await checkPin(context)) return;
                        if (!context.mounted) return;
                        final ok = await confirm(context, 'Hapus peserta?', '${p.name} akan dihapus. Riwayat hasil tesnya tetap tersimpan.', yes: 'Hapus', danger: true);
                        if (ok) await st.deleteParticipant(p.id);
                      },
                      icon: const Icon(Icons.delete_outline, color: Colors.red),
                    ),
                  ]),
                ),
              ),
          ]),
        ),
      ]),
    );
  }
}

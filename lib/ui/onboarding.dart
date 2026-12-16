import 'package:flutter/material.dart';

import '../core/app_state.dart';
import '../core/models.dart';
import '../core/util.dart';
import '../core/weton.dart';
import 'widgets.dart';

class OnboardingScreen extends StatefulWidget {
  final bool first;
  final Participant? edit;
  const OnboardingScreen({super.key, this.first = false, this.edit});
  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  int step = 0;
  String module = 'dewasa';
  final nameC = TextEditingController();
  String gender = 'L';
  DateTime? birth;
  bool saving = false;

  @override
  void initState() {
    super.initState();
    final e = widget.edit;
    if (e != null) {
      step = 1;
      module = e.module;
      nameC.text = e.name;
      gender = e.gender;
      birth = e.birthDate;
    }
  }

  @override
  void dispose() {
    nameC.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final init = birth ?? DateTime(module == 'anak' ? now.year - 9 : now.year - 22, 1, 1);
    final d = await showDatePicker(
      context: context,
      initialDate: init.isAfter(now) ? now : init,
      firstDate: DateTime(1930),
      lastDate: now,
      helpText: 'Pilih tanggal lahir',
      initialDatePickerMode: DatePickerMode.year,
      locale: const Locale('id'),
    );
    if (d != null) setState(() => birth = d);
  }

  Future<void> _save() async {
    final name = nameC.text.trim();
    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Nama wajib diisi')));
      return;
    }
    if (birth == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Tanggal lahir wajib diisi')));
      return;
    }
    final age = ageOn(birth!, DateTime.now());
    if (module == 'anak' && (age < 5 || age > 18)) {
      final ok = await confirm(context, 'Periksa usia', 'Modul anak dirancang untuk usia 6–18 tahun (usia saat ini $age tahun). Tetap lanjutkan?');
      if (!ok) return;
    }
    if (module == 'dewasa' && age < 15) {
      if (!mounted) return;
      final ok = await confirm(context, 'Periksa usia', 'Modul dewasa dirancang untuk usia 15 tahun ke atas (usia saat ini $age tahun). Tetap lanjutkan?');
      if (!ok) return;
    }
    if (!mounted || saving) return;
    setState(() => saving = true);
    final st = AppScope.read(context);
    final e = widget.edit;
    if (e != null) {
      e
        ..name = name
        ..gender = gender
        ..birthDate = birth!
        ..module = module;
      await st.updateParticipant(e);
    } else {
      await st.addParticipant(Participant(id: newId(), name: name, gender: gender, birthDate: birth!, module: module));
    }
    if (!mounted) return;
    if (!widget.first) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final st = AppScope.of(context).settings;
    final tablet = isTabletLayout(context, st.layout);
    return Scaffold(
      appBar: widget.first ? null : AppBar(title: Text(widget.edit != null ? 'Ubah Peserta' : 'Peserta Baru')),
      body: SafeArea(
        child: ListView(padding: const EdgeInsets.all(20), children: [
          ContentBox(max: tablet ? 820 : 600, child: step == 0 ? _modulePage(tablet) : _dataPage()),
        ]),
      ),
    );
  }

  Widget _moduleCard(String id, String emoji, String title, String desc, List<Color> colors) {
    final sel = module == id;
    final st = AppScope.of(context).settings;
    return GestureDetector(
      onTap: () => setState(() => module = id),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          gradient: LinearGradient(colors: sel ? colors : [fade(colors.first, 0.12), fade(colors.last, 0.12)]),
          borderRadius: BorderRadius.circular(st.radius + 4),
          border: Border.all(color: sel ? colors.last : fade(colors.first, 0.4), width: sel ? 3 : 1.5),
          boxShadow: sel ? [BoxShadow(color: fade(colors.first, 0.35), blurRadius: 16, offset: const Offset(0, 6))] : null,
        ),
        child: Row(children: [
          Text(emoji, style: const TextStyle(fontSize: 48)),
          const SizedBox(width: 14),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title, style: TextStyle(fontSize: 19, fontWeight: FontWeight.w900, color: sel ? Colors.white : null)),
              const SizedBox(height: 4),
              Text(desc, style: TextStyle(color: sel ? Colors.white : null, height: 1.35)),
            ]),
          ),
          if (sel) const Icon(Icons.check_circle, color: Colors.white, size: 30),
        ]),
      ),
    );
  }

  Widget _modulePage(bool tablet) {
    final anak = _moduleCard('anak', '🎒', 'Anak (Masa Sekolah)', 'Usia 6–18 tahun • kecerdasan, konsentrasi, gaya belajar, minat bakat & sosial-emosi.',
        const [Color(0xFF26A69A), Color(0xFF42A5F5)]);
    final dewasa = _moduleCard('dewasa', '💼', 'Dewasa (Pencari Kerja)', 'Psikotes kerja • verbal, numerik, logika, figural, Kraepelin, kepribadian & minat kerja.',
        const [Color(0xFF7E57C2), Color(0xFFEC407A)]);
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      const SizedBox(height: 10),
      Center(
        child: ClipRRect(borderRadius: BorderRadius.circular(28), child: Image.asset('assets/icon/icon.png', width: 130, height: 130)),
      ),
      const SizedBox(height: 16),
      Text('Selamat Datang 👋', textAlign: TextAlign.center, style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w900)),
      const SizedBox(height: 6),
      const Text('Psikotest standar lengkap dengan hasil psikologi, weton Jawa, dan perbandingannya.', textAlign: TextAlign.center),
      const SizedBox(height: 24),
      Text('Pilih modul tes:', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
      const SizedBox(height: 10),
      if (tablet)
        IntrinsicHeight(child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [Expanded(child: anak), const SizedBox(width: 14), Expanded(child: dewasa)]))
      else ...[
        anak,
        const SizedBox(height: 12),
        dewasa,
      ],
      const SizedBox(height: 24),
      FilledButton.icon(
        onPressed: () => setState(() => step = 1),
        icon: const Icon(Icons.arrow_forward_rounded),
        label: const Text('Lanjut'),
        style: FilledButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16)),
      ),
      const SizedBox(height: 8),
      const PembuatFooter(),
    ]);
  }

  Widget _dataPage() {
    final cs = Theme.of(context).colorScheme;
    final w = birth == null ? null : hitungWeton(birth!);
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      if (widget.edit == null)
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(onPressed: () => setState(() => step = 0), icon: const Icon(Icons.arrow_back), label: const Text('Ganti modul')),
        ),
      Text('Data Diri', style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w900)),
      const SizedBox(height: 16),
      SegmentedButton<String>(
        segments: const [
          ButtonSegment(value: 'anak', label: Text('Anak'), icon: Text('🎒')),
          ButtonSegment(value: 'dewasa', label: Text('Dewasa'), icon: Text('💼')),
        ],
        selected: {module},
        onSelectionChanged: (v) => setState(() => module = v.first),
      ),
      const SizedBox(height: 16),
      TextField(
        controller: nameC,
        textCapitalization: TextCapitalization.words,
        decoration: const InputDecoration(labelText: 'Nama lengkap', prefixIcon: Icon(Icons.person_outline)),
      ),
      const SizedBox(height: 16),
      const Text('Jenis kelamin', style: TextStyle(fontWeight: FontWeight.w700)),
      const SizedBox(height: 8),
      SegmentedButton<String>(
        segments: const [
          ButtonSegment(value: 'L', label: Text('Laki-laki'), icon: Icon(Icons.male)),
          ButtonSegment(value: 'P', label: Text('Perempuan'), icon: Icon(Icons.female)),
        ],
        selected: {gender},
        onSelectionChanged: (v) => setState(() => gender = v.first),
      ),
      const SizedBox(height: 16),
      const Text('Tanggal lahir', style: TextStyle(fontWeight: FontWeight.w700)),
      const SizedBox(height: 8),
      SoftCard(
        onTap: _pickDate,
        child: Row(children: [
          Icon(Icons.cake_outlined, color: cs.primary),
          const SizedBox(width: 12),
          Expanded(child: Text(birth == null ? 'Ketuk untuk memilih' : tglPanjang(birth!), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600))),
          const Icon(Icons.calendar_month),
        ]),
      ),
      if (w != null) ...[
        const SizedBox(height: 12),
        GradHeader(
          colors: const [Color(0xFF6D4C41), Color(0xFFB8860B)],
          padding: const EdgeInsets.all(14),
          child: Row(children: [
            const Text('🗓️', style: TextStyle(fontSize: 30)),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Usia ${ageOn(birth!, DateTime.now())} tahun', style: const TextStyle(fontWeight: FontWeight.w700)),
                Text('Weton: ${w.nama} • neptu ${w.neptu}', style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w900)),
                Text(lakuning(w.neptu).nama),
              ]),
            ),
          ]),
        ),
      ],
      const SizedBox(height: 26),
      FilledButton.icon(
        onPressed: saving ? null : _save,
        icon: const Icon(Icons.check_rounded),
        label: Text(widget.edit != null ? 'Simpan Perubahan' : 'Simpan & Lanjut'),
        style: FilledButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16)),
      ),
    ]);
  }
}

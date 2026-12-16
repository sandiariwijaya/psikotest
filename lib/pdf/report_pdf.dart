import 'dart:io';
import 'dart:typed_data';

import 'package:image/image.dart' as img;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import 'package:flutter/material.dart'
    show BuildContext, Icon, Icons, ListTile, Navigator, SafeArea, ScaffoldMessenger, SnackBar, Text, Column, MainAxisSize, showModalBottomSheet;
import 'package:flutter/services.dart' show rootBundle;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../core/models.dart';
import '../core/scoring.dart';
import '../core/util.dart';
import '../core/weton.dart';

/// Font standar PDF (Helvetica) hanya mendukung huruf Latin dasar,
/// jadi emoji & simbol khusus diganti/dibuang agar tidak error.
String _t(String x) {
  const rep = {
    '—': '-', '–': '-', '×': 'x', '•': '-', '…': '...', '“': '"', '”': '"', '‘': "'", '’': "'",
    '≥': '>=', '≤': '<=', '−': '-', '÷': ':',
  };
  var s = x;
  rep.forEach((k, v) => s = s.replaceAll(k, v));
  final b = StringBuffer();
  for (final r in s.runes) {
    if (r == 10 || (r >= 32 && r <= 126)) b.writeCharCode(r);
  }
  return b.toString().replaceAll(RegExp(r' {2,}'), ' ').trim();
}

String _fileName(TestResult r) {
  final n = r.name.replaceAll(RegExp(r'[^A-Za-z0-9 _-]'), '').trim().replaceAll(' ', '_');
  return 'Psikotest_${n.isEmpty ? 'peserta' : n}_${r.date.year}${two(r.date.month)}${two(r.date.day)}.pdf';
}

Future<Uint8List> buildPdf(TestResult result) async {
  final rep = Report(result);
  final r = result;
  final doc = pw.Document(title: 'Hasil Psikotest ${r.name}', author: 'Aplikasi Psikotest');
  pw.MemoryImage? logo;
  try {
    final data = await rootBundle.load('assets/icon/icon.png');
    logo = pw.MemoryImage(data.buffer.asUint8List());
  } catch (_) {}

  const primary = PdfColor.fromInt(0xFF7E57C2);
  const gold = PdfColor.fromInt(0xFFB8860B);

  pw.Widget h(String text, {PdfColor color = primary}) => pw.Container(
        margin: const pw.EdgeInsets.only(top: 12, bottom: 6),
        padding: const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: pw.BoxDecoration(color: color, borderRadius: pw.BorderRadius.circular(4)),
        child: pw.Text(_t(text), style: pw.TextStyle(color: PdfColors.white, fontWeight: pw.FontWeight.bold, fontSize: 11)),
      );
  pw.Widget p(String text, {bool italic = false, double size = 9.5}) => pw.Padding(
        padding: const pw.EdgeInsets.only(bottom: 3),
        child: pw.Text(_t(text), style: pw.TextStyle(fontSize: size, fontStyle: italic ? pw.FontStyle.italic : pw.FontStyle.normal, lineSpacing: 1.5)),
      );
  pw.Widget table(List<String> head, List<List<String>> rows, {Map<int, pw.TableColumnWidth>? widths}) => pw.TableHelper.fromTextArray(
        headers: head.map(_t).toList(),
        data: rows.map((e) => e.map(_t).toList()).toList(),
        headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 9, color: PdfColors.white),
        headerDecoration: const pw.BoxDecoration(color: PdfColors.grey700),
        cellStyle: const pw.TextStyle(fontSize: 9),
        cellAlignment: pw.Alignment.centerLeft,
        columnWidths: widths,
        border: pw.TableBorder.all(color: PdfColors.grey400, width: 0.5),
        cellPadding: const pw.EdgeInsets.symmetric(horizontal: 5, vertical: 3),
      );
  pw.Widget bullets(List<String> l) => pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [for (final s in l) p('- $s')],
      );

  final kes = rep.kesimpulan;
  final kr = rep.kraepelin;
  final iq = rep.iq;
  final w = rep.weton;
  final lk = lakuning(w.neptu);

  final body = <pw.Widget>[
    pw.Row(children: [
      if (logo != null) pw.Container(width: 54, height: 54, child: pw.Image(logo)),
      if (logo != null) pw.SizedBox(width: 12),
      pw.Expanded(
        child: pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
          pw.Text('LAPORAN HASIL PSIKOTEST', style: pw.TextStyle(fontSize: 17, fontWeight: pw.FontWeight.bold, color: primary)),
          pw.Text(_t('${r.moduleLabel}${rep.practice ? ' - MODE LATIHAN' : ''}'), style: const pw.TextStyle(fontSize: 10)),
          pw.Text(_t('Tanggal tes: ${tglJam(r.date)}'), style: const pw.TextStyle(fontSize: 9)),
          pw.Text(pembuatApp, style: pw.TextStyle(fontSize: 9, fontWeight: pw.FontWeight.bold, color: gold)),
        ]),
      ),
    ]),
    pw.Divider(color: primary, thickness: 2),
    table(['Identitas', ''], [
      ['Nama', r.name],
      ['Jenis kelamin', r.genderLabel],
      ['Tanggal lahir / usia', '${tglPanjang(r.birthDate)} / ${rep.age} tahun'],
      ['Weton', '${w.nama} (neptu ${w.neptu})'],
    ], widths: {0: const pw.FlexColumnWidth(1), 1: const pw.FlexColumnWidth(2.5)}),
    pw.SizedBox(height: 8),
    pw.Container(
      padding: const pw.EdgeInsets.all(8),
      decoration: pw.BoxDecoration(border: pw.Border.all(color: primary, width: 1.5), borderRadius: pw.BorderRadius.circular(6)),
      child: pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
        pw.Text('KESIMPULAN: ${_t(kes.label)}', style: pw.TextStyle(fontSize: 13, fontWeight: pw.FontWeight.bold, color: primary)),
        p(kes.desc),
        p(rep.ringkasPsikologi, italic: true),
      ]),
    ),
    if (iq != null) ...[
      h('Estimasi Kecerdasan'),
      p('Skor estimasi: $iq - ${kategoriIQ(iq).label}. ${kategoriIQ(iq).desc} (rata-rata jawaban benar ${rep.cogPercent.round()}%).'),
    ],
    if (rep.subtests.isNotEmpty) ...[
      h('Aspek Kemampuan'),
      table(['Aspek', 'Benar', 'Persentase', 'Kategori'], [
        for (final s in rep.subtests)
          [
            '${s['aspect']}',
            '${s['correct']}/${s['total']}',
            '${(s['percent'] as num).round()}%',
            levelPct((s['percent'] as num).toDouble()),
          ]
      ]),
    ],
    if (kr != null) ...[
      h(rep.anak ? 'Konsentrasi (Kraepelin)' : 'Sikap Kerja (Kraepelin)'),
      table(['Indikator', 'Nilai', 'Kategori'], kr.rows()),
      pw.SizedBox(height: 4),
      p('Jumlah jawaban per lajur: ${kr.counts.join(', ')}'),
      p(kr.ringkas),
    ],
  ];

  if (!rep.anak) {
    final b5 = rep.bigFive;
    if (b5.isNotEmpty) {
      body.addAll([
        h('Profil Kepribadian'),
        table(['Dimensi', 'Skor', 'Tingkat', 'Interpretasi'], [
          for (final e in b5.entries) [bigFiveNames[e.key] ?? e.key, '${e.value.round()}%', levelPct(e.value), teksBigFive(e.key, e.value)]
        ], widths: {0: const pw.FlexColumnWidth(1.3), 1: const pw.FlexColumnWidth(0.6), 2: const pw.FlexColumnWidth(0.7), 3: const pw.FlexColumnWidth(3.5)}),
        if ((rep.lie ?? 0) >= 75) p('Catatan: skala kejujuran tinggi (faking good); tafsirkan profil kepribadian dengan hati-hati.', italic: true),
      ]);
    }
    final ri = rep.riasec;
    if (ri.isNotEmpty) {
      body.addAll([
        h('Minat Kerja (RIASEC)'),
        table(['Tipe minat', 'Skor'], [for (final e in sortedDesc(ri)) [riasecNames[e.key] ?? e.key, '${e.value.round()}%']]),
        pw.SizedBox(height: 4),
        p('Kode minat: ${rep.topRiasec.join()}. Pekerjaan yang sesuai: ${[for (final k in rep.topRiasec.take(2)) ...?riasecJobs[k]].join(', ')}.'),
      ]);
    }
  } else {
    if (rep.vak.isNotEmpty) {
      final top = rep.topVak!;
      body.addAll([
        h('Gaya Belajar'),
        table(['Gaya', 'Skor'], [for (final e in sortedDesc(rep.vak)) [vakNames[e.key] ?? e.key, '${e.value.round()}%']]),
        p('Dominan: ${vakNames[top]}. Saran: ${vakTips[top]}'),
      ]);
    }
    if (rep.mi.isNotEmpty) {
      body.addAll([
        h('Minat & Bakat (Kecerdasan Majemuk)'),
        table(['Kecerdasan', 'Skor'], [for (final e in sortedDesc(rep.mi)) [e.key, '${e.value.round()}%']]),
        for (final k in rep.topMi) p('$k: ${miInfo[k]?[0] ?? ''} Kegiatan: ${miInfo[k]?[1] ?? ''}'),
      ]);
    }
    if (rep.sosial.isNotEmpty) {
      body.addAll([
        h('Sosial & Emosi'),
        table(['Aspek', 'Skor', 'Tingkat'], [for (final e in rep.sosial.entries) [sosialNames[e.key] ?? e.key, '${e.value.round()}%', levelPct(e.value)]]),
      ]);
    }
    if (rep.age <= 7) body.addAll([h('Kesiapan Sekolah'), p(rep.kesiapanSekolah)]);
    if (rep.age >= 12) body.addAll([h('Arah Minat Jurusan'), bullets(rep.arahJurusan)]);
  }

  if (rep.kekuatan.isNotEmpty) body.addAll([h('Kekuatan'), bullets(rep.kekuatan)]);
  if (rep.pengembangan.isNotEmpty) body.addAll([h('Saran Pengembangan'), bullets(rep.pengembangan)]);

  body.addAll([
    h('Weton Jawa & Hasil Versi Jawa', color: gold),
    table(['Hari', 'Pasaran', 'Neptu', 'Lakuning'], [
      ['${w.hari} (${w.nHari})', '${w.pasaran} (${w.nPasaran})', '${w.neptu}', lk.nama]
    ]),
    pw.SizedBox(height: 4),
    p(rep.narasiJawa, italic: true),
    p('Keluwihan (kelebihan): ${rep.keluwihanJawa.join(', ')}.'),
    p('Kekirangan (kekurangan): ${rep.kekiranganJawa.join(', ')}.'),
    p('${rep.anak ? 'Bakat' : 'Pekerjaan'} menurut primbon: ${(rep.anak ? miJawa(w) : pekerjaanJawa(w)).join(', ')}.'),
    p('Pitutur: ${rep.pitutur.join(' ')}'),
    h('Perbandingan Psikologi VS Weton Jawa', color: gold),
    table(['Aspek', 'Psikologi', 'Weton Jawa', 'Cocok'], [
      for (final v in rep.vsRows) [v.label, v.psikologi, v.jawa, v.match == 1 ? 'Ya' : (v.match == 0.5 ? 'Sebagian' : 'Tidak')],
      [
        rep.anak ? 'Bakat menonjol' : 'Minat kerja',
        rep.bakatPsikologi.take(2).join(', '),
        rep.bakatJawa.join(', '),
        rep.bakatSama.isNotEmpty ? 'Ya' : 'Tidak'
      ],
    ]),
    p('Tingkat kecocokan: ${rep.kecocokan.round()}%.'),
    pw.SizedBox(height: 10),
    p(disclaimerPsikologi, italic: true, size: 8),
    p(disclaimerWeton, italic: true, size: 8),
    pw.SizedBox(height: 24),
    pw.Row(mainAxisAlignment: pw.MainAxisAlignment.spaceBetween, children: [
      pw.Column(children: [pw.Text('Peserta', style: const pw.TextStyle(fontSize: 9)), pw.SizedBox(height: 40), pw.Text(_t('( ${r.name} )'), style: const pw.TextStyle(fontSize: 9))]),
      pw.Column(children: [pw.Text('Pemeriksa / Pengawas', style: const pw.TextStyle(fontSize: 9)), pw.SizedBox(height: 40), pw.Text('( ......................... )', style: const pw.TextStyle(fontSize: 9))]),
    ]),
  ]);

  doc.addPage(pw.MultiPage(
    pageFormat: PdfPageFormat.a4,
    margin: const pw.EdgeInsets.fromLTRB(36, 32, 36, 32),
    footer: (ctx) => pw.Container(
      padding: const pw.EdgeInsets.only(top: 4),
      decoration: const pw.BoxDecoration(border: pw.Border(top: pw.BorderSide(color: PdfColors.grey400, width: 0.5))),
      child: pw.Row(mainAxisAlignment: pw.MainAxisAlignment.spaceBetween, children: [
        pw.Text(pembuatApp, style: const pw.TextStyle(fontSize: 8, color: PdfColors.grey700)),
        pw.Text('Psikotest & Weton Jawa - halaman ${ctx.pageNumber}/${ctx.pagesCount}', style: const pw.TextStyle(fontSize: 8, color: PdfColors.grey600)),
      ]),
    ),
    build: (ctx) => body,
  ));
  return doc.save();
}

Future<void> sharePdf(BuildContext context, TestResult r) async {
  try {
    final bytes = await buildPdf(r);
    await Printing.sharePdf(bytes: bytes, filename: _fileName(r));
  } catch (e) {
    if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Gagal membuat PDF: $e')));
  }
}

Future<void> printPdf(BuildContext context, TestResult r) async {
  try {
    final bytes = await buildPdf(r);
    await Printing.layoutPdf(onLayout: (_) async => bytes, name: _fileName(r));
  } catch (e) {
    if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Gagal mencetak: $e')));
  }
}

// ============================ EKSPOR JPG ============================

/// Mengubah laporan PDF menjadi gambar JPG (latar putih).
/// [perHalaman] = true -> satu file per halaman; false -> satu gambar panjang.
Future<List<Uint8List>> buildJpg(TestResult result, {bool perHalaman = false, double dpi = 130}) async {
  final pdf = await buildPdf(result);
  final pages = <img.Image>[];
  await for (final page in Printing.raster(pdf, dpi: dpi)) {
    final src = img.Image.fromBytes(
      width: page.width,
      height: page.height,
      bytes: page.pixels.buffer,
      bytesOffset: page.pixels.offsetInBytes,
      numChannels: 4,
      order: img.ChannelOrder.rgba,
    );
    final white = img.Image(width: page.width, height: page.height);
    img.fill(white, color: img.ColorRgb8(255, 255, 255));
    img.compositeImage(white, src);
    pages.add(white);
  }
  if (pages.isEmpty) return [];
  if (perHalaman || pages.length == 1) {
    return [for (final p in pages) img.encodeJpg(p, quality: 88)];
  }
  const gap = 16;
  final w = pages.map((e) => e.width).reduce((a, b) => a > b ? a : b);
  final h = pages.fold<int>(0, (a, b) => a + b.height) + gap * (pages.length - 1);
  final canvas = img.Image(width: w, height: h);
  img.fill(canvas, color: img.ColorRgb8(225, 225, 225));
  int y = 0;
  for (final p in pages) {
    img.compositeImage(canvas, p, dstX: (w - p.width) ~/ 2, dstY: y);
    y += p.height + gap;
  }
  return [img.encodeJpg(canvas, quality: 85)];
}

Future<void> shareJpg(BuildContext context, TestResult r, {bool perHalaman = false}) async {
  final messenger = ScaffoldMessenger.of(context);
  messenger.showSnackBar(const SnackBar(content: Text('Membuat gambar JPG...'), duration: Duration(seconds: 2)));
  try {
    final images = await buildJpg(r, perHalaman: perHalaman);
    if (images.isEmpty) throw Exception('halaman kosong');
    final dir = await getTemporaryDirectory();
    final base = _fileName(r).replaceAll('.pdf', '');
    final files = <XFile>[];
    for (int i = 0; i < images.length; i++) {
      final name = images.length == 1 ? '$base.jpg' : '${base}_hal${i + 1}.jpg';
      final f = File('${dir.path}/$name');
      await f.writeAsBytes(images[i], flush: true);
      files.add(XFile(f.path, mimeType: 'image/jpeg', name: name));
    }
    await Share.shareXFiles(files, text: 'Hasil Psikotest ${r.name}\n$pembuatApp');
  } catch (e) {
    messenger.showSnackBar(SnackBar(content: Text('Gagal membuat JPG: $e')));
  }
}

/// Pilihan bentuk JPG lalu bagikan.
Future<void> askShareJpg(BuildContext context, TestResult r) async {
  final pilih = await showModalBottomSheet<bool>(
    context: context,
    showDragHandle: true,
    builder: (ctx) => SafeArea(
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        ListTile(
          leading: const Icon(Icons.view_day_rounded),
          title: const Text('Satu gambar panjang'),
          subtitle: const Text('Semua halaman digabung menjadi 1 file JPG'),
          onTap: () => Navigator.pop(ctx, false),
        ),
        ListTile(
          leading: const Icon(Icons.collections_rounded),
          title: const Text('Per halaman'),
          subtitle: const Text('Setiap halaman menjadi file JPG terpisah'),
          onTap: () => Navigator.pop(ctx, true),
        ),
      ]),
    ),
  );
  if (pilih == null || !context.mounted) return;
  await shareJpg(context, r, perHalaman: pilih);
}

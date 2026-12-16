import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/app_state.dart';
import '../core/models.dart';
import '../core/util.dart';

class ContentBox extends StatelessWidget {
  final Widget child;
  final double max;
  const ContentBox({super.key, required this.child, this.max = 640});
  @override
  Widget build(BuildContext context) => Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(constraints: BoxConstraints(maxWidth: max), child: child),
      );
}

List<Color> headerColors(BuildContext context, AppSettings s, [Color? base]) {
  final cs = Theme.of(context).colorScheme;
  final b = base ?? cs.primary;
  if (!s.colorful) return [b, Color.lerp(b, Colors.black, 0.15)!];
  return [b, const Color(0xFFEC407A), const Color(0xFFFFA726)];
}

class GradHeader extends StatelessWidget {
  final Widget child;
  final List<Color>? colors;
  final EdgeInsets padding;
  const GradHeader({super.key, required this.child, this.colors, this.padding = const EdgeInsets.all(20)});
  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context).settings;
    return Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: colors ?? headerColors(context, s), begin: Alignment.topLeft, end: Alignment.bottomRight),
        borderRadius: BorderRadius.circular(s.radius + 6),
      ),
      child: DefaultTextStyle.merge(style: const TextStyle(color: Colors.white), child: IconTheme(data: const IconThemeData(color: Colors.white), child: child)),
    );
  }
}

class SoftCard extends StatelessWidget {
  final Widget child;
  final Color? color;
  final EdgeInsets padding;
  final VoidCallback? onTap;
  final Color? border;
  const SoftCard({super.key, required this.child, this.color, this.padding = const EdgeInsets.all(16), this.onTap, this.border});
  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context).settings;
    final cs = Theme.of(context).colorScheme;
    final br = BorderRadius.circular(s.radius);
    return Material(
      color: color ?? cs.surfaceContainerLow,
      shape: RoundedRectangleBorder(
          borderRadius: br, side: border == null ? BorderSide(color: fade(cs.outlineVariant, 0.6)) : BorderSide(color: border!, width: 2)),
      clipBehavior: Clip.antiAlias,
      child: InkWell(onTap: onTap, child: Padding(padding: padding, child: child)),
    );
  }
}

class SectionTitle extends StatelessWidget {
  final String text;
  final String? icon;
  const SectionTitle(this.text, {super.key, this.icon});
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(4, 18, 4, 8),
        child: Row(children: [
          if (icon != null) Text('$icon  ', style: const TextStyle(fontSize: 20)),
          Expanded(child: Text(text, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800))),
        ]),
      );
}

class Pill extends StatelessWidget {
  final String text;
  final Color color;
  final bool solid;
  const Pill(this.text, {super.key, required this.color, this.solid = false});
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(color: solid ? color : fade(color, 0.15), borderRadius: BorderRadius.circular(30)),
        child: Text(text,
            style: TextStyle(color: solid ? Colors.white : color, fontWeight: FontWeight.w700, fontSize: 12.5)),
      );
}

class ScoreBar extends StatelessWidget {
  final String label;
  final double value; // 0..100
  final Color color;
  final String? trailing;
  const ScoreBar({super.key, required this.label, required this.value, required this.color, this.trailing});
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Expanded(child: Text(label, style: const TextStyle(fontWeight: FontWeight.w600))),
          Text(trailing ?? '${value.round()}%', style: TextStyle(fontWeight: FontWeight.w800, color: color)),
        ]),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: LinearProgressIndicator(
            value: (value / 100).clamp(0.0, 1.0),
            minHeight: 11,
            color: color,
            backgroundColor: fade(color, 0.15),
          ),
        ),
      ]),
    );
  }
}

class RadarChart extends StatelessWidget {
  final Map<String, double> values; // 0..100
  final Color color;
  final double size;
  final Map<String, double>? compare;
  final Color? compareColor;
  const RadarChart({super.key, required this.values, required this.color, this.size = 260, this.compare, this.compareColor});
  @override
  Widget build(BuildContext context) {
    if (values.length < 3) return const SizedBox();
    final txt = Theme.of(context).colorScheme.onSurface;
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _RadarPainter(values, color, txt, compare, compareColor ?? Colors.orange)),
    );
  }
}

class _RadarPainter extends CustomPainter {
  final Map<String, double> values;
  final Color color, textColor, compareColor;
  final Map<String, double>? compare;
  _RadarPainter(this.values, this.color, this.textColor, this.compare, this.compareColor);

  @override
  void paint(Canvas canvas, Size size) {
    final keys = values.keys.toList();
    final n = keys.length;
    final c = Offset(size.width / 2, size.height / 2);
    final rad = min(size.width, size.height) / 2 - 38;
    Offset pt(int i, double frac) {
      final a = -pi / 2 + 2 * pi * i / n;
      return c + Offset(cos(a), sin(a)) * rad * frac;
    }

    final grid = Paint()
      ..style = PaintingStyle.stroke
      ..color = fade(textColor, 0.15)
      ..strokeWidth = 1;
    for (int lv = 1; lv <= 4; lv++) {
      final p = Path();
      for (int i = 0; i < n; i++) {
        final o = pt(i, lv / 4);
        i == 0 ? p.moveTo(o.dx, o.dy) : p.lineTo(o.dx, o.dy);
      }
      p.close();
      canvas.drawPath(p, grid);
    }
    for (int i = 0; i < n; i++) {
      canvas.drawLine(c, pt(i, 1), grid);
    }

    void poly(Map<String, double> v, Color col) {
      final p = Path();
      for (int i = 0; i < n; i++) {
        final o = pt(i, ((v[keys[i]] ?? 0) / 100).clamp(0.04, 1.0));
        i == 0 ? p.moveTo(o.dx, o.dy) : p.lineTo(o.dx, o.dy);
      }
      p.close();
      canvas.drawPath(p, Paint()..color = fade(col, 0.25));
      canvas.drawPath(
          p,
          Paint()
            ..color = col
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.5);
    }

    if (compare != null) poly(compare!, compareColor);
    poly(values, color);

    for (int i = 0; i < n; i++) {
      final tp = TextPainter(
        text: TextSpan(text: keys[i], style: TextStyle(color: textColor, fontSize: 11, fontWeight: FontWeight.w600)),
        textAlign: TextAlign.center,
        textDirection: TextDirection.ltr,
      )..layout(maxWidth: 80);
      final o = pt(i, 1.18);
      tp.paint(canvas, o - Offset(tp.width / 2, tp.height / 2));
    }
  }

  @override
  bool shouldRepaint(covariant _RadarPainter old) => true;
}

class LineChartBox extends StatelessWidget {
  final List<num> values;
  final Color color;
  final double height;
  const LineChartBox({super.key, required this.values, required this.color, this.height = 150});
  @override
  Widget build(BuildContext context) => SizedBox(
        height: height,
        width: double.infinity,
        child: CustomPaint(painter: _LinePainter(values, color, Theme.of(context).colorScheme.onSurface)),
      );
}

class _LinePainter extends CustomPainter {
  final List<num> v;
  final Color color, txt;
  _LinePainter(this.v, this.color, this.txt);
  @override
  void paint(Canvas canvas, Size size) {
    if (v.isEmpty) return;
    const left = 28.0, bottom = 18.0;
    final w = size.width - left - 6, h = size.height - bottom - 8;
    final maxV = max(1, v.reduce((a, b) => a > b ? a : b)).toDouble();
    final axis = Paint()
      ..color = fade(txt, 0.25)
      ..strokeWidth = 1;
    canvas.drawLine(Offset(left, 8), Offset(left, 8 + h), axis);
    canvas.drawLine(Offset(left, 8 + h), Offset(left + w, 8 + h), axis);
    void label(String s, Offset o) {
      final tp = TextPainter(text: TextSpan(text: s, style: TextStyle(color: fade(txt, 0.7), fontSize: 10)), textDirection: TextDirection.ltr)..layout();
      tp.paint(canvas, o);
    }

    label(maxV.round().toString(), const Offset(2, 2));
    label('0', Offset(10, 8 + h - 7));
    final n = v.length;
    Offset pt(int i) => Offset(left + (n == 1 ? w / 2 : w * i / (n - 1)), 8 + h - h * (v[i] / maxV));
    final p = Path()..moveTo(pt(0).dx, pt(0).dy);
    for (int i = 1; i < n; i++) {
      p.lineTo(pt(i).dx, pt(i).dy);
    }
    canvas.drawPath(
        p,
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.5);
    for (int i = 0; i < n; i++) {
      canvas.drawCircle(pt(i), 3.5, Paint()..color = color);
    }
    label('Lajur 1', Offset(left, 8 + h + 3));
    label('$n', Offset(left + w - 10, 8 + h + 3));
  }

  @override
  bool shouldRepaint(covariant _LinePainter old) => true;
}

/// Bilah nama pembuat di bawah layar (dipasang global di main.dart).
class PembuatBar extends StatelessWidget {
  const PembuatBar({super.key});
  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Material(
      color: cs.surfaceContainerHigh,
      child: SafeArea(
        top: false,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
          decoration: BoxDecoration(border: Border(top: BorderSide(color: fade(cs.outlineVariant, 0.8)))),
          child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            Icon(Icons.storefront_rounded, size: 14, color: cs.primary),
            const SizedBox(width: 6),
            Flexible(
              child: Text(pembuatApp,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: cs.onSurfaceVariant)),
            ),
          ]),
        ),
      ),
    );
  }
}

/// Dialog PIN pengawas. Mengembalikan true bila PIN kosong / benar.
Future<bool> checkPin(BuildContext context) async {
  final pin = AppScope.read(context).settings.pin;
  if (pin.isEmpty) return true;
  final c = TextEditingController();
  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('PIN Pengawas'),
      content: TextField(
        controller: c,
        autofocus: true,
        obscureText: true,
        keyboardType: TextInputType.number,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        decoration: const InputDecoration(hintText: 'Masukkan PIN'),
        onSubmitted: (_) => Navigator.pop(ctx, c.text == pin),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Batal')),
        FilledButton(onPressed: () => Navigator.pop(ctx, c.text == pin), child: const Text('Buka')),
      ],
    ),
  );
  if (ok != true && context.mounted) {
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('PIN salah atau dibatalkan')));
  }
  return ok == true;
}

Future<bool> confirm(BuildContext context, String title, String msg, {String yes = 'Ya', bool danger = false}) async {
  final r = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(title),
      content: Text(msg),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Batal')),
        FilledButton(
          style: danger ? FilledButton.styleFrom(backgroundColor: Colors.red) : null,
          onPressed: () => Navigator.pop(ctx, true),
          child: Text(yes),
        ),
      ],
    ),
  );
  return r == true;
}

void buzz(BuildContext context, {bool heavy = false}) {
  if (!AppScope.read(context).settings.haptic) return;
  heavy ? HapticFeedback.heavyImpact() : HapticFeedback.selectionClick();
}

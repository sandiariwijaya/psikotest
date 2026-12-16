import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'core/app_state.dart';
import 'ui/home.dart';
import 'ui/onboarding.dart';
import 'ui/widgets.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final state = AppState();
  await state.load();
  runApp(PsikotestApp(state: state));
}

class PsikotestApp extends StatelessWidget {
  final AppState state;
  const PsikotestApp({super.key, required this.state});

  @override
  Widget build(BuildContext context) => AppScope(state: state, child: const _AppView());
}

class _AppView extends StatelessWidget {
  const _AppView();

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context).settings;
    ThemeData theme(Brightness b) {
      final cs = ColorScheme.fromSeed(seedColor: Color(s.seed), brightness: b);
      final r = BorderRadius.circular(s.radius);
      return ThemeData(
        useMaterial3: true,
        colorScheme: cs,
        scaffoldBackgroundColor: b == Brightness.light ? Color.lerp(cs.surface, cs.primaryContainer, 0.08) : cs.surface,
        appBarTheme: AppBarTheme(centerTitle: false, backgroundColor: Colors.transparent, titleTextStyle: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: cs.onSurface)),
        inputDecorationTheme: InputDecorationTheme(border: OutlineInputBorder(borderRadius: r), filled: true, fillColor: cs.surface),
        filledButtonTheme: FilledButtonThemeData(style: FilledButton.styleFrom(shape: RoundedRectangleBorder(borderRadius: r))),
        outlinedButtonTheme: OutlinedButtonThemeData(style: OutlinedButton.styleFrom(shape: RoundedRectangleBorder(borderRadius: r))),
        segmentedButtonTheme: SegmentedButtonThemeData(
          style: ButtonStyle(shape: WidgetStatePropertyAll(RoundedRectangleBorder(borderRadius: BorderRadius.circular(s.radius.clamp(4.0, 30.0))))),
        ),
      );
    }

    return MaterialApp(
      title: 'Psikotest & Weton Jawa',
      debugShowCheckedModeBanner: false,
      theme: theme(Brightness.light),
      darkTheme: theme(Brightness.dark),
      themeMode: const [ThemeMode.system, ThemeMode.light, ThemeMode.dark][s.themeMode.clamp(0, 2)],
      locale: const Locale('id'),
      supportedLocales: const [Locale('id'), Locale('en')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      builder: (ctx, child) {
        final mq = MediaQuery.of(ctx);
        final sys = mq.textScaler.scale(10) / 10;
        final keyboard = mq.viewInsets.bottom > 0;
        return MediaQuery(
          data: mq.copyWith(textScaler: TextScaler.linear((sys * s.fontScale).clamp(0.7, 2.0))),
          child: Column(children: [
            Expanded(
              child: keyboard
                  ? (child ?? const SizedBox())
                  : Builder(builder: (c2) => MediaQuery.removePadding(context: c2, removeBottom: true, child: child ?? const SizedBox())),
            ),
            // Nama pembuat tampil tetap di semua halaman (disembunyikan saat keyboard terbuka).
            if (!keyboard) const PembuatBar(),
          ]),
        );
      },
      home: const RootGate(),
    );
  }
}

class RootGate extends StatelessWidget {
  const RootGate({super.key});
  @override
  Widget build(BuildContext context) {
    final st = AppScope.of(context);
    return st.participants.isEmpty ? const OnboardingScreen(first: true) : const HomeScreen();
  }
}

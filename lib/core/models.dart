import 'util.dart';

class Participant {
  final String id;
  String name;
  String gender; // 'L' | 'P'
  DateTime birthDate;
  String module; // 'anak' | 'dewasa'

  Participant({
    required this.id,
    required this.name,
    required this.gender,
    required this.birthDate,
    required this.module,
  });

  int get ageYears => ageOn(birthDate, DateTime.now());
  String get genderLabel => gender == 'P' ? 'Perempuan' : 'Laki-laki';

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'gender': gender,
        'birth': birthDate.toIso8601String(),
        'module': module,
      };

  factory Participant.fromJson(Map<String, dynamic> j) => Participant(
        id: (j['id'] ?? newId()).toString(),
        name: (j['name'] ?? '').toString(),
        gender: j['gender'] == 'P' ? 'P' : 'L',
        birthDate: DateTime.tryParse((j['birth'] ?? '').toString()) ?? DateTime(2000),
        module: j['module'] == 'anak' ? 'anak' : 'dewasa',
      );
}

class TestResult {
  final String id;
  final String participantId;
  final String name;
  final String gender;
  final DateTime birthDate;
  final String module;
  final DateTime date;
  final Map<String, dynamic> data;

  TestResult({
    required this.id,
    required this.participantId,
    required this.name,
    required this.gender,
    required this.birthDate,
    required this.module,
    required this.date,
    required this.data,
  });

  int get age => ageOn(birthDate, date);
  String get genderLabel => gender == 'P' ? 'Perempuan' : 'Laki-laki';
  String get moduleLabel => module == 'anak' ? 'Anak (Masa Sekolah)' : 'Dewasa (Pencari Kerja)';

  Map<String, dynamic> toJson() => {
        'id': id,
        'pid': participantId,
        'name': name,
        'gender': gender,
        'birth': birthDate.toIso8601String(),
        'module': module,
        'date': date.toIso8601String(),
        'data': data,
      };

  factory TestResult.fromJson(Map<String, dynamic> j) => TestResult(
        id: (j['id'] ?? newId()).toString(),
        participantId: (j['pid'] ?? '').toString(),
        name: (j['name'] ?? '').toString(),
        gender: j['gender'] == 'P' ? 'P' : 'L',
        birthDate: DateTime.tryParse((j['birth'] ?? '').toString()) ?? DateTime(2000),
        module: j['module'] == 'anak' ? 'anak' : 'dewasa',
        date: DateTime.tryParse((j['date'] ?? '').toString()) ?? DateTime.now(),
        data: j['data'] is Map ? Map<String, dynamic>.from(j['data'] as Map) : <String, dynamic>{},
      );
}

class AppSettings {
  int themeMode; // 0 sistem, 1 terang, 2 gelap
  int seed;
  bool colorful;
  String layout; // auto | hp | tablet
  double fontScale;
  double radius;
  bool timerOn;
  bool autoNext;
  bool breakBetween;
  bool showReview;
  bool hideResult;
  bool haptic;
  int kraepelinCols;
  int kraepelinSec;
  String pin;

  AppSettings({
    this.themeMode = 0,
    this.seed = 0xFF7E57C2,
    this.colorful = true,
    this.layout = 'auto',
    this.fontScale = 1.0,
    this.radius = 18,
    this.timerOn = true,
    this.autoNext = true,
    this.breakBetween = true,
    this.showReview = true,
    this.hideResult = false,
    this.haptic = true,
    this.kraepelinCols = 20,
    this.kraepelinSec = 15,
    this.pin = '',
  });

  Map<String, dynamic> toJson() => {
        'themeMode': themeMode,
        'seed': seed,
        'colorful': colorful,
        'layout': layout,
        'fontScale': fontScale,
        'radius': radius,
        'timerOn': timerOn,
        'autoNext': autoNext,
        'breakBetween': breakBetween,
        'showReview': showReview,
        'hideResult': hideResult,
        'haptic': haptic,
        'kraepelinCols': kraepelinCols,
        'kraepelinSec': kraepelinSec,
        'pin': pin,
      };

  factory AppSettings.fromJson(Map<String, dynamic> j) {
    final d = AppSettings();
    int i(String k, int def) => (j[k] is num) ? (j[k] as num).toInt() : def;
    double dbl(String k, double def) => (j[k] is num) ? (j[k] as num).toDouble() : def;
    bool b(String k, bool def) => (j[k] is bool) ? j[k] as bool : def;
    String s(String k, String def) => (j[k] is String) ? j[k] as String : def;
    return AppSettings(
      themeMode: i('themeMode', d.themeMode).clamp(0, 2),
      seed: i('seed', d.seed),
      colorful: b('colorful', d.colorful),
      layout: ['auto', 'hp', 'tablet'].contains(j['layout']) ? j['layout'] as String : 'auto',
      fontScale: dbl('fontScale', d.fontScale).clamp(0.8, 1.4),
      radius: dbl('radius', d.radius).clamp(0, 32),
      timerOn: b('timerOn', d.timerOn),
      autoNext: b('autoNext', d.autoNext),
      breakBetween: b('breakBetween', d.breakBetween),
      showReview: b('showReview', d.showReview),
      hideResult: b('hideResult', d.hideResult),
      haptic: b('haptic', d.haptic),
      kraepelinCols: i('kraepelinCols', d.kraepelinCols).clamp(4, 50),
      kraepelinSec: i('kraepelinSec', d.kraepelinSec).clamp(10, 60),
      pin: s('pin', ''),
    );
  }

  AppSettings copy() => AppSettings.fromJson(toJson());
}

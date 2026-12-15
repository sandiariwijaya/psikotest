import 'dart:convert';

import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'models.dart';

class AppState extends ChangeNotifier {
  SharedPreferences? _p;
  AppSettings settings = AppSettings();
  List<Participant> participants = [];
  List<TestResult> _results = [];
  String? activeId;

  List<TestResult> get results {
    final l = List<TestResult>.of(_results);
    l.sort((a, b) => b.date.compareTo(a.date));
    return l;
  }

  Participant? get active {
    if (participants.isEmpty) return null;
    for (final p in participants) {
      if (p.id == activeId) return p;
    }
    return participants.first;
  }

  Future<void> load() async {
    _p = await SharedPreferences.getInstance();
    final p = _p!;
    try {
      final s = p.getString('settings');
      if (s != null) settings = AppSettings.fromJson(Map<String, dynamic>.from(jsonDecode(s) as Map));
    } catch (_) {
      settings = AppSettings();
    }
    try {
      participants = (jsonDecode(p.getString('participants') ?? '[]') as List)
          .map((e) => Participant.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();
    } catch (_) {
      participants = [];
    }
    try {
      _results = (jsonDecode(p.getString('results') ?? '[]') as List)
          .map((e) => TestResult.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();
    } catch (_) {
      _results = [];
    }
    activeId = p.getString('activeId');
  }

  Future<void> _saveParticipants() async {
    await _p?.setString('participants', jsonEncode(participants.map((e) => e.toJson()).toList()));
    if (activeId != null) await _p?.setString('activeId', activeId!);
  }

  Future<void> _saveResults() async {
    await _p?.setString('results', jsonEncode(_results.map((e) => e.toJson()).toList()));
  }

  Future<void> saveSettings(AppSettings s) async {
    settings = s;
    notifyListeners();
    await _p?.setString('settings', jsonEncode(s.toJson()));
  }

  Future<void> addParticipant(Participant p) async {
    participants.add(p);
    activeId = p.id;
    notifyListeners();
    await _saveParticipants();
  }

  Future<void> updateParticipant(Participant p) async {
    final i = participants.indexWhere((e) => e.id == p.id);
    if (i >= 0) participants[i] = p;
    notifyListeners();
    await _saveParticipants();
  }

  Future<void> deleteParticipant(String id) async {
    participants.removeWhere((e) => e.id == id);
    if (activeId == id) activeId = participants.isEmpty ? null : participants.first.id;
    notifyListeners();
    if (activeId == null) await _p?.remove('activeId');
    await _saveParticipants();
  }

  Future<void> setActive(String id) async {
    activeId = id;
    notifyListeners();
    await _p?.setString('activeId', id);
  }

  Future<void> addResult(TestResult r) async {
    _results.add(r);
    notifyListeners();
    await _saveResults();
  }

  Future<void> deleteResult(String id) async {
    _results.removeWhere((e) => e.id == id);
    notifyListeners();
    await _saveResults();
  }

  Future<void> clearResults() async {
    _results = [];
    notifyListeners();
    await _saveResults();
  }

  Future<void> resetAll() async {
    participants = [];
    _results = [];
    activeId = null;
    settings = AppSettings();
    await _p?.clear();
    notifyListeners();
  }
}

class AppScope extends InheritedNotifier<AppState> {
  const AppScope({super.key, required AppState state, required super.child}) : super(notifier: state);

  /// Membaca state dan ikut rebuild ketika state berubah.
  static AppState of(BuildContext c) => c.dependOnInheritedWidgetOfExactType<AppScope>()!.notifier!;

  /// Membaca state tanpa mendaftar rebuild (aman di callback).
  static AppState read(BuildContext c) =>
      (c.getElementForInheritedWidgetOfExactType<AppScope>()!.widget as AppScope).notifier!;
}

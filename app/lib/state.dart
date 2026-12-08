import 'dart:convert';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'pack.dart';
import 'theme.dart';

/// Days since 1 Jan 2020 in local time: the unit for streaks and review scheduling.
int dayNumber([DateTime? t]) {
  final n = t ?? DateTime.now();
  return DateTime(n.year, n.month, n.day).difference(DateTime(2020, 1, 1)).inDays;
}

/// One review item's schedule.
class Sched {
  int due, interval, reps, lapses;
  double ease;
  Sched({this.due = 0, this.interval = 0, this.reps = 0, this.lapses = 0, this.ease = 2.5});
  factory Sched.fromJson(Map<String, dynamic> j) => Sched(
      due: j['d'] ?? 0, interval: j['i'] ?? 0, reps: j['r'] ?? 0, lapses: j['l'] ?? 0, ease: (j['e'] ?? 2.5).toDouble());
  Map<String, dynamic> toJson() => {'d': due, 'i': interval, 'r': reps, 'l': lapses, 'e': ease};
}

/// App-wide settings and progress, saved on the phone.
class AppState extends ChangeNotifier {
  final SharedPreferences prefs;
  final Pack pack;
  final AudioPlayer _player = AudioPlayer();
  Map<String, Sched>? _srs;

  AppState(this.prefs, this.pack);

  // ---------- settings ----------
  Palette get palette => paletteById(prefs.getString('theme') ?? 'fjord');
  String get voice => prefs.getString('voice') ?? 'salka';
  bool get caseColours => prefs.getBool('caseColours') ?? true;
  bool get showEnglish => prefs.getBool('showEnglish') ?? false;
  bool get autoPlay => prefs.getBool('autoPlay') ?? true;
  bool get unlockAllYule => prefs.getBool('unlockAllYule') ?? false;
  bool get onboarded => prefs.getBool('onboarded_${pack.code}') ?? false;
  String get pathId => prefs.getString('path_${pack.code}') ?? 'love';
  LearnerPath get path => pack.path(pathId);
  int get goalMinutes => prefs.getInt('goal') ?? 10;

  Future<void> setTheme(String id) async {
    await prefs.setString('theme', id);
    notifyListeners();
  }

  Future<void> setVoice(String id) async {
    await prefs.setString('voice', id);
    notifyListeners();
  }

  Future<void> setFlag(String key, bool v) async {
    await prefs.setBool(key, v);
    notifyListeners();
  }

  Future<void> finishOnboarding(String path, int goal) async {
    await prefs.setString('path_${pack.code}', path);
    await prefs.setInt('goal', goal);
    await prefs.setBool('onboarded_${pack.code}', true);
    notifyListeners();
  }

  Future<void> setPath(String path) async {
    await prefs.setString('path_${pack.code}', path);
    notifyListeners();
  }

  Future<void> setGoal(int minutes) async {
    await prefs.setInt('goal', minutes);
    notifyListeners();
  }

  // ---------- course progress ----------
  Set<String> get completed => (prefs.getStringList('done_${pack.code}') ?? const []).toSet();
  Set<String> get seenWords => (prefs.getStringList('seen_${pack.code}') ?? const []).toSet();
  Set<String> get soundsOpened => (prefs.getStringList('sounds_${pack.code}') ?? const []).toSet();

  /// Chapters in the order the learner's path puts them.
  List<Chapter> get chapterOrder {
    final byId = {for (final c in pack.chapters) c.id: c};
    final out = [for (final id in path.chapters) if (byId[id] != null) byId[id]!];
    for (final c in pack.chapters) {
      if (!out.contains(c)) out.add(c);
    }
    return out;
  }

  List<Scene> get sceneOrder => [for (final c in chapterOrder) for (final id in c.sceneIds) pack.scene(id)];

  Scene get nextScene {
    final d = completed;
    final order = sceneOrder;
    return order.firstWhere((s) => !d.contains(s.id), orElse: () => order.last);
  }

  Future<void> complete(Scene s) async {
    final d = completed..add(s.id);
    await prefs.setStringList('done_${pack.code}', d.toList());
    await markActiveToday();
    notifyListeners();
  }

  Future<void> markSeen(String lemmaKey) async {
    if (lemmaKey.isEmpty) return;
    final s = seenWords;
    if (s.add(lemmaKey)) await prefs.setStringList('seen_${pack.code}', s.toList());
  }

  Future<void> markSoundOpened(String id) async {
    final s = soundsOpened;
    if (s.add(id)) {
      await prefs.setStringList('sounds_${pack.code}', s.toList());
      notifyListeners();
    }
  }

  // ---------- streak ----------
  int get streak {
    final last = prefs.getInt('lastDay') ?? -10;
    final s = prefs.getInt('streak') ?? 0;
    final gap = dayNumber() - last;
    if (gap <= 1) return s;
    if (gap - 1 <= stormDays) return s; // storm days will cover it
    return 0;
  }

  bool get activeToday => prefs.getInt('lastDay') == dayNumber();
  int get stormDays => prefs.getInt('storm') ?? 2;

  /// Called after a review session or a finished scene.
  Future<void> markActiveToday() async {
    final today = dayNumber();
    final last = prefs.getInt('lastDay') ?? -10;
    if (last == today) return;
    var s = prefs.getInt('streak') ?? 0;
    var storm = stormDays;
    final gap = today - last;
    if (gap == 1) {
      s += 1;
    } else if (gap - 1 <= storm) {
      storm -= gap - 1;
      s += 1;
    } else {
      s = 1;
    }
    if (s > 0 && s % 7 == 0 && storm < 2) storm += 1; // earn a storm day every week
    await prefs.setInt('streak', s);
    await prefs.setInt('storm', storm);
    await prefs.setInt('lastDay', today);
    notifyListeners();
  }

  // ---------- review schedule ----------
  Map<String, Sched> get srs {
    if (_srs != null) return _srs!;
    final raw = prefs.getString('srs_${pack.code}');
    final m = <String, Sched>{};
    if (raw != null) {
      (jsonDecode(raw) as Map<String, dynamic>)
          .forEach((k, v) => m[k] = Sched.fromJson(Map<String, dynamic>.from(v)));
    }
    return _srs = m;
  }

  void grade(String key, bool correct) {
    final s = srs.putIfAbsent(key, () => Sched());
    final today = dayNumber();
    if (correct) {
      s.interval = s.reps == 0 ? 1 : (s.reps == 1 ? 3 : (s.interval * s.ease).round().clamp(1, 365));
      s.reps += 1;
      s.ease = (s.ease + 0.05).clamp(1.3, 3.0);
    } else {
      s.interval = 0;
      s.lapses += 1;
      s.ease = (s.ease - 0.2).clamp(1.3, 3.0);
    }
    s.due = today + s.interval;
  }

  Future<void> saveSrs() async {
    await prefs.setString('srs_${pack.code}', jsonEncode(srs.map((k, v) => MapEntry(k, v.toJson()))));
  }

  int get dueCount {
    final today = dayNumber();
    return srs.values.where((s) => s.due <= today).length;
  }

  // ---------- audio ----------
  bool canPlay(String text) => pack.clip(text) != null;

  Future<void> play(String text) async {
    final id = pack.clip(text);
    if (id == null) return;
    try {
      await _player.stop();
      await _player.play(AssetSource(pack.audioPath(voice, id)));
    } catch (_) {}
  }

  Future<void> playFile(String path) async {
    try {
      await _player.stop();
      await _player.play(DeviceFileSource(path));
    } catch (_) {}
  }
}

class AppScope extends InheritedNotifier<AppState> {
  const AppScope({super.key, required AppState state, required super.child}) : super(notifier: state);
  static AppState of(BuildContext c) => c.dependOnInheritedWidgetOfExactType<AppScope>()!.notifier!;
}

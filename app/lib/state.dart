import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'pack.dart';
import 'theme.dart';

/// App-wide settings and progress, saved on the phone.
class AppState extends ChangeNotifier {
  final SharedPreferences prefs;
  final Pack pack;
  final AudioPlayer _player = AudioPlayer();

  AppState(this.prefs, this.pack);

  Palette get palette => paletteById(prefs.getString('theme') ?? 'fjord');
  String get voice => prefs.getString('voice') ?? 'salka';
  bool get caseColours => prefs.getBool('caseColours') ?? true;
  bool get showEnglish => prefs.getBool('showEnglish') ?? false;
  bool get autoPlay => prefs.getBool('autoPlay') ?? true;

  Set<String> get completed => (prefs.getStringList('done_${pack.code}') ?? const []).toSet();
  Set<String> get seenWords => (prefs.getStringList('seen_${pack.code}') ?? const []).toSet();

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

  Future<void> complete(Scene s) async {
    final d = completed..add(s.id);
    await prefs.setStringList('done_${pack.code}', d.toList());
    notifyListeners();
  }

  Future<void> markSeen(String lemmaKey) async {
    if (lemmaKey.isEmpty) return;
    final s = seenWords;
    if (s.add(lemmaKey)) await prefs.setStringList('seen_${pack.code}', s.toList());
  }

  /// Index of the first scene not finished yet.
  int get nextScene {
    final d = completed;
    final i = pack.scenes.indexWhere((s) => !d.contains(s.id));
    return i < 0 ? pack.scenes.length - 1 : i;
  }

  bool canPlay(String text) => pack.clip(text) != null;

  Future<void> play(String text) async {
    final id = pack.clip(text);
    if (id == null) return;
    try {
      await _player.stop();
      await _player.play(AssetSource(pack.audioPath(voice, id)));
    } catch (_) {}
  }
}

class AppScope extends InheritedNotifier<AppState> {
  const AppScope({super.key, required AppState state, required super.child}) : super(notifier: state);
  static AppState of(BuildContext c) => c.dependOnInheritedWidgetOfExactType<AppScope>()!.notifier!;
}

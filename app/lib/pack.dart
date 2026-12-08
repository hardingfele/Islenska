// A language pack: everything the app knows about one language, loaded from
// assets/packs/<code>/. Adding a language means adding a folder, not code.
import 'dart:convert';
import 'package:flutter/services.dart' show rootBundle;

class Voice {
  final String id, name, gender;
  Voice(this.id, this.name, this.gender);
}

class Line {
  final String speaker; // 'A' = the other person, 'U' = you
  final String text, en;
  Line(this.speaker, this.text, this.en);
  bool get isYou => speaker == 'U';
}

class Word {
  final String text, en;
  Word(this.text, this.en);
}

class Tip {
  final String en;
  final List<String> examples;
  Tip(this.en, this.examples);
}

class Scene {
  final String id, title, enTitle, setting, npcName;
  final bool intro;
  final List<Word> words;
  final List<Line> dialogue;
  final List<Line> build;
  final List<Tip> tips;
  Scene({
    required this.id,
    required this.title,
    required this.enTitle,
    required this.setting,
    required this.npcName,
    required this.intro,
    required this.words,
    required this.dialogue,
    required this.build,
    required this.tips,
  });
}

/// One word in a sentence, as tagged by the word engine (tools/morph.py).
class Token {
  final String text;
  final int? start, end;
  final String lemma, pos, lemmaKey, why, src;
  final Map<String, dynamic> f;
  final String? phraseIs, phraseEn, en;
  final int amb;
  Token.fromJson(Map<String, dynamic> j)
      : text = j['t'] ?? '',
        start = j['s'],
        end = j['e'],
        lemma = j['l'] ?? '',
        pos = j['p'] ?? '',
        lemmaKey = j['k'] ?? '',
        why = j['why'] ?? '',
        src = j['src'] ?? '',
        f = Map<String, dynamic>.from(j['f'] ?? const {}),
        phraseIs = j['ph']?['is'],
        phraseEn = j['ph']?['en'],
        en = j['en'],
        amb = j['amb'] ?? 0;
  bool get isPunct => pos == 'punct';
  String? get grammaticalCase => f['case'] as String?;
  bool get guessed => src == 'guess' && amb > 1;
}

class Lemma {
  final String lemma, cat;
  final String? en, gender;
  final Map<String, String> forms;
  Lemma.fromJson(Map<String, dynamic> j)
      : lemma = j['l'] ?? '',
        cat = j['c'] ?? '',
        en = j['en'],
        gender = j['gender'],
        forms = Map<String, String>.from(j['forms'] ?? const {});
}

class Pack {
  final String code, name, nativeName, credits;
  final List<Voice> voices;
  final List<Scene> scenes;
  final Map<String, String> ids; // sentence text -> audio clip id
  final Map<String, List<Token>> tokens; // sentence text -> tagged words
  final Map<String, Lemma> lemmas;
  Pack({
    required this.code,
    required this.name,
    required this.nativeName,
    required this.credits,
    required this.voices,
    required this.scenes,
    required this.ids,
    required this.tokens,
    required this.lemmas,
  });

  String? clip(String text) => ids[text];
  String audioPath(String voice, String clipId) => 'packs/$code/audio/$voice/$clipId.mp3';

  static Future<List<String>> available() async {
    final j = jsonDecode(await rootBundle.loadString('assets/packs/index.json'));
    return List<String>.from(j['packs']);
  }

  static Future<Pack> load(String code) async {
    Future<dynamic> read(String f) async =>
        jsonDecode(await rootBundle.loadString('assets/packs/$code/$f'));
    final manifest = await read('manifest.json');
    final scenesJ = await read('scenes.json');
    final idsJ = await read('ids.json');
    final morphJ = await read('morph.json');
    final lemmasJ = await read('lemmas.json');

    List<Line> lines(dynamic xs, {String? speaker}) => [
          for (final l in (xs ?? const []))
            Line(speaker ?? (l['spk'] ?? 'A'), l['is'] ?? '', l['en'] ?? '')
        ];

    final scenes = <Scene>[
      for (final s in scenesJ['scenes'])
        Scene(
          id: s['id'] ?? '',
          title: s['is_title'] ?? '',
          enTitle: s['en_title'] ?? '',
          setting: s['setting'] ?? '',
          npcName: (s['npc']?['en'] ?? s['npc']?['role'] ?? 'Them').toString(),
          intro: s['intro'] == true,
          words: [for (final w in (s['words'] ?? const [])) Word(w['is'] ?? '', w['en'] ?? '')],
          dialogue: lines(s['dialogue']),
          build: lines(s['build'], speaker: 'U'),
          tips: [
            for (final t in (s['tips'] ?? const []))
              Tip(t['en'] ?? '', List<String>.from(t['ex'] ?? const []))
          ],
        )
    ];

    final tokens = <String, List<Token>>{};
    (morphJ['texts'] as Map<String, dynamic>).forEach((_, e) {
      tokens[e['text']] = [for (final t in e['toks']) Token.fromJson(Map<String, dynamic>.from(t))];
    });
    final lemmas = <String, Lemma>{};
    (lemmasJ['lemmas'] as Map<String, dynamic>).forEach((k, v) {
      lemmas[k] = Lemma.fromJson(Map<String, dynamic>.from(v));
    });

    return Pack(
      code: manifest['code'],
      name: manifest['name'],
      nativeName: manifest['native'],
      credits: manifest['credits'] ?? '',
      voices: [for (final v in manifest['voices']) Voice(v['id'], v['name'], v['g'])],
      scenes: scenes,
      ids: Map<String, String>.from(idsJ),
      tokens: tokens,
      lemmas: lemmas,
    );
  }
}

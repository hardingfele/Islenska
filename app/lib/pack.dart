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

class Chapter {
  final String id, title, enTitle, place;
  final List<String> sceneIds;
  Chapter(this.id, this.title, this.enTitle, this.place, this.sceneIds);
}

class LearnerPath {
  final String id, en, note;
  final List<String> chapters;
  LearnerPath(this.id, this.en, this.note, this.chapters);
}

class SoundPair {
  final String a, aEn, b, bEn;
  SoundPair(this.a, this.aEn, this.b, this.bEn);
}

class SoundUnit {
  final String id, title, enTitle, en;
  final List<String> examples;
  final List<SoundPair> pairs;
  SoundUnit(this.id, this.title, this.enTitle, this.en, this.examples, this.pairs);
}

class YuleLad {
  final int day;
  final String name, en;
  final List<Line> lines;
  YuleLad(this.day, this.name, this.en, this.lines);
}

class GrammarTable {
  final String caption;
  final List<String> head;
  final List<List<String>> rows;
  GrammarTable(this.caption, this.head, this.rows);
}

class QuizItem {
  final String q, why;
  final List<String> options;
  final int answer;
  QuizItem(this.q, this.options, this.answer, this.why);
}

class GrammarLesson {
  final String id, title, intro;
  final List<GrammarTable> tables;
  final List<Line> examples;
  final List<QuizItem> quiz;
  GrammarLesson(this.id, this.title, this.intro, this.tables, this.examples, this.quiz);
}

class VocabCategory {
  final String title;
  final List<Word> words;
  final List<String> notes;
  VocabCategory(this.title, this.words, this.notes);
}

class Reading {
  final String title, level;
  final List<Line> sentences;
  Reading(this.title, this.level, this.sentences);
}

class Scene {
  final String id, title, enTitle, setting, npcName, chapter;
  final String? focusTitle, focusEn;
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
    required this.chapter,
    this.focusTitle,
    this.focusEn,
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
  final List<Chapter> chapters;
  final List<LearnerPath> paths;
  final List<SoundUnit> sounds;
  final List<YuleLad> yule;
  final List<GrammarLesson> grammar;
  final List<VocabCategory> vocab;
  final List<Reading> readings;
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
    required this.chapters,
    required this.paths,
    required this.sounds,
    required this.yule,
    required this.grammar,
    required this.vocab,
    required this.readings,
    required this.ids,
    required this.tokens,
    required this.lemmas,
  });

  String? clip(String text) => ids[text];
  Scene scene(String id) => scenes.firstWhere((s) => s.id == id);
  Chapter chapterOf(Scene s) => chapters.firstWhere((c) => c.id == s.chapter, orElse: () => chapters.first);
  LearnerPath path(String id) => paths.firstWhere((p) => p.id == id, orElse: () => paths.last);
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
    final refJ = await read('reference.json');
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
          chapter: s['chapter'] ?? '',
          focusTitle: s['focus']?['t'],
          focusEn: s['focus']?['en'],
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
      chapters: [
        for (final c in (scenesJ['chapters'] ?? const []))
          Chapter(c['id'], c['is_title'], c['en_title'], c['place'] ?? '', List<String>.from(c['scenes']))
      ],
      paths: [
        for (final p in (scenesJ['paths'] ?? const []))
          LearnerPath(p['id'], p['en'], p['note'] ?? '', List<String>.from(p['chapters']))
      ],
      sounds: [
        for (final u in (scenesJ['sounds'] ?? const []))
          SoundUnit(u['id'], u['is_title'], u['en_title'], u['en'], List<String>.from(u['ex'] ?? const []), [
            for (final p in (u['pairs'] ?? const [])) SoundPair(p['a'], p['a_en'], p['b'], p['b_en'])
          ])
      ],
      yule: [
        for (final y in (scenesJ['yule'] ?? const []))
          YuleLad(y['day'], y['name'], y['en'], [for (final l in y['lines']) Line('A', l['is'], l['en'])])
      ],
      grammar: [
        for (final g in (refJ['grammar'] ?? const []))
          GrammarLesson(
            g['id'] ?? '',
            g['title'] ?? '',
            g['intro'] ?? '',
            [
              for (final t in (g['tables'] ?? const []))
                GrammarTable(t['caption'] ?? '', List<String>.from(t['head'] ?? const []),
                    [for (final r in (t['rows'] ?? const [])) List<String>.from(r)])
            ],
            [for (final e in (g['examples'] ?? const [])) Line('A', e['is'] ?? '', e['en'] ?? '')],
            [
              for (final q in (g['quiz'] ?? const []))
                QuizItem(q['q'] ?? '', List<String>.from(q['opts'] ?? const []), q['a'] ?? 0, q['why'] ?? '')
            ],
          )
      ],
      vocab: [
        for (final c in (refJ['vocab'] ?? const []))
          VocabCategory(c['cat'] ?? '', [for (final w in (c['items'] ?? const [])) Word(w['is'] ?? '', w['en'] ?? '')],
              [for (final w in (c['items'] ?? const [])) (w['note'] ?? '').toString()])
      ],
      readings: [
        for (final r in (refJ['reading'] ?? const []))
          Reading(r['title'] ?? '', r['level'] ?? '',
              [for (final l in (r['sentences'] ?? const [])) Line(l['spk'] ?? 'A', l['is'] ?? '', l['en'] ?? '')])
      ],
      ids: Map<String, String>.from(idsJ),
      tokens: tokens,
      lemmas: lemmas,
    );
  }
}

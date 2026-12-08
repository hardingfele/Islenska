// Builds the daily review: words from finished scenes, "why this case?" questions,
// and sound pairs, scheduled by spaced repetition (AppState.srs).
import 'dart:math';
import 'pack.dart';
import 'state.dart';

enum CardKind { wordToEn, enToWord, grammaticalCase, soundPair }

class ReviewCard {
  final String key;
  final CardKind kind;
  final String prompt; // what's shown or played
  final String? sentence; // for case cards: the whole sentence
  final Token? token; // for case cards: the word asked about
  final List<String> options;
  final int answer;
  final String? explain;
  final String? audio; // text whose clip to play
  ReviewCard({
    required this.key,
    required this.kind,
    required this.prompt,
    required this.options,
    required this.answer,
    this.sentence,
    this.token,
    this.explain,
    this.audio,
  });
}

const caseNames = {'nf': 'nominative', 'þf': 'accusative', 'þgf': 'dative', 'ef': 'genitive'};
const _caseRoles = {'prep', 'obj', 'subj', 'poss', 'time', 'age', 'agree', 'prd'};

class Review {
  final AppState app;
  final _rng = Random();
  Review(this.app);

  Pack get pack => app.pack;

  List<Scene> get _done => [for (final s in app.sceneOrder) if (app.completed.contains(s.id)) s];

  /// Every item the learner could review: words, case questions and sound pairs.
  Map<String, ReviewCard Function()> pool() {
    final out = <String, ReviewCard Function()>{};
    final done = _done;
    final allWords = [for (final s in pack.scenes) ...s.words];
    for (final s in done) {
      for (final w in s.words) {
        out['w|${w.text}'] = () => _wordCard(w, allWords);
      }
      for (final l in [...s.dialogue, ...s.build]) {
        final toks = pack.tokens[l.text];
        if (toks == null) continue;
        for (var i = 0; i < toks.length; i++) {
          final t = toks[i];
          final r = t.f['case'];
          if (r == null || t.src == 'guess' || t.amb > 1 || t.why.isEmpty) continue;
          if (!_caseRoleOk(t)) continue;
          out['c|${l.text}|$i'] = () => _caseCard(l, t, i);
        }
      }
    }
    for (final u in pack.sounds) {
      if (!app.soundsOpened.contains(u.id)) continue;
      for (var i = 0; i < u.pairs.length; i++) {
        out['p|${u.id}|$i'] = () => _pairCard(u, i);
      }
    }
    return out;
  }

  bool _caseRoleOk(Token t) {
    // skip words whose role the engine didn't record; keep the clear ones
    return t.why.contains('because') || t.why.contains('object') || t.why.contains('subject') ||
        t.why.contains('agrees') || t.why.contains('whose') || t.why.contains('long') || t.why.contains('age') ||
        _caseRoles.contains(t.pos);
  }

  /// Today's session: due items first, then a few new ones.
  List<ReviewCard> session() {
    final goal = app.goalMinutes;
    final total = goal <= 5 ? 10 : (goal <= 10 ? 18 : 26);
    final newMax = goal <= 5 ? 4 : (goal <= 10 ? 7 : 10);
    final today = dayNumber();
    final p = pool();
    final due = p.keys.where((k) => app.srs[k] != null && app.srs[k]!.due <= today).toList()
      ..sort((a, b) => app.srs[a]!.due.compareTo(app.srs[b]!.due));
    final fresh = p.keys.where((k) => app.srs[k] == null).toList();
    // introduce words before their case questions, in course order
    fresh.sort((a, b) => (a.startsWith('w') ? 0 : 1).compareTo(b.startsWith('w') ? 0 : 1));
    final picked = <String>[...due.take(total)];
    for (final k in fresh) {
      if (picked.length >= total || picked.length - due.length >= newMax) break;
      picked.add(k);
    }
    picked.shuffle(_rng);
    return [for (final k in picked) p[k]!()];
  }

  /// A short run of case questions for the case game (no scheduling needed).
  List<ReviewCard> caseGame([int n = 10]) {
    final keys = pool().entries.where((e) => e.key.startsWith('c|')).toList()..shuffle(_rng);
    return [for (final e in keys.take(n)) e.value()];
  }

  ReviewCard _wordCard(Word w, List<Word> all) {
    final reps = app.srs['w|${w.text}']?.reps ?? 0;
    final others = (all.where((x) => x.en != w.en && x.text != w.text).toList()..shuffle(_rng)).take(3).toList();
    if (reps.isEven) {
      final opts = [w.en, ...others.map((x) => x.en)]..shuffle(_rng);
      return ReviewCard(
          key: 'w|${w.text}', kind: CardKind.wordToEn, prompt: w.text, options: opts, answer: opts.indexOf(w.en), audio: w.text);
    }
    final opts = [w.text, ...others.map((x) => x.text)]..shuffle(_rng);
    return ReviewCard(
        key: 'w|${w.text}', kind: CardKind.enToWord, prompt: w.en, options: opts, answer: opts.indexOf(w.text), audio: w.text);
  }

  ReviewCard _caseCard(Line l, Token t, int i) {
    final opts = ['nf', 'þf', 'þgf', 'ef'];
    return ReviewCard(
      key: 'c|${l.text}|$i',
      kind: CardKind.grammaticalCase,
      prompt: t.text,
      sentence: l.text,
      token: t,
      options: [for (final o in opts) caseNames[o]!],
      answer: opts.indexOf(t.f['case']),
      explain: t.why,
      audio: l.text,
    );
  }

  ReviewCard _pairCard(SoundUnit u, int i) {
    final p = u.pairs[i];
    final first = _rng.nextBool();
    final said = first ? p.a : p.b;
    final opts = ['${p.a} — ${p.aEn}', '${p.b} — ${p.bEn}'];
    return ReviewCard(
      key: 'p|${u.id}|$i',
      kind: CardKind.soundPair,
      prompt: 'Which word did you hear?',
      options: opts,
      answer: first ? 0 : 1,
      explain: u.en,
      audio: said,
    );
  }
}

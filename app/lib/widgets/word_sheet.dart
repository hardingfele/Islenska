import 'package:flutter/material.dart';
import '../pack.dart';
import '../state.dart';
import '../theme.dart';

const _cases = {'nf': 'nominative', 'þf': 'accusative', 'þgf': 'dative', 'ef': 'genitive'};
const _caseMarks = {'nf': 'NF', 'þf': 'ÞF', 'þgf': 'ÞGF', 'ef': 'EF'};
const _genders = {'kk': 'masculine', 'kvk': 'feminine', 'hk': 'neuter'};
const _numbers = {'et': 'singular', 'ft': 'plural'};
const _pos = {
  'no': 'noun', 'so': 'verb', 'lo': 'adjective', 'fn': 'pronoun', 'pfn': 'pronoun', 'fs': 'preposition',
  'ao': 'adverb', 'st': 'conjunction', 'uh': 'interjection', 'to': 'number', 'töl': 'number',
  'nhm': 'infinitive marker', 'person': 'name', 'gr': 'article',
};

Future<void> showWordSheet(BuildContext context, Token t) {
  final app = AppScope.of(context);
  app.markSeen(t.lemmaKey);
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    builder: (_) => AppScope(state: app, child: _WordSheet(t)),
  );
}

class _WordSheet extends StatelessWidget {
  final Token t;
  const _WordSheet(this.t);

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final p = app.palette;
    final lemma = app.pack.lemmas[t.lemmaKey];
    final en = t.en ?? lemma?.en;
    final f = t.f;
    final tags = <Widget>[
      if (f['case'] != null) _tag(p, _cases[f['case']] ?? '', fill: p.caseColor(f['case'])),
      if (f['gender'] != null) _tag(p, _genders[f['gender']] ?? ''),
      if (f['num'] != null) _tag(p, _numbers[f['num']] ?? ''),
      if (f['def'] == true) _tag(p, 'with “the”'),
      if (f['tense'] != null) _tag(p, f['tense'] == 'nt' ? 'present' : 'past'),
      if (f['mood'] != null && f['mood'] != 'indicative') _tag(p, '${f['mood']}'),
      if (f['form'] != null) _tag(p, '${f['form']}'),
    ];
    final body = TextStyle(color: p.ink, fontSize: 15, height: 1.4);

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.62,
      maxChildSize: 0.92,
      minChildSize: 0.3,
      builder: (context, scroll) => ListView(
        controller: scroll,
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
        children: [
          Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
            Flexible(child: Text(t.text, style: display(p, 34, color: p.ink))),
            const SizedBox(width: 10),
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Text(_pos[t.pos] ?? t.pos, style: TextStyle(color: p.ink2, fontSize: 15)),
            ),
            const Spacer(),
            if (app.canPlay(t.text) || app.canPlay(t.lemma))
              IconButton.filledTonal(
                onPressed: () => app.play(app.canPlay(t.text) ? t.text : t.lemma),
                icon: const Icon(Icons.volume_up_rounded),
                tooltip: 'Listen',
              ),
          ]),
          const SizedBox(height: 4),
          Text.rich(
            TextSpan(style: TextStyle(color: p.ink2, fontSize: 15), children: [
              if (t.lemma.isNotEmpty && t.lemma.toLowerCase() != t.text.toLowerCase()) ...[
                const TextSpan(text: 'from '),
                TextSpan(text: t.lemma, style: TextStyle(color: p.ink, fontWeight: FontWeight.w600)),
                const TextSpan(text: ' · '),
              ],
              TextSpan(text: en ?? 'no meaning yet'),
            ]),
          ),
          if (tags.isNotEmpty) ...[
            const SizedBox(height: 12),
            Wrap(spacing: 6, runSpacing: 6, children: tags),
          ],
          if (t.why.isNotEmpty) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
              decoration: BoxDecoration(
                color: p.panel,
                borderRadius: BorderRadius.circular(10),
                border: Border(left: BorderSide(color: p.accent, width: 4)),
              ),
              child: Text(t.why, style: body),
            ),
          ],
          if (t.phraseIs != null) ...[
            const SizedBox(height: 10),
            Text('Part of “${t.phraseIs}” = ${t.phraseEn}', style: TextStyle(color: p.ink2, fontSize: 14)),
          ],
          if (t.guessed) ...[
            const SizedBox(height: 8),
            Text('Best guess: this word could be read ${t.amb} ways here.',
                style: TextStyle(color: p.caseColor('þgf'), fontSize: 13)),
          ],
          if (lemma != null && lemma.forms.isNotEmpty) ...[
            const SizedBox(height: 18),
            _FormsTable(lemma: lemma, token: t),
          ],
        ],
      ),
    );
  }

  Widget _tag(Palette p, String s, {Color? fill}) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: fill ?? p.panel,
          borderRadius: BorderRadius.circular(99),
          border: fill == null ? Border.all(color: p.line) : null,
        ),
        child: Text(s,
            style: TextStyle(
                fontSize: 13,
                fontWeight: fill == null ? FontWeight.w500 : FontWeight.w700,
                color: fill == null ? p.ink : const Color(0xFF0B1B31))),
      );
}

/// Inflection table for the word's lemma, with the form in the sentence highlighted.
class _FormsTable extends StatefulWidget {
  final Lemma lemma;
  final Token token;
  const _FormsTable({required this.lemma, required this.token});
  @override
  State<_FormsTable> createState() => _FormsTableState();
}

class _FormsTableState extends State<_FormsTable> {
  late String number = (widget.token.f['num'] as String?) ?? 'et';

  bool _hit(String? form) => form != null && form.toLowerCase() == widget.token.text.toLowerCase();

  @override
  Widget build(BuildContext context) {
    final p = AppScope.of(context).palette;
    final l = widget.lemma;
    final F = l.forms;
    final head = TextStyle(color: p.ink2, fontSize: 12);
    Widget cell(String? v, {bool hit = false}) => Container(
          padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 6),
          decoration: hit
              ? BoxDecoration(color: p.accent.withValues(alpha: 0.25), borderRadius: BorderRadius.circular(4))
              : null,
          child: Text(v ?? '–',
              style: TextStyle(color: p.ink, fontSize: 14, fontWeight: hit ? FontWeight.w700 : FontWeight.w400)),
        );
    Widget label(String s) => Padding(padding: const EdgeInsets.symmetric(vertical: 6), child: Text(s, style: head));
    TableRow row(List<Widget> c) =>
        TableRow(decoration: BoxDecoration(border: Border(bottom: BorderSide(color: p.line))), children: c);
    Widget title(String s) =>
        Padding(padding: const EdgeInsets.only(bottom: 6), child: Text(s, style: TextStyle(color: p.ink2, fontSize: 13, fontWeight: FontWeight.w600)));

    final c = widget.token.f['case'] as String?;
    final cm = c == null ? null : _caseMarks[c];

    // verbs
    if (l.cat == 'so') {
      const persons = [
        ['1P-ET', 'ég'], ['2P-ET', 'þú'], ['3P-ET', 'hann / hún'],
        ['1P-FT', 'við'], ['2P-FT', 'þið'], ['3P-FT', 'þeir / þær / þau'],
      ];
      final extras = [
        ['GM-NH', 'infinitive'], ['GM-SAGNB', 'supine'], ['GM-BH-ST', 'imperative'], ['LHÞT-SB-KK-NFET', 'past participle'],
      ].where((e) => F[e[0]] != null).map((e) => '${e[1]}: ${F[e[0]]}').join('  ·  ');
      return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        title('Conjugation'),
        Table(columnWidths: const {0: FlexColumnWidth(1.3)}, children: [
          row([label(''), label('present'), label('past')]),
          for (final pr in persons)
            row([
              label(pr[1]),
              cell(F['GM-FH-NT-${pr[0]}'], hit: _hit(F['GM-FH-NT-${pr[0]}'])),
              cell(F['GM-FH-ÞT-${pr[0]}'], hit: _hit(F['GM-FH-ÞT-${pr[0]}'])),
            ]),
        ]),
        const SizedBox(height: 8),
        Text(extras, style: TextStyle(color: p.ink2, fontSize: 13)),
      ]);
    }

    // nouns and names
    if (_genders.containsKey(l.cat) || l.cat == 'person') {
      final tnum = widget.token.f['num'];
      final def = widget.token.f['def'] == true;
      bool on(String m, String n, bool d) => cm == m && tnum == n && def == d && _hit(F[m + (n == 'et' ? 'ET' : 'FT') + (d ? 'gr' : '')]);
      return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        title('All forms'),
        Table(columnWidths: const {0: FlexColumnWidth(1.4)}, children: [
          row([label(''), label('one'), label('the one'), label('many'), label('the many')]),
          for (final e in _caseMarks.entries)
            row([
              label(_cases[e.key]!),
              cell(F['${e.value}ET'], hit: on(e.value, 'et', false)),
              cell(F['${e.value}ETgr'], hit: on(e.value, 'et', true)),
              cell(F['${e.value}FT'], hit: on(e.value, 'ft', false)),
              cell(F['${e.value}FTgr'], hit: on(e.value, 'ft', true)),
            ]),
        ]),
      ]);
    }

    // personal pronouns
    if (l.cat == 'pfn') {
      return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        title('All forms'),
        Table(columnWidths: const {0: FlexColumnWidth(1.4)}, children: [
          row([label(''), label('singular'), label('plural')]),
          for (final e in _caseMarks.entries)
            row([label(_cases[e.key]!), cell(F['${e.value}ET'], hit: _hit(F['${e.value}ET'])), cell(F['${e.value}FT'], hit: _hit(F['${e.value}FT']))]),
        ]),
      ]);
    }

    // adjectives and gendered pronouns/numbers
    final prefix = l.cat == 'lo' ? 'FSB-' : '';
    if (F.keys.any((k) => k.startsWith('${prefix}KK-'))) {
      final n = number == 'ft' ? 'FT' : 'ET';
      final g = widget.token.f['gender'];
      bool on(String gm, String m) => cm == m && (g == null || _genders.keys.elementAt(['KK', 'KVK', 'HK'].indexOf(gm)) == g) && _hit(F['$prefix$gm-$m$n']);
      return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          title(l.cat == 'lo' ? 'All forms (strong)' : 'All forms'),
          const Spacer(),
          SegmentedButton<String>(
            showSelectedIcon: false,
            segments: const [ButtonSegment(value: 'et', label: Text('one')), ButtonSegment(value: 'ft', label: Text('many'))],
            selected: {number},
            onSelectionChanged: (s) => setState(() => number = s.first),
          ),
        ]),
        Table(columnWidths: const {0: FlexColumnWidth(1.4)}, children: [
          row([label(''), label('masc.'), label('fem.'), label('neut.')]),
          for (final e in _caseMarks.entries)
            row([
              label(_cases[e.key]!),
              for (final gm in const ['KK', 'KVK', 'HK']) cell(F['$prefix$gm-${e.value}$n'], hit: on(gm, e.value)),
            ]),
        ]),
      ]);
    }
    return const SizedBox.shrink();
  }
}

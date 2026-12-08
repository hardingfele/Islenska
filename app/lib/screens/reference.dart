import 'package:flutter/material.dart';
import '../pack.dart';
import '../state.dart';
import '../theme.dart';
import '../widgets/tappable_text.dart';

/// Look-it-up section: grammar lessons, word lists and short readings.
class ReferenceScreen extends StatelessWidget {
  const ReferenceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final p = app.palette;
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: p.bg,
          foregroundColor: p.onBg,
          title: const Text('Look it up'),
          bottom: TabBar(
            labelColor: p.onBg,
            unselectedLabelColor: p.onBg2,
            indicatorColor: p.accent,
            tabs: const [Tab(text: 'Grammar'), Tab(text: 'Words'), Tab(text: 'Reading')],
          ),
        ),
        body: TabBarView(children: [
          _list(context, [
            for (final g in app.pack.grammar)
              _row(p, g.title, g.intro, () => _push(context, _GrammarScreen(lesson: g))),
          ]),
          _list(context, [
            for (final c in app.pack.vocab)
              _row(p, c.title, '${c.words.length} words', () => _push(context, _VocabScreen(cat: c))),
          ]),
          _list(context, [
            for (final r in app.pack.readings)
              _row(p, r.title, '${r.level} · ${r.sentences.length} lines', () => _push(context, _ReadingScreen(reading: r))),
          ]),
        ]),
      ),
    );
  }

  void _push(BuildContext c, Widget w) => Navigator.push(c, MaterialPageRoute(builder: (_) => w));

  Widget _list(BuildContext context, List<Widget> rows) =>
      ListView(padding: const EdgeInsets.fromLTRB(16, 12, 16, 24), children: rows);

  Widget _row(Palette p, String title, String sub, VoidCallback onTap) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Material(
          color: p.panel,
          borderRadius: BorderRadius.circular(16),
          child: ListTile(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            title: Text(title, style: TextStyle(color: p.ink, fontWeight: FontWeight.w600)),
            subtitle: Text(sub, maxLines: 2, overflow: TextOverflow.ellipsis, style: TextStyle(color: p.ink2)),
            trailing: Icon(Icons.chevron_right_rounded, color: p.ink2),
            onTap: onTap,
          ),
        ),
      );
}

Widget _sentence(BuildContext context, Line l, {bool showEnglish = true}) {
  final app = AppScope.of(context);
  final p = app.palette;
  return Container(
    margin: const EdgeInsets.only(bottom: 10),
    padding: const EdgeInsets.fromLTRB(14, 10, 6, 10),
    decoration: BoxDecoration(color: p.panel, borderRadius: BorderRadius.circular(14)),
    child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Expanded(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          TappableText(l.text, style: display(p, 20, weight: FontWeight.w500, color: p.ink)),
          if (showEnglish) Text(l.en, style: TextStyle(color: p.ink2, fontSize: 14)),
        ]),
      ),
      if (app.canPlay(l.text))
        IconButton(icon: Icon(Icons.volume_up_rounded, color: p.accent), onPressed: () => app.play(l.text)),
    ]),
  );
}

class _GrammarScreen extends StatefulWidget {
  final GrammarLesson lesson;
  const _GrammarScreen({required this.lesson});
  @override
  State<_GrammarScreen> createState() => _GrammarScreenState();
}

class _GrammarScreenState extends State<_GrammarScreen> {
  final Map<int, int> picked = {};

  @override
  Widget build(BuildContext context) {
    final p = AppScope.of(context).palette;
    final g = widget.lesson;
    return Scaffold(
      appBar: AppBar(backgroundColor: p.bg, foregroundColor: p.onBg),
      body: ListView(padding: const EdgeInsets.fromLTRB(20, 0, 20, 28), children: [
        Text(g.title, style: display(p, 28)),
        const SizedBox(height: 10),
        Text(g.intro, style: TextStyle(color: p.onBg, fontSize: 16, height: 1.45)),
        for (final t in g.tables) ...[
          const SizedBox(height: 18),
          if (t.caption.isNotEmpty)
            Text(t.caption, style: TextStyle(color: p.onBg2, fontSize: 13, fontWeight: FontWeight.w600)),
          const SizedBox(height: 6),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: DataTable(
              headingRowHeight: 36,
              dataRowMinHeight: 34,
              dataRowMaxHeight: 52,
              columnSpacing: 18,
              headingTextStyle: TextStyle(color: p.onBg2, fontSize: 12, fontWeight: FontWeight.w600),
              dataTextStyle: TextStyle(color: p.onBg, fontSize: 14),
              columns: [for (final h in t.head) DataColumn(label: Text(h))],
              rows: [
                for (final r in t.rows)
                  DataRow(cells: [
                    for (var i = 0; i < t.head.length; i++) DataCell(Text(i < r.length ? r[i] : '')),
                  ]),
              ],
            ),
          ),
        ],
        if (g.examples.isNotEmpty) ...[
          const SizedBox(height: 18),
          Text('Examples', style: TextStyle(color: p.onBg2, fontSize: 13, fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          for (final e in g.examples) _sentence(context, e),
        ],
        if (g.quiz.isNotEmpty) ...[
          const SizedBox(height: 18),
          Text('Check yourself', style: TextStyle(color: p.onBg2, fontSize: 13, fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          for (var i = 0; i < g.quiz.length; i++) _quiz(p, i, g.quiz[i]),
        ],
      ]),
    );
  }

  Widget _quiz(Palette p, int i, QuizItem q) {
    final chosen = picked[i];
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: p.panel, borderRadius: BorderRadius.circular(14)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(q.q, style: display(p, 19, weight: FontWeight.w500, color: p.ink)),
        const SizedBox(height: 8),
        Wrap(spacing: 8, runSpacing: 8, children: [
          for (var k = 0; k < q.options.length; k++)
            ChoiceChip(
              label: Text(q.options[k]),
              selected: chosen == k,
              selectedColor: k == q.answer ? p.accent.withValues(alpha: 0.4) : const Color(0x55E05A5A),
              onSelected: chosen == null ? (_) => setState(() => picked[i] = k) : null,
            ),
        ]),
        if (chosen != null) ...[
          const SizedBox(height: 8),
          Text((chosen == q.answer ? 'Right. ' : 'Not quite: it\'s ${q.options[q.answer]}. ') + q.why,
              style: TextStyle(color: p.ink2, fontSize: 14)),
        ],
      ]),
    );
  }
}

class _VocabScreen extends StatelessWidget {
  final VocabCategory cat;
  const _VocabScreen({required this.cat});

  @override
  Widget build(BuildContext context) {
    final p = AppScope.of(context).palette;
    return Scaffold(
      appBar: AppBar(backgroundColor: p.bg, foregroundColor: p.onBg, title: Text(cat.title)),
      body: ListView(padding: const EdgeInsets.fromLTRB(16, 8, 16, 24), children: [
        for (var i = 0; i < cat.words.length; i++)
          _sentence(context,
              Line('A', cat.words[i].text, cat.words[i].en + (cat.notes[i].isEmpty ? '' : '  ·  ${cat.notes[i]}'))),
      ]),
    );
  }
}

class _ReadingScreen extends StatefulWidget {
  final Reading reading;
  const _ReadingScreen({required this.reading});
  @override
  State<_ReadingScreen> createState() => _ReadingScreenState();
}

class _ReadingScreenState extends State<_ReadingScreen> {
  bool english = false;

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final p = app.palette;
    final r = widget.reading;
    return Scaffold(
      appBar: AppBar(backgroundColor: p.bg, foregroundColor: p.onBg, actions: [
        TextButton(
          onPressed: () => setState(() => english = !english),
          child: Text(english ? 'Hide English' : 'Show English', style: TextStyle(color: p.accent)),
        ),
      ]),
      body: ListView(padding: const EdgeInsets.fromLTRB(16, 0, 16, 24), children: [
        Text(r.title, style: display(p, 28)),
        Text(r.level, style: TextStyle(color: p.onBg2)),
        const SizedBox(height: 14),
        for (final l in r.sentences) _sentence(context, l, showEnglish: english || app.showEnglish),
      ]),
    );
  }
}

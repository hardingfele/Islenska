import 'package:flutter/material.dart';
import '../pack.dart';
import '../state.dart';
import '../theme.dart';
import '../widgets/record_compare.dart';
import '../widgets/tappable_text.dart';

/// Story mode: meet the words, then live the conversation one line at a time.
class SceneScreen extends StatefulWidget {
  final Scene scene;
  const SceneScreen({super.key, required this.scene});
  @override
  State<SceneScreen> createState() => _SceneScreenState();
}

enum _Stage { intro, talk, turn, tips, done }

class _SceneScreenState extends State<SceneScreen> {
  _Stage stage = _Stage.intro;
  int shown = 0; // dialogue lines revealed
  int turn = 0; // "your turn" prompt
  bool revealed = false;
  final Set<int> english = {}; // lines with English revealed
  final scroll = ScrollController();

  Scene get s => widget.scene;

  int get totalSteps => 1 + s.dialogue.length + s.build.length + (s.tips.isEmpty ? 0 : 1);
  int get step => switch (stage) {
        _Stage.intro => 0,
        _Stage.talk => shown,
        _Stage.turn => s.dialogue.length + turn + 1,
        _Stage.tips => s.dialogue.length + s.build.length + 1,
        _Stage.done => totalSteps,
      };

  void _next() {
    final app = AppScope.of(context);
    setState(() {
      if (stage == _Stage.intro) {
        stage = s.dialogue.isEmpty ? _Stage.done : _Stage.talk;
        shown = s.dialogue.isEmpty ? 0 : 1;
      } else if (stage == _Stage.talk && shown < s.dialogue.length) {
        shown++;
      } else if (stage == _Stage.talk && s.build.isNotEmpty) {
        stage = _Stage.turn;
        turn = 0;
        revealed = false;
      } else if (stage == _Stage.turn && turn + 1 < s.build.length) {
        turn++;
        revealed = false;
      } else if (stage == _Stage.talk || stage == _Stage.turn) {
        stage = s.tips.isEmpty ? _Stage.done : _Stage.tips;
      } else if (stage == _Stage.tips) {
        stage = _Stage.done;
      }
    });
    if (stage == _Stage.talk) {
      final line = s.dialogue[shown - 1];
      if (app.autoPlay) app.play(line.text);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (scroll.hasClients) {
          scroll.animateTo(scroll.position.maxScrollExtent,
              duration: const Duration(milliseconds: 300), curve: Curves.easeOut);
        }
      });
    }
    if (stage == _Stage.done) app.complete(s);
  }

  @override
  void dispose() {
    scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final p = app.palette;
    final label = switch (stage) {
      _Stage.intro => 'Start the conversation',
      _Stage.talk => 'Continue',
      _Stage.turn => revealed ? 'Next' : 'Skip',
      _Stage.tips => 'Finish',
      _Stage.done => 'Back to the journey',
    };

    return Scaffold(
      appBar: AppBar(
        backgroundColor: p.bg,
        foregroundColor: p.onBg,
        elevation: 0,
        titleSpacing: 0,
        title: ClipRRect(
          borderRadius: BorderRadius.circular(99),
          child: LinearProgressIndicator(
            value: step / totalSteps,
            minHeight: 8,
            backgroundColor: p.line,
            color: p.accent,
          ),
        ),
        actions: const [SizedBox(width: 20)],
      ),
      body: SafeArea(
        child: Column(children: [
          Expanded(
            child: switch (stage) {
              _Stage.intro => _intro(p),
              _Stage.talk => _talk(p),
              _Stage.turn => _turn(p),
              _Stage.tips => _tips(p),
              _Stage.done => _done(p),
            },
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            child: FilledButton(
              onPressed: stage == _Stage.done ? () => Navigator.pop(context) : _next,
              child: Text(label),
            ),
          ),
        ]),
      ),
    );
  }

  Widget _intro(Palette p) {
    final app = AppScope.of(context);
    return ListView(padding: const EdgeInsets.fromLTRB(20, 8, 20, 16), children: [
      Text(s.title, style: display(p, 32)),
      const SizedBox(height: 4),
      Text(s.enTitle, style: TextStyle(color: p.onBg2, fontSize: 16)),
      const SizedBox(height: 14),
      Text(s.setting, style: TextStyle(color: p.onBg, fontSize: 16, height: 1.45)),
      if (s.focusTitle != null) ...[
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: p.panel,
            borderRadius: BorderRadius.circular(16),
            border: Border(left: BorderSide(color: p.accent, width: 4)),
          ),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Pattern', style: TextStyle(color: p.accent, fontSize: 12, fontWeight: FontWeight.w700)),
            const SizedBox(height: 2),
            Text(s.focusTitle!, style: display(p, 19, color: p.ink)),
            if (s.focusEn != null) Text(s.focusEn!, style: TextStyle(color: p.ink2, fontSize: 14, height: 1.4)),
          ]),
        ),
      ],
      if (s.words.isNotEmpty) ...[
        const SizedBox(height: 22),
        Text('Words you\'ll need — tap to hear, tap a word for more',
            style: TextStyle(color: p.onBg2, fontSize: 13, fontWeight: FontWeight.w600)),
        const SizedBox(height: 10),
        Wrap(spacing: 8, runSpacing: 8, children: [
          for (final w in s.words)
            Material(
              color: p.panel,
              borderRadius: BorderRadius.circular(14),
              child: InkWell(
                borderRadius: BorderRadius.circular(14),
                onTap: () => app.play(w.text),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    TappableText(w.text, style: display(p, 19, weight: FontWeight.w500, color: p.ink)),
                    Text(w.en, style: TextStyle(color: p.ink2, fontSize: 13)),
                  ]),
                ),
              ),
            ),
        ]),
      ],
    ]);
  }

  Widget _talk(Palette p) {
    return ListView.builder(
      controller: scroll,
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      itemCount: shown,
      itemBuilder: (context, i) => _bubble(p, s.dialogue[i], i),
    );
  }

  Widget _bubble(Palette p, Line l, int i) {
    final app = AppScope.of(context);
    final showEn = app.showEnglish || english.contains(i);
    return Align(
      alignment: l.isYou ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 520),
        margin: EdgeInsets.only(bottom: 12, left: l.isYou ? 36 : 0, right: l.isYou ? 0 : 36),
        padding: const EdgeInsets.fromLTRB(14, 10, 8, 10),
        decoration: BoxDecoration(
          color: l.isYou ? p.accent.withValues(alpha: 0.16) : p.panel,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: l.isYou ? p.accent.withValues(alpha: 0.5) : p.line),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(l.isYou ? 'You' : s.npcName,
              style: TextStyle(color: p.ink2, fontSize: 12, fontWeight: FontWeight.w600)),
          const SizedBox(height: 2),
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Expanded(child: TappableText(l.text, style: display(p, 22, weight: FontWeight.w500, color: p.ink))),
            if (app.canPlay(l.text) && !l.isYou)
              IconButton(
                visualDensity: VisualDensity.compact,
                icon: Icon(Icons.volume_up_rounded, color: p.accent),
                tooltip: 'Listen',
                onPressed: () => app.play(l.text),
              ),
          ]),
          if (l.isYou) RecordCompare(text: l.text),
          const SizedBox(height: 4),
          GestureDetector(
            onTap: () => setState(() => english.contains(i) ? english.remove(i) : english.add(i)),
            child: Text(showEn ? l.en : 'Show English',
                style: TextStyle(
                    color: p.ink2, fontSize: 14, decoration: showEn ? null : TextDecoration.underline)),
          ),
        ]),
      ),
    );
  }

  Widget _turn(Palette p) {
    final l = s.build[turn];
    return ListView(padding: const EdgeInsets.fromLTRB(20, 8, 20, 16), children: [
      Text('Your turn', style: TextStyle(color: p.accent, fontSize: 13, fontWeight: FontWeight.w700)),
      const SizedBox(height: 4),
      Text('Say it in ${AppScope.of(context).pack.name}:', style: TextStyle(color: p.onBg2, fontSize: 15)),
      const SizedBox(height: 10),
      Text(l.en, style: display(p, 28)),
      const SizedBox(height: 14),
      Text('Say it out loud (record yourself if you like), then check.',
          style: TextStyle(color: p.onBg2, fontSize: 14)),
      const SizedBox(height: 6),
      RecordCompare(key: ValueKey('turn$turn'), text: l.text),
      const SizedBox(height: 14),
      if (!revealed)
        OutlinedButton(
          onPressed: () {
            setState(() => revealed = true);
            AppScope.of(context).play(l.text);
          },
          style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(50), foregroundColor: p.onBg),
          child: const Text('Show the answer'),
        )
      else
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(color: p.panel, borderRadius: BorderRadius.circular(16)),
          child: TappableText(l.text, style: display(p, 24, weight: FontWeight.w500, color: p.ink)),
        ),
    ]);
  }

  Widget _tips(Palette p) {
    return ListView(padding: const EdgeInsets.fromLTRB(20, 8, 20, 16), children: [
      Text('Good to know', style: display(p, 28)),
      const SizedBox(height: 14),
      for (final t in s.tips)
        Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(color: p.panel, borderRadius: BorderRadius.circular(16)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(t.en, style: TextStyle(color: p.ink, fontSize: 15, height: 1.45)),
            for (final ex in t.examples) ...[
              const SizedBox(height: 8),
              TappableText(ex, style: display(p, 19, weight: FontWeight.w500, color: p.ink)),
            ],
          ]),
        ),
    ]);
  }

  Widget _done(Palette p) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Icon(Icons.check_circle_rounded, size: 72, color: p.accent),
          const SizedBox(height: 16),
          Text('Vel gert!', style: display(p, 34)),
          const SizedBox(height: 4),
          Text('Well done — “${s.title}” is complete.',
              textAlign: TextAlign.center, style: TextStyle(color: p.onBg2, fontSize: 16)),
        ]),
      ),
    );
  }
}

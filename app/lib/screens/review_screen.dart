import 'package:flutter/material.dart';
import '../review.dart';
import '../state.dart';
import '../theme.dart';

/// Plays a list of review cards: the daily loop, the case game or a sound quiz.
class ReviewScreen extends StatefulWidget {
  final List<ReviewCard> cards;
  final String title;
  final bool daily;
  const ReviewScreen({super.key, required this.cards, required this.title, this.daily = false});
  @override
  State<ReviewScreen> createState() => _ReviewScreenState();
}

class _ReviewScreenState extends State<ReviewScreen> {
  late final List<ReviewCard> queue = [...widget.cards];
  final Set<String> missedOnce = {};
  int index = 0, right = 0, answered = 0;
  int? picked;
  bool finished = false;

  ReviewCard get card => queue[index];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _autoPlay());
  }

  void _autoPlay() {
    if (queue.isEmpty || finished) return;
    final c = card;
    if (c.kind == CardKind.wordToEn || c.kind == CardKind.soundPair) {
      AppScope.of(context).play(c.audio ?? '');
    }
  }

  void _pick(int i) {
    if (picked != null) return;
    final app = AppScope.of(context);
    final ok = i == card.answer;
    setState(() {
      picked = i;
      answered++;
      if (ok) right++;
    });
    // first answer counts for the schedule; a missed card comes back once at the end
    if (!missedOnce.contains(card.key)) app.grade(card.key, ok);
    if (!ok && !missedOnce.contains(card.key)) {
      missedOnce.add(card.key);
      queue.add(card);
    }
    if (card.kind != CardKind.wordToEn && card.audio != null) app.play(card.audio!);
  }

  Future<void> _next() async {
    if (index + 1 >= queue.length) {
      final app = AppScope.of(context);
      await app.saveSrs();
      if (widget.daily) await app.markActiveToday();
      setState(() => finished = true);
      return;
    }
    setState(() {
      index++;
      picked = null;
    });
    _autoPlay();
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final p = app.palette;
    return Scaffold(
      appBar: AppBar(
        backgroundColor: p.bg,
        foregroundColor: p.onBg,
        titleSpacing: 0,
        title: queue.isEmpty || finished
            ? Text(widget.title)
            : ClipRRect(
                borderRadius: BorderRadius.circular(99),
                child: LinearProgressIndicator(
                    value: index / queue.length, minHeight: 8, backgroundColor: p.line, color: p.accent),
              ),
        actions: const [SizedBox(width: 20)],
      ),
      body: SafeArea(
        child: queue.isEmpty
            ? _empty(p)
            : finished
                ? _summary(p)
                : _card(p),
      ),
    );
  }

  Widget _empty(Palette p) => Center(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Text('Nothing to review yet. Finish a scene first, and its words will come back here.',
              textAlign: TextAlign.center, style: TextStyle(color: p.onBg2, fontSize: 16, height: 1.4)),
        ),
      );

  Widget _summary(Palette p) {
    final app = AppScope.of(context);
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(children: [
        const Spacer(),
        Text(right == answered ? 'Fullkomið!' : 'Vel gert!', style: display(p, 36)),
        const SizedBox(height: 8),
        Text('$right of $answered right first time', style: TextStyle(color: p.onBg2, fontSize: 16)),
        if (widget.daily) ...[
          const SizedBox(height: 18),
          Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            Icon(Icons.local_fire_department_rounded, color: p.accent, size: 30),
            const SizedBox(width: 6),
            Text('${app.streak}-day streak', style: display(p, 22, weight: FontWeight.w500)),
          ]),
        ],
        const Spacer(),
        FilledButton(onPressed: () => Navigator.pop(context), child: const Text('Done')),
      ]),
    );
  }

  Widget _card(Palette p) {
    final app = AppScope.of(context);
    final c = card;
    final big = display(p, 34, color: p.onBg);
    Widget prompt;
    String question;
    switch (c.kind) {
      case CardKind.wordToEn:
        question = 'What does this mean?';
        prompt = Column(children: [
          Text(c.prompt, style: big, textAlign: TextAlign.center),
          IconButton(
              icon: Icon(Icons.volume_up_rounded, color: p.accent), onPressed: () => app.play(c.audio ?? '')),
        ]);
      case CardKind.enToWord:
        question = 'How do you say this?';
        prompt = Text(c.prompt, style: big, textAlign: TextAlign.center);
      case CardKind.grammaticalCase:
        question = 'Which case is “${c.prompt}” in?';
        prompt = _highlighted(p, c);
      case CardKind.soundPair:
        question = c.prompt;
        prompt = IconButton.filled(
          iconSize: 56,
          style: IconButton.styleFrom(backgroundColor: p.accent, foregroundColor: const Color(0xFF0B1B31)),
          icon: const Icon(Icons.volume_up_rounded),
          onPressed: () => app.play(c.audio ?? ''),
        );
    }
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text(question, style: TextStyle(color: p.onBg2, fontSize: 15, fontWeight: FontWeight.w600)),
        Expanded(child: Center(child: SingleChildScrollView(child: prompt))),
        if (picked != null && c.explain != null && c.kind != CardKind.soundPair)
          Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: p.panel,
              borderRadius: BorderRadius.circular(12),
              border: Border(left: BorderSide(color: p.accent, width: 4)),
            ),
            child: Text(c.explain!, style: TextStyle(color: p.ink, fontSize: 15)),
          ),
        for (var i = 0; i < c.options.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: _option(p, c, i),
          ),
        if (picked != null) FilledButton(onPressed: _next, child: const Text('Continue')),
      ]),
    );
  }

  Widget _highlighted(Palette p, ReviewCard c) {
    final s = c.sentence ?? '';
    final t = c.token;
    final style = display(p, 26, weight: FontWeight.w500, color: p.onBg);
    if (t == null || t.start == null || t.end == null || t.end! > s.length) {
      return Text(s, style: style, textAlign: TextAlign.center);
    }
    return Text.rich(
      TextSpan(style: style, children: [
        TextSpan(text: s.substring(0, t.start!)),
        TextSpan(
            text: s.substring(t.start!, t.end!),
            style: TextStyle(
                fontWeight: FontWeight.w700,
                backgroundColor: p.accent.withValues(alpha: 0.28),
                color: p.onBg)),
        TextSpan(text: s.substring(t.end!)),
      ]),
      textAlign: TextAlign.center,
    );
  }

  Widget _option(Palette p, ReviewCard c, int i) {
    final chosen = picked == i;
    final isAnswer = i == c.answer;
    Color bg = p.panel, border = p.line;
    if (picked != null && isAnswer) {
      bg = p.accent.withValues(alpha: 0.30);
      border = p.accent;
    } else if (chosen) {
      bg = const Color(0x33E05A5A);
      border = const Color(0xFFE05A5A);
    }
    final label = c.options[i];
    return Material(
      color: bg,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () => _pick(i),
        child: Container(
          constraints: const BoxConstraints(minHeight: 54),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(14), border: Border.all(color: border)),
          alignment: Alignment.centerLeft,
          child: c.kind == CardKind.enToWord
              ? Text(label, style: display(p, 20, weight: FontWeight.w500, color: p.ink))
              : Text(label, style: TextStyle(color: p.ink, fontSize: 16, fontWeight: FontWeight.w500)),
        ),
      ),
    );
  }
}

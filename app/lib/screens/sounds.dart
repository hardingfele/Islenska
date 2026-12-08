import 'package:flutter/material.dart';
import '../pack.dart';
import '../review.dart';
import '../state.dart';
import '../theme.dart';
import '../widgets/record_compare.dart';
import 'review_screen.dart';

/// The sounds of the language, each with examples, a record-and-compare,
/// and a listening quiz on near-identical words.
class SoundsScreen extends StatelessWidget {
  const SoundsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final p = app.palette;
    return Scaffold(
      appBar: AppBar(backgroundColor: p.bg, foregroundColor: p.onBg, title: const Text('Sounds')),
      body: ListView(padding: const EdgeInsets.fromLTRB(16, 4, 16, 24), children: [
        for (final u in app.pack.sounds)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Material(
              color: p.panel,
              borderRadius: BorderRadius.circular(18),
              child: ListTile(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                title: Text(u.title, style: display(p, 21, color: p.ink)),
                subtitle: Text(u.enTitle, style: TextStyle(color: p.ink2)),
                trailing: app.soundsOpened.contains(u.id)
                    ? Icon(Icons.check_rounded, color: p.accent)
                    : Icon(Icons.chevron_right_rounded, color: p.ink2),
                onTap: () {
                  app.markSoundOpened(u.id);
                  Navigator.push(context, MaterialPageRoute(builder: (_) => SoundUnitScreen(unit: u)));
                },
              ),
            ),
          ),
      ]),
    );
  }
}

class SoundUnitScreen extends StatelessWidget {
  final SoundUnit unit;
  const SoundUnitScreen({super.key, required this.unit});

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final p = app.palette;
    return Scaffold(
      appBar: AppBar(backgroundColor: p.bg, foregroundColor: p.onBg),
      body: ListView(padding: const EdgeInsets.fromLTRB(20, 0, 20, 24), children: [
        Text(unit.title, style: display(p, 34)),
        Text(unit.enTitle, style: TextStyle(color: p.onBg2, fontSize: 16)),
        const SizedBox(height: 14),
        Text(unit.en, style: TextStyle(color: p.onBg, fontSize: 16, height: 1.45)),
        const SizedBox(height: 20),
        Text('Listen, then say it yourself', style: TextStyle(color: p.onBg2, fontSize: 13, fontWeight: FontWeight.w600)),
        const SizedBox(height: 8),
        for (final w in unit.examples)
          Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.fromLTRB(14, 8, 8, 8),
            decoration: BoxDecoration(color: p.panel, borderRadius: BorderRadius.circular(16)),
            child: Row(children: [
              Expanded(child: Text(w, style: display(p, 24, weight: FontWeight.w500, color: p.ink))),
              RecordCompare(text: w, compact: true),
            ]),
          ),
        if (unit.pairs.isNotEmpty) ...[
          const SizedBox(height: 14),
          Text('Near-identical words', style: TextStyle(color: p.onBg2, fontSize: 13, fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          for (final pr in unit.pairs)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(children: [
                Expanded(child: _word(context, pr.a, pr.aEn)),
                const SizedBox(width: 8),
                Expanded(child: _word(context, pr.b, pr.bEn)),
              ]),
            ),
          const SizedBox(height: 12),
          FilledButton(
            onPressed: () {
              final entries = Review(app).pool().entries.where((e) => e.key.startsWith('p|${unit.id}|')).toList();
              final cards = [for (var k = 0; k < 3; k++) for (final e in entries) e.value()]..shuffle();
              Navigator.push(context, MaterialPageRoute(builder: (_) => ReviewScreen(cards: cards, title: unit.title)));
            },
            child: const Text('Test your ears'),
          ),
        ],
      ]),
    );
  }

  Widget _word(BuildContext context, String w, String en) {
    final app = AppScope.of(context);
    final p = app.palette;
    return Material(
      color: p.panel,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () => app.play(w),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(children: [
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(w, style: display(p, 20, weight: FontWeight.w500, color: p.ink)),
                Text(en, style: TextStyle(color: p.ink2, fontSize: 13)),
              ]),
            ),
            Icon(Icons.volume_up_rounded, color: p.accent),
          ]),
        ),
      ),
    );
  }
}

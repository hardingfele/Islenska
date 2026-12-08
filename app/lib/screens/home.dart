import 'package:flutter/material.dart';
import '../pack.dart';
import '../review.dart';
import '../state.dart';
import '../theme.dart';
import '../widgets/ring_map.dart';
import 'reference.dart';
import 'review_screen.dart';
import 'scene.dart';
import 'settings.dart';
import 'sounds.dart';
import 'yule.dart';

bool yuleSeason(AppState app) {
  final n = DateTime.now();
  return app.unlockAllYule || n.month == 12 || (n.month == 1 && n.day <= 6);
}

/// Home: today's review, the next scene, the map, practice games and every chapter.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final p = app.palette;
    final done = app.completed;
    final next = app.nextScene;
    final total = app.pack.scenes.length;
    final review = Review(app);
    final dueNow = review.session().length;

    Widget card({required Widget child, VoidCallback? onTap, Color? color}) => Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
          child: Material(
            color: color ?? p.panel,
            borderRadius: BorderRadius.circular(22),
            child: InkWell(
              borderRadius: BorderRadius.circular(22),
              onTap: onTap,
              child: Padding(padding: const EdgeInsets.all(18), child: child),
            ),
          ),
        );
    final small = TextStyle(color: p.accent, fontWeight: FontWeight.w600, fontSize: 13);

    return Scaffold(
      body: SafeArea(
        child: ListView(padding: const EdgeInsets.only(bottom: 32), children: [
          // header
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 8, 14),
            child: Row(children: [
              Expanded(child: Text(app.pack.nativeName, style: display(p, 34))),
              Tooltip(
                message: '${app.stormDays} storm day${app.stormDays == 1 ? '' : 's'} saved: a missed day won\'t break your streak',
                child: Row(children: [
                  Icon(Icons.local_fire_department_rounded, color: app.activeToday ? p.accent : p.onBg2),
                  const SizedBox(width: 2),
                  Text('${app.streak}', style: TextStyle(color: p.onBg, fontWeight: FontWeight.w700, fontSize: 17)),
                  const SizedBox(width: 8),
                  Icon(Icons.ac_unit_rounded, size: 18, color: p.onBg2),
                  Text('${app.stormDays}', style: TextStyle(color: p.onBg2, fontSize: 14)),
                ]),
              ),
              IconButton(
                icon: Icon(Icons.tune_rounded, color: p.onBg),
                tooltip: 'Settings',
                onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SettingsScreen())),
              ),
            ]),
          ),

          // today's review
          card(
            onTap: () => _review(context, review),
            child: Row(children: [
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('Í dag · Today', style: small),
                  const SizedBox(height: 4),
                  Text(
                      done.isEmpty
                          ? 'Finish your first scene to unlock reviews'
                          : (dueNow == 0
                              ? 'All caught up'
                              : (app.activeToday ? '$dueNow more to practise' : '$dueNow cards · about ${app.goalMinutes} min')),
                      style: TextStyle(color: p.ink, fontSize: 17, fontWeight: FontWeight.w600)),
                ]),
              ),
              Icon(app.activeToday ? Icons.check_circle_rounded : Icons.play_circle_fill_rounded,
                  color: p.accent, size: 38),
            ]),
          ),

          // up next
          card(
            onTap: () => _open(context, next),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(done.length == total ? 'All done — play any scene again' : 'Up next · ${app.pack.chapterOf(next).enTitle}',
                  style: small),
              const SizedBox(height: 6),
              Text(next.title, style: display(p, 28, color: p.ink)),
              Text(next.enTitle, style: TextStyle(color: p.ink2, fontSize: 15)),
              if (next.focusTitle != null) ...[
                const SizedBox(height: 8),
                Text('Pattern: ${next.focusTitle}', style: TextStyle(color: p.ink, fontSize: 14)),
              ],
              const SizedBox(height: 14),
              FilledButton(onPressed: () => _open(context, next), child: const Text('Start')),
            ]),
          ),

          // map
          card(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Your journey · ${done.length} of $total scenes', style: small),
              const SizedBox(height: 8),
              const RingMap(),
            ]),
          ),

          // practice
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
            child: Row(children: [
              Expanded(
                child: _tile(p, Icons.graphic_eq_rounded, 'Sounds', 'Hear it',
                    () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SoundsScreen()))),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _tile(p, Icons.palette_outlined, 'Case game', 'Why this form', () {
                  final cards = Review(app).caseGame();
                  Navigator.push(context,
                      MaterialPageRoute(builder: (_) => ReviewScreen(cards: cards, title: 'Case game')));
                }),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _tile(p, Icons.menu_book_rounded, 'Look it up', 'Grammar, words',
                    () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ReferenceScreen()))),
              ),
            ]),
          ),
          if (yuleSeason(app))
            card(
              color: const Color(0xFF7A1F2B),
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const YuleScreen())),
              child: Row(children: [
                const Icon(Icons.nightlight_round, color: Colors.white, size: 30),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('Jólasveinarnir', style: display(p, 22, color: Colors.white)),
                    const Text('The 13 Yule Lads arrive one a night from 12 December',
                        style: TextStyle(color: Color(0xFFF3D9DC), fontSize: 14)),
                  ]),
                ),
              ]),
            ),

          // chapters
          for (final c in app.chapterOrder) ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 4),
              child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(c.title, style: display(p, 22)),
                    Text('${c.enTitle} · ${c.place}', style: TextStyle(color: p.onBg2, fontSize: 13)),
                  ]),
                ),
                Text('${doneIn(c, done)}/${c.sceneIds.length}', style: TextStyle(color: p.onBg2, fontSize: 13)),
              ]),
            ),
            for (final id in c.sceneIds) _sceneTile(context, app.pack.scene(id), done, next),
          ],
        ]),
      ),
    );
  }

  Widget _tile(Palette p, IconData icon, String title, String sub, VoidCallback onTap) => Material(
        color: p.panel,
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Icon(icon, color: p.accent),
              const SizedBox(height: 8),
              Text(title, style: TextStyle(color: p.ink, fontWeight: FontWeight.w600, fontSize: 16)),
              Text(sub, style: TextStyle(color: p.ink2, fontSize: 13)),
            ]),
          ),
        ),
      );

  Widget _sceneTile(BuildContext context, Scene s, Set<String> done, Scene next) {
    final p = AppScope.of(context).palette;
    final isDone = done.contains(s.id);
    final isNext = s.id == next.id;
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 0),
      leading: CircleAvatar(
        radius: 17,
        backgroundColor: isDone ? p.accent : (isNext ? p.panel : Colors.transparent),
        foregroundColor: isDone ? const Color(0xFF0B1B31) : p.onBg,
        child: Icon(isDone ? Icons.check_rounded : (isNext ? Icons.play_arrow_rounded : Icons.circle_outlined),
            size: isDone || isNext ? 20 : 14, color: isDone ? const Color(0xFF0B1B31) : (isNext ? p.accent : p.onBg2)),
      ),
      title: Text(s.title, style: display(p, 18, weight: FontWeight.w500)),
      subtitle: Text(s.enTitle, style: TextStyle(color: p.onBg2)),
      onTap: () => _open(context, s),
    );
  }

  void _open(BuildContext context, Scene s) =>
      Navigator.push(context, MaterialPageRoute(builder: (_) => SceneScreen(scene: s)));

  void _review(BuildContext context, Review review) {
    final cards = review.session();
    Navigator.push(context,
        MaterialPageRoute(builder: (_) => ReviewScreen(cards: cards, title: 'Today', daily: true)));
  }
}

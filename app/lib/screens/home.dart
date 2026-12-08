import 'package:flutter/material.dart';
import '../state.dart';
import '../theme.dart';
import 'scene.dart';
import 'settings.dart';

/// The journey: every scene in order, the next one ready to start.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final p = app.palette;
    final scenes = app.pack.scenes;
    final done = app.completed;
    final next = app.nextScene;
    final nextScene = scenes[next];

    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 16, 12, 8),
            sliver: SliverToBoxAdapter(
              child: Row(children: [
                Expanded(child: Text(app.pack.nativeName, style: display(p, 34))),
                IconButton(
                  icon: Icon(Icons.tune_rounded, color: p.onBg),
                  tooltip: 'Settings',
                  onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SettingsScreen())),
                ),
              ]),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
            sliver: SliverToBoxAdapter(
              child: Text('${done.length} of ${scenes.length} scenes · ${app.seenWords.length} words explored',
                  style: TextStyle(color: p.onBg2, fontSize: 14)),
            ),
          ),
          // the next scene, large
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
            sliver: SliverToBoxAdapter(
              child: Material(
                color: p.panel,
                borderRadius: BorderRadius.circular(22),
                child: InkWell(
                  borderRadius: BorderRadius.circular(22),
                  onTap: () => _open(context, next),
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(done.length == scenes.length ? 'All done — practise again' : 'Up next',
                          style: TextStyle(color: p.accent, fontWeight: FontWeight.w600, fontSize: 13)),
                      const SizedBox(height: 6),
                      Text(nextScene.title, style: display(p, 28, color: p.ink)),
                      const SizedBox(height: 2),
                      Text(nextScene.enTitle, style: TextStyle(color: p.ink2, fontSize: 15)),
                      const SizedBox(height: 10),
                      Text(nextScene.setting, style: TextStyle(color: p.ink, fontSize: 15, height: 1.4)),
                      const SizedBox(height: 16),
                      FilledButton(onPressed: () => _open(context, next), child: const Text('Start')),
                    ]),
                  ),
                ),
              ),
            ),
          ),
          SliverList.builder(
            itemCount: scenes.length,
            itemBuilder: (context, i) {
              final s = scenes[i];
              final isDone = done.contains(s.id);
              final isNext = i == next;
              return ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 2),
                leading: CircleAvatar(
                  radius: 18,
                  backgroundColor: isDone ? p.accent : (isNext ? p.panel : Colors.transparent),
                  foregroundColor: isDone ? const Color(0xFF0B1B31) : p.onBg,
                  child: isDone
                      ? const Icon(Icons.check_rounded, size: 20)
                      : Text('${i + 1}', style: const TextStyle(fontWeight: FontWeight.w600)),
                ),
                title: Text(s.title, style: display(p, 19, weight: FontWeight.w500)),
                subtitle: Text(s.enTitle, style: TextStyle(color: p.onBg2)),
                trailing: isNext ? Icon(Icons.play_arrow_rounded, color: p.accent) : null,
                onTap: () => _open(context, i),
              );
            },
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 32)),
        ]),
      ),
    );
  }

  void _open(BuildContext context, int i) {
    final app = AppScope.of(context);
    Navigator.push(context, MaterialPageRoute(builder: (_) => SceneScreen(scene: app.pack.scenes[i])));
  }
}

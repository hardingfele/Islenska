import 'package:flutter/material.dart';
import '../pack.dart';
import '../state.dart';
import '../theme.dart';
import '../widgets/tappable_text.dart';

const _red = Color(0xFF7A1F2B);

bool ladArrived(AppState app, YuleLad l) {
  if (app.unlockAllYule) return true;
  final n = DateTime.now();
  if (n.month == 1) return true; // after Christmas they've all come
  return n.month == 12 && n.day >= l.day;
}

/// The Yule Lads: one arrives each night from 12 December, each with a short story.
class YuleScreen extends StatelessWidget {
  const YuleScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final p = app.palette;
    final lads = app.pack.yule;
    final arrived = lads.where((l) => ladArrived(app, l)).length;
    return Scaffold(
      appBar: AppBar(backgroundColor: _red, foregroundColor: Colors.white, title: const Text('Jólasveinarnir')),
      body: ListView(padding: const EdgeInsets.fromLTRB(16, 16, 16, 24), children: [
        Text(
            'Thirteen troublemaking brothers come down from the mountains, one each night from 12 December. '
            'Children put a shoe in the window, and each lad leaves a small gift — or a potato if you\'ve been naughty.',
            style: TextStyle(color: p.onBg, fontSize: 15, height: 1.45)),
        const SizedBox(height: 8),
        Text('$arrived of 13 have arrived', style: TextStyle(color: p.onBg2, fontSize: 13)),
        const SizedBox(height: 14),
        GridView.count(
          crossAxisCount: 3,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 10,
          crossAxisSpacing: 10,
          childAspectRatio: 0.95,
          children: [
            for (final l in lads)
              Material(
                color: ladArrived(app, l) ? _red : p.panel,
                borderRadius: BorderRadius.circular(16),
                child: InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: ladArrived(app, l)
                      ? () => Navigator.push(context, MaterialPageRoute(builder: (_) => _LadScreen(lad: l)))
                      : () => ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('He arrives on the night of ${l.day - 1}–${l.day} December.'))),
                  child: Padding(
                    padding: const EdgeInsets.all(10),
                    child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                      Text('${l.day}. des.',
                          style: TextStyle(
                              color: ladArrived(app, l) ? const Color(0xFFF3D9DC) : p.ink2, fontSize: 12)),
                      const SizedBox(height: 6),
                      Icon(ladArrived(app, l) ? Icons.nightlight_round : Icons.lock_outline_rounded,
                          color: ladArrived(app, l) ? Colors.white : p.ink2),
                      const SizedBox(height: 6),
                      Text(ladArrived(app, l) ? l.name : '?',
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                              color: ladArrived(app, l) ? Colors.white : p.ink2,
                              fontSize: 12,
                              fontWeight: FontWeight.w600)),
                    ]),
                  ),
                ),
              ),
          ],
        ),
      ]),
    );
  }
}

class _LadScreen extends StatefulWidget {
  final YuleLad lad;
  const _LadScreen({required this.lad});
  @override
  State<_LadScreen> createState() => _LadScreenState();
}

class _LadScreenState extends State<_LadScreen> {
  bool english = false;

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final p = app.palette;
    final l = widget.lad;
    return Scaffold(
      appBar: AppBar(backgroundColor: _red, foregroundColor: Colors.white),
      body: ListView(padding: const EdgeInsets.fromLTRB(20, 16, 20, 24), children: [
        Row(children: [
          Expanded(child: Text(l.name, style: display(p, 34))),
          IconButton(icon: Icon(Icons.volume_up_rounded, color: p.accent), onPressed: () => app.play(l.name)),
        ]),
        Text('${l.en} · arrives ${l.day} December', style: TextStyle(color: p.onBg2, fontSize: 15)),
        const SizedBox(height: 18),
        for (final line in l.lines)
          Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.fromLTRB(14, 10, 8, 10),
            decoration: BoxDecoration(color: p.panel, borderRadius: BorderRadius.circular(16)),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Expanded(child: TappableText(line.text, style: display(p, 22, weight: FontWeight.w500, color: p.ink))),
                IconButton(icon: Icon(Icons.volume_up_rounded, color: p.accent), onPressed: () => app.play(line.text)),
              ]),
              if (english || app.showEnglish)
                Text(line.en, style: TextStyle(color: p.ink2, fontSize: 14)),
            ]),
          ),
        TextButton(
          onPressed: () => setState(() => english = !english),
          child: Text(english ? 'Hide English' : 'Show English'),
        ),
      ]),
    );
  }
}

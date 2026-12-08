import 'package:flutter/material.dart';
import '../state.dart';
import '../theme.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final p = app.palette;
    final head = TextStyle(color: p.onBg2, fontSize: 13, fontWeight: FontWeight.w600);

    return Scaffold(
      appBar: AppBar(backgroundColor: p.bg, foregroundColor: p.onBg, title: const Text('Settings')),
      body: ListView(padding: const EdgeInsets.fromLTRB(16, 8, 16, 32), children: [
        Text('Colours', style: head),
        const SizedBox(height: 10),
        Wrap(spacing: 10, runSpacing: 10, children: [
          for (final t in palettes)
            GestureDetector(
              onTap: () => app.setTheme(t.id),
              child: Container(
                width: 104,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: t.bg,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: t.id == p.id ? p.accent : p.line, width: t.id == p.id ? 3 : 1),
                ),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(children: [
                    CircleAvatar(radius: 8, backgroundColor: t.accent),
                    const SizedBox(width: 4),
                    CircleAvatar(radius: 8, backgroundColor: t.panel),
                  ]),
                  const SizedBox(height: 8),
                  Text(t.name, style: TextStyle(color: t.onBg, fontWeight: FontWeight.w600, fontSize: 13)),
                  Text(t.enName, style: TextStyle(color: t.onBg2, fontSize: 11)),
                ]),
              ),
            ),
        ]),
        const SizedBox(height: 24),
        Text('Voice', style: head),
        const SizedBox(height: 10),
        Wrap(spacing: 8, runSpacing: 8, children: [
          for (final v in app.pack.voices)
            ChoiceChip(
              label: Text('${v.name} ${v.gender == 'f' ? '♀' : '♂'}'),
              selected: app.voice == v.id,
              onSelected: (_) {
                app.setVoice(v.id);
                app.play(app.pack.scenes.first.words.isNotEmpty ? app.pack.scenes.first.words.first.text : '');
              },
            ),
        ]),
        const SizedBox(height: 20),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text('Colour words by case', style: TextStyle(color: p.onBg)),
          subtitle: Text('Underline each word in the colour of its case', style: TextStyle(color: p.onBg2)),
          value: app.caseColours,
          onChanged: (v) => app.setFlag('caseColours', v),
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text('Always show English', style: TextStyle(color: p.onBg)),
          subtitle: Text('Off: tap “Show English” under a line when you need it', style: TextStyle(color: p.onBg2)),
          value: app.showEnglish,
          onChanged: (v) => app.setFlag('showEnglish', v),
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text('Play each line aloud', style: TextStyle(color: p.onBg)),
          value: app.autoPlay,
          onChanged: (v) => app.setFlag('autoPlay', v),
        ),
        const SizedBox(height: 16),
        Text('Why you\'re learning', style: head),
        const SizedBox(height: 8),
        Wrap(spacing: 8, runSpacing: 8, children: [
          for (final lp in app.pack.paths)
            ChoiceChip(label: Text(lp.en), selected: app.pathId == lp.id, onSelected: (_) => app.setPath(lp.id)),
        ]),
        const SizedBox(height: 16),
        Text('Daily goal', style: head),
        const SizedBox(height: 8),
        Wrap(spacing: 8, children: [
          for (final g in const [5, 10, 15])
            ChoiceChip(label: Text('$g min'), selected: app.goalMinutes == g, onSelected: (_) => app.setGoal(g)),
        ]),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text('Unlock all Yule Lads now', style: TextStyle(color: p.onBg)),
          subtitle: Text('Normally one arrives each night from 12 December', style: TextStyle(color: p.onBg2)),
          value: app.unlockAllYule,
          onChanged: (v) => app.setFlag('unlockAllYule', v),
        ),
        const SizedBox(height: 16),
        Text('Case colours', style: head),
        const SizedBox(height: 8),
        Wrap(spacing: 14, runSpacing: 6, children: [
          for (final c in const [['nf', 'nominative'], ['þf', 'accusative'], ['þgf', 'dative'], ['ef', 'genitive']])
            Row(mainAxisSize: MainAxisSize.min, children: [
              Container(width: 22, height: 4, color: p.caseColor(c[0])),
              const SizedBox(width: 6),
              Text(c[1], style: TextStyle(color: p.onBg2, fontSize: 13)),
            ]),
        ]),
        const SizedBox(height: 24),
        Text('About', style: head),
        const SizedBox(height: 8),
        Text(app.pack.credits, style: TextStyle(color: p.onBg2, fontSize: 13, height: 1.45)),
        const SizedBox(height: 8),
        Text('Explanations are machine-made and awaiting a native speaker\'s review.',
            style: TextStyle(color: p.onBg2, fontSize: 13)),
      ]),
    );
  }
}

import 'package:flutter/material.dart';
import '../state.dart';
import '../theme.dart';

/// First launch: why you're learning (sets the chapter order) and a daily goal.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});
  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  String? path;
  int goal = 10;
  int page = 0;

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final p = app.palette;
    Widget choice(String title, String sub, bool on, VoidCallback tap) => Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Material(
            color: on ? p.accent.withValues(alpha: 0.22) : p.panel,
            borderRadius: BorderRadius.circular(16),
            child: InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: tap,
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16), border: Border.all(color: on ? p.accent : p.line)),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(title, style: TextStyle(color: p.ink, fontSize: 17, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 2),
                  Text(sub, style: TextStyle(color: p.ink2, fontSize: 14)),
                ]),
              ),
            ),
          ),
        );

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Text(page == 0 ? 'Velkomin!' : 'Hvað lengi á dag?', style: display(p, 40)),
            const SizedBox(height: 6),
            Text(page == 0 ? 'Why are you learning ${app.pack.name}?' : 'How long a day? You can change this any time.',
                style: TextStyle(color: p.onBg2, fontSize: 16)),
            const SizedBox(height: 22),
            Expanded(
              child: ListView(children: [
                if (page == 0)
                  for (final lp in app.pack.paths) choice(lp.en, lp.note, path == lp.id, () => setState(() => path = lp.id))
                else
                  for (final g in const [
                    [5, 'Light', 'A few minutes, every day'],
                    [10, 'Steady', 'The sweet spot for most people'],
                    [15, 'Serious', 'Faster progress'],
                  ])
                    choice('${g[0]} minutes · ${g[1]}', g[2] as String, goal == g[0], () => setState(() => goal = g[0] as int)),
              ]),
            ),
            FilledButton(
              onPressed: page == 0
                  ? (path == null ? null : () => setState(() => page = 1))
                  : () => app.finishOnboarding(path!, goal),
              child: Text(page == 0 ? 'Next' : 'Byrjum! (Let\'s begin)'),
            ),
          ]),
        ),
      ),
    );
  }
}

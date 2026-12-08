import 'package:flutter/material.dart';
import '../pack.dart';
import '../state.dart';
import 'word_sheet.dart';

/// A sentence whose words can each be tapped to open the word sheet.
/// Words are underlined in the colour of their case when case colours are on.
class TappableText extends StatelessWidget {
  final String text;
  final TextStyle style;
  const TappableText(this.text, {super.key, required this.style});

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final p = app.palette;
    final toks = app.pack.tokens[text];
    if (toks == null) return Text(text, style: style);

    final spans = <InlineSpan>[];
    var pos = 0;
    for (final t in toks) {
      if (t.isPunct || t.start == null || t.end == null || t.start! < pos || t.end! > text.length) continue;
      if (t.start! > pos) spans.add(TextSpan(text: text.substring(pos, t.start!)));
      final shown = text.substring(t.start!, t.end!);
      final c = app.caseColours ? p.caseColor(t.grammaticalCase) : Colors.transparent;
      spans.add(WidgetSpan(
        alignment: PlaceholderAlignment.baseline,
        baseline: TextBaseline.alphabetic,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => showWordSheet(context, t),
          child: Container(
            padding: const EdgeInsets.only(bottom: 1),
            decoration: BoxDecoration(
              border: Border(bottom: BorderSide(color: c, width: 3)),
            ),
            child: Text(
              shown,
              style: t.guessed
                  ? style.copyWith(
                      decoration: TextDecoration.underline,
                      decorationStyle: TextDecorationStyle.dotted,
                      decorationColor: p.onBg2)
                  : style,
            ),
          ),
        ),
      ));
      pos = t.end!;
    }
    if (pos < text.length) spans.add(TextSpan(text: text.substring(pos)));
    return Text.rich(TextSpan(style: style, children: spans));
  }
}

import 'dart:math';
import 'package:flutter/material.dart';
import '../pack.dart';
import '../state.dart';
import '../theme.dart';

/// The journey as a loop around the island: one dot per scene, lit when finished,
/// with each chapter's place name where the chapter starts.
class RingMap extends StatelessWidget {
  const RingMap({super.key});

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final p = app.palette;
    final scenes = app.sceneOrder;
    final done = app.completed;
    final next = app.nextScene;
    final labels = <int, String>{};
    var i = 0;
    for (final c in app.chapterOrder) {
      labels[i] = c.place;
      i += c.sceneIds.length;
    }
    return AspectRatio(
      aspectRatio: 1.9,
      child: CustomPaint(
        painter: _RingPainter(
          p: p,
          count: scenes.length,
          done: [for (final s in scenes) done.contains(s.id)],
          next: scenes.indexOf(next),
          labels: labels,
          textScale: MediaQuery.textScalerOf(context),
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  final Palette p;
  final int count, next;
  final List<bool> done;
  final Map<int, String> labels;
  final TextScaler textScale;
  _RingPainter({
    required this.p,
    required this.count,
    required this.done,
    required this.next,
    required this.labels,
    required this.textScale,
  });

  Offset _at(Size s, int i) {
    // start in the south-west (Keflavík) and go clockwise round an island-ish loop
    final t = -pi * 0.85 + 2 * pi * i / max(count, 1);
    final wobble = 1 + 0.07 * sin(3 * t) + 0.04 * cos(5 * t);
    final rx = s.width * 0.40 * wobble, ry = s.height * 0.36 * wobble;
    return Offset(s.width / 2 + rx * cos(t), s.height / 2 + ry * sin(t));
  }

  @override
  void paint(Canvas canvas, Size s) {
    // land
    final land = Path();
    for (var k = 0; k <= 120; k++) {
      final t = 2 * pi * k / 120;
      final wobble = 1.18 + 0.08 * sin(3 * t) + 0.05 * cos(5 * t) + 0.03 * sin(9 * t);
      final pt = Offset(s.width / 2 + s.width * 0.40 * wobble * cos(t), s.height / 2 + s.height * 0.36 * wobble * sin(t));
      if (k == 0) {
        land.moveTo(pt.dx, pt.dy);
      } else {
        land.lineTo(pt.dx, pt.dy);
      }
    }
    land.close();
    canvas.drawPath(land, Paint()..color = p.panel);
    canvas.drawPath(land, Paint()
      ..color = p.line
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5);

    // road
    final road = Path();
    for (var i = 0; i <= count; i++) {
      final o = _at(s, i % max(count, 1));
      if (i == 0) {
        road.moveTo(o.dx, o.dy);
      } else {
        road.lineTo(o.dx, o.dy);
      }
    }
    canvas.drawPath(road, Paint()
      ..color = p.onBg2.withValues(alpha: 0.35)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2);

    for (var i = 0; i < count; i++) {
      final o = _at(s, i);
      if (done[i]) {
        canvas.drawCircle(o, 6, Paint()..color = p.accent);
      } else if (i == next) {
        canvas.drawCircle(o, 9, Paint()..color = p.accent.withValues(alpha: 0.30));
        canvas.drawCircle(o, 5, Paint()..color = p.accent);
      } else {
        canvas.drawCircle(o, 4, Paint()..color = p.onBg2.withValues(alpha: 0.55));
      }
    }

    // chapter places
    labels.forEach((i, name) {
      final o = _at(s, i);
      final tp = TextPainter(
        text: TextSpan(text: name, style: TextStyle(color: p.onBg, fontSize: 12, fontWeight: FontWeight.w600)),
        textDirection: TextDirection.ltr,
        textScaler: textScale,
      )..layout();
      final c = Offset(s.width / 2, s.height / 2);
      final dir = (o - c);
      final unit = dir / max(dir.distance, 1);
      var at = o - unit * 22 - Offset(tp.width / 2, tp.height / 2);
      at = Offset(at.dx.clamp(2, s.width - tp.width - 2), at.dy.clamp(2, s.height - tp.height - 2));
      tp.paint(canvas, at);
    });
  }

  @override
  bool shouldRepaint(covariant _RingPainter old) => true;
}

/// Exported for the home screen's chapter rows.
int doneIn(Chapter c, Set<String> done) => c.sceneIds.where(done.contains).length;

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';
import '../state.dart';

/// Record yourself saying [text], then play your take and the native voice side by side.
class RecordCompare extends StatefulWidget {
  final String text;
  final bool compact;
  const RecordCompare({super.key, required this.text, this.compact = false});
  @override
  State<RecordCompare> createState() => _RecordCompareState();
}

class _RecordCompareState extends State<RecordCompare> {
  final _rec = AudioRecorder();
  bool recording = false;
  String? mine;

  @override
  void dispose() {
    _rec.dispose();
    super.dispose();
  }

  Future<void> _toggle() async {
    if (recording) {
      final path = await _rec.stop();
      setState(() {
        recording = false;
        mine = path;
      });
      if (path != null && mounted) AppScope.of(context).playFile(path);
      return;
    }
    if (!await _rec.hasPermission()) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Allow microphone access to record yourself.')));
      }
      return;
    }
    final dir = await getTemporaryDirectory();
    final path = '${dir.path}${Platform.pathSeparator}take_${DateTime.now().millisecondsSinceEpoch}.m4a';
    await _rec.start(const RecordConfig(encoder: AudioEncoder.aacLc), path: path);
    setState(() => recording = true);
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final p = app.palette;
    final buttons = <Widget>[
      if (app.canPlay(widget.text))
        IconButton(
          tooltip: 'Native voice',
          icon: Icon(Icons.volume_up_rounded, color: p.accent),
          onPressed: () => app.play(widget.text),
        ),
      IconButton(
        tooltip: recording ? 'Stop' : 'Record yourself',
        icon: Icon(recording ? Icons.stop_circle_rounded : Icons.mic_rounded,
            color: recording ? const Color(0xFFE05A5A) : p.accent),
        onPressed: _toggle,
      ),
      if (mine != null && !recording)
        IconButton(
          tooltip: 'Your take',
          icon: Icon(Icons.record_voice_over_rounded, color: p.ink),
          onPressed: () => app.playFile(mine!),
        ),
    ];
    if (widget.compact) return Row(mainAxisSize: MainAxisSize.min, children: buttons);
    return Wrap(crossAxisAlignment: WrapCrossAlignment.center, children: [
      ...buttons,
      if (recording) Text('Recording… tap stop', style: TextStyle(color: p.ink2, fontSize: 13)),
      if (mine != null && !recording) Text('Compare: native ↔ you', style: TextStyle(color: p.ink2, fontSize: 13)),
    ]);
  }
}

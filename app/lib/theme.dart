import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// The five story-mode palettes carried over from v1.
class Palette {
  final String id, name, enName;
  final Color bg, onBg, onBg2, accent, panel, sheet, ink, ink2, line;
  final bool dark;
  const Palette({
    required this.id,
    required this.name,
    required this.enName,
    required this.bg,
    required this.onBg,
    required this.onBg2,
    required this.accent,
    required this.panel,
    required this.sheet,
    required this.ink,
    required this.ink2,
    required this.line,
    required this.dark,
  });

  /// Underline colours for the four cases.
  Color caseColor(String? c) {
    switch (c) {
      case 'nf':
        return dark ? const Color(0xFFDFE9F7) : const Color(0xFF3B5F8F);
      case 'þf':
        return dark ? const Color(0xFF7FD3A6) : const Color(0xFF1F7A4D);
      case 'þgf':
        return dark ? const Color(0xFFF2B05E) : const Color(0xFFA65F00);
      case 'ef':
        return dark ? const Color(0xFFE9A0D0) : const Color(0xFFA3337A);
    }
    return Colors.transparent;
  }
}

const palettes = <Palette>[
  Palette(
      id: 'fjord', name: 'Fjörður', enName: 'Fjord night', dark: true,
      bg: Color(0xFF10243F), onBg: Colors.white, onBg2: Color(0xFFB9C8DC), accent: Color(0xFF7FD3A6),
      panel: Color(0xFF173055), sheet: Color(0xFF0B1B31), ink: Colors.white, ink2: Color(0xFFB9C8DC),
      line: Color(0x1FFFFFFF)),
  Palette(
      id: 'lava', name: 'Hraun og mosi', enName: 'Lava & moss', dark: true,
      bg: Color(0xFF38322B), onBg: Color(0xFFF6F1E7), onBg2: Color(0xFFC9BFAD), accent: Color(0xFFA8C66C),
      panel: Color(0xFF4A423A), sheet: Color(0xFF2A2621), ink: Color(0xFFF6F1E7), ink2: Color(0xFFC9BFAD),
      line: Color(0x1FFFFFFF)),
  Palette(
      id: 'aurora', name: 'Norðurljós', enName: 'Aurora', dark: true,
      bg: Color(0xFF12163A), onBg: Colors.white, onBg2: Color(0xFFB8BDE6), accent: Color(0xFF5EE0A0),
      panel: Color(0xFF1E2356), sheet: Color(0xFF0C0F2A), ink: Colors.white, ink2: Color(0xFFB8BDE6),
      line: Color(0x1FFFFFFF)),
  Palette(
      id: 'glacier', name: 'Jökull', enName: 'Glacier day', dark: false,
      bg: Color(0xFFDCEBEE), onBg: Color(0xFF0F2F36), onBg2: Color(0xFF3D5B62), accent: Color(0xFF0D7A6E),
      panel: Colors.white, sheet: Colors.white, ink: Color(0xFF0F2F36), ink2: Color(0xFF4A6369),
      line: Color(0xFFD3E2E5)),
  Palette(
      id: 'puffin', name: 'Lundi', enName: 'Puffin', dark: true,
      bg: Color(0xFF1B1E21), onBg: Colors.white, onBg2: Color(0xFFB5BCC2), accent: Color(0xFFF7C548),
      panel: Color(0xFF2A2E33), sheet: Color(0xFF141619), ink: Colors.white, ink2: Color(0xFFB5BCC2),
      line: Color(0x1FFFFFFF)),
];

Palette paletteById(String id) => palettes.firstWhere((p) => p.id == id, orElse: () => palettes.first);

TextStyle display(Palette p, double size, {FontWeight weight = FontWeight.w700, Color? color}) =>
    GoogleFonts.fraunces(fontSize: size, fontWeight: weight, color: color ?? p.onBg, height: 1.15);

ThemeData buildTheme(Palette p) {
  final base = ThemeData(
    useMaterial3: true,
    brightness: p.dark ? Brightness.dark : Brightness.light,
    scaffoldBackgroundColor: p.bg,
    colorScheme: ColorScheme.fromSeed(
      seedColor: p.accent,
      brightness: p.dark ? Brightness.dark : Brightness.light,
      surface: p.sheet,
    ),
  );
  return base.copyWith(
    textTheme: GoogleFonts.interTextTheme(base.textTheme).apply(bodyColor: p.onBg, displayColor: p.onBg),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: p.accent,
        foregroundColor: p.dark ? const Color(0xFF0B1B31) : Colors.white,
        minimumSize: const Size.fromHeight(54),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        textStyle: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
      ),
    ),
    bottomSheetTheme: BottomSheetThemeData(backgroundColor: p.sheet, showDragHandle: true),
  );
}

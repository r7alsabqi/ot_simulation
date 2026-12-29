import 'package:material_ui/material_ui.dart';

import '../core/simulation/models.dart';

/// Clinical palette. Text colours meet WCAG AA on the light glass panels.
abstract final class Palette {
  static const text = Color(0xFF0B2B3C);
  static const muted = Color(0xFF3F5B68);
  static const primary = Color(0xFF00707F);
  static const blue = Color(0xFF1F5FA8);
  static const success = Color(0xFF0B7350);
  static const warning = Color(0xFF8F4A00);
  static const danger = Color(0xFFBE2A37);
}

/// Conventional patient monitor colours, on a near-black screen.
abstract final class MonitorPalette {
  static const screen = Color(0xFF04121A);
  static const ecg = Color(0xFF4DF58A);
  static const spo2 = Color(0xFF38E1FF);
  static const co2 = Color(0xFFFFD84D);
  static const pressure = Color(0xFFFF7A85);
  static const temp = Color(0xFFE3EEF2);
}

Color courseColor(Course c) => c == Course.a ? Palette.success : Palette.danger;

const tabular = [FontFeature.tabularFigures()];

final appTheme = ThemeData(
  useMaterial3: true,
  brightness: Brightness.light,
  scaffoldBackgroundColor: const Color(0xFFE6F3F5),
  colorScheme: ColorScheme.fromSeed(seedColor: Palette.primary, brightness: Brightness.light),
);

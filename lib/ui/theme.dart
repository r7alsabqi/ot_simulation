import 'package:material_ui/material_ui.dart';

import '../core/simulation/models.dart';

abstract final class Palette {
  static const ink = Color(0xFF0B0824);
  static const violet = Color(0xFF8B5CF6);
  static const pink = Color(0xFFFF5FA2);
  static const cyan = Color(0xFF38E1FF);
  static const amber = Color(0xFFFFC857);
  static const mint = Color(0xFF4DF5B0);
  static const coral = Color(0xFFFF6B6B);
  static const text = Colors.white;
  static const muted = Color(0xD0FFFFFF);
}

Color courseColor(Course c) => c == Course.a ? Palette.mint : Palette.coral;

const tabular = [FontFeature.tabularFigures()];

final appTheme = ThemeData(
  useMaterial3: true,
  brightness: Brightness.dark,
  scaffoldBackgroundColor: Palette.ink,
  colorScheme: ColorScheme.fromSeed(seedColor: Palette.violet, brightness: Brightness.dark),
);

import 'package:flutter/material.dart';

class DeckSwatch {
  const DeckSwatch({
    required this.name,
    required this.hex,
    required this.color,
    required this.tint,
  });

  final String name;
  final String hex;
  final Color color;
  final Color tint;
}

class AppColors {
  AppColors._();

  static const Color bgCanvasLight = Color(0xFFF5F5F7);
  static const Color bgSurfaceLight = Color(0xFFFFFFFF);
  static const Color bgSecondaryLight = Color(0xFFF2F2F7);
  static const Color primaryLight = Color(0xFF007AFF);
  static const Color primaryTintLight = Color(0xFFEBF5FF);
  static const Color secondaryLight = Color(0xFF5856D6);
  static const Color secondaryTintLight = Color(0xFFEFEFFE);
  static const Color successLight = Color(0xFF34C759);
  static const Color successTintLight = Color(0xFFEAFBF0);
  static const Color warningLight = Color(0xFFFF9500);
  static const Color warningTintLight = Color(0xFFFFF4E5);
  static const Color errorLight = Color(0xFFFF3B30);
  static const Color errorTintLight = Color(0xFFFFECEB);
  static const Color infoLight = Color(0xFF30B0C7);
  static const Color infoTintLight = Color(0xFFEAF8FB);
  static const Color textPrimaryLight = Color(0xFF1C1C1E);
  static const Color textSecondaryLight = Color(0xFF636366);
  static const Color textTertiaryLight = Color(0xFFAEAEB2);
  static const Color dividerLight = Color(0xFFE5E5EA);

  static const Color bgCanvasDark = Color(0xFF000000);
  static const Color bgSurfaceDark = Color(0xFF1C1C1E);
  static const Color bgSecondaryDark = Color(0xFF2C2C2E);
  static const Color primaryDark = Color(0xFF0A84FF);
  static const Color primaryTintDark = Color(0xFF12263A);
  static const Color secondaryDark = Color(0xFF5E5CE6);
  static const Color secondaryTintDark = Color(0xFF222142);
  static const Color successDark = Color(0xFF30D158);
  static const Color successTintDark = Color(0xFF132E1C);
  static const Color warningDark = Color(0xFFFF9F0A);
  static const Color warningTintDark = Color(0xFF332610);
  static const Color errorDark = Color(0xFFFF453A);
  static const Color errorTintDark = Color(0xFF381614);
  static const Color infoDark = Color(0xFF40C8E0);
  static const Color infoTintDark = Color(0xFF122D33);
  static const Color textPrimaryDark = Color(0xFFF5F5F7);
  static const Color textSecondaryDark = Color(0xFF98989D);
  static const Color textTertiaryDark = Color(0xFF636366);
  static const Color dividerDark = Color(0xFF2C2C2E);

  static const List<DeckSwatch> deckSwatches = [
    DeckSwatch(
      name: 'Ocean Blue',
      hex: '#007AFF',
      color: Color(0xFF007AFF),
      tint: Color(0xFFEBF5FF),
    ),
    DeckSwatch(
      name: 'Royal Indigo',
      hex: '#5856D6',
      color: Color(0xFF5856D6),
      tint: Color(0xFFEFEFFE),
    ),
    DeckSwatch(
      name: 'Mint Green',
      hex: '#34C759',
      color: Color(0xFF34C759),
      tint: Color(0xFFEAFBF0),
    ),
    DeckSwatch(
      name: 'Warm Amber',
      hex: '#FF9500',
      color: Color(0xFFFF9500),
      tint: Color(0xFFFFF4E5),
    ),
    DeckSwatch(
      name: 'Coral Pink',
      hex: '#FF2D55',
      color: Color(0xFFFF2D55),
      tint: Color(0xFFFFEBEF),
    ),
    DeckSwatch(
      name: 'Sky Teal',
      hex: '#30B0C7',
      color: Color(0xFF30B0C7),
      tint: Color(0xFFEAF8FB),
    ),
  ];

  static const Map<String, IconData> deckIcons = {
    'book': Icons.menu_book_rounded,
    'code': Icons.code_rounded,
    'science': Icons.science_rounded,
    'language': Icons.translate_rounded,
    'history': Icons.account_balance_rounded,
    'math': Icons.calculate_rounded,
    'sparkles': Icons.auto_awesome_rounded,
    'psychology': Icons.psychology_rounded,
  };

  static DeckSwatch swatchByHex(String hex) {
    final normalized = hex.toUpperCase();
    for (final swatch in deckSwatches) {
      if (swatch.hex.toUpperCase() == normalized) {
        return swatch;
      }
    }
    return deckSwatches.first;
  }

  static IconData iconByName(String name) {
    return deckIcons[name] ?? Icons.menu_book_rounded;
  }

  static Color primary(Brightness brightness) =>
      brightness == Brightness.dark ? primaryDark : primaryLight;

  static Color secondary(Brightness brightness) =>
      brightness == Brightness.dark ? secondaryDark : secondaryLight;

  static Color success(Brightness brightness) =>
      brightness == Brightness.dark ? successDark : successLight;

  static Color warning(Brightness brightness) =>
      brightness == Brightness.dark ? warningDark : warningLight;

  static Color error(Brightness brightness) =>
      brightness == Brightness.dark ? errorDark : errorLight;

  static Color info(Brightness brightness) =>
      brightness == Brightness.dark ? infoDark : infoLight;

  static Color canvas(Brightness brightness) =>
      brightness == Brightness.dark ? bgCanvasDark : bgCanvasLight;

  static Color surface(Brightness brightness) =>
      brightness == Brightness.dark ? bgSurfaceDark : bgSurfaceLight;

  static Color secondarySurface(Brightness brightness) =>
      brightness == Brightness.dark ? bgSecondaryDark : bgSecondaryLight;

  static Color textPrimary(Brightness brightness) =>
      brightness == Brightness.dark ? textPrimaryDark : textPrimaryLight;

  static Color textSecondary(Brightness brightness) =>
      brightness == Brightness.dark ? textSecondaryDark : textSecondaryLight;

  static Color textTertiary(Brightness brightness) =>
      brightness == Brightness.dark ? textTertiaryDark : textTertiaryLight;

  static Color divider(Brightness brightness) =>
      brightness == Brightness.dark ? dividerDark : dividerLight;
}

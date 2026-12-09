import 'package:material_ui/material_ui.dart';

abstract final class AppColors {
  // Primary Seed & Backgrounds (derived from 0xFF0B131E)
  static const backgroundPrimary = Color(0xFF0B131E);
  static const backgroundSecondary = Color(0xFF121D2D);

  // Surfaces & Table (tonal steps of 0xFF0B131E)
  static const surfacePrimary = Color(0xFF1A283D);
  static const surfaceElevated = Color(0xFF233550);
  static const gameTable = Color(0xFF0E1B2B);
  static const tableDark = Color(0xFF080F18);
  static const darkBlue = Color(0xFF132236);
  static const lightGreen = Color(0xFF2B4366);

  // Actions & Accents (dark jewel tones paired with 0xFF0B131E)
  static const actionPrimary = Color.fromARGB(
    255,
    24,
    37,
    45,
  ); // Deep Steel Sapphire
  static const actionPrimaryForeground = Color(0xFFF3F6FA); // Crisp Ice White
  static const actionBorder = Color.fromARGB(
    255,
    18,
    25,
    30,
  ); // Crisp edge for dark buttons
  static const actionAccentLight = Color.fromARGB(
    255,
    83,
    103,
    119,
  ); // Legible icon/text tint
  static const accent = Color(0xFF1B5E58); // Deep Forest Teal
  static const accentPurple = Color(0xFF3E356B); // Deep Velvet Indigo
  static const gold = Color(0xFFD4A74A);

  // Text
  static const textPrimary = Color(0xFFF3F6FA);
  static const textSecondary = Color(0xFF9DB0C9);
  static const textMuted = Color(0xFF637894);

  // Card Colors
  static const cardRed = Color(0xFFE11D48);
  static const cardBlack = Color(0xFF0B131E);
  static const cardSurface = Color(0xFFFFFFFF);
  static const cardBackBase = Color(0xFF122033);
  static const cardBackBorder = Color(0x8AF3F6FA);
  static const cardBorderMuted = Color(0x3DF3F6FA);

  // Semantic Status
  static const success = Color(0xFF34D399);
  static const error = Color(0xFFF87171);
  static const warning = Color(0xFFFBBF24);

  // Borders & Dividers
  static const borderSubtle = Color(0xFF243650);
  static const border = Color(0xFF334B6E);
  static const handleBar = Color(0xFFCBD5E1);

  // Light Palette Tokens
  static const lightBackground = Color(0xFFF3F6FA);
  static const lightSurface = Color(0xFFFFFFFF);
  static const lightTextPrimary = Color(0xFF0B131E);
  static const lightTextSecondary = Color(0xFF475B75);

  // Shadows, Scrims & Utility
  static const transparent = Color(0x00000000);
  static const adBackground = Color(0xFF000000);
  static const shadowLight = Color(0x1F000000);
  static const cardShadow = Color(0x42000000);
  static const scrimDark = Color(0x61000000);
  static const scrimStrong = Color(0x66000000);

  static const List<Color> colorsList = [
    actionPrimary,
    actionAccentLight,
    accent,
    accentPurple,
    gold,
    success,
    cardRed,
  ];
}

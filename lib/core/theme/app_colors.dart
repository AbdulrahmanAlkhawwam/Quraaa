import 'package:flutter/material.dart';

abstract class AppColors {
  // Primary Scale
  static const Color primary50 = Color(0xFFF0F9EC);
  static const Color primary100 = Color(0xFFE1F2D9);
  static const Color primary200 = Color(0xFFD2ECC6);
  static const Color primary300 = Color(0xFFB4DF9F);
  static const Color primary400 = Color(0xFF97D279);
  static const Color primary500 = Color(0xFF62A841);
  static const Color primary600 = Color(0xFF3F7D27);
  static const Color primary700 = Color(0xFF30651C);
  static const Color primary800 = Color(0xFF234C13);
  static const Color primary900 = Color(0xFF203913);

  // Neutral Scale
  static const Color neutralBackground = Color(0xFFF7F4EC);
  static const Color surface = Color(0xFFEDE8DC);
  static const Color card = Color(0xFFFFFFFF);
  static const Color textPrimary = Color(0xFF1E2A16);
  static const Color textSecondary = Color(0xFF56604D);
  static const Color textTertiary = Color(0xFF8B8A7B);
  static const Color neutralBackgroundDark = Color(0xFF0E130C);
  static const Color surfaceDark = Color(0xFF162013);
  static const Color cardDark = Color(0xFF1B2618);
  static const Color textPrimaryDark = Color(0xFFF3F6EF);
  static const Color textSecondaryDark = Color(0xFFC5CEC0);
  static const Color textTertiaryDark = Color(0xFF8D9788);
  static const Color outlineDark = Color(0xFF34412F);

  // Semantics
  static const Color success500 = Color(0xFF4A8D29);
  static const Color warning500 = Color(0xFFA88032);
  static const Color error500 = Color(0xFFA54747);

  // Special Colors
  static const Color libraryGreen = Color(0xFF163A07);
  static const Color forestGreen = Color(0xFF33641A);
  static const Color leafGreen = Color(0xFF74C14C);
  static const Color woodBrown = Color(0xFF6A4B2A);
  static const Color bookPaper = Color(0xFFF7F4EC);

  // Warm accents: ratings, highlights and badges.
  static const Color gold = Color(0xFFC9973A);
  static const Color goldSoft = Color(0xFFF6EBD2);
  static const Color paperBorder = Color(0xFFEAE3D2);

  // Overlay Alphas
  static const int overlayLightAlpha = 100;
  static const int overlayMediumAlpha = 120;

  // Edit Profile / Avatar
  static const Color editProfileBackground = Color(0xFFFCFCFB);
  static const Color editProfileTitle = Color(0xFF243B18);
  static const Color editProfileSectionTitle = Color(0xFF2D3A27);
  static const Color editProfileHint = Color(0xFF8A9A84);
  static const Color editProfileBorder = Color(0xFFC3E5B8);
  static const Color avatarTabBackground = Color(0xFFF4F6F1);
  static const Color avatarTabSelected = Color(0xFFEEF7E9);
  static const Color avatarDefaultBackground = Color(0xFF78D7E8);

  /// Two-row palette used for the avatar background selector.
  static const List<List<Color>> avatarBackgroundPalette = <List<Color>>[
    <Color>[
      Color(0xFFFF9098),
      Color(0xFFFFA58F),
      Color(0xFFFFB18E),
      Color(0xFFFFC08D),
      Color(0xFFFFE17C),
      Color(0xFF93DCA7),
      Color(0xFF79D9D3),
    ],
    <Color>[
      Color(0xFF72D1DC),
      Color(0xFF74CFE8),
      Color(0xFF75B9F1),
      Color(0xFFA7A4EE),
      Color(0xFFDB8CE8),
      Color(0xFFD4BBA9),
      Color(0xFFB7A89E),
    ],
  ];

  // File / explorer semantics
  static const Color textMuted = textTertiary;
  static const Color borderLight = primary100;
  static const Color pdfLabel = error500;
  static const Color pdfSurface = Color(0xFFFBEAEA);
  static const Color pdfFold = error500;
  static const Color unsupportedFileLabel = textTertiary;
  static const Color unsupportedFileSurface = surface;
  static const Color unsupportedFileFold = textTertiary;
  static const Color folderTab = primary600;
  static const Color folderBody = primary300;
  static const Color noteSurface = Color(0xFFFFF8E1);
  static const Color noteBorder = warning500;

  // Backward compatibility mappings
  static const Color primary = primary600;
  static const Color secondary = forestGreen;
  static const Color backgroundLight = neutralBackground;
  static const Color surfaceLight = surface;
  static const Color backgroundDark = neutralBackground;
  static const Color surfaceDarkLightCompat = surface;
  // static const Color primary = Color(0xFF16324F);
  // static const Color secondary = Color(0xFF2D6A4F);
  // static const Color backgroundLight = Color(0xFFF6F7FB);
  // static const Color surfaceLight = Color(0xFFFFFFFF);
  // static const Color backgroundDark = Color(0xFF0E1116);
  // static const Color surfaceDark = Color(0xFF181D25);
  // static const Color textPrimary = Color(0xFF243629);
  // static const Color textSecondary = Color(0xFF536458);
  // static const Color textMuted = Color(0xFFB7BEB8);
  // static const Color borderLight = Color(0xFFE3E8E2);
  // static const Color folderTab = Color(0xFF92D174);
  // static const Color folderBody = Color(0xFFB5E1A1);
  // static const Color pdfSurface = Color(0xFFF2938C);
  // static const Color pdfFold = Color(0xFFF5BBB6);
  // static const Color pdfLabel = Color(0xFFD33A2C);
  // static const Color unsupportedFileSurface = Color(0xFFEAF4E6);
  // static const Color unsupportedFileFold = Color(0xFFDDEED7);
  // static const Color unsupportedFileLabel = Color(0xFFD2E6CC);
  // static const Color noteSurface = Color(0xFFF1FAEC);
  // static const Color noteBorder = Color(0xFFDDEED7);

  // Settings feature colors.
  static const Color settingsBackground = Color(0xFFF7F4EC);
  static const Color settingsBackgroundDark = Color(0xFF0D160F);
  static const Color settingsSheetDark = Color(0xFF111D13);
  static const Color settingsHeader = Color(0xFFDCEBCF);
  static const Color settingsHeaderDark = Color(0xFF1F3A17);
  static const Color settingsCardBackground = Color(0xFFF0FAEC);
  static const Color settingsCardBackgroundDark = Color(0xFF1A2B18);
  static const Color settingsActiveGreen = Color(0xFF4D9138);
  static const Color settingsActiveGreenDark = Color(0xFF95D977);
  static const Color settingsAccentGreen = Color(0xFF78C85B);
  static const Color settingsInactiveIcon = Color(0xFFA7D99B);
  static const Color settingsInactiveIconDark = Color(0xFF628F5A);
  static const Color settingsTextDark = Color(0xFFEAF6E7);
  static const Color settingsTextMutedDark = Color(0xFFAFC3AA);
  static const Color settingsBorder = Color(0xFFC9EDBE);
  static const Color settingsBorderDark = Color(0xFF385B34);
  static const Color settingsToggleInactive = Color(0xFFD8F0D3);
  static const Color settingsLogout = Color(0xFFED4032);
  static const Color settingsLogoutDark = Color(0xFFD84D40);
}

/// The app's greens as a full Material colour scheme, so default widgets
/// (switches, chips, sheets, dialogs, menus) never fall back to purple tints.
const ColorScheme lightColors = ColorScheme(
  brightness: Brightness.light,
  primary: AppColors.forestGreen,
  onPrimary: AppColors.card,
  primaryContainer: AppColors.primary100,
  onPrimaryContainer: AppColors.libraryGreen,
  secondary: AppColors.primary600,
  onSecondary: AppColors.card,
  secondaryContainer: AppColors.primary100,
  onSecondaryContainer: AppColors.libraryGreen,
  tertiary: AppColors.woodBrown,
  onTertiary: AppColors.card,
  tertiaryContainer: Color(0xFFF3E9DC),
  onTertiaryContainer: Color(0xFF3D2A14),
  error: AppColors.error500,
  onError: AppColors.card,
  errorContainer: Color(0xFFFBEAEA),
  onErrorContainer: Color(0xFF5C1F1F),
  surface: AppColors.card,
  onSurface: AppColors.textPrimary,
  onSurfaceVariant: AppColors.textSecondary,
  surfaceDim: AppColors.surface,
  surfaceBright: AppColors.card,
  surfaceContainerLowest: AppColors.card,
  surfaceContainerLow: Color(0xFFFBF9F4),
  surfaceContainer: AppColors.primary50,
  surfaceContainerHigh: Color(0xFFE9F4E3),
  surfaceContainerHighest: AppColors.primary100,
  outline: AppColors.primary200,
  outlineVariant: AppColors.paperBorder,
  inverseSurface: AppColors.libraryGreen,
  onInverseSurface: AppColors.primary50,
  inversePrimary: AppColors.primary300,
  shadow: Color(0x1A1B2B12),
  scrim: Color(0x99101A0B),
  surfaceTint: Colors.transparent,
);

const ColorScheme darkColors = ColorScheme(
  brightness: Brightness.dark,
  primary: AppColors.primary400,
  onPrimary: AppColors.libraryGreen,
  primaryContainer: AppColors.primary800,
  onPrimaryContainer: AppColors.primary50,
  secondary: AppColors.primary300,
  onSecondary: AppColors.libraryGreen,
  secondaryContainer: Color(0xFF2A3D22),
  onSecondaryContainer: AppColors.primary100,
  tertiary: Color(0xFFD9B98F),
  onTertiary: Color(0xFF3D2A14),
  tertiaryContainer: Color(0xFF4A3520),
  onTertiaryContainer: Color(0xFFF3E9DC),
  error: Color(0xFFE08A8A),
  onError: Color(0xFF3B0E0E),
  errorContainer: Color(0xFF5C1F1F),
  onErrorContainer: Color(0xFFFBEAEA),
  surface: AppColors.cardDark,
  onSurface: AppColors.textPrimaryDark,
  onSurfaceVariant: AppColors.textSecondaryDark,
  surfaceDim: AppColors.neutralBackgroundDark,
  surfaceBright: Color(0xFF2A3326),
  surfaceContainerLowest: AppColors.neutralBackgroundDark,
  surfaceContainerLow: AppColors.surfaceDark,
  surfaceContainer: AppColors.cardDark,
  surfaceContainerHigh: Color(0xFF283224),
  surfaceContainerHighest: Color(0xFF303B2B),
  outline: AppColors.outlineDark,
  outlineVariant: Color(0xFF2A3526),
  inverseSurface: AppColors.primary50,
  onInverseSurface: AppColors.libraryGreen,
  inversePrimary: AppColors.forestGreen,
  shadow: Colors.black54,
  scrim: Color(0xB3000000),
  surfaceTint: Colors.transparent,
);

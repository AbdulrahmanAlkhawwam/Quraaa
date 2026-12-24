import 'package:flutter/cupertino.dart' show CupertinoPageTransitionsBuilder;
import 'package:animations/animations.dart';
import 'package:flutter/material.dart';
import 'package:quraaa/core/shared.dart';

import 'styles/app_bar.dart';
import 'styles/filled_button.dart';
import 'styles/outlined_button.dart';
import 'styles/text_button.dart';
import 'styles/text_input_feild.dart';

abstract class AppTheme {
  static ThemeData light() => _build(lightColors, AppColors.neutralBackground);

  static ThemeData dark() =>
      _build(darkColors, AppColors.neutralBackgroundDark);

  /// One theme for both modes, so every Material widget uses the app's
  /// greens, rounded shapes and motion.
  static ThemeData _build(ColorScheme c, Color background) {
    final bool dark = c.brightness == Brightness.dark;
    final TextTheme text = dark
        ? AppTextStyles.textTheme().apply(
            bodyColor: AppColors.textPrimaryDark,
            displayColor: AppColors.textPrimaryDark,
          )
        : AppTextStyles.textTheme();
    const RoundedRectangleBorder sheetShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(
        top: Radius.circular(AppRadius.radius28),
      ),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: c.brightness,
      fontFamily: 'Thmanyah Sans',
      colorScheme: c,
      scaffoldBackgroundColor: background,
      canvasColor: background,
      cardColor: c.surface,
      dividerColor: c.outlineVariant,
      splashFactory: InkSparkle.splashFactory,
      textTheme: text,
      appBarTheme: appBarStyle(c),
      filledButtonTheme: filledButtonTheme(c),
      outlinedButtonTheme: outlinedButtonTheme(c),
      textButtonTheme: textButtonTheme(c),
      inputDecorationTheme: textInputFeildTheme(c),
      // New pages zoom gently in over a fade; iOS keeps its native
      // swipe-back.
      pageTransitionsTheme: PageTransitionsTheme(
        builders: <TargetPlatform, PageTransitionsBuilder>{
          TargetPlatform.android: SharedAxisPageTransitionsBuilder(
            transitionType: SharedAxisTransitionType.scaled,
            fillColor: background,
          ),
          TargetPlatform.iOS: const CupertinoPageTransitionsBuilder(),
          TargetPlatform.linux: SharedAxisPageTransitionsBuilder(
            transitionType: SharedAxisTransitionType.scaled,
            fillColor: background,
          ),
          TargetPlatform.macOS: const CupertinoPageTransitionsBuilder(),
          TargetPlatform.windows: const FadeForwardsPageTransitionsBuilder(),
        },
      ),
      dividerTheme: DividerThemeData(
        color: c.outlineVariant,
        thickness: 1,
        space: 1,
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        borderRadius: BorderRadius.circular(AppRadius.radius40),
        linearMinHeight: 6,
        strokeWidth: 4,
        strokeCap: StrokeCap.round,
        color: c.primary,
        linearTrackColor: c.primaryContainer,
        circularTrackColor: Colors.transparent,
      ),
      cardTheme: CardThemeData(
        color: c.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.radius16),
          side: BorderSide(color: c.outlineVariant),
        ),
      ),
      iconTheme: IconThemeData(color: c.onSurface),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: c.primary,
        foregroundColor: c.onPrimary,
        elevation: 2,
        highlightElevation: 4,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.radius20),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: c.surfaceContainer,
        selectedColor: c.primary,
        disabledColor: c.surfaceContainerHigh,
        checkmarkColor: c.onPrimary,
        labelStyle: AppTextStyles.bodySmall.copyWith(
          color: c.onSurface,
          fontWeight: FontWeight.w600,
        ),
        secondaryLabelStyle: AppTextStyles.bodySmall.copyWith(
          color: c.onPrimary,
          fontWeight: FontWeight.w600,
        ),
        side: BorderSide(color: c.outlineVariant),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.radius20),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: c.surface,
        modalBackgroundColor: c.surface,
        surfaceTintColor: Colors.transparent,
        dragHandleColor: c.outline,
        shape: sheetShape,
        modalBarrierColor: c.scrim,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: c.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.radius24),
        ),
        titleTextStyle: AppTextStyles.titleLarge.copyWith(
          color: c.onSurface,
          fontWeight: FontWeight.w600,
        ),
        contentTextStyle: AppTextStyles.bodyMedium.copyWith(
          color: c.onSurfaceVariant,
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: c.inverseSurface,
        contentTextStyle: AppTextStyles.bodySmall.copyWith(
          color: c.onInverseSurface,
        ),
        actionTextColor: c.inversePrimary,
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.radius12),
        ),
      ),
      listTileTheme: ListTileThemeData(
        iconColor: c.primary,
        textColor: c.onSurface,
        selectedColor: c.primary,
        selectedTileColor: c.primaryContainer.withValues(alpha: 0.5),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.radius12),
        ),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith<Color?>(
          (Set<WidgetState> s) =>
              s.contains(WidgetState.selected) ? c.onPrimary : c.outline,
        ),
        trackColor: WidgetStateProperty.resolveWith<Color?>(
          (Set<WidgetState> s) => s.contains(WidgetState.selected)
              ? c.primary
              : c.surfaceContainerHigh,
        ),
        trackOutlineColor: WidgetStateProperty.resolveWith<Color?>(
          (Set<WidgetState> s) =>
              s.contains(WidgetState.selected) ? c.primary : c.outline,
        ),
      ),
      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith<Color?>(
          (Set<WidgetState> s) =>
              s.contains(WidgetState.selected) ? c.primary : null,
        ),
        checkColor: WidgetStatePropertyAll<Color>(c.onPrimary),
        side: BorderSide(color: c.outline, width: 1.5),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.radius4),
        ),
      ),
      radioTheme: RadioThemeData(
        fillColor: WidgetStateProperty.resolveWith<Color?>(
          (Set<WidgetState> s) =>
              s.contains(WidgetState.selected) ? c.primary : c.outline,
        ),
      ),
      sliderTheme: SliderThemeData(
        activeTrackColor: c.primary,
        inactiveTrackColor: c.primaryContainer,
        thumbColor: c.primary,
        overlayColor: c.primary.withValues(alpha: 0.12),
        trackHeight: 4,
      ),
      tabBarTheme: TabBarThemeData(
        labelColor: c.primary,
        unselectedLabelColor: c.onSurfaceVariant,
        indicatorColor: c.primary,
        dividerColor: c.outlineVariant,
        labelStyle: AppTextStyles.bodyMedium.copyWith(
          fontWeight: FontWeight.w700,
        ),
        unselectedLabelStyle: AppTextStyles.bodyMedium,
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: SegmentedButton.styleFrom(
          selectedBackgroundColor: c.primary,
          selectedForegroundColor: c.onPrimary,
          foregroundColor: c.onSurface,
          side: BorderSide(color: c.outline),
        ),
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: c.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 3,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.radius16),
        ),
        textStyle: AppTextStyles.bodyMedium.copyWith(color: c.onSurface),
      ),
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: c.inverseSurface,
          borderRadius: BorderRadius.circular(AppRadius.radius8),
        ),
        textStyle: AppTextStyles.caption.copyWith(color: c.onInverseSurface),
      ),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: c.primary,
        selectionColor: c.primary.withValues(alpha: 0.25),
        selectionHandleColor: c.primary,
      ),
      badgeTheme: const BadgeThemeData(
        backgroundColor: AppColors.leafGreen,
        textColor: AppColors.libraryGreen,
      ),
    );
  }
}

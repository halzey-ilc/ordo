import 'package:material_ui/material_ui.dart';
import 'package:ordo/design_system/page_transitions.dart';
import 'package:ordo/design_system/tokens/colors.dart';
import 'package:ordo/design_system/tokens/icons.dart';
import 'package:ordo/design_system/tokens/radii.dart';
import 'package:ordo/design_system/tokens/spacing.dart';
import 'package:ordo/design_system/tokens/typography.dart';

/// Тема приложения, собранная из токенов.
///
/// Нужна для стандартных виджетов Material (поле ввода, диалоги, шторки,
/// выделение текста), чтобы и они выглядели по-нашему. Собственные виджеты
/// Ordo берут значения из токенов напрямую.
ThemeData buildOrdoTheme() {
  const scheme = ColorScheme.light(
    primary: OrdoColors.primary,
    primaryContainer: OrdoColors.primaryContainer,
    onPrimaryContainer: OrdoColors.primary,
    secondary: OrdoColors.accent,
    onSecondary: OrdoColors.graphite,
    error: OrdoColors.danger,
    errorContainer: OrdoColors.dangerContainer,
    onSurface: OrdoColors.graphite,
    onSurfaceVariant: OrdoColors.muted,
    surfaceContainerHighest: OrdoColors.surfaceSunken,
    outline: OrdoColors.border,
    outlineVariant: OrdoColors.border,
    scrim: OrdoColors.scrim,
  );

  OutlineInputBorder border(Color color, double width) => OutlineInputBorder(
    borderRadius: OrdoRadii.mdAll,
    borderSide: BorderSide(color: color, width: width),
  );

  return ThemeData(
    fontFamily: OrdoTypography.family,
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: OrdoColors.background,
    // Отклик на нажатие даёт «пружинка», волна Material здесь лишняя.
    splashFactory: NoSplash.splashFactory,
    pageTransitionsTheme: const PageTransitionsTheme(
      builders: {
        TargetPlatform.android: OrdoPageTransitionsBuilder(),
        TargetPlatform.iOS: OrdoPageTransitionsBuilder(),
      },
    ),
    dividerColor: OrdoColors.border,
    dividerTheme: const DividerThemeData(
      color: OrdoColors.border,
      thickness: 0.5,
      space: 0.5,
    ),
    textTheme: TextTheme(
      displaySmall: OrdoTypography.display,
      headlineMedium: OrdoTypography.largeTitle,
      headlineSmall: OrdoTypography.title1,
      titleLarge: OrdoTypography.title2,
      titleMedium: OrdoTypography.head,
      bodyLarge: OrdoTypography.body,
      bodyMedium: OrdoTypography.subhead,
      bodySmall: OrdoTypography.footnote,
      labelLarge: OrdoTypography.label,
    ),
    // Один «назад» на всех экранах: шеврон, а не стрелка Android.
    actionIconTheme: ActionIconThemeData(
      backButtonIconBuilder: (_) => const Icon(OrdoIcons.chevronLeft),
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: OrdoColors.background,
      surfaceTintColor: OrdoColors.transparent,
      foregroundColor: OrdoColors.graphite,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleTextStyle: OrdoTypography.head,
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: OrdoColors.background,
      surfaceTintColor: OrdoColors.transparent,
      showDragHandle: true,
      dragHandleColor: OrdoColors.border,
      dragHandleSize: Size(36, 5),
      shape: RoundedRectangleBorder(borderRadius: OrdoRadii.sheetTop),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: OrdoColors.surface,
      surfaceTintColor: OrdoColors.transparent,
      shape: const RoundedRectangleBorder(borderRadius: OrdoRadii.xlAll),
      titleTextStyle: OrdoTypography.title2,
      contentTextStyle: OrdoTypography.body,
    ),
    listTileTheme: ListTileThemeData(
      minTileHeight: OrdoSizes.row,
      titleTextStyle: OrdoTypography.callout,
      subtitleTextStyle: OrdoTypography.footnote.copyWith(
        color: OrdoColors.muted,
      ),
      iconColor: OrdoColors.primary,
    ),
    switchTheme: SwitchThemeData(
      thumbColor: const WidgetStatePropertyAll(OrdoColors.surface),
      trackColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected)
            ? OrdoColors.primary
            : OrdoColors.border,
      ),
      trackOutlineColor: const WidgetStatePropertyAll(OrdoColors.transparent),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: OrdoColors.graphite,
      contentTextStyle: OrdoTypography.subhead.copyWith(
        color: OrdoColors.onGraphite,
      ),
      actionTextColor: OrdoColors.accent,
      shape: const RoundedRectangleBorder(borderRadius: OrdoRadii.pillAll),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: OrdoColors.primary,
        textStyle: OrdoTypography.label,
      ),
    ),
    progressIndicatorTheme: const ProgressIndicatorThemeData(
      color: OrdoColors.primary,
    ),
    textSelectionTheme: const TextSelectionThemeData(
      cursorColor: OrdoColors.primary,
      selectionColor: OrdoColors.primaryContainer,
      selectionHandleColor: OrdoColors.primary,
    ),
    inputDecorationTheme: InputDecorationThemeData(
      filled: true,
      fillColor: OrdoColors.surface,
      constraints: const BoxConstraints(minHeight: OrdoSizes.control),
      contentPadding: const EdgeInsets.symmetric(
        horizontal: OrdoSpacing.lg,
        vertical: OrdoSpacing.lg,
      ),
      hintStyle: OrdoTypography.body.copyWith(color: OrdoColors.muted),
      helperStyle: OrdoTypography.footnote.copyWith(color: OrdoColors.muted),
      errorStyle: OrdoTypography.footnote.copyWith(color: OrdoColors.danger),
      enabledBorder: border(OrdoColors.border, OrdoSizes.borderWidth),
      focusedBorder: border(OrdoColors.primary, OrdoSizes.focusBorderWidth),
      errorBorder: border(OrdoColors.danger, OrdoSizes.focusBorderWidth),
      focusedErrorBorder: border(OrdoColors.danger, OrdoSizes.focusBorderWidth),
      disabledBorder: border(OrdoColors.surfaceSunken, OrdoSizes.borderWidth),
    ),
  );
}

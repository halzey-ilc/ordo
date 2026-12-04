import 'package:material_ui/material_ui.dart';
import 'package:ordo/design_system/tokens/colors.dart';
import 'package:ordo/design_system/tokens/radii.dart';
import 'package:ordo/design_system/tokens/spacing.dart';
import 'package:ordo/design_system/tokens/typography.dart';

/// Тема приложения, собранная из токенов.
///
/// Нужна для стандартных виджетов Material (поле ввода, диалоги, выделение
/// текста), чтобы и они выглядели по-нашему. Собственные виджеты Ordo берут
/// значения из токенов напрямую.
ThemeData buildOrdoTheme() {
  const scheme = ColorScheme.light(
    primary: OrdoColors.graphite,
    onPrimary: OrdoColors.onGraphite,
    secondary: OrdoColors.lime,
    onSecondary: OrdoColors.graphite,
    error: OrdoColors.danger,
    onSurface: OrdoColors.graphite,
    onSurfaceVariant: OrdoColors.muted,
    outline: OrdoColors.border,
    scrim: OrdoColors.scrim,
  );

  OutlineInputBorder border(Color color, double width) => OutlineInputBorder(
    borderRadius: OrdoRadii.mdAll,
    borderSide: BorderSide(color: color, width: width),
  );

  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: OrdoColors.background,
    fontFamily: OrdoTypography.uiFamily,
    // Отклик на нажатие даёт «пружинка», волна Material здесь лишняя.
    splashFactory: NoSplash.splashFactory,
    textTheme: TextTheme(
      headlineSmall: OrdoTypography.headline,
      titleLarge: OrdoTypography.title,
      titleMedium: OrdoTypography.subtitle,
      bodyLarge: OrdoTypography.body,
      bodyMedium: OrdoTypography.bodySmall,
      bodySmall: OrdoTypography.caption,
      labelLarge: OrdoTypography.label,
    ),
    textSelectionTheme: const TextSelectionThemeData(
      cursorColor: OrdoColors.graphite,
      selectionColor: OrdoColors.lime,
      selectionHandleColor: OrdoColors.graphite,
    ),
    inputDecorationTheme: InputDecorationThemeData(
      filled: true,
      fillColor: OrdoColors.surface,
      constraints: const BoxConstraints(minHeight: OrdoSizes.control),
      contentPadding: const EdgeInsets.symmetric(
        horizontal: OrdoSpacing.lg,
        vertical: OrdoSpacing.md,
      ),
      hintStyle: OrdoTypography.body.copyWith(color: OrdoColors.muted),
      errorStyle: OrdoTypography.caption.copyWith(color: OrdoColors.danger),
      enabledBorder: border(OrdoColors.border, OrdoSizes.borderWidth),
      focusedBorder: border(OrdoColors.graphite, OrdoSizes.focusBorderWidth),
      errorBorder: border(OrdoColors.danger, OrdoSizes.borderWidth),
      focusedErrorBorder: border(OrdoColors.danger, OrdoSizes.focusBorderWidth),
      disabledBorder: border(OrdoColors.surfaceSunken, OrdoSizes.borderWidth),
    ),
  );
}

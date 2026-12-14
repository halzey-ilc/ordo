import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordo/design_system/tokens/colors.dart';
import 'package:ordo/design_system/tokens/spacing.dart';
import 'package:ordo/design_system/tokens/typography.dart';

/// Поле ввода с подписью над ним.
///
/// Подпись сверху, а не внутри поля: продавец видит, что вводит, даже когда
/// поле уже заполнено. Оформление рамок задаёт тема (`buildOrdoTheme`).
class OrdoTextField extends StatelessWidget {
  const new({
    required this.label,
    this.controller,
    this.hint,
    this.errorText,
    this.helperText,
    this.keyboardType,
    this.textInputAction,
    this.inputFormatters,
    this.onChanged,
    this.onSubmitted,
    this.autofocus = false,
    this.enabled = true,
    this.prefixText,
    this.autofillHints,
    this.large = false,
    super.key,
  });

  final String label;
  final TextEditingController? controller;
  final String? hint;

  /// Текст ошибки под полем. `null` — ошибки нет.
  final String? errorText;

  /// Подсказка под полем, например пересчитанная цена.
  final String? helperText;

  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final List<TextInputFormatter>? inputFormatters;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final bool autofocus;
  final bool enabled;

  /// Неизменяемое начало значения, например код страны `+996`.
  final String? prefixText;

  /// Подсказки системе автозаполнения: телефон, код из SMS.
  final Iterable<String>? autofillHints;

  /// Крупный полужирный текст: номер телефона на экране входа.
  final bool large;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: OrdoSpacing.sm),
          child: Text(
            label,
            style: OrdoTypography.caption.copyWith(color: OrdoColors.muted),
          ),
        ),
        TextField(
          controller: controller,
          keyboardType: keyboardType,
          textInputAction: textInputAction,
          inputFormatters: inputFormatters,
          onChanged: onChanged,
          onSubmitted: onSubmitted,
          autofocus: autofocus,
          enabled: enabled,
          autofillHints: autofillHints,
          style: large ? OrdoTypography.title2 : OrdoTypography.body,
          decoration: InputDecoration(
            prefixText: prefixText == null ? null : '$prefixText  ',
            prefixStyle: (large ? OrdoTypography.title2 : OrdoTypography.body)
                .copyWith(color: OrdoColors.muted),
            // Иначе код страны виден только после касания поля.
            floatingLabelBehavior: FloatingLabelBehavior.always,
            hintText: hint,
            errorText: errorText,
            helperText: helperText,
            // Подсказки и ошибки переносятся, а не обрезаются многоточием.
            helperMaxLines: 3,
            errorMaxLines: 3,
          ),
        ),
      ],
    );
  }
}

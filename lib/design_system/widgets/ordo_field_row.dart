import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordo/design_system/tokens/colors.dart';
import 'package:ordo/design_system/tokens/spacing.dart';
import 'package:ordo/design_system/tokens/typography.dart';

/// Поле строкой внутри `OrdoGroup`: подпись слева, значение справа, без
/// рамок. Несколько полей читаются как одна карточка, а не как анкета.
class OrdoFieldRow extends StatefulWidget {
  const new({
    required this.label,
    required this.controller,
    this.hint,
    this.suffix,
    this.trailing,
    this.error,
    this.keyboardType,
    this.inputFormatters,
    this.textInputAction = TextInputAction.next,
    this.textCapitalization = TextCapitalization.none,
    this.onChanged,
    this.onSubmitted,
    this.autofocus = false,
    this.wide = false,
    this.focusNode,
    super.key,
  });

  final String label;
  final TextEditingController controller;
  final String? hint;

  /// Единица после значения: «сом».
  final String? suffix;

  /// Значок состояния в конце строки.
  final Widget? trailing;
  final String? error;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final TextInputAction textInputAction;
  final TextCapitalization textCapitalization;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final bool autofocus;

  /// Значение во всю ширину, подпись живёт внутри поля: название товара.
  final bool wide;
  final FocusNode? focusNode;

  @override
  State<OrdoFieldRow> createState() => _OrdoFieldRowState();
}

class _OrdoFieldRowState extends State<OrdoFieldRow> {
  late final FocusNode _own = FocusNode();
  FocusNode get _focus => widget.focusNode ?? _own;

  @override
  void dispose() {
    _own.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final w = widget;
    final muted = OrdoTypography.body.copyWith(color: OrdoColors.muted);
    final field = Semantics(
      label: w.label,
      child: TextField(
        controller: w.controller,
        focusNode: _focus,
        autofocus: w.autofocus,
        keyboardType: w.keyboardType,
        inputFormatters: w.inputFormatters,
        textInputAction: w.textInputAction,
        textCapitalization: w.textCapitalization,
        textAlign: w.wide ? TextAlign.start : TextAlign.end,
        onChanged: w.onChanged,
        onSubmitted: w.onSubmitted,
        style: w.wide ? OrdoTypography.title2 : OrdoTypography.head,
        decoration: InputDecoration(
          isCollapsed: true,
          filled: false,
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(vertical: OrdoSpacing.md),
          hintText: w.hint ?? (w.wide ? w.label : null),
          hintStyle: (w.wide ? OrdoTypography.title2 : OrdoTypography.body)
              .copyWith(
                color: OrdoColors.muted,
                fontWeight: OrdoTypography.regular,
              ),
        ),
      ),
    );
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      excludeFromSemantics: true,
      onTap: _focus.requestFocus,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: OrdoSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ConstrainedBox(
              constraints: const BoxConstraints(
                minHeight: OrdoSizes.minTouchTarget,
              ),
              child: Row(
                children: [
                  Expanded(
                    // Подпись, значение и единица стоят на одной строке.
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        if (!w.wide) ...[
                          ExcludeSemantics(child: Text(w.label, style: muted)),
                          const SizedBox(width: OrdoSpacing.md),
                        ],
                        Expanded(child: field),
                        if (w.suffix case final suffix?)
                          // Пустому полю единица не нужна: там подсказка.
                          ValueListenableBuilder(
                            valueListenable: w.controller,
                            builder: (context, value, child) =>
                                value.text.isEmpty
                                ? const SizedBox.shrink()
                                : child!,
                            child: Padding(
                              padding: const EdgeInsets.only(
                                left: OrdoSpacing.xs,
                              ),
                              child: Text(suffix, style: muted),
                            ),
                          ),
                      ],
                    ),
                  ),
                  if (w.trailing case final trailing?) ...[
                    const SizedBox(width: OrdoSpacing.sm),
                    trailing,
                  ],
                ],
              ),
            ),
            if (w.error case final error?)
              Padding(
                padding: const EdgeInsets.only(bottom: OrdoSpacing.sm),
                child: Text(
                  error,
                  style: OrdoTypography.footnote.copyWith(
                    color: OrdoColors.danger,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordo/design_system/design_system.dart';

/// Код из SMS по клеткам, как в макете F-01a.
///
/// Под клетками лежит одно настоящее поле ввода: так работают вставка,
/// автозаполнение кода из SMS и экранные читалки, а клетки только рисуют
/// введённые цифры.
class CodeCells extends StatefulWidget {
  const new({
    required this.controller,
    required this.length,
    required this.semanticLabel,
    required this.onCompleted,
    this.hasError = false,
    this.enabled = true,
    super.key,
  });

  final TextEditingController controller;
  final int length;
  final String semanticLabel;

  /// Введена последняя цифра.
  final ValueChanged<String> onCompleted;

  final bool hasError;
  final bool enabled;

  @override
  State<CodeCells> createState() => _CodeCellsState();
}

class _CodeCellsState extends State<CodeCells> {
  final _focus = FocusNode();

  @override
  void initState() {
    super.initState();
    _focus.addListener(_rebuild);
    widget.controller.addListener(_rebuild);
    _takeFocus();
  }

  /// `autofocus` не забирает курсор у поля номера, а код ждут здесь.
  void _takeFocus() => WidgetsBinding.instance.addPostFrameCallback((_) {
    if (mounted && widget.enabled) _focus.requestFocus();
  });

  @override
  void didUpdateWidget(CodeCells oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller.removeListener(_rebuild);
      widget.controller.addListener(_rebuild);
    }
    // Код не подошёл: поле снова открыто, можно сразу набирать заново.
    if (widget.enabled && !oldWidget.enabled) _takeFocus();
  }

  @override
  void dispose() {
    widget.controller.removeListener(_rebuild);
    _focus.dispose();
    super.dispose();
  }

  void _rebuild() => setState(() {});

  @override
  Widget build(BuildContext context) {
    final text = widget.controller.text;
    return Stack(
      children: [
        Row(
          children: [
            for (var i = 0; i < widget.length; i++) ...[
              if (i > 0) const SizedBox(width: OrdoSpacing.sm),
              Expanded(child: _cell(i, text)),
            ],
          ],
        ),
        // Поле поверх клеток и прозрачное: касание по любой клетке
        // открывает клавиатуру.
        Positioned.fill(
          child: Opacity(
            opacity: 0,
            child: TextField(
              controller: widget.controller,
              focusNode: _focus,
              enabled: widget.enabled,
              keyboardType: TextInputType.number,
              autofillHints: const [AutofillHints.oneTimeCode],
              showCursor: false,
              maxLength: widget.length,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: InputDecoration(
                counterText: '',
                semanticCounterText: '',
                labelText: widget.semanticLabel,
              ),
              onChanged: (value) {
                if (value.length == widget.length) widget.onCompleted(value);
              },
            ),
          ),
        ),
      ],
    );
  }

  Widget _cell(int index, String text) {
    final filled = index < text.length;
    final active = _focus.hasFocus && index == text.length;
    final borderColor = widget.hasError
        ? OrdoColors.danger
        : active
        ? OrdoColors.primary
        : OrdoColors.border;
    return AnimatedContainer(
      duration: OrdoMotion.of(context, OrdoMotion.fast),
      curve: OrdoMotion.curve,
      height: OrdoSizes.control,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: OrdoColors.surface,
        borderRadius: OrdoRadii.mdAll,
        border: Border.all(
          color: borderColor,
          width: active ? OrdoSizes.focusBorderWidth : OrdoSizes.borderWidth,
        ),
      ),
      child: filled
          ? Text(text[index], style: OrdoTypography.title1)
          : active
          ? const SizedBox(
              width: OrdoSizes.focusBorderWidth,
              height: OrdoSpacing.xl,
              child: ColoredBox(color: OrdoColors.primary),
            )
          : null,
    );
  }
}

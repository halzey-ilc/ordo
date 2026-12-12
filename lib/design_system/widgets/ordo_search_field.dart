import 'package:material_ui/material_ui.dart';
import 'package:ordo/design_system/tokens/colors.dart';
import 'package:ordo/design_system/tokens/icons.dart';
import 'package:ordo/design_system/tokens/radii.dart';
import 'package:ordo/design_system/tokens/spacing.dart';
import 'package:ordo/design_system/tokens/typography.dart';

/// Поиск капсулой: лупа слева, крестик, когда есть что стереть.
class OrdoSearchField extends StatefulWidget {
  const new({
    required this.hint,
    required this.onChanged,
    this.controller,
    this.trailing,
    super.key,
  });

  final String hint;
  final ValueChanged<String> onChanged;

  /// Свой контроллер нужен, только если текст меняют и снаружи.
  final TextEditingController? controller;

  /// Кнопка внутри поля справа, пока поле пустое: скан.
  final Widget? trailing;

  @override
  State<OrdoSearchField> createState() => _OrdoSearchFieldState();
}

class _OrdoSearchFieldState extends State<OrdoSearchField> {
  late final _own = TextEditingController();
  TextEditingController get _text => widget.controller ?? _own;

  @override
  void dispose() {
    _own.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const border = OutlineInputBorder(
      borderRadius: OrdoRadii.pillAll,
      borderSide: BorderSide.none,
    );
    return SizedBox(
      height: OrdoSizes.minTouchTarget,
      child: ListenableBuilder(
        listenable: _text,
        builder: (context, _) => TextField(
          controller: _text,
          onChanged: widget.onChanged,
          textInputAction: TextInputAction.search,
          textAlignVertical: TextAlignVertical.center,
          style: OrdoTypography.callout,
          decoration: InputDecoration(
            hintText: widget.hint,
            hintStyle: OrdoTypography.callout.copyWith(color: OrdoColors.muted),
            isDense: true,
            constraints: const BoxConstraints(),
            contentPadding: const EdgeInsets.symmetric(
              vertical: OrdoSpacing.md,
            ),
            prefixIcon: const Icon(
              OrdoIcons.search,
              size: OrdoSizes.icon,
              color: OrdoColors.muted,
            ),
            suffixIcon: _text.text.isEmpty
                ? widget.trailing
                : IconButton(
                    tooltip: MaterialLocalizations.of(context)
                        .deleteButtonTooltip,
                    onPressed: () {
                      _text.clear();
                      widget.onChanged('');
                    },
                    icon: const Icon(
                      OrdoIcons.close,
                      size: 20,
                      color: OrdoColors.muted,
                    ),
                  ),
            border: border,
            enabledBorder: border,
            focusedBorder: border,
          ),
        ),
      ),
    );
  }
}

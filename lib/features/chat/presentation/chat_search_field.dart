import 'package:material_ui/material_ui.dart';
import 'package:ordo/design_system/design_system.dart';

/// Поиск над чатами: подпись по центру, пока в поле не начали писать.
class ChatSearchField extends StatefulWidget {
  const new({
    required this.controller,
    required this.hint,
    required this.onChanged,
    super.key,
  });

  final TextEditingController controller;
  final String hint;
  final ValueChanged<String> onChanged;

  @override
  State<ChatSearchField> createState() => _ChatSearchFieldState();
}

class _ChatSearchFieldState extends State<ChatSearchField> {
  final _focus = FocusNode();

  static const _border = OutlineInputBorder(
    borderRadius: OrdoRadii.smAll,
    borderSide: BorderSide.none,
  );

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: Listenable.merge([_focus, widget.controller]),
    builder: (context, _) {
      final idle = !_focus.hasFocus && widget.controller.text.isEmpty;
      final icon = Icon(
        OrdoIcons.search,
        size: 18,
        color: idle ? OrdoColors.muted : OrdoColors.primary,
      );
      return SizedBox(
        height: OrdoSizes.controlSmall,
        child: Stack(
          alignment: Alignment.center,
          children: [
            TextField(
              controller: widget.controller,
              focusNode: _focus,
              onChanged: widget.onChanged,
              textInputAction: TextInputAction.search,
              textAlignVertical: TextAlignVertical.center,
              expands: true,
              maxLines: null,
              decoration: InputDecoration(
                hintText: idle ? null : widget.hint,
                prefixIcon: idle ? null : icon,
                filled: true,
                fillColor: OrdoColors.surfaceSunken,
                isDense: true,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: OrdoSpacing.md,
                ),
                border: _border,
                enabledBorder: _border,
                focusedBorder: _border,
              ),
            ),
            if (idle)
              IgnorePointer(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: OrdoSpacing.sm,
                  children: [
                    icon,
                    Text(
                      widget.hint,
                      style: OrdoTypography.callout.copyWith(
                        color: OrdoColors.muted,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      );
    },
  );
}

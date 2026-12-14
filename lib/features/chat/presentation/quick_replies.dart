import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/features/chat/presentation/chat_look_view_model.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';

List<String> _ready(AppLocalizations l10n) => [
  l10n.quickReplyInStock,
  l10n.quickReplyHold,
  l10n.quickReplyPrice,
  l10n.quickReplyTradeIn,
  l10n.quickReplyHours,
];

/// Готовые ответы покупателю над пустым полем. Касание ставит текст в
/// поле: перед отправкой его можно поправить.
class QuickRepliesBar extends ConsumerWidget {
  const new({required this.controller, required this.palette, super.key});

  final TextEditingController controller;
  final ChatPalette palette;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final replies = ref.watch(quickRepliesProvider) ?? _ready(l10n);
    return ListenableBuilder(
      listenable: controller,
      builder: (context, child) => OrdoAnimatedSize(
        duration: OrdoMotion.fast,
        alignment: Alignment.bottomCenter,
        child: controller.text.isEmpty
            ? child!
            : const SizedBox(width: double.infinity),
      ),
      child: SizedBox(
        height: OrdoSizes.controlSmall + OrdoSpacing.xs,
        child: ListView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.only(bottom: OrdoSpacing.xs),
          children: [
            _Chip(
              palette: palette,
              icon: OrdoIcons.tune,
              label: l10n.quickRepliesEdit,
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const QuickRepliesScreen(),
                ),
              ),
            ),
            for (final reply in replies)
              _Chip(
                palette: palette,
                label: reply,
                onTap: () {
                  unawaited(HapticFeedback.selectionClick());
                  controller.value = TextEditingValue(
                    text: reply,
                    selection: TextSelection.collapsed(offset: reply.length),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const new({
    required this.palette,
    required this.label,
    required this.onTap,
    this.icon,
  });

  final ChatPalette palette;

  /// С [icon] — только для экранного диктора.
  final String label;
  final IconData? icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(right: OrdoSpacing.sm),
    child: Pressable(
      semanticLabel: label,
      onPressed: onTap,
      child: Container(
        // Без ширины капсула с выравниванием заняла бы всю полосу.
        width: icon == null ? null : OrdoSizes.controlSmall,
        constraints: const BoxConstraints(maxWidth: 260),
        padding: EdgeInsets.symmetric(
          horizontal: icon == null ? OrdoSpacing.lg : 0,
        ),
        decoration: BoxDecoration(
          color: palette.field,
          borderRadius: OrdoRadii.pillAll,
        ),
        child: icon == null
            ? Center(
                widthFactor: 1,
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: OrdoTypography.subhead.copyWith(color: palette.text),
                ),
              )
            : Icon(icon, size: 20, color: palette.action),
      ),
    ),
  );
}

/// Свои быстрые ответы: добавить, исправить, убрать.
class QuickRepliesScreen extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<QuickRepliesScreen> createState() => _QuickRepliesState();
}

class _QuickRepliesState extends ConsumerState<QuickRepliesScreen> {
  static const _limit = 12;

  final _text = TextEditingController();

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _save(List<String> replies) =>
      ref.read(quickRepliesProvider.notifier).save(replies);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final replies = ref.watch(quickRepliesProvider) ?? _ready(l10n);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.quickRepliesTitle)),
      body: ListView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: const EdgeInsets.only(bottom: OrdoSpacing.xl),
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: OrdoSpacing.xl),
            child: Text(
              l10n.quickRepliesHint,
              style: OrdoTypography.subhead.copyWith(color: OrdoColors.muted),
            ),
          ),
          const SizedBox(height: OrdoSpacing.lg),
          if (replies.length < _limit)
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: OrdoSpacing.screen,
              ),
              child: ListenableBuilder(
                listenable: _text,
                builder: (context, _) => Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: OrdoTextField(
                        controller: _text,
                        label: l10n.quickRepliesNew,
                        inputFormatters: [
                          LengthLimitingTextInputFormatter(200),
                        ],
                      ),
                    ),
                    const SizedBox(width: OrdoSpacing.sm),
                    OrdoRoundButton(
                      icon: OrdoIcons.add,
                      label: l10n.quickRepliesAdd,
                      accent: _text.text.trim().isNotEmpty,
                      onPressed: _text.text.trim().isEmpty
                          ? null
                          : () {
                              unawaited(_save([_text.text.trim(), ...replies]));
                              _text.clear();
                            },
                    ),
                  ],
                ),
              ),
            ),
          const SizedBox(height: OrdoSpacing.lg),
          if (replies.isNotEmpty)
            OrdoGroup(
              children: [
                for (final (i, reply) in replies.indexed)
                  OrdoRow(
                    title: reply,
                    chevron: false,
                    trailing: IconButton(
                      tooltip: l10n.quickRepliesRemove,
                      onPressed: () =>
                          unawaited(_save([...replies]..removeAt(i))),
                      icon: const Icon(
                        OrdoIcons.close,
                        size: 18,
                        color: OrdoColors.muted,
                      ),
                    ),
                  ),
              ],
            ),
        ],
      ),
    );
  }
}

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordo/core/share/whatsapp.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/features/assistant/domain/assistant_result.dart';
import 'package:ordo/features/assistant/presentation/assistant_skin.dart';
import 'package:ordo/features/assistant/presentation/assistant_view_model.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';

/// Отложено: готовое сообщение клиенту, отправка и отмена брони.
class AssistantHeldCard extends ConsumerStatefulWidget {
  const new({required this.result, super.key});

  final HeldResult result;

  @override
  ConsumerState<AssistantHeldCard> createState() => _AssistantHeldCardState();
}

class _AssistantHeldCardState extends ConsumerState<AssistantHeldCard> {
  TextEditingController? _text;

  /// Куда открыли сообщение: `null` — ещё никуда.
  bool? _telegram;

  @override
  void dispose() {
    _text?.dispose();
    super.dispose();
  }

  String get _until => DateFormat.Hm('ru').format(widget.result.until);

  String _message(AppLocalizations l10n) {
    final HeldResult(:item, :place, :customer) = widget.result;
    final title = item.variant.title;
    final price = item.variant.salePrice.format();
    return customer == null
        ? l10n.aiHoldTextUntil(title, price, _until, place)
        : l10n.aiHoldTextNamedUntil(customer.name, title, price, _until, place);
  }

  Future<void> _send(String text, {required bool telegram}) async {
    final phone = widget.result.customer?.phone;
    final opened = telegram
        ? await openTelegramText(text)
        : phone == null
        ? await openWhatsAppText(text)
        : await openWhatsApp(phone, text);
    if (opened && mounted) setState(() => _telegram = telegram);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final vm = ref.read(assistantViewModelProvider.notifier);
    final text = _text ??= TextEditingController(text: _message(l10n));
    final link = TextButton.styleFrom(
      foregroundColor: AssistantSkin.of(context).glow,
      minimumSize: const Size(0, OrdoSizes.minTouchTarget),
    );
    if (_telegram case final telegram?) {
      final name = widget.result.customer?.name;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            telegram ? l10n.aiSentTelegram : l10n.aiSentWhatsApp,
            style: OrdoTypography.title1.copyWith(color: OrdoColors.onGraphite),
          ),
          const SizedBox(height: OrdoSpacing.sm),
          Text(
            name == null
                ? l10n.aiSentHintNoName(_until)
                : l10n.aiSentHint(name, _until),
            style: OrdoTypography.callout.copyWith(
              color: AssistantSkin.of(context).muted,
            ),
          ),
          const SizedBox(height: OrdoSpacing.xlg),
          OrdoButton(label: l10n.aiSentOk, onPressed: vm.reset),
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DecoratedBox(
          decoration: const BoxDecoration(
            color: OrdoColors.surface,
            borderRadius: OrdoRadii.lgAll,
          ),
          child: MessageField(controller: text),
        ),
        const SizedBox(height: OrdoSpacing.md),
        OrdoButton(
          label: l10n.aiSendWhatsApp,
          icon: OrdoIcons.whatsapp,
          onPressed: () => unawaited(_send(text.text, telegram: false)),
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            TextButton.icon(
              style: link,
              onPressed: () => unawaited(_send(text.text, telegram: true)),
              icon: const Icon(OrdoIcons.telegram, color: OrdoColors.telegram),
              label: Text(l10n.aiViaTelegram),
            ),
            TextButton(
              style: link,
              onPressed: () {
                vm.cancelHold();
                ScaffoldMessenger.of(
                  context,
                ).showSnackBar(SnackBar(content: Text(l10n.aiHoldCancelled)));
              },
              child: Text(l10n.aiHoldCancel),
            ),
          ],
        ),
      ],
    );
  }
}

/// Сообщение без рамки поля: правится касанием прямо в пузыре.
class MessageField extends StatelessWidget {
  const new({
    required this.controller,
    this.focus,
    this.readOnly = false,
    super.key,
  });

  final TextEditingController controller;
  final FocusNode? focus;
  final bool readOnly;

  @override
  Widget build(BuildContext context) => TextField(
    controller: controller,
    focusNode: focus,
    readOnly: readOnly,
    minLines: 2,
    maxLines: 8,
    style: OrdoTypography.callout,
    decoration: const InputDecoration(
      filled: false,
      contentPadding: EdgeInsets.all(OrdoSpacing.lg),
      border: InputBorder.none,
      enabledBorder: InputBorder.none,
      focusedBorder: InputBorder.none,
    ),
  );
}

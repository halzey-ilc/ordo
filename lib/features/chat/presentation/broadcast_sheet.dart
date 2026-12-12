import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordo/core/result/result.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/features/chat/data/chat_providers.dart';
import 'package:ordo/features/chat/presentation/chat_view_model.dart';
import 'package:ordo/features/chat/presentation/chat_widgets.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';
import 'package:powersync/powersync.dart' show uuid;

/// Рассылка покупателям магазина (только владелец и администратор).
Future<void> showBroadcastSheet(BuildContext context, String orgId) =>
    showOrdoSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: OrdoColors.background,
      shape: const RoundedRectangleBorder(borderRadius: OrdoRadii.sheetTop),
      builder: (_) => _BroadcastSheet(orgId: orgId),
    );

class _BroadcastSheet extends ConsumerStatefulWidget {
  const new({required this.orgId});

  final String orgId;

  @override
  ConsumerState<_BroadcastSheet> createState() => _BroadcastSheetState();
}

class _BroadcastSheetState extends ConsumerState<_BroadcastSheet> {
  // Один id на открытие листа: повтор после обрыва не шлёт второй раз.
  final String _id = uuid.v4();
  final _text = TextEditingController();
  String? _error;
  var _busy = false;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final l10n = AppLocalizations.of(context);
    setState(() {
      _busy = true;
      _error = null;
    });
    final result = await ref
        .read(chatRepositoryProvider)
        .broadcast(id: _id, orgId: widget.orgId, body: _text.text);
    if (!mounted) return;
    switch (result) {
      case Ok(:final value):
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(content: Text(l10n.chatBroadcastDone(value))),
          );
      case Err(:final failure):
        setState(() {
          _busy = false;
          _error = chatErrorText(l10n, failure);
        });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final count = ref.watch(broadcastCountProvider(widget.orgId));
    final people = count.value ?? 0;
    final error =
        _error ??
        switch (count) {
          AsyncError(:final error) => chatErrorText(l10n, error),
          _ => null,
        };
    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          OrdoSpacing.screen,
          OrdoSpacing.xl,
          OrdoSpacing.screen,
          OrdoSpacing.lg + MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(l10n.chatBroadcast, style: OrdoTypography.title2),
            const SizedBox(height: OrdoSpacing.md),
            TextField(
              controller: _text,
              minLines: 3,
              maxLines: 6,
              maxLength: 1000,
              textCapitalization: TextCapitalization.sentences,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                labelText: l10n.chatBroadcastText,
                hintText: l10n.chatBroadcastExample,
                hintMaxLines: 3,
              ),
            ),
            const SizedBox(height: OrdoSpacing.sm),
            Text(
              count.hasValue && people == 0
                  ? l10n.chatBroadcastNobody
                  : l10n.chatBroadcastNote,
              style: OrdoTypography.footnote.copyWith(color: OrdoColors.muted),
            ),
            if (error != null)
              Padding(
                padding: const EdgeInsets.only(top: OrdoSpacing.sm),
                child: Text(
                  error,
                  style: OrdoTypography.footnote.copyWith(
                    color: OrdoColors.danger,
                  ),
                ),
              ),
            const SizedBox(height: OrdoSpacing.lg),
            OrdoButton(
              label: l10n.chatBroadcastSend(people),
              loading: _busy,
              onPressed: people == 0 || _text.text.trim().isEmpty
                  ? null
                  : _send,
            ),
          ],
        ),
      ),
    );
  }
}

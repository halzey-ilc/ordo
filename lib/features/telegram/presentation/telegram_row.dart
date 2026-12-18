import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordo/core/result/result.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/features/telegram/data/telegram_providers.dart';
import 'package:ordo/features/telegram/domain/telegram.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';
import 'package:url_launcher/url_launcher.dart';

String telegramFailureText(AppLocalizations l10n, TelegramFailure f) =>
    switch (f) {
      TelegramNotConfigured() => l10n.telegramNotConfigured,
      TelegramNotAllowed() => l10n.telegramNotAllowed,
      TelegramOffline() => l10n.telegramOffline,
    };

/// Строка «Отчёт в Telegram» в меню аккаунта. Не подключён — касание
/// открывает бота; подключён — шторка с «Отключить».
class TelegramRow extends ConsumerStatefulWidget {
  const new({required this.orgId, super.key});

  final String orgId;

  @override
  ConsumerState<TelegramRow> createState() => _TelegramRowState();
}

class _TelegramRowState extends ConsumerState<TelegramRow> {
  bool _busy = false;

  Future<void> _connect() async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _busy = true);
    final result = await ref
        .read(telegramRepositoryProvider)
        .link(widget.orgId);
    if (!mounted) return;
    setState(() => _busy = false);
    switch (result) {
      case Ok(value: final url):
        messenger.showSnackBar(SnackBar(content: Text(l10n.telegramOpenBot)));
        await launchUrl(url, mode: LaunchMode.externalApplication);
      case Err(:final failure):
        messenger.showSnackBar(
          SnackBar(content: Text(telegramFailureText(l10n, failure))),
        );
    }
  }

  Future<void> _manage() => showOrdoSheet<void>(
    context: context,
    useRootNavigator: true,
    backgroundColor: OrdoColors.background,
    shape: const RoundedRectangleBorder(borderRadius: OrdoRadii.sheetTop),
    builder: (sheet) {
      final l10n = AppLocalizations.of(sheet);
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(OrdoSpacing.xlg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(l10n.telegramTitle, style: OrdoTypography.title1),
              const SizedBox(height: OrdoSpacing.xs),
              Text(
                l10n.telegramHint,
                style: OrdoTypography.subhead.copyWith(color: OrdoColors.muted),
              ),
              const SizedBox(height: OrdoSpacing.xlg),
              OrdoButton.secondary(
                label: l10n.telegramDisconnect,
                onPressed: () {
                  Navigator.of(sheet).pop();
                  unawaited(
                    ref.read(telegramRepositoryProvider).unlink(widget.orgId),
                  );
                },
              ),
            ],
          ),
        ),
      );
    },
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final connected =
        ref.watch(telegramConnectedProvider(widget.orgId)).value ?? false;
    return OrdoRow(
      leading: const OrdoIconTile(
        OrdoIcons.telegram,
        color: OrdoColors.telegram,
      ),
      title: l10n.telegramTitle,
      subtitle: connected ? null : l10n.telegramHint,
      trailing: _busy
          ? const SizedBox.square(
              dimension: OrdoSpacing.lg,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : Text(
              connected ? l10n.telegramOn : l10n.telegramConnect,
              style: OrdoTypography.callout.copyWith(
                color: connected ? OrdoColors.success : OrdoColors.primary,
              ),
            ),
      onTap: _busy ? null : (connected ? _manage : _connect),
    );
  }
}

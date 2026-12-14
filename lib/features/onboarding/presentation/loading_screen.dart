import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/features/sync/sync.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';

/// Первая загрузка данных после входа. Если сервер молчит, экран не держит
/// человека: объясняет, что случилось, и предлагает Маркет или выход.
class LoadingScreen extends StatefulWidget {
  const new({this.onMarket, super.key});

  /// Сколько ждём, прежде чем признать, что загрузка затянулась.
  static const patience = Duration(seconds: 10);

  /// `null` — данные с сервера не ждём, выходить некуда.
  final VoidCallback? onMarket;

  @override
  State<LoadingScreen> createState() => _LoadingScreenState();
}

class _LoadingScreenState extends State<LoadingScreen> {
  late final Timer _timer;
  bool _slow = false;

  @override
  void initState() {
    super.initState();
    _timer = Timer(LoadingScreen.patience, () => setState(() => _slow = true));
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final onMarket = widget.onMarket;
    final stuck = _slow && onMarket != null;
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(OrdoSpacing.lg),
          child: Column(
            children: [
              const Spacer(),
              const OrdoMark(size: 64),
              const SizedBox(height: OrdoSpacing.lg),
              Text(
                stuck ? l10n.loadingSlowTitle : l10n.syncStatusLoading,
                textAlign: TextAlign.center,
                style: stuck
                    ? OrdoTypography.head
                    : OrdoTypography.body.copyWith(color: OrdoColors.muted),
              ),
              if (stuck) ...[
                const SizedBox(height: OrdoSpacing.sm),
                Text(
                  l10n.loadingSlowBody,
                  textAlign: TextAlign.center,
                  style: OrdoTypography.body.copyWith(color: OrdoColors.muted),
                ),
              ],
              const Spacer(),
              if (stuck) ...[
                OrdoButton(label: l10n.loadingToMarket, onPressed: onMarket),
                const SizedBox(height: OrdoSpacing.sm),
                const _SignOut(),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Выход отсюда без вопроса: терять нечего, данные ещё не пришли. Если на
/// телефоне всё же есть неотправленное, сервис выхода откажет.
class _SignOut extends ConsumerWidget {
  const new();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final busy = ref.watch(signOutViewModelProvider);
    return OrdoButton.secondary(
      label: l10n.signOut,
      onPressed: busy
          ? null
          : () async {
              final pending = await ref
                  .read(signOutViewModelProvider.notifier)
                  .signOut();
              if (pending == null || !context.mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(l10n.signOutBlocked(pending))),
              );
            },
    );
  }
}

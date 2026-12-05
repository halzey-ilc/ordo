import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordo/core/result/result.dart';
import 'package:ordo/features/sync/data/backend_providers.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'sign_out_button.g.dart';

/// Выход с проверкой очереди. Возвращает число неотправленных изменений,
/// если выйти нельзя, иначе `null`.
@riverpod
class SignOutViewModel extends _$SignOutViewModel {
  @override
  bool build() => false;

  Future<int?> signOut() async {
    if (state) return null;
    state = true;
    final result = await ref.read(signOutServiceProvider).signOut();
    if (ref.mounted) state = false;
    return switch (result) {
      Ok() => null,
      Err(:final failure) => failure.pendingUploads,
    };
  }
}

/// Кнопка «Выйти» с подтверждением.
class SignOutButton extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final busy = ref.watch(signOutViewModelProvider);
    return IconButton(
      tooltip: l10n.signOut,
      icon: const Icon(Icons.logout),
      onPressed: busy
          ? null
          : () async {
              final confirmed = await showDialog<bool>(
                context: context,
                builder: (context) => AlertDialog(
                  title: Text(l10n.signOutConfirmTitle),
                  content: Text(l10n.signOutConfirmBody),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context, false),
                      child: Text(l10n.commonCancel),
                    ),
                    TextButton(
                      onPressed: () => Navigator.pop(context, true),
                      child: Text(l10n.signOut),
                    ),
                  ],
                ),
              );
              if (confirmed != true) return;
              final pending = await ref
                  .read(signOutViewModelProvider.notifier)
                  .signOut();
              if (pending != null && context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(l10n.signOutBlocked(pending))),
                );
              }
            },
    );
  }
}

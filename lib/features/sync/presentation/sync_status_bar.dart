import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/features/sync/domain/sync_state.dart';
import 'package:ordo/features/sync/presentation/rejections_sheet.dart';
import 'package:ordo/features/sync/presentation/sync_view_model.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';

/// Строка состояния синхронизации: есть ли связь и сколько изменений ждут
/// отправки. Продавцу важно видеть, что продажа сохранена, даже без сети.
/// Офлайн — не ошибка: серый цвет и «сохранено на телефоне».
class SyncStatusBar extends ConsumerWidget {
  const new({this.quiet = false, super.key});

  /// Показывать, только когда есть что сказать: нет сети, идёт отправка,
  /// отказ сервера.
  final bool quiet;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state =
        ref.watch(syncStateProvider).value ?? const SyncState.initial();
    if (quiet && state.isCalm) return const SizedBox.shrink();
    final view = SyncStatusView(state: state);
    if (state.rejected == 0) return view;
    return InkWell(
      borderRadius: OrdoRadii.smAll,
      onTap: () => showRejections(context, ref),
      child: view,
    );
  }
}

/// Отображение без зависимости от провайдеров, чтобы проверять в тестах.
class SyncStatusView extends StatelessWidget {
  const new({required this.state, super.key});

  final SyncState state;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final (label, color) = switch (state) {
      SyncState(rejected: > 0) => (
        l10n.syncRejected(state.rejected),
        OrdoColors.danger,
      ),
      SyncState(isOnline: false, hasPendingUploads: true) => (
        l10n.syncStatusOfflinePending(state.pendingUploads),
        OrdoColors.offline,
      ),
      SyncState(isOnline: false) => (
        l10n.syncStatusOffline,
        OrdoColors.offline,
      ),
      SyncState(hasPendingUploads: true) => (
        l10n.syncStatusSending(state.pendingUploads),
        OrdoColors.info,
      ),
      SyncState(hasSynced: false) => (l10n.syncStatusLoading, OrdoColors.info),
      _ => (l10n.syncStatusSynced, OrdoColors.success),
    };
    return Semantics(
      liveRegion: true,
      label: label,
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          DecoratedBox(
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            child: const SizedBox.square(dimension: OrdoSpacing.sm),
          ),
          const SizedBox(width: OrdoSpacing.xs),
          Flexible(
            child: Text(
              label,
              style: OrdoTypography.caption.copyWith(color: color),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}

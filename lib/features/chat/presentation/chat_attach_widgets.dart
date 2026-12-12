import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/features/market/market.dart';
import 'package:ordo/features/photos/photos.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';

/// «Отмена», сколько выбрано и выбор альбома.
class AttachHeader extends StatelessWidget {
  const new({
    required this.title,
    required this.onCancel,
    required this.onAlbum,
    super.key,
  });

  final String title;
  final VoidCallback onCancel;
  final VoidCallback? onAlbum;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: OrdoSpacing.sm),
      child: Row(
        children: [
          Expanded(
            child: Align(
              alignment: Alignment.centerLeft,
              child: _Side(label: l10n.chatAttachCancel, onTap: onCancel),
            ),
          ),
          Text(title, style: OrdoTypography.head),
          Expanded(
            child: Align(
              alignment: Alignment.centerRight,
              child: onAlbum == null
                  ? null
                  : _Side(label: l10n.chatAttachAlbum, onTap: onAlbum!),
            ),
          ),
        ],
      ),
    );
  }
}

class _Side extends StatelessWidget {
  const new({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => TextButton(
    onPressed: onTap,
    style: TextButton.styleFrom(
      foregroundColor: OrdoColors.primary,
      minimumSize: const Size.square(OrdoSizes.minTouchTarget),
      textStyle: OrdoTypography.callout,
      padding: const EdgeInsets.symmetric(horizontal: OrdoSpacing.lg),
    ),
    child: Text(label),
  );
}

/// Действия по четыре в ряд.
class AttachActions extends StatelessWidget {
  const new(this.tiles, {super.key});

  static const _inRow = 4;

  final List<Widget> tiles;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(
      OrdoSpacing.sm,
      OrdoSpacing.lg,
      OrdoSpacing.sm,
      OrdoSpacing.md,
    ),
    child: Column(
      spacing: OrdoSpacing.md,
      children: [
        for (var row = 0; row < tiles.length; row += _inRow)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (var i = row; i < row + _inRow; i++)
                Expanded(child: tiles.elementAtOrNull(i) ?? const SizedBox()),
            ],
          ),
      ],
    ),
  );
}

/// Альбомы телефона: «Все фото», камера, мессенджеры.
class AttachAlbums extends StatelessWidget {
  const new({required this.albums, required this.current, super.key});

  final List<GalleryAlbum> albums;
  final GalleryAlbum? current;

  @override
  Widget build(BuildContext context) => SafeArea(
    child: ListView.builder(
      shrinkWrap: true,
      padding: const EdgeInsets.only(bottom: OrdoSpacing.lg),
      itemCount: albums.length,
      itemBuilder: (context, i) => OrdoRow(
        title: albums[i].name.isEmpty
            ? AppLocalizations.of(context).chatAttachAll
            : albums[i].name,
        trailing: Text(
          '${albums[i].count}',
          style: OrdoTypography.callout.copyWith(color: OrdoColors.muted),
        ),
        emphasized: albums[i].id == current?.id,
        chevron: false,
        onTap: () => Navigator.of(context).pop(albums[i]),
      ),
    ),
  );
}

/// Подпись к альбому и отправка.
class AttachCaptionBar extends StatelessWidget {
  const new({
    required this.controller,
    required this.count,
    required this.sending,
    required this.onSend,
    super.key,
  });

  final TextEditingController controller;
  final int count;
  final bool sending;
  final VoidCallback onSend;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    const border = OutlineInputBorder(
      borderRadius: OrdoRadii.pillAll,
      borderSide: BorderSide(color: OrdoColors.transparent),
    );
    return DecoratedBox(
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: OrdoColors.border, width: 0.5)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(OrdoSpacing.md),
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: controller,
                maxLength: 500,
                textCapitalization: TextCapitalization.sentences,
                style: OrdoTypography.callout,
                decoration: InputDecoration(
                  hintText: l10n.chatAttachCaption,
                  counterText: '',
                  isDense: true,
                  filled: true,
                  fillColor: OrdoColors.background,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: OrdoSpacing.lg,
                    vertical: OrdoSpacing.md,
                  ),
                  border: border,
                  enabledBorder: border,
                  focusedBorder: border,
                ),
              ),
            ),
            const SizedBox(width: OrdoSpacing.sm),
            Pressable(
              semanticLabel: l10n.chatAttachSendPhotos(count),
              onPressed: sending ? null : onSend,
              child: ExcludeSemantics(
                child: Container(
                  height: OrdoSizes.minTouchTarget,
                  constraints: const BoxConstraints(minWidth: 68),
                  padding: const EdgeInsets.symmetric(
                    horizontal: OrdoSpacing.lg,
                  ),
                  alignment: Alignment.center,
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [OrdoColors.primaryLight, OrdoColors.primary],
                    ),
                    borderRadius: OrdoRadii.pillAll,
                    boxShadow: OrdoShadows.thumb,
                  ),
                  child: sending
                      ? const SizedBox.square(
                          dimension: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: OrdoColors.onGraphite,
                          ),
                        )
                      : Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              OrdoIcons.telegram,
                              size: 18,
                              color: OrdoColors.onGraphite,
                            ),
                            const SizedBox(width: OrdoSpacing.xs),
                            Text(
                              '$count',
                              style: OrdoTypography.head.copyWith(
                                color: OrdoColors.onGraphite,
                              ),
                            ),
                          ],
                        ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Открытые брони магазина: вставляет в сообщение код и товар.
class AttachOrderPicker extends ConsumerWidget {
  const new({required this.orgId, required this.l10n, super.key});

  final String orgId;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final orders = ref.watch(shopOrdersProvider(orgId));
    final open = orders.value?.where((o) => o.status.isOpen).toList();
    return SafeArea(
      child: open == null && orders.isLoading
          ? const SizedBox(
              height: 160,
              child: Center(child: CircularProgressIndicator()),
            )
          : open == null || open.isEmpty
          ? Padding(
              padding: const EdgeInsets.all(OrdoSpacing.xl),
              child: Text(
                open == null ? l10n.chatErrorOffline : l10n.chatNoOrders,
                textAlign: TextAlign.center,
                style: OrdoTypography.body.copyWith(color: OrdoColors.muted),
              ),
            )
          : ListView(
              shrinkWrap: true,
              padding: const EdgeInsets.symmetric(vertical: OrdoSpacing.lg),
              children: [
                OrdoGroup(
                  children: [
                    for (final o in open)
                      OrdoRow(
                        title: l10n.chatOrderBanner(o.code),
                        subtitle: '${o.title} · ${o.total.format()}',
                        onTap: () => Navigator.of(context).pop(
                          '${l10n.chatOrderBanner(o.code)}\n'
                          '${o.title}, ${o.total.format()}',
                        ),
                      ),
                  ],
                ),
              ],
            ),
    );
  }
}

/// Круглая кнопка вложения с подписью.
class AttachTile extends StatelessWidget {
  const new({
    required this.icon,
    required this.label,
    required this.onTap,
    this.color = OrdoColors.primaryContainer,
    this.iconColor = OrdoColors.primary,
    super.key,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color color;
  final Color iconColor;

  @override
  Widget build(BuildContext context) => Pressable(
    onPressed: onTap,
    child: Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          DecoratedBox(
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            child: SizedBox.square(
              dimension: 56,
              child: Icon(icon, color: iconColor),
            ),
          ),
          const SizedBox(height: OrdoSpacing.sm),
          Text(
            label,
            textAlign: TextAlign.center,
            style: OrdoTypography.footnote,
          ),
        ],
      ),
    ),
  );
}

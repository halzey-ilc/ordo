import 'package:flutter/widgets.dart';
import 'package:ordo/design_system/tokens/colors.dart';
import 'package:ordo/design_system/tokens/typography.dart';

/// Смысл бейджа. Статус всегда со словом, не одним цветом.
enum OrdoBadgeTone {
  success,
  warning,
  danger,
  offline,
  primary,

  /// Шафран: «Лучшее».
  accent,
}

/// Бейдж-капсула: «Сходится», «Срок сегодня», «Офлайн · сохранено».
class OrdoBadge extends StatelessWidget {
  const new(this.label, {this.tone = OrdoBadgeTone.primary, super.key});

  final String label;
  final OrdoBadgeTone tone;

  @override
  Widget build(BuildContext context) {
    final (background, foreground) = switch (tone) {
      OrdoBadgeTone.success => (
        OrdoColors.successContainer,
        OrdoColors.success,
      ),
      OrdoBadgeTone.warning => (
        OrdoColors.warningContainer,
        OrdoColors.warning,
      ),
      OrdoBadgeTone.danger => (OrdoColors.dangerContainer, OrdoColors.danger),
      OrdoBadgeTone.offline => (
        OrdoColors.offlineContainer,
        OrdoColors.offline,
      ),
      OrdoBadgeTone.primary => (
        OrdoColors.primaryContainer,
        OrdoColors.primary,
      ),
      OrdoBadgeTone.accent => (OrdoColors.accent, OrdoColors.graphite),
    };
    return Container(
      height: 26,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: background,
        borderRadius: const BorderRadius.all(Radius.circular(13)),
      ),
      // widthFactor: значок по ширине текста, даже в свободном месте.
      child: Align(
        widthFactor: 1,
        child: Text(
          label,
          maxLines: 1,
          style: OrdoTypography.caption.copyWith(
            color: foreground,
            fontSize: 12,
            fontWeight: OrdoTypography.semibold,
          ),
        ),
      ),
    );
  }
}

/// Красный счётчик на круглой кнопке: непрочитанные, тревоги.
class OrdoCounter extends StatelessWidget {
  const new(
    this.count, {
    this.accent = false,
    this.calm = false,
    this.quiet = false,
    super.key,
  });

  final int count;

  /// Шафрановый счётчик на тёмном фоне кассы.
  final bool accent;

  /// Серый: вкладка не выбрана.
  final bool quiet;

  /// Спокойный бирюзовый: непрочитанные сообщения — не тревога.
  final bool calm;

  @override
  Widget build(BuildContext context) => Container(
    constraints: const BoxConstraints(minWidth: 20),
    height: 20,
    padding: const EdgeInsets.symmetric(horizontal: 5),
    alignment: Alignment.center,
    decoration: BoxDecoration(
      color: accent
          ? OrdoColors.accent
          : quiet
          ? OrdoColors.muted
          : calm
          ? OrdoColors.primary
          : OrdoColors.danger,
      borderRadius: const BorderRadius.all(Radius.circular(10)),
      border: Border.all(color: OrdoColors.background, width: 2),
    ),
    child: Text(
      count > 99 ? '99+' : '$count',
      style: OrdoTypography.caption.copyWith(
        fontSize: 11,
        height: 1,
        fontWeight: OrdoTypography.bold,
        color: accent ? OrdoColors.graphite : OrdoColors.onGraphite,
      ),
    ),
  );
}

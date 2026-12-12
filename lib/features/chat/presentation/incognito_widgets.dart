import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordo/core/result/result.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/features/chat/data/chat_providers.dart';
import 'package:ordo/features/chat/domain/chat.dart';
import 'package:ordo/features/chat/presentation/chat_widgets.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';

/// Сроки, из которых выбирают. Первый — для нового чата.
const incognitoTtls = [
  Duration(hours: 24),
  Duration(hours: 1),
  Duration(days: 7),
];

/// Правила инкогнито вверху переписки. Обещаем только то, что делаем:
/// снимок экрана другой стороной запретить нельзя.
class IncognitoNote extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Center(
      child: Container(
        constraints: const BoxConstraints(maxWidth: 314),
        margin: const EdgeInsets.all(OrdoSpacing.lg),
        padding: const EdgeInsets.all(OrdoSpacing.lg),
        decoration: BoxDecoration(
          color: OrdoColors.torgSurface,
          borderRadius: OrdoRadii.lgAll,
          border: Border.all(color: OrdoColors.torgBorder),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const OrdoLockMark(size: 38, color: OrdoColors.torgSuccess),
            const SizedBox(height: OrdoSpacing.sm),
            Text(
              l10n.chatIncognito,
              style: OrdoTypography.head.copyWith(color: OrdoColors.torgText),
            ),
            const SizedBox(height: OrdoSpacing.xs),
            Text(
              l10n.chatIncognitoRules,
              style: OrdoTypography.subhead.copyWith(color: OrdoColors.torgDim),
            ),
          ],
        ),
      ),
    );
  }
}

/// Срок исчезновения слева от поля: касание меняет его для новых сообщений.
class IncognitoTimer extends ConsumerWidget {
  const new({required this.chat, super.key});

  final ChatSummary chat;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final ttl = chat.ttl;
    final other = chat.otherUserId;
    if (ttl == null || other == null) return const SizedBox.shrink();
    return PopupMenuButton<Duration>(
      tooltip: l10n.chatIncognitoTimer,
      color: OrdoColors.torgSurfaceRaised,
      onSelected: (value) async {
        final result = await ref
            .read(chatRepositoryProvider)
            .create(memberIds: [other], ttl: value);
        if (!context.mounted) return;
        if (result case Err(:final failure)) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(
              SnackBar(content: Text(chatErrorText(l10n, failure))),
            );
        }
      },
      itemBuilder: (_) => [
        for (final value in incognitoTtls)
          PopupMenuItem(
            value: value,
            child: Text(
              chatTtlText(l10n, value),
              style: OrdoTypography.body.copyWith(color: OrdoColors.torgText),
            ),
          ),
      ],
      child: Container(
        height: OrdoSizes.minTouchTarget,
        margin: const EdgeInsets.only(right: OrdoSpacing.xxs),
        padding: const EdgeInsets.symmetric(horizontal: OrdoSpacing.md),
        decoration: const BoxDecoration(
          color: OrdoColors.torgSurfaceRaised,
          borderRadius: OrdoRadii.pillAll,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              OrdoIcons.timerOutlined,
              size: 18,
              color: OrdoColors.torgSuccess,
            ),
            const SizedBox(width: OrdoSpacing.xs),
            Text(
              chatTtlText(l10n, ttl),
              style: OrdoTypography.label.copyWith(
                color: OrdoColors.torgSuccess,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Сколько сообщению осталось: кольцо тает вместе со сроком.
class IncognitoRing extends StatelessWidget {
  const new({required this.message, required this.color, super.key});

  final ChatMessage message;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final expires = message.expiresAt;
    if (expires == null) return const SizedBox.shrink();
    final whole = expires.difference(message.createdAt).inSeconds;
    final left = expires.difference(DateTime.now()).inSeconds;
    return Padding(
      padding: const EdgeInsets.only(left: OrdoSpacing.xs),
      child: CustomPaint(
        size: const Size.square(11),
        painter: _RingPainter(
          whole <= 0 ? 0 : (left / whole).clamp(0, 1),
          color,
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  const new(this.share, this.color);

  final double share;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = (Offset.zero & size).deflate(1);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4;
    canvas
      ..drawArc(
        rect,
        0,
        2 * pi,
        false,
        paint..color = color.withValues(alpha: 0.3),
      )
      ..drawArc(rect, -pi / 2, 2 * pi * share, false, paint..color = color);
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.share != share || old.color != color;
}

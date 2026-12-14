import 'dart:async';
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
  Duration(minutes: 5),
  Duration(hours: 1),
  Duration(days: 7),
];

/// Правила инкогнито вместо пустой переписки. Обещаем только то, что
/// делаем: сфотографировать экран другим телефоном запретить нельзя.
class IncognitoNote extends StatelessWidget {
  const new({this.palette = ChatPalette.moon, super.key});

  final ChatPalette palette;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(OrdoSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            MoonMark(palette: palette),
            const SizedBox(height: OrdoSpacing.xlg),
            Text(
              l10n.chatIncognito,
              style: OrdoTypography.title1.copyWith(color: palette.text),
            ),
            const SizedBox(height: OrdoSpacing.lg),
            for (final (icon, text) in [
              (OrdoIcons.timerOutlined, l10n.incognitoRuleTimer),
              (OrdoIcons.shieldOutlined, l10n.incognitoRuleScreen),
              (OrdoIcons.lockOutline, l10n.incognitoRuleJournal),
            ])
              Container(
                constraints: const BoxConstraints(maxWidth: 320),
                margin: const EdgeInsets.only(bottom: OrdoSpacing.sm),
                padding: const EdgeInsets.all(OrdoSpacing.md),
                decoration: BoxDecoration(
                  color: palette.other.withValues(alpha: 0.8),
                  borderRadius: OrdoRadii.mdAll,
                ),
                child: Row(
                  children: [
                    Icon(icon, size: 22, color: palette.action),
                    const SizedBox(width: OrdoSpacing.md),
                    Expanded(
                      child: Text(
                        text,
                        style: OrdoTypography.subhead.copyWith(
                          color: palette.text,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Месяц в мягком сиянии — знак инкогнито.
class MoonMark extends StatelessWidget {
  const new({this.palette = ChatPalette.moon, this.size = 96, super.key});

  final ChatPalette palette;
  final double size;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      gradient: palette.mineGradient,
      boxShadow: [
        BoxShadow(
          color: palette.action.withValues(alpha: 0.28),
          blurRadius: size * 0.45,
        ),
      ],
    ),
    child: Icon(OrdoIcons.darkMode, size: size * 0.5, color: palette.action),
  );
}

/// Срок исчезновения слева от поля: касание меняет его для новых сообщений.
class IncognitoTimer extends ConsumerWidget {
  const new({required this.chat, this.palette = ChatPalette.moon, super.key});

  final ChatSummary chat;
  final ChatPalette palette;

  Future<void> _pick(BuildContext context, WidgetRef ref, String other) async {
    final l10n = AppLocalizations.of(context);
    final ttl = await showOrdoMenu<Duration>(
      context,
      title: l10n.chatIncognitoTimer,
      items: [
        for (final value in [...incognitoTtls]..sort())
          OrdoMenuItem(
            value: value,
            icon: value == chat.ttl ? OrdoIcons.check : OrdoIcons.timerOutlined,
            color: palette.mine,
            title: chatTtlText(l10n, value),
          ),
      ],
    );
    if (ttl == null || ttl == chat.ttl) return;
    final result = await ref
        .read(chatRepositoryProvider)
        .create(memberIds: [other], ttl: ttl);
    if (!context.mounted) return;
    if (result case Err(:final failure)) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(chatErrorText(l10n, failure))));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final ttl = chat.ttl;
    final other = chat.otherUserId;
    if (ttl == null || other == null) return const SizedBox.shrink();
    return Pressable(
      semanticLabel: '${l10n.chatIncognitoTimer}: ${chatTtlText(l10n, ttl)}',
      onPressed: () => unawaited(_pick(context, ref, other)),
      child: Container(
        height: OrdoSizes.minTouchTarget,
        margin: const EdgeInsets.only(right: OrdoSpacing.xxs),
        padding: const EdgeInsets.symmetric(horizontal: OrdoSpacing.md),
        decoration: BoxDecoration(
          color: palette.field,
          borderRadius: OrdoRadii.pillAll,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(OrdoIcons.timerOutlined, size: 18, color: palette.action),
            const SizedBox(width: OrdoSpacing.xs),
            Text(
              chatTtlText(l10n, ttl),
              style: OrdoTypography.label.copyWith(color: palette.action),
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

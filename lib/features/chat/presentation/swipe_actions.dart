import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';

/// Строка чата со смахиванием: вправо — прочитано, влево — убрать.
class SwipeChat extends StatelessWidget {
  const new({
    required this.onRead,
    required this.onHide,
    required this.child,
    required super.key,
  });

  /// `null` — всё прочитано, вправо не тянется.
  final VoidCallback? onRead;
  final VoidCallback onHide;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    Widget side(IconData icon, String label, Color color, Alignment align) =>
        Container(
          color: color,
          alignment: align,
          padding: const EdgeInsets.symmetric(horizontal: OrdoSpacing.xl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, color: OrdoColors.onGraphite),
              Text(
                label,
                style: OrdoTypography.caption.copyWith(
                  color: OrdoColors.onGraphite,
                ),
              ),
            ],
          ),
        );
    return Dismissible(
      key: key!,
      direction: onRead == null
          ? DismissDirection.endToStart
          : DismissDirection.horizontal,
      dismissThresholds: const {
        DismissDirection.startToEnd: 0.25,
        DismissDirection.endToStart: 0.3,
      },
      background: side(
        OrdoIcons.doneAll,
        l10n.chatSwipeRead,
        OrdoColors.primary,
        Alignment.centerLeft,
      ),
      secondaryBackground: side(
        OrdoIcons.archiveOutlined,
        l10n.chatSwipeHide,
        OrdoColors.offline,
        Alignment.centerRight,
      ),
      // Строку убирает сама база: список придёт уже без неё.
      confirmDismiss: (direction) async {
        await HapticFeedback.lightImpact();
        direction == DismissDirection.startToEnd ? onRead?.call() : onHide();
        return false;
      },
      child: child,
    );
  }
}

/// Сообщение тянут влево — ответить.
class SwipeToReply extends StatefulWidget {
  const new({required this.onReply, required this.child, super.key});

  /// `null` — отвечать нельзя.
  final VoidCallback? onReply;
  final Widget child;

  @override
  State<SwipeToReply> createState() => _SwipeToReplyState();
}

class _SwipeToReplyState extends State<SwipeToReply>
    with SingleTickerProviderStateMixin {
  static const _max = 72.0;
  static const _trigger = 48.0;

  late final _back = AnimationController.unbounded(vsync: this);
  bool _armed = false;

  @override
  void dispose() {
    _back.dispose();
    super.dispose();
  }

  void _drag(DragUpdateDetails d) {
    _back.value = (_back.value - d.delta.dx).clamp(0, _max);
    final armed = _back.value >= _trigger;
    if (armed && !_armed) unawaited(HapticFeedback.lightImpact());
    _armed = armed;
  }

  void _end() {
    if (_armed) widget.onReply?.call();
    _armed = false;
    _back.animateTo(0, duration: OrdoMotion.fast, curve: OrdoMotion.curve);
  }

  @override
  Widget build(BuildContext context) {
    if (widget.onReply == null) return widget.child;
    return GestureDetector(
      onHorizontalDragUpdate: _drag,
      onHorizontalDragEnd: (_) => _end(),
      onHorizontalDragCancel: _end,
      child: AnimatedBuilder(
        animation: _back,
        child: widget.child,
        builder: (context, child) => Stack(
          alignment: Alignment.centerRight,
          children: [
            if (_back.value > 0)
              Opacity(
                opacity: (_back.value / _trigger).clamp(0, 1),
                child: Transform.scale(
                  scale: 0.6 + 0.4 * (_back.value / _trigger).clamp(0, 1),
                  child: Container(
                    width: 34,
                    height: 34,
                    decoration: const BoxDecoration(
                      color: OrdoColors.offline,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      OrdoIcons.reply,
                      size: 18,
                      color: OrdoColors.onGraphite,
                    ),
                  ),
                ),
              ),
            Transform.translate(offset: Offset(-_back.value, 0), child: child),
          ],
        ),
      ),
    );
  }
}

/// Новое сообщение раздвигает место и всплывает снизу.
class MessageAppear extends StatelessWidget {
  const new({required this.animate, required this.child, super.key});

  final bool animate;
  final Widget child;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(begin: animate ? 0 : 1, end: 1),
    duration: OrdoMotion.of(context, OrdoMotion.base),
    curve: OrdoMotion.curve,
    builder: (_, value, child) => value == 1
        ? child!
        : ClipRect(
            child: Align(
              alignment: Alignment.topCenter,
              heightFactor: value,
              child: Opacity(opacity: value.clamp(0, 1), child: child),
            ),
          ),
    child: child,
  );
}

import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:ordo/design_system/tokens/colors.dart';
import 'package:ordo/design_system/tokens/motion.dart';
import 'package:ordo/design_system/tokens/radii.dart';
import 'package:ordo/design_system/tokens/shadows.dart';
import 'package:ordo/design_system/tokens/spacing.dart';
import 'package:ordo/design_system/tokens/typography.dart';

/// Тост «отмена вместо подтверждения»: «Продажа проведена · Вернуть · 5».
///
/// Действие уже выполнено. Тост даёт [seconds] секунд, чтобы его отменить,
/// и сам считает их вниз. Окон «Вы уверены?» в Ordo нет.
class OrdoUndoToast extends StatefulWidget {
  const new({
    required this.message,
    required this.actionLabel,
    required this.onAction,
    required this.onExpired,
    this.seconds = 5,
    super.key,
  });

  final String message;

  /// «Вернуть»: к подписи добавляется число оставшихся секунд.
  final String actionLabel;

  final VoidCallback onAction;

  /// Время вышло, отменить уже нельзя.
  final VoidCallback onExpired;

  final int seconds;

  @override
  State<OrdoUndoToast> createState() => _OrdoUndoToastState();
}

class _OrdoUndoToastState extends State<OrdoUndoToast> {
  late int _left = widget.seconds;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_left <= 1) {
        timer.cancel();
        widget.onExpired();
        return;
      }
      setState(() => _left--);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _act() {
    _timer?.cancel();
    widget.onAction();
  }

  @override
  Widget build(BuildContext context) => OrdoToast(
    message: widget.message,
    action: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: _act,
      child: Container(
        height: 44,
        padding: const EdgeInsets.symmetric(horizontal: OrdoSpacing.md),
        alignment: Alignment.center,
        child: Text(
          '${widget.actionLabel} · $_left',
          style: OrdoTypography.label.copyWith(
            color: OrdoColors.accent,
            fontWeight: OrdoTypography.bold,
          ),
        ),
      ),
    ),
  );
}

/// Тёмная капсула-сообщение внизу экрана.
class OrdoToast extends StatelessWidget {
  const new({required this.message, this.action, super.key});

  final String message;
  final Widget? action;

  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: true,
    child: AnimatedContainer(
      duration: OrdoMotion.of(context, OrdoMotion.base),
      constraints: const BoxConstraints(minHeight: 52),
      padding: const EdgeInsets.only(left: 18, right: OrdoSpacing.sm),
      decoration: const BoxDecoration(
        color: OrdoColors.graphite,
        borderRadius: OrdoRadii.pillAll,
        boxShadow: OrdoShadows.toast,
      ),
      child: Row(
        children: [
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: OrdoSpacing.md),
              child: Text(
                message,
                style: OrdoTypography.subhead.copyWith(
                  color: OrdoColors.onGraphite,
                ),
              ),
            ),
          ),
          ?action,
        ],
      ),
    ),
  );
}

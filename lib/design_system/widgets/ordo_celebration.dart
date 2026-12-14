import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordo/design_system/tokens/colors.dart';
import 'package:ordo/design_system/tokens/gradients.dart';
import 'package:ordo/design_system/tokens/motion.dart';
import 'package:ordo/design_system/tokens/spacing.dart';
import 'package:ordo/design_system/tokens/typography.dart';
import 'package:ordo/design_system/widgets/ordo_button.dart';
import 'package:ordo/design_system/widgets/ordo_confetti.dart';
import 'package:ordo/design_system/widgets/ordo_success_mark.dart';

/// Поздравление на весь экран: сделка в Торге или покупка.
///
/// Уходит само; с программой чтения экрана ждёт кнопку, чтобы текст успели
/// дослушать.
class OrdoCelebration extends StatefulWidget {
  const new({
    required this.title,
    required this.amount,
    required this.action,
    required this.onDone,
    this.item,
    this.note,
    super.key,
  });

  final String title;

  /// Готовая сумма: «93 400 сом».
  final String amount;

  /// Что купили или продали.
  final String? item;

  /// «Сторговали 1 600 сом».
  final String? note;
  final String action;
  final VoidCallback onDone;

  @override
  State<OrdoCelebration> createState() => _OrdoCelebrationState();
}

class _OrdoCelebrationState extends State<OrdoCelebration> {
  Timer? _hold;
  var _done = false;

  @override
  void initState() {
    super.initState();
    unawaited(HapticFeedback.mediumImpact());
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _hold?.cancel();
    if (MediaQuery.accessibleNavigationOf(context)) return;
    _hold = Timer(OrdoMotion.celebrateHold, _finish);
  }

  @override
  void dispose() {
    _hold?.cancel();
    super.dispose();
  }

  void _finish() {
    if (_done) return;
    _done = true;
    _hold?.cancel();
    widget.onDone();
  }

  @override
  Widget build(BuildContext context) => AnnotatedRegion<SystemUiOverlayStyle>(
    value: SystemUiOverlayStyle.light,
    child: Material(
      color: OrdoColors.torgBackground,
      child: DecoratedBox(
        decoration: const BoxDecoration(gradient: OrdoGradients.torg),
        child: Stack(
          fit: StackFit.expand,
          children: [
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(OrdoSpacing.xl),
                child: Column(
                  children: [
                    Expanded(
                      child: Center(
                        child: SingleChildScrollView(child: _text()),
                      ),
                    ),
                    OrdoButton(label: widget.action, onPressed: _finish),
                  ],
                ),
              ),
            ),
            const OrdoConfetti(origin: Alignment(0, -0.35)),
          ],
        ),
      ),
    ),
  );

  Widget _text() {
    final dim = OrdoTypography.body.copyWith(color: OrdoColors.torgDim);
    return Semantics(
      liveRegion: true,
      child: Column(
        children: [
          const Padding(
            padding: EdgeInsets.all(OrdoSpacing.xxxl),
            child: OrdoSuccessMark(size: 112),
          ),
          Text(
            widget.title,
            textAlign: TextAlign.center,
            style: OrdoTypography.title1.copyWith(color: OrdoColors.torgText),
          ),
          const SizedBox(height: OrdoSpacing.sm),
          FittedBox(
            child: Text(
              widget.amount,
              style: OrdoTypography.display.copyWith(
                color: OrdoColors.torgSignal,
              ),
            ),
          ),
          if (widget.item case final item?) ...[
            const SizedBox(height: OrdoSpacing.sm),
            Text(item, textAlign: TextAlign.center, style: dim),
          ],
          if (widget.note case final note?) ...[
            const SizedBox(height: OrdoSpacing.xs),
            Text(
              note,
              textAlign: TextAlign.center,
              style: OrdoTypography.label.copyWith(
                color: OrdoColors.torgSuccess,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Показывает поздравление поверх экрана и ждёт, пока оно уйдёт.
Future<void> showOrdoCelebration(
  BuildContext context, {
  required String title,
  required String amount,
  required String action,
  String? item,
  String? note,
}) => Navigator.of(context, rootNavigator: true).push<void>(
  PageRouteBuilder(
    transitionDuration: OrdoMotion.of(context, OrdoMotion.base),
    reverseTransitionDuration: OrdoMotion.of(context, OrdoMotion.base),
    pageBuilder: (context, _, _) => OrdoCelebration(
      title: title,
      amount: amount,
      action: action,
      item: item,
      note: note,
      onDone: () {
        // «Назад» могли нажать раньше таймера.
        if (ModalRoute.of(context)?.isCurrent ?? false) {
          Navigator.of(context).pop();
        }
      },
    ),
    transitionsBuilder: (_, animation, _, child) =>
        FadeTransition(opacity: animation, child: child),
  ),
);

import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/features/assistant/domain/assistant_result.dart';
import 'package:ordo/features/assistant/presentation/assistant_skin.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';

/// Сделанные шаги с галочками. Показываем только то, что правда сделано.
class AssistantSteps extends StatelessWidget {
  const new({required this.steps, super.key});

  final List<AssistantStep> steps;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final (i, step) in steps.indexed)
          TweenAnimationBuilder<double>(
            key: ValueKey(i),
            tween: Tween(begin: 0, end: 1),
            // Шаги проявляются по очереди, но ответ не ждёт анимацию.
            duration: OrdoMotion.of(context, OrdoMotion.base * (i + 1)),
            curve: OrdoMotion.curve,
            builder: (_, t, child) => Opacity(opacity: t, child: child),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: OrdoSpacing.xs),
              child: Row(
                children: [
                  Icon(
                    OrdoIcons.checkCircle,
                    size: 20,
                    color: AssistantSkin.of(context).glow,
                  ),
                  const SizedBox(width: OrdoSpacing.sm),
                  Expanded(
                    child: Text(
                      switch (step) {
                        FoundStep(:final count, :final place) =>
                          l10n.aiStepFound(count, place),
                        HeldStep(:final until) => l10n.aiStepHeldUntil(
                          DateFormat.Hm('ru').format(until),
                        ),
                        MessageStep() => l10n.aiStepMessage,
                        CashStep() => l10n.aiStepCash,
                        DebtsStep() => l10n.aiStepDebts,
                        CountedStep() => l10n.aiStepCounted,
                        StockStep() => l10n.aiStepStock,
                      },
                      style: OrdoTypography.callout.copyWith(
                        color: OrdoColors.onGraphite,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

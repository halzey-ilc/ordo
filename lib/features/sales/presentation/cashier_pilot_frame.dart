import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/features/sales/presentation/cashier_pilot.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';

/// Рамка «управляет помощник»: светящийся край, что он делает и «Стоп».
/// Касание в любом месте возвращает управление человеку.
class CashierPilotFrame extends ConsumerWidget {
  const new({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pilot = ref.watch(cashierPilotProvider);
    final l10n = AppLocalizations.of(context);
    final stop = ref.read(cashierPilotProvider.notifier).stop;
    return PopScope(
      onPopInvokedWithResult: (_, _) => stop(),
      child: Stack(
        children: [
          // Касание прерывает помощника и сразу работает как обычно.
          Listener(
            onPointerDown: pilot == null ? null : (_) => stop(),
            // Экран сдвигается под плашку: поиск и чек остаются видны.
            child: ColoredBox(
              color: OrdoColors.background,
              child: AnimatedPadding(
                duration: OrdoMotion.of(context, OrdoMotion.base),
                curve: OrdoMotion.curve,
                padding: EdgeInsets.only(top: pilot == null ? 0 : 84),
                child: child,
              ),
            ),
          ),
          if (pilot != null) ...[
            IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  border: Border.all(color: OrdoColors.assistantDeep, width: 4),
                ),
                child: const SizedBox.expand(),
              ),
            ),
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(OrdoSpacing.md),
                child: _Pill(
                  title: switch (pilot.step) {
                    PilotStep.open => l10n.aiPilotOpen,
                    PilotStep.search => l10n.aiPilotSearch(
                      pilot.variant.productName,
                    ),
                    PilotStep.add => l10n.aiPilotAdd(pilot.variant.title),
                    PilotStep.pay => l10n.aiPilotPay,
                    PilotStep.check => l10n.aiPilotCheck,
                  },
                  subtitle: pilot.step == PilotStep.check
                      ? l10n.aiPilotMoney
                      : l10n.aiPilotTouch,
                  onStop: stop,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  const new({
    required this.title,
    required this.subtitle,
    required this.onStop,
  });

  final String title;
  final String subtitle;
  final VoidCallback onStop;

  @override
  Widget build(BuildContext context) => Material(
    color: OrdoColors.assistantBase,
    borderRadius: OrdoRadii.pillAll,
    child: Padding(
      padding: const EdgeInsets.all(OrdoSpacing.sm),
      child: Row(
        children: [
          const DecoratedBox(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: SweepGradient(
                colors: [
                  OrdoColors.assistantDeep,
                  OrdoColors.assistantMint,
                  OrdoColors.assistantBase,
                  OrdoColors.assistantDeep,
                ],
              ),
            ),
            child: SizedBox.square(dimension: 40),
          ),
          const SizedBox(width: OrdoSpacing.md),
          Expanded(
            child: Semantics(
              liveRegion: true,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: OrdoTypography.label.copyWith(
                      color: OrdoColors.onGraphite,
                    ),
                  ),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: OrdoTypography.footnote.copyWith(
                      color: OrdoColors.assistantMuted,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: OrdoSpacing.sm),
          Pressable(
            onPressed: onStop,
            child: Container(
              height: OrdoSizes.minTouchTarget,
              alignment: Alignment.center,
              padding: const EdgeInsets.symmetric(horizontal: OrdoSpacing.lg),
              decoration: const BoxDecoration(
                color: OrdoColors.glassOnDark,
                borderRadius: OrdoRadii.pillAll,
              ),
              child: Text(
                AppLocalizations.of(context).aiPilotStop,
                style: OrdoTypography.label.copyWith(
                  color: OrdoColors.onGraphite,
                ),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

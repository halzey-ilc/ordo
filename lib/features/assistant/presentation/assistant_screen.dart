import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/features/assistant/domain/assistant_command.dart';
import 'package:ordo/features/assistant/domain/assistant_result.dart';
import 'package:ordo/features/assistant/presentation/assistant_composer.dart';
import 'package:ordo/features/assistant/presentation/assistant_mode.dart';
import 'package:ordo/features/assistant/presentation/assistant_orb.dart';
import 'package:ordo/features/assistant/presentation/assistant_report_view.dart';
import 'package:ordo/features/assistant/presentation/assistant_result_view.dart';
import 'package:ordo/features/assistant/presentation/assistant_skin.dart';
import 'package:ordo/features/assistant/presentation/assistant_stages.dart';
import 'package:ordo/features/assistant/presentation/assistant_view_model.dart';
import 'package:ordo/features/sales/sales.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';

/// Помощник: поручение словами — действие в приложении.
///
/// Знакомство показывается один раз. Всё считается на телефоне, поэтому
/// помощник отвечает и без интернета.
class AssistantScreen extends ConsumerStatefulWidget {
  const new({
    required this.onCashier,
    required this.onReceipt,
    required this.onAnalytics,
    required this.onProduct,
    required this.onPhoto,
    required this.onOpen,
    super.key,
  });

  final VoidCallback onCashier;
  final VoidCallback onReceipt;
  final VoidCallback onAnalytics;
  final ValueChanged<String> onProduct;

  /// Открыть раздел приложения по поручению.
  final ValueChanged<AssistantSection> onOpen;

  /// Приход по фото коробки.
  final VoidCallback onPhoto;

  @override
  ConsumerState<AssistantScreen> createState() => _AssistantScreenState();
}

class _AssistantScreenState extends ConsumerState<AssistantScreen> {
  final _input = TextEditingController();
  final _focus = FocusNode();

  @override
  void dispose() {
    _input.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _ask(String phrase) {
    _focus.unfocus();
    _input.clear();
    unawaited(ref.read(assistantViewModelProvider.notifier).ask(phrase));
  }

  /// Подставить начало фразы: человеку остаётся назвать товар.
  void _prefill(String text) {
    _input.value = TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
    _focus.requestFocus();
  }

  void _pick(ShelfItem item, {required bool sell}) {
    if (!sell) return widget.onProduct(item.variant.productId);
    unawaited(HapticFeedback.mediumImpact());
    // Чек собирает помощник на глазах у продавца; деньги принимает человек.
    unawaited(
      ref
          .read(cashierPilotProvider.notifier)
          .sell(item.variant, unitId: item.unitId, imei: item.imei),
    );
    ref.read(assistantViewModelProvider.notifier).reset();
    widget.onCashier();
  }

  /// Без снятия фокуса клавиатура всплыла бы сама по возвращении со снимка.
  void _photo() {
    FocusManager.instance.primaryFocus?.unfocus();
    widget.onPhoto();
  }

  /// То, что помощник делает сам, без касания.
  void _autopilot(AssistantState? before, AssistantState now) {
    if (now.stage != AssistantStage.done || before?.stage == now.stage) return;
    switch (now.result) {
      case OpenResult(:final section):
        final vm = ref.read(assistantViewModelProvider.notifier);
        // Остались дела — ждут здесь, когда человек вернётся.
        now.next.isEmpty ? vm.reset() : vm.continueNext();
        widget.onOpen(section);
      // Подошёл один товар: в «Турбо» выбирать не заставляем.
      case ShelfResult(sell: true, items: [final item])
          when ref.read(assistantTurboProvider):
        _pick(item, sell: true);
      case _:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(assistantViewModelProvider, _autopilot);
    final turbo = ref.watch(assistantTurboProvider);
    return AssistantSkin(
      turbo: turbo,
      child: Builder(builder: _content),
    );
  }

  Widget _content(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final skin = AssistantSkin.of(context);
    final state = ref.watch(assistantViewModelProvider);
    final vm = ref.read(assistantViewModelProvider.notifier);
    final stage = state.stage;
    final intro = stage == AssistantStage.intro;
    final turbo = ref.watch(assistantTurboProvider);
    void setMode(bool value) =>
        unawaited(ref.read(assistantTurboProvider.notifier).set(turbo: value));
    final review = switch (state.result) {
      final ReviewResult r => r,
      _ => null,
    };
    final composer = AssistantComposer(
      controller: _input,
      focus: _focus,
      light: review != null,
      listening: stage == AssistantStage.listening,
      onSend: _ask,
      onPhoto: _photo,
      onMic: () {
        _focus.unfocus();
        stage == AssistantStage.listening ? vm.stopListening() : vm.listen();
      },
    );
    if (review != null) {
      return PopScope(
        canPop: false,
        onPopInvokedWithResult: (popped, _) {
          if (!popped) vm.reset();
        },
        child: AssistantReportView(
          phrase: state.phrase,
          result: review,
          composer: composer,
          onAnalytics: widget.onAnalytics,
          onBack: vm.reset,
        ),
      );
    }
    final compact =
        stage == AssistantStage.working ||
        stage == AssistantStage.done ||
        MediaQuery.viewInsetsOf(context).bottom > 0;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: skin.base,
        body: DecoratedBox(
          decoration: BoxDecoration(gradient: skin.background),
          child: SafeArea(
            child: Column(
              children: [
                SizedBox(
                  height: 56,
                  child: Row(
                    children: [
                      const SizedBox(width: OrdoSpacing.md),
                      OrdoCircleButton(
                        dark: true,
                        icon: OrdoIcons.chevronLeft,
                        semanticLabel: MaterialLocalizations.of(context)
                            .backButtonTooltip,
                        onPressed: () => Navigator.of(context).maybePop(),
                      ),
                      const Spacer(),
                      if (!intro && stage != AssistantStage.loading)
                        AssistantModePill(
                          turbo: turbo,
                          onPressed: () => setMode(!turbo),
                        ),
                      const SizedBox(width: OrdoSpacing.lg),
                    ],
                  ),
                ),
                AnimatedContainer(
                  duration: OrdoMotion.of(context, OrdoMotion.slow),
                  curve: OrdoMotion.curve,
                  height: compact ? 96 : 232,
                  width: compact ? 96 : 232,
                  child: AssistantOrb(
                    busy:
                        stage == AssistantStage.working ||
                        stage == AssistantStage.listening,
                  ),
                ),
                const SizedBox(height: OrdoSpacing.xl),
                Expanded(
                  child: AnimatedSwitcher(
                    duration: OrdoMotion.of(context, OrdoMotion.base),
                    switchInCurve: OrdoMotion.curve,
                    child: KeyedSubtree(
                      key: ValueKey(stage),
                      child: switch (stage) {
                        AssistantStage.loading => const SizedBox.expand(),
                        AssistantStage.intro => AssistantIntro(
                          turbo: turbo,
                          onMode: setMode,
                          onStart: () => unawaited(vm.finishIntro()),
                        ),
                        AssistantStage.home => AssistantHome(
                          turbo: turbo,
                          trouble: state.trouble,
                          onPrefill: _prefill,
                          onOpen: widget.onOpen,
                          onAsk: _ask,
                          onSell: () => _prefill(l10n.aiSellPrefix),
                          onHold: () => _prefill(l10n.aiHoldPrefix),
                          onPhoto: _photo,
                        ),
                        AssistantStage.listening => AssistantListening(
                          words: state.phrase,
                        ),
                        AssistantStage.working => AssistantWorking(
                          phrase: state.phrase,
                          steps: state.steps,
                        ),
                        AssistantStage.done => AssistantResultView(
                          phrase: state.phrase,
                          result: state.result ?? const UnknownResult(),
                          steps: state.steps,
                          onPick: _pick,
                          onHold: vm.hold,
                          onReceipt: _photo,
                          onAnalytics: widget.onAnalytics,
                          onAgain: vm.reset,
                          next: state.next.firstOrNull,
                          onNext: vm.continueNext,
                          onAsk: _ask,
                          onOpen: widget.onOpen,
                          onConfirm: (c) => unawaited(vm.confirm(c)),
                          onTurbo: () => unawaited(vm.askInTurbo()),
                        ),
                      },
                    ),
                  ),
                ),
                if (!intro && stage != AssistantStage.loading) composer,
              ],
            ),
          ),
        ),
      ),
    );
  }
}

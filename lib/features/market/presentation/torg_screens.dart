import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordo/core/result/result.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/features/market/data/market_providers.dart';
import 'package:ordo/features/market/domain/market.dart';
import 'package:ordo/features/market/presentation/market_view_model.dart';
import 'package:ordo/features/market/presentation/market_widgets.dart';
import 'package:ordo/features/market/presentation/torg_arena.dart';
import 'package:ordo/features/market/presentation/torg_live_screen.dart';
import 'package:ordo/features/onboarding/onboarding.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';

/// Ordo Торг: покупатель говорит, что ищет, магазины торгуются.
class TorgScreen extends ConsumerStatefulWidget {
  const new({this.initialText = '', super.key});

  /// Начало запроса: товар, с которого пришли.
  final String initialText;

  @override
  ConsumerState<TorgScreen> createState() => _TorgScreenState();
}

class _TorgScreenState extends ConsumerState<TorgScreen> {
  late final _text = TextEditingController(text: widget.initialText);
  bool _busy = false;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _start() async {
    final draft = TorgDraft.parse(_text.text);
    if (draft.isEmpty) return;
    if (!await requireAccount(context, ref, AccountReason.torg)) return;
    if (!mounted) return;
    setState(() => _busy = true);
    final result = await ref
        .read(marketRepositoryProvider)
        .createRequest(draft);
    if (!mounted) return;
    setState(() => _busy = false);
    switch (result) {
      case Ok(:final value):
        _text.clear();
        ref.invalidate(myRequestsProvider);
        await Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => TorgLiveScreen(
              requestId: value,
              title: draft.model ?? draft.text,
              kind: TorgKind.buy,
              tradeInValue: null,
              budget: draft.budget,
            ),
          ),
        );
      case Err(:final failure):
        showMarketError(context, failure);
    }
  }

  @override
  Widget build(BuildContext context) =>
      // Торг — тёмное «табло»: значки строки состояния светлые.
      AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.light,
        child: Builder(builder: _build),
      );

  Widget _build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final draft = TorgDraft.parse(_text.text);
    final requests = ref.watch(myRequestsProvider).value ?? const [];
    return TorgBackdrop(
      child: Scaffold(
        backgroundColor: OrdoColors.transparent,
        body: SafeArea(
          bottom: false,
          child: ListView(
            // Снизу висит плавающая панель вкладок маркета.
            padding: const EdgeInsets.fromLTRB(
              OrdoSpacing.screen,
              OrdoSpacing.screen,
              OrdoSpacing.screen,
              OrdoSpacing.tabBarClearance,
            ),
            children: [
              if (Navigator.of(context).canPop() &&
                  widget.initialText.isNotEmpty)
                Align(
                  alignment: Alignment.centerLeft,
                  child: OrdoCircleButton(
                    dark: true,
                    icon: OrdoIcons.chevronLeft,
                    semanticLabel: l10n.marketBack,
                    onPressed: () => Navigator.of(context).maybePop(),
                  ),
                ),
              Text(
                'ordo торг',
                style: OrdoTypography.largeTitle.copyWith(
                  color: OrdoColors.torgText,
                ),
              ),
              Text(
                l10n.torgSubtitle,
                style: OrdoTypography.bodySmall.copyWith(
                  color: OrdoColors.torgDim,
                ),
              ),
              const SizedBox(height: OrdoSpacing.lg),
              Container(
                padding: const EdgeInsets.all(OrdoSpacing.lg),
                decoration: BoxDecoration(
                  color: OrdoColors.torgSurface,
                  borderRadius: OrdoRadii.xlAll,
                  border: Border.all(color: OrdoColors.torgBorder),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      draft.isEmpty ? l10n.torgListening : l10n.torgUnderstood,
                      style: OrdoTypography.caption.copyWith(
                        color: OrdoColors.torgSignal,
                        letterSpacing: 1.2,
                      ),
                    ),
                    TextField(
                      controller: _text,
                      minLines: 2,
                      maxLines: 4,
                      maxLength: 500,
                      style: OrdoTypography.title.copyWith(
                        color: OrdoColors.torgText,
                      ),
                      decoration: InputDecoration(
                        hintText: l10n.torgHint,
                        hintStyle: OrdoTypography.body.copyWith(
                          color: OrdoColors.torgDim,
                        ),
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                        filled: false,
                        counterText: '',
                      ),
                      onChanged: (_) => setState(() {}),
                    ),
                    if (!draft.isEmpty) ...[
                      const SizedBox(height: OrdoSpacing.sm),
                      Wrap(
                        spacing: OrdoSpacing.xs,
                        runSpacing: OrdoSpacing.xs,
                        children: [
                          if (draft.model case final m?)
                            _Fact(label: l10n.torgModel, value: m),
                          if (draft.budget case final b?)
                            _Fact(
                              label: l10n.torgBudget,
                              value: l10n.torgUpTo(b.format()),
                            ),
                          if (draft.when case final w?)
                            _Fact(label: l10n.torgWhen, value: w),
                          if (draft.tradeIn case final t?)
                            _Fact(label: 'Trade-in', value: t),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: OrdoSpacing.md),
              OrdoButton(
                label: l10n.torgStart,
                onPressed: _busy || draft.model == null ? null : _start,
              ),
              if (requests.isNotEmpty) ...[
                const SizedBox(height: OrdoSpacing.lg),
                Text(
                  l10n.torgMyRequests,
                  style: OrdoTypography.head.copyWith(
                    color: OrdoColors.torgText,
                  ),
                ),
                const SizedBox(height: OrdoSpacing.sm),
                for (final r in requests)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(
                      r.kind == TorgKind.tradeIn
                          ? OrdoIcons.swapHoriz
                          : OrdoIcons.localOfferOutlined,
                      color: OrdoColors.torgSignal,
                    ),
                    title: Text(
                      r.text,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: OrdoTypography.label.copyWith(
                        color: OrdoColors.torgText,
                      ),
                    ),
                    subtitle: Text(
                      l10n.torgOffersCount(r.offers),
                      style: OrdoTypography.footnote.copyWith(
                        color: OrdoColors.torgDim,
                      ),
                    ),
                    trailing: r.bestPrice == null
                        ? null
                        : Text(
                            r.bestPrice!.format(),
                            style: OrdoTypography.torgMono.copyWith(
                              fontSize: 18,
                              color: OrdoColors.torgSignal,
                            ),
                          ),
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => TorgLiveScreen(
                          requestId: r.id,
                          title: r.text,
                          kind: r.kind,
                          tradeInValue: null,
                          live: false,
                        ),
                      ),
                    ),
                  ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _Fact extends StatelessWidget {
  const new({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(
      horizontal: OrdoSpacing.sm,
      vertical: OrdoSpacing.xxs,
    ),
    decoration: const BoxDecoration(
      color: OrdoColors.torgSurfaceRaised,
      borderRadius: OrdoRadii.pillAll,
    ),
    child: Text.rich(
      TextSpan(
        children: [
          TextSpan(
            text: '$label ',
            style: OrdoTypography.caption.copyWith(color: OrdoColors.torgDim),
          ),
          TextSpan(
            text: value,
            style: OrdoTypography.caption.copyWith(color: OrdoColors.torgText),
          ),
        ],
      ),
    ),
  );
}

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordo/core/money/money_input.dart';
import 'package:ordo/core/result/result.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/features/market/data/market_providers.dart';
import 'package:ordo/features/market/domain/market.dart';
import 'package:ordo/features/market/presentation/market_widgets.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';

/// Правила агента (F-10): маржа, скидка, подарки, порог «спрашивать меня».
/// Каждая строка открывает короткий диалог; сохраняет родитель.
class AgentRulesGroup extends StatelessWidget {
  const new({required this.settings, required this.onSave, super.key});

  final MarketSettings settings;
  final ValueChanged<MarketSettings> onSave;

  Future<void> _edit(
    BuildContext context, {
    required String title,
    required String hint,
    required String initial,
    required bool digits,
    required void Function(String value) apply,
  }) async {
    final value = await showDialog<String>(
      context: context,
      builder: (_) => _ValueDialog(
        title: title,
        hint: hint,
        initial: initial,
        digits: digits,
      ),
    );
    if (value != null) apply(value);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final s = settings;
    Widget value(String text) => Text(
      text,
      style: OrdoTypography.label.copyWith(color: OrdoColors.muted),
    );
    final gift = s.gift?.trim() ?? '';
    return OrdoGroup(
      children: [
        OrdoRow(
          title: l10n.shopMarketAgent,
          subtitle: l10n.shopMarketAgentHint,
          trailing: Switch(
            value: s.agentEnabled,
            onChanged: (v) => onSave(s.copyWith(agentEnabled: v)),
          ),
        ),
        OrdoRow(
          title: l10n.shopMarketMinMargin,
          trailing: value(l10n.shopMarketPct(s.minMarginPct)),
          onTap: () => _edit(
            context,
            title: l10n.shopMarketMinMargin,
            hint: l10n.shopMarketMarginHint,
            initial: '${s.minMarginPct}',
            digits: true,
            apply: (v) {
              final pct = int.tryParse(v);
              if (pct == null || pct > 50) return;
              onSave(s.copyWith(minMarginPct: pct));
            },
          ),
        ),
        OrdoRow(
          title: l10n.shopMarketMaxDiscount,
          trailing: value(s.maxDiscount.format()),
          onTap: () => _edit(
            context,
            title: l10n.shopMarketMaxDiscount,
            hint: l10n.shopMarketDiscountHint,
            initial: '${s.maxDiscount.amountMinor ~/ 100}',
            digits: true,
            apply: (v) {
              final money = parseSom(v);
              if (money != null) onSave(s.copyWith(maxDiscount: money));
            },
          ),
        ),
        OrdoRow(
          title: l10n.shopMarketGifts,
          trailing: value(gift.isEmpty ? l10n.shopMarketNone : gift),
          onTap: () => _edit(
            context,
            title: l10n.shopMarketGifts,
            hint: l10n.shopMarketGiftsHint,
            initial: gift,
            digits: false,
            apply: (v) => onSave(s.copyWith(gift: v.trim())),
          ),
        ),
        OrdoRow(
          title: l10n.shopMarketAskFrom,
          trailing: value(s.askFrom?.format() ?? l10n.shopMarketNever),
          onTap: () => _edit(
            context,
            title: l10n.shopMarketAskFrom,
            hint: l10n.shopMarketAskHint,
            initial: switch (s.askFrom) {
              final a? => '${a.amountMinor ~/ 100}',
              null => '',
            },
            digits: true,
            apply: (v) {
              if (v.trim().isEmpty) {
                onSave(s.copyWith(askFrom: () => null));
                return;
              }
              final money = parseSom(v);
              if (money != null && money.amountMinor > 0) {
                onSave(s.copyWith(askFrom: () => money));
              }
            },
          ),
        ),
      ],
    );
  }
}

class _ValueDialog extends StatefulWidget {
  const new({
    required this.title,
    required this.hint,
    required this.initial,
    required this.digits,
  });

  final String title;
  final String hint;
  final String initial;
  final bool digits;

  @override
  State<_ValueDialog> createState() => _ValueDialogState();
}

class _ValueDialogState extends State<_ValueDialog> {
  late final _value = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _value.dispose();
    super.dispose();
  }

  void _submit() => Navigator.of(context).pop(_value.text);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(widget.title),
      content: OrdoTextField(
        label: widget.title,
        helperText: widget.hint,
        controller: _value,
        autofocus: true,
        keyboardType: widget.digits ? TextInputType.number : null,
        inputFormatters: widget.digits
            ? [FilteringTextInputFormatter.digitsOnly]
            : null,
        onSubmitted: (_) => _submit(),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.commonCancel),
        ),
        TextButton(onPressed: _submit, child: Text(l10n.shopMarketSave)),
      ],
    );
  }
}

/// Пробный торг: владелец пишет модель и видит, что ответит агент.
/// Ничего не создаёт и покупателям не видно.
Future<void> showAgentTrial(BuildContext context, String orgId) =>
    showDialog<void>(
      context: context,
      builder: (_) => _TrialDialog(orgId: orgId),
    );

class _TrialDialog extends ConsumerStatefulWidget {
  const new({required this.orgId});

  final String orgId;

  @override
  ConsumerState<_TrialDialog> createState() => _TrialDialogState();
}

class _TrialDialogState extends ConsumerState<_TrialDialog> {
  final _model = TextEditingController();
  bool _busy = false;
  bool _tried = false;
  AgentTrial? _trial;

  @override
  void dispose() {
    _model.dispose();
    super.dispose();
  }

  Future<void> _run() async {
    final model = _model.text.trim();
    if (model.isEmpty || _busy) return;
    setState(() => _busy = true);
    final result = await ref
        .read(marketRepositoryProvider)
        .tryAgent(widget.orgId, model);
    if (!mounted) return;
    setState(() => _busy = false);
    switch (result) {
      case Ok(:final value):
        setState(() {
          _tried = true;
          _trial = value;
        });
      case Err(:final failure):
        showMarketError(context, failure);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final muted = OrdoTypography.caption.copyWith(color: OrdoColors.muted);
    return AlertDialog(
      title: Text(l10n.shopMarketTry),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          OrdoTextField(
            label: l10n.shopMarketTryHint,
            controller: _model,
            autofocus: true,
            onSubmitted: (_) => _run(),
          ),
          if (_tried) ...[
            const SizedBox(height: OrdoSpacing.md),
            if (_trial case final t?) ...[
              Text(
                l10n.shopMarketTryResult(t.price.format()),
                style: OrdoTypography.head,
              ),
              Text(
                [
                  l10n.shopMarketTryFrom(t.product, t.salePrice.format()),
                  ?t.perk,
                ].join(' + '),
                style: muted,
              ),
              if (t.needsApproval)
                Text(
                  l10n.shopMarketTryAsk,
                  style: muted.copyWith(color: OrdoColors.warning),
                ),
            ] else
              Text(l10n.shopMarketTryNone, style: muted),
          ],
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.commonCancel),
        ),
        TextButton(
          onPressed: _busy ? null : _run,
          child: Text(l10n.shopMarketTryRun),
        ),
      ],
    );
  }
}

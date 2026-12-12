import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordo/core/money/money_input.dart';
import 'package:ordo/core/result/result.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/features/fines/data/fine_providers.dart';
import 'package:ordo/features/fines/domain/fine.dart';
import 'package:ordo/features/stock/stock.dart';
import 'package:ordo/features/team/team.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';

String fineReasonLabel(AppLocalizations l10n, FineReason reason) =>
    switch (reason) {
      FineReason.cashMismatch => l10n.fineCash,
      FineReason.belowMin => l10n.fineBelowMin,
      FineReason.saleCancelled => l10n.fineCancelledSale,
      FineReason.shortage => l10n.fineShortage,
      FineReason.late => l10n.fineLate,
      FineReason.other => l10n.fineOther,
    };

/// Лист «Назначить штраф». Из тревоги причина и продавец уже выбраны.
Future<void> showFineSheet(
  BuildContext context,
  WidgetRef ref, {
  String? alertId,
  String? alertKind,
}) async {
  final l10n = AppLocalizations.of(context);
  // Точки приходят потоком: дожидаемся, а не читаем пустое значение.
  final held = ref.listenManual(currentLocationProvider, (_, _) {});
  await ref.read(workLocationsProvider.future);
  final location = held.read();
  held.close();
  if (location == null) return;
  final suspect = alertId == null
      ? null
      : await ref.read(fineRepositoryProvider).suspectOf(alertId);
  if (!context.mounted) return;
  final issued = await showOrdoSheet<bool>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: OrdoColors.background,
    builder: (context) => Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: _FineSheet(
        orgId: location.orgId,
        alertId: alertId,
        suspect: suspect,
        reason: alertKind == null
            ? FineReason.late
            : FineReason.fromAlertKind(alertKind),
      ),
    ),
  );
  if (issued != true || !context.mounted) return;
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(alertId == null ? l10n.finesSavedPlain : l10n.finesSaved),
      ),
    );
}

class _FineSheet extends ConsumerStatefulWidget {
  const new({
    required this.orgId,
    required this.reason,
    this.alertId,
    this.suspect,
  });

  final String orgId;
  final FineReason reason;
  final String? alertId;
  final String? suspect;

  @override
  ConsumerState<_FineSheet> createState() => _FineSheetState();
}

class _FineSheetState extends ConsumerState<_FineSheet> {
  static const _presets = [200, 500, 1000, 2000];

  late FineReason _reason = widget.reason;
  late String? _member = widget.suspect;
  final _amount = TextEditingController(text: '500');
  final _note = TextEditingController();
  bool _saving = false;
  bool _failed = false;

  @override
  void dispose() {
    _amount.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _save(FineDraft draft) async {
    setState(() => _saving = true);
    final result = await ref.read(fineRepositoryProvider).issue(draft);
    if (!mounted) return;
    switch (result) {
      case Ok():
        Navigator.of(context).pop(true);
      case Err():
        setState(() {
          _saving = false;
          _failed = true;
        });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final sellers = [
      for (final m
          in ref.watch(teamMembersProvider(widget.orgId)).value ??
              const <TeamMember>[])
        if (!m.role.isManager) m,
    ];
    // Один продавец — выбирать не из кого.
    final member = _member ?? (sellers.length == 1 ? sellers.first.id : null);
    final amount = parseSom(_amount.text);
    final draft = member == null || amount == null
        ? null
        : switch (FineDraft.create(
            orgId: widget.orgId,
            membershipId: member,
            reason: _reason,
            amount: amount,
            note: _note.text,
            alertId: widget.alertId,
          )) {
            Ok(:final value) => value,
            Err() => null,
          };
    return SingleChildScrollView(
      padding: const EdgeInsets.all(OrdoSpacing.screen),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.finesAdd, style: OrdoTypography.title1),
          const SizedBox(height: OrdoSpacing.lg),
          Text(l10n.finesWho, style: OrdoTypography.label),
          const SizedBox(height: OrdoSpacing.sm),
          if (sellers.isEmpty)
            Text(l10n.finesNoSellers, style: OrdoTypography.subhead)
          else
            _Chips(
              children: [
                for (final s in sellers)
                  OrdoChip(
                    label: s.name ?? s.phone ?? l10n.teamNoName,
                    selected: member == s.id,
                    onSelected: (_) => setState(() => _member = s.id),
                  ),
              ],
            ),
          const SizedBox(height: OrdoSpacing.lg),
          Text(l10n.finesReason, style: OrdoTypography.label),
          const SizedBox(height: OrdoSpacing.sm),
          _Chips(
            children: [
              for (final r in FineReason.values)
                OrdoChip(
                  label: fineReasonLabel(l10n, r),
                  selected: _reason == r,
                  onSelected: (_) => setState(() => _reason = r),
                ),
            ],
          ),
          const SizedBox(height: OrdoSpacing.lg),
          OrdoTextField(
            label: l10n.finesAmount,
            controller: _amount,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            large: true,
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: OrdoSpacing.sm),
          _Chips(
            children: [
              for (final preset in _presets)
                OrdoChip(
                  label: '$preset',
                  selected: _amount.text == '$preset',
                  onSelected: (_) => setState(() => _amount.text = '$preset'),
                ),
            ],
          ),
          const SizedBox(height: OrdoSpacing.lg),
          OrdoTextField(
            label: l10n.finesNote,
            controller: _note,
            inputFormatters: [
              LengthLimitingTextInputFormatter(FineDraft.maxNote),
            ],
          ),
          const SizedBox(height: OrdoSpacing.md),
          Text(
            _failed ? l10n.finesFailed : l10n.finesKeep,
            style: OrdoTypography.footnote.copyWith(
              color: _failed ? OrdoColors.danger : OrdoColors.muted,
            ),
          ),
          const SizedBox(height: OrdoSpacing.lg),
          OrdoButton(
            label: l10n.finesAdd,
            onPressed: draft == null || _saving ? null : () => _save(draft),
          ),
        ],
      ),
    );
  }
}

class _Chips extends StatelessWidget {
  const new({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: OrdoSpacing.sm,
    runSpacing: OrdoSpacing.sm,
    children: children,
  );
}

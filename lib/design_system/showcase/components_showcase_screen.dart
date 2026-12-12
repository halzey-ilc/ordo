import 'package:material_ui/material_ui.dart';
import 'package:ordo/core/imei/imei.dart';
import 'package:ordo/core/money/money.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/design_system/showcase/showcase_section.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';

enum _Period { day, week, month }

enum _Filter { all, fresh, used }

/// Витрина компонентов дизайн-системы. Доступна только в dev-сборке по
/// адресу `/dev/components`: чтобы посмотреть всё на телефоне вживую.
class ComponentsShowcaseScreen extends StatefulWidget {
  const new({super.key});

  @override
  State<ComponentsShowcaseScreen> createState() => _ShowcaseState();
}

class _ShowcaseState extends State<ComponentsShowcaseScreen> {
  static final _itemPrice = Money.major(1250, Currency.kgs);

  var _markKey = 0;
  _Period _period = .day;
  _Filter _filter = .all;
  var _total = Money.major(67990, Currency.kgs);
  String? _imeiInput;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.devShowcaseTitle, style: OrdoTypography.title),
        backgroundColor: OrdoColors.background,
      ),
      body: ListView(
        padding: const EdgeInsets.all(OrdoSpacing.screen),
        children: [
          ShowcaseSection(
            title: l10n.devShowcaseBrand,
            children: [
              Row(
                children: [
                  OrdoMark(key: ValueKey(_markKey), size: 64),
                  const SizedBox(width: OrdoSpacing.xl),
                  DecoratedBox(
                    decoration: const BoxDecoration(
                      color: OrdoColors.graphite,
                      borderRadius: OrdoRadii.lgAll,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(OrdoSpacing.md),
                      child: OrdoMark.onDark(key: ValueKey(-_markKey - 1)),
                    ),
                  ),
                  const SizedBox(width: OrdoSpacing.lg),
                  Text(l10n.appTitle, style: OrdoTypography.logo),
                ],
              ),
              OrdoButton.secondary(
                label: l10n.devShowcaseReplay,
                onPressed: () => setState(() => _markKey++),
              ),
            ],
          ),
          ShowcaseSection(
            title: l10n.devShowcaseButtons,
            children: [
              OrdoButton(label: l10n.devShowcaseSell, onPressed: () {}),
              OrdoButton.secondary(
                label: l10n.devShowcaseHold,
                onPressed: () {},
              ),
              OrdoButton(
                label: l10n.devShowcaseReceive,
                variant: OrdoButtonVariant.primary,
                onPressed: () {},
              ),
              OrdoButton(label: l10n.devShowcaseDisabled, onPressed: null),
            ],
          ),
          ShowcaseSection(
            title: l10n.devShowcaseCards,
            children: [
              OrdoSummaryCard(
                title: l10n.devShowcaseToday,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    OrdoAmount(_total, color: OrdoColors.onGraphite),
                    Text(
                      l10n.devShowcaseReceipts(23),
                      style: OrdoTypography.bodySmall.copyWith(
                        color: OrdoColors.mutedOnDark,
                      ),
                    ),
                  ],
                ),
              ),
              OrdoCard(
                onTap: () {},
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.devShowcaseProduct,
                            style: OrdoTypography.subtitle,
                          ),
                          Text(
                            l10n.devShowcaseProductDetails,
                            style: OrdoTypography.bodySmall.copyWith(
                              color: OrdoColors.muted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    OrdoAmount(
                      Money.major(67990, Currency.kgs),
                      size: OrdoAmountSize.small,
                      countFromZero: false,
                    ),
                  ],
                ),
              ),
            ],
          ),
          ShowcaseSection(
            title: l10n.devShowcaseChips,
            children: [
              Wrap(
                spacing: OrdoSpacing.sm,
                runSpacing: OrdoSpacing.sm,
                children: [
                  for (final (filter, label, count) in [
                    (_Filter.all, l10n.devShowcaseChipAll, 48),
                    (_Filter.fresh, l10n.devShowcaseChipNew, 31),
                    (_Filter.used, l10n.devShowcaseChipUsed, 17),
                  ])
                    OrdoChip(
                      label: label,
                      count: count,
                      selected: _filter == filter,
                      onSelected: (_) => setState(() => _filter = filter),
                    ),
                ],
              ),
            ],
          ),
          ShowcaseSection(
            title: l10n.devShowcaseSegmented,
            children: [
              OrdoSegmentedControl<_Period>(
                selected: _period,
                onChanged: (value) => setState(() => _period = value),
                segments: [
                  OrdoSegment(value: _Period.day, label: l10n.devShowcaseDay),
                  OrdoSegment(value: _Period.week, label: l10n.devShowcaseWeek),
                  OrdoSegment(
                    value: _Period.month,
                    label: l10n.devShowcaseMonth,
                  ),
                ],
              ),
            ],
          ),
          ShowcaseSection(
            title: l10n.devShowcaseInput,
            children: [
              OrdoTextField(
                label: l10n.devShowcaseImeiLabel,
                hint: l10n.devShowcaseImeiHint,
                keyboardType: TextInputType.number,
                onChanged: (value) => setState(() => _imeiInput = value),
                errorText: _imeiError(l10n),
              ),
              if (_validImei case final imei?)
                Text(
                  l10n.devShowcaseImeiOk(imei.masked),
                  style: OrdoTypography.bodySmall.copyWith(
                    color: OrdoColors.success,
                  ),
                ),
            ],
          ),
          ShowcaseSection(
            title: l10n.devShowcaseAmount,
            children: [
              OrdoAmount(_total),
              OrdoButton(
                label: l10n.devShowcaseAddItem,
                icon: OrdoIcons.add,
                onPressed: () => setState(() => _total += _itemPrice),
              ),
            ],
          ),
          ShowcaseSection(
            title: l10n.devShowcaseColors,
            children: const [ColorSwatches()],
          ),
        ],
      ),
    );
  }

  Imei? get _validImei {
    final input = _imeiInput;
    if (input == null || input.isEmpty) return null;
    return Imei.parse(input).valueOrNull;
  }

  String? _imeiError(AppLocalizations l10n) {
    final input = _imeiInput;
    if (input == null || input.isEmpty) return null;
    final failure = Imei.parse(input).failureOrNull;
    if (failure == null) return null;
    return switch (failure) {
      ImeiEmpty() => l10n.imeiErrorEmpty,
      ImeiNotDigits() => l10n.imeiErrorNotDigits,
      ImeiWrongLength(:final actualLength) => l10n.imeiErrorLength(
        actualLength,
      ),
      ImeiBadCheckDigit() => l10n.imeiErrorCheckDigit,
    };
  }
}

import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/features/market/presentation/passport_screen.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';

/// Поиск по витринам. Пока поле пустое, подсказки сменяют друг друга:
/// видно, что искать можно и по цене, и «б/у с гарантией».
class MarketSearchField extends StatefulWidget {
  const new({required this.onChanged, super.key});

  final ValueChanged<String> onChanged;

  @override
  State<MarketSearchField> createState() => _MarketSearchFieldState();
}

class _MarketSearchFieldState extends State<MarketSearchField> {
  static const _height = 52.0;

  final _text = TextEditingController();
  late final Timer _timer;
  int _hint = 0;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 3), (_) {
      if (_text.text.isEmpty) setState(() => _hint++);
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final hints = [
      l10n.marketHint1,
      l10n.marketHint2,
      l10n.marketHint3,
      l10n.marketHint4,
    ];
    final hint = hints[_hint % hints.length];
    return Container(
      height: _height,
      padding: const EdgeInsets.only(
        left: OrdoSpacing.lg,
        right: OrdoSpacing.xs,
      ),
      decoration: const BoxDecoration(
        color: OrdoColors.surface,
        borderRadius: OrdoRadii.pillAll,
        boxShadow: OrdoShadows.card,
      ),
      child: Row(
        children: [
          const Icon(OrdoIcons.search, color: OrdoColors.primary, size: 22),
          const SizedBox(width: OrdoSpacing.sm),
          Expanded(
            child: Stack(
              alignment: Alignment.centerLeft,
              children: [
                ValueListenableBuilder(
                  valueListenable: _text,
                  builder: (context, value, _) => value.text.isEmpty
                      ? ExcludeSemantics(
                          child: AnimatedSwitcher(
                            duration: OrdoMotion.of(context, OrdoMotion.slow),
                            // Прежняя подсказка гаснет, и только потом
                            // появляется новая: вместе их не прочитать.
                            switchInCurve: const Interval(0.5, 1),
                            switchOutCurve: const Interval(0.5, 1),
                            layoutBuilder: (current, previous) => Stack(
                              alignment: Alignment.centerLeft,
                              children: [...previous, ?current],
                            ),
                            child: Text(
                              hint,
                              key: ValueKey(hint),
                              maxLines: 1,
                              style: OrdoTypography.body.copyWith(
                                color: OrdoColors.muted,
                              ),
                            ),
                          ),
                        )
                      : const SizedBox.shrink(),
                ),
                Semantics(
                  label: l10n.marketSearchHint,
                  child: TextField(
                    controller: _text,
                    textInputAction: TextInputAction.search,
                    style: OrdoTypography.body,
                    onChanged: widget.onChanged,
                    decoration: const InputDecoration(
                      filled: false,
                      isCollapsed: true,
                      constraints: BoxConstraints(),
                      contentPadding: EdgeInsets.zero,
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                    ),
                  ),
                ),
              ],
            ),
          ),
          // Проверить чужой телефон по IMEI можно прямо из поиска.
          Pressable(
            semanticLabel: l10n.passportTitle,
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const PassportScreen()),
            ),
            child: const SizedBox.square(
              dimension: OrdoSizes.minTouchTarget,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: OrdoGradients.primary,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  OrdoIcons.qrCodeScanner,
                  size: 20,
                  color: OrdoColors.onGraphite,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

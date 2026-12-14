import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/features/onboarding/presentation/welcome_art.dart';
import 'package:ordo/features/onboarding/presentation/welcome_stand.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';

/// Первый запуск: знак Ordo на стенде, Маркет и Торг — и сразу в Маркет,
/// без регистрации. Показывается один раз.
class WelcomeScreen extends StatefulWidget {
  const new({required this.onMarket, required this.onShop, super.key});

  final VoidCallback onMarket;

  /// «У меня магазин»: сразу к регистрации магазина.
  final VoidCallback onShop;

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  final _pages = PageController();
  int _page = 0;

  bool get _last => _page == WelcomePage.values.length - 1;

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  void _next() {
    if (_last) return widget.onMarket();
    _pages.animateToPage(
      _page + 1,
      duration: OrdoMotion.of(context, OrdoMotion.slow),
      curve: OrdoMotion.curve,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: OrdoColors.primary,
        body: DecoratedBox(
          decoration: const BoxDecoration(gradient: OrdoGradients.welcome),
          child: SafeArea(
            child: Column(
              children: [
                _Skip(visible: !_last, onPressed: widget.onMarket),
                Expanded(
                  child: Stack(
                    children: [
                      const Positioned.fill(child: WelcomeStand()),
                      PageView.builder(
                        controller: _pages,
                        itemCount: WelcomePage.values.length,
                        onPageChanged: (page) => setState(() => _page = page),
                        itemBuilder: (context, i) => _Turn(
                          pages: _pages,
                          index: i,
                          child: WelcomeArt(page: WelcomePage.values[i]),
                        ),
                      ),
                    ],
                  ),
                ),
                AnimatedSwitcher(
                  duration: OrdoMotion.of(context, OrdoMotion.base),
                  switchInCurve: OrdoMotion.curve,
                  switchOutCurve: OrdoMotion.curve,
                  child: _Words(
                    key: ValueKey(_page),
                    page: WelcomePage.values[_page],
                  ),
                ),
                const SizedBox(height: OrdoSpacing.xl),
                _Dots(count: WelcomePage.values.length, current: _page),
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    OrdoSpacing.screen,
                    OrdoSpacing.xl,
                    OrdoSpacing.screen,
                    OrdoSpacing.sm,
                  ),
                  child: OrdoButton(
                    label: _last ? l10n.welcomeStart : l10n.onboardingNext,
                    shine: _last,
                    onPressed: _next,
                  ),
                ),
                SizedBox(
                  height: OrdoSizes.minTouchTarget,
                  child: TextButton(
                    onPressed: widget.onShop,
                    child: Text(
                      l10n.welcomeShop,
                      style: OrdoTypography.label.copyWith(
                        color: OrdoColors.onGraphite,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: OrdoSpacing.sm),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Skip extends StatelessWidget {
  const new({required this.visible, required this.onPressed});

  final bool visible;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: OrdoSizes.minTouchTarget,
    child: Align(
      alignment: Alignment.centerRight,
      child: visible
          ? TextButton(
              onPressed: onPressed,
              child: Text(
                AppLocalizations.of(context).welcomeSkip,
                style: OrdoTypography.label.copyWith(
                  color: OrdoColors.onPrimaryMuted,
                ),
              ),
            )
          : null,
    ),
  );
}

/// Предмет уходит в сторону и тает, стенд под ним остаётся.
class _Turn extends StatelessWidget {
  const new({required this.pages, required this.index, required this.child});

  final PageController pages;
  final int index;
  final Widget child;

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: pages,
    child: child,
    builder: (context, child) {
      final at = pages.hasClients && pages.position.haveDimensions
          ? pages.page ?? 0
          : 0.0;
      final away = (at - index).abs().clamp(0.0, 1.0);
      return Opacity(
        opacity: 1 - away,
        child: Transform.scale(
          scale: 1 - away * 0.18,
          alignment: const Alignment(0, welcomeFloor * 2 - 1),
          child: child,
        ),
      );
    },
  );
}

class _Words extends StatelessWidget {
  const new({required this.page, super.key});

  final WelcomePage page;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final (title, text) = switch (page) {
      WelcomePage.brand => (null, l10n.welcomeBrandText),
      WelcomePage.market => (l10n.welcomeMarketTitle, l10n.welcomeMarketText),
      WelcomePage.torg => (l10n.welcomeTorgTitle, l10n.welcomeTorgText),
    };
    return Semantics(
      liveRegion: true,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: OrdoSpacing.xxl),
        child: ConstrainedBox(
          // Кнопки не прыгают, когда слово сменяется заголовком.
          constraints: const BoxConstraints(minHeight: 116),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.end,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (title == null)
                const OrdoWordmark.onDark(height: 58)
              else
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: OrdoTypography.largeTitle.copyWith(
                    color: OrdoColors.onGraphite,
                  ),
                ),
              const SizedBox(height: OrdoSpacing.md),
              Text(
                text,
                textAlign: TextAlign.center,
                style: OrdoTypography.body.copyWith(
                  color: OrdoColors.onPrimaryMuted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Dots extends StatelessWidget {
  const new({required this.count, required this.current});

  final int count;
  final int current;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Row(
      mainAxisAlignment: MainAxisAlignment.center,
      spacing: OrdoSpacing.sm - 2,
      children: [
        for (var i = 0; i < count; i++)
          AnimatedContainer(
            duration: OrdoMotion.of(context, OrdoMotion.base),
            curve: OrdoMotion.curve,
            width: i == current ? OrdoSpacing.xl : OrdoSpacing.sm,
            height: OrdoSpacing.sm,
            decoration: BoxDecoration(
              color: i == current
                  ? OrdoColors.accent
                  : OrdoColors.onGraphite.withValues(alpha: 0.28),
              borderRadius: OrdoRadii.pillAll,
            ),
          ),
      ],
    ),
  );
}

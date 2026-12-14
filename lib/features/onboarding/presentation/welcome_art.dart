import 'package:flutter/widgets.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/features/onboarding/presentation/welcome_stand.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';

/// Что стоит на стенде. Сцена одна, предметы сменяются.
enum WelcomePage { brand, market, torg }

class WelcomeArt extends StatelessWidget {
  const new({required this.page, super.key});

  final WelcomePage page;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      // Предметы стоят на верхней ступени при любой высоте экрана.
      final height = box.maxHeight * welcomeFloor;
      final tall = (height * 0.9).clamp(0.0, box.maxWidth * 0.8);
      return Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            left: 0,
            right: 0,
            bottom: box.maxHeight - height - tall * 0.02,
            height: tall,
            child: switch (page) {
              WelcomePage.brand => Align(
                alignment: Alignment.bottomCenter,
                child: WelcomeMark(size: tall * 0.82),
              ),
              WelcomePage.market => _Phones(height: tall),
              WelcomePage.torg => _Haggle(height: tall),
            },
          ),
        ],
      );
    },
  );
}

/// Три телефона и цены двух магазинов на один и тот же.
class _Phones extends StatelessWidget {
  const new({required this.height});

  final double height;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    Widget phone(double x, double angle, double scale, PhoneFinish finish) =>
        Align(
          alignment: Alignment(x, 1),
          child: Transform.rotate(
            angle: angle,
            alignment: Alignment.bottomCenter,
            child: PhoneArt(height: height * scale, finish: finish),
          ),
        );
    return Stack(
      clipBehavior: Clip.none,
      children: [
        phone(-0.36, -0.16, 0.74, PhoneFinish.blue),
        phone(0.36, 0.16, 0.74, PhoneFinish.gold),
        phone(0, 0, 0.9, PhoneFinish.green),
        Align(
          alignment: const Alignment(-0.92, -0.5),
          child: _Tag(shop: l10n.welcomeShopA, text: l10n.welcomePriceA),
        ),
        Align(
          alignment: const Alignment(0.92, -0.02),
          child: _Tag(
            shop: l10n.welcomeShopB,
            text: l10n.welcomePriceB,
            best: true,
          ),
        ),
      ],
    );
  }
}

/// Просьба покупателя и ответ магазина.
class _Haggle extends StatelessWidget {
  const new({required this.height});

  final double height;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Align(
          alignment: Alignment.bottomCenter,
          child: PhoneArt(height: height * 0.9, finish: PhoneFinish.violet),
        ),
        Align(
          alignment: const Alignment(0.9, -0.55),
          child: _Tag(shop: l10n.welcomeYou, text: l10n.welcomeAsk),
        ),
        Align(
          alignment: const Alignment(-0.9, 0),
          child: _Tag(
            shop: l10n.welcomeShopB,
            text: l10n.welcomeAnswer,
            best: true,
          ),
        ),
      ],
    );
  }
}

/// Карточка в воздухе: кто и что говорит. Лучшая — шафрановая.
class _Tag extends StatelessWidget {
  const new({required this.shop, required this.text, this.best = false});

  final String shop;
  final String text;
  final bool best;

  @override
  Widget build(BuildContext context) => OrdoEntrance(
    order: best ? 3 : 1,
    child: Container(
      padding: const EdgeInsets.symmetric(
        horizontal: OrdoSpacing.md + 2,
        vertical: OrdoSpacing.sm + 2,
      ),
      decoration: BoxDecoration(
        gradient: best ? OrdoGradients.accent : null,
        color: best ? null : OrdoColors.surface,
        borderRadius: OrdoRadii.lgAll,
        boxShadow: OrdoShadows.toast,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            shop,
            style: OrdoTypography.caption.copyWith(
              color: best ? OrdoColors.graphite : OrdoColors.muted,
            ),
          ),
          Text(
            text,
            style: OrdoTypography.head.copyWith(color: OrdoColors.graphite),
          ),
        ],
      ),
    ),
  );
}

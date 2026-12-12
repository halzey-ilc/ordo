import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/features/market/domain/market.dart';
import 'package:ordo/features/market/presentation/product_art.dart';
import 'package:ordo/features/photos/photos.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';

/// Верх страницы товара на светлом фоне. Пролистнул — телефон вырос:
/// человек рассматривает. Касание фото — во весь экран, смахнул вниз —
/// вернулся. Без фото магазина листается рисованный телефон.
class MarketGallery extends StatefulWidget {
  const new({required this.product, required this.overlay, super.key});

  final MarketProduct product;

  /// Кружки цветов справа.
  final Widget overlay;

  @override
  State<MarketGallery> createState() => _MarketGalleryState();
}

class _MarketGalleryState extends State<MarketGallery> {
  final _pages = PageController();
  int _index = 0;
  bool _grown = false;

  List<String> get _photos => widget.product.photoPaths;

  @override
  void didUpdateWidget(MarketGallery old) {
    super.didUpdateWidget(old);
    // Другой цвет — другой набор фото, начинаем с первого.
    if (old.product.best.groupKey != widget.product.best.groupKey &&
        _photos.isNotEmpty) {
      _index = 0;
      if (_pages.hasClients) _pages.jumpToPage(0);
    }
  }

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  Future<void> _open() async {
    final index = await Navigator.of(context).push(
      PageRouteBuilder<int>(
        transitionDuration: OrdoMotion.of(context, OrdoMotion.base),
        reverseTransitionDuration: OrdoMotion.of(context, OrdoMotion.base),
        pageBuilder: (_, _, _) =>
            _FullScreenPhotos(paths: _photos, initial: _index),
        transitionsBuilder: (_, animation, _, child) =>
            FadeTransition(opacity: animation, child: child),
      ),
    );
    if (index != null && mounted) _pages.jumpToPage(index);
  }

  void _tap() =>
      _photos.isEmpty ? setState(() => _grown = !_grown) : unawaited(_open());

  Widget _page(int i, double height) {
    final best = widget.product.best;
    if (_photos.isNotEmpty) {
      return Hero(
        tag: _photos[i],
        child: ProductPhoto(path: _photos[i], size: height),
      );
    }
    if (!best.isSerial) {
      return Icon(
        accessoryIcon(best.productName),
        size: height * 0.6,
        color: OrdoColors.primary,
      );
    }
    return PhoneArt(
      height: height,
      finish: PhoneFinish.fromName(best.variantName) ?? PhoneFinish.black,
      front: i == 1,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final top = MediaQuery.paddingOf(context).top;
    final art = _grown ? 360.0 : 232.0;
    final count = _photos.isNotEmpty
        ? _photos.length
        : widget.product.best.isSerial
        ? 2
        : 1;
    return AnimatedContainer(
      duration: OrdoMotion.of(context, OrdoMotion.base),
      curve: OrdoMotion.curve,
      height: top + art + 72,
      decoration: const BoxDecoration(
        gradient: RadialGradient(
          center: Alignment(0, -0.3),
          radius: 0.9,
          colors: [OrdoColors.surface, OrdoColors.stage],
        ),
      ),
      child: Stack(
        children: [
          Positioned.fill(
            top: top,
            child: PageView.builder(
              controller: _pages,
              itemCount: count,
              onPageChanged: (i) => setState(() {
                _index = i;
                _grown = true;
              }),
              itemBuilder: (context, i) => Semantics(
                button: true,
                label: l10n.marketPhotoOpen,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: _tap,
                  child: Center(child: FittedBox(child: _page(i, art))),
                ),
              ),
            ),
          ),
          Positioned(
            top: top + OrdoSpacing.sm,
            left: OrdoSpacing.screen,
            child: OrdoCircleButton(
              icon: OrdoIcons.chevronLeft,
              semanticLabel: l10n.marketBack,
              onPressed: () => Navigator.of(context).maybePop(),
            ),
          ),
          Positioned(
            top: top + OrdoSpacing.sm,
            right: OrdoSpacing.screen,
            child: OrdoCircleButton(
              icon: _grown ? OrdoIcons.closeFullscreen : OrdoIcons.openInFull,
              semanticLabel: _grown
                  ? l10n.marketPhotoLess
                  : l10n.marketPhotoMore,
              onPressed: () => setState(() => _grown = !_grown),
            ),
          ),
          Positioned(
            top: top + 64,
            right: OrdoSpacing.screen,
            child: widget.overlay,
          ),
          if (count > 1)
            Positioned(
              left: 0,
              right: 0,
              bottom: OrdoSpacing.xl,
              child: _Dots(count: count, selected: _index),
            ),
        ],
      ),
    );
  }
}

class _Dots extends StatelessWidget {
  const new({required this.count, required this.selected});

  final int count;
  final int selected;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Row(
      mainAxisAlignment: MainAxisAlignment.center,
      spacing: OrdoSpacing.xs,
      children: [
        for (var i = 0; i < count; i++)
          AnimatedContainer(
            duration: OrdoMotion.of(context, OrdoMotion.base),
            curve: OrdoMotion.curve,
            width: i == selected ? 20 : 6,
            height: 6,
            decoration: BoxDecoration(
              color: i == selected ? OrdoColors.primary : OrdoColors.chevron,
              borderRadius: OrdoRadii.pillAll,
            ),
          ),
      ],
    ),
  );
}

/// Фото во весь экран: щипок увеличивает, движение вниз закрывает.
class _FullScreenPhotos extends StatefulWidget {
  const new({required this.paths, required this.initial});

  final List<String> paths;
  final int initial;

  @override
  State<_FullScreenPhotos> createState() => _FullScreenPhotosState();
}

class _FullScreenPhotosState extends State<_FullScreenPhotos> {
  late final _pages = PageController(initialPage: widget.initial);
  final _zoom = TransformationController();
  late int _index = widget.initial;
  double _pull = 0;
  bool _zoomed = false;

  @override
  void dispose() {
    _pages.dispose();
    _zoom.dispose();
    super.dispose();
  }

  void _close() => Navigator.of(context).pop(_index);

  void _endPull(DragEndDetails details) {
    if (_pull > 110 || (details.primaryVelocity ?? 0) > 700) return _close();
    setState(() => _pull = 0);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final size = MediaQuery.sizeOf(context).width;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _close();
      },
      child: Scaffold(
        backgroundColor: OrdoColors.night.withValues(
          alpha: (1 - _pull / 400).clamp(0.4, 1),
        ),
        body: SafeArea(
          child: Stack(
            children: [
              Positioned.fill(
                child: GestureDetector(
                  // Увеличенное фото двигают пальцем: закрытие отключаем.
                  onVerticalDragUpdate: _zoomed
                      ? null
                      : (d) => setState(
                          () => _pull = (_pull + d.delta.dy).clamp(0, 600),
                        ),
                  onVerticalDragEnd: _zoomed ? null : _endPull,
                  child: Transform.translate(
                    offset: Offset(0, _pull),
                    child: PageView.builder(
                      controller: _pages,
                      physics: _zoomed
                          ? const NeverScrollableScrollPhysics()
                          : null,
                      itemCount: widget.paths.length,
                      onPageChanged: (i) => setState(() => _index = i),
                      itemBuilder: (context, i) => Center(
                        child: InteractiveViewer(
                          transformationController: i == _index ? _zoom : null,
                          maxScale: 4,
                          panEnabled: _zoomed,
                          onInteractionEnd: (_) => setState(
                            () => _zoomed =
                                _zoom.value.getMaxScaleOnAxis() > 1.02,
                          ),
                          child: Hero(
                            tag: widget.paths[i],
                            child: ProductPhoto(
                              path: widget.paths[i],
                              size: size,
                              radius: 0,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              Positioned(
                top: OrdoSpacing.sm,
                left: OrdoSpacing.md,
                child: OrdoCircleButton(
                  dark: true,
                  icon: OrdoIcons.close,
                  semanticLabel: l10n.marketPhotoClose,
                  onPressed: _close,
                ),
              ),
              if (widget.paths.length > 1)
                Positioned(
                  top: OrdoSpacing.xlg,
                  left: 0,
                  right: 0,
                  child: Text(
                    l10n.marketPhotoOf(
                      '${_index + 1}',
                      '${widget.paths.length}',
                    ),
                    textAlign: TextAlign.center,
                    style: OrdoTypography.label.copyWith(
                      color: OrdoColors.onGraphite,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

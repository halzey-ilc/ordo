import 'package:material_ui/material_ui.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/features/photos/photos.dart';
import 'package:ordo/features/stock/domain/stock.dart';
import 'package:ordo/features/stock/domain/unit_story.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';

String conditionLabel(AppLocalizations l10n, UnitCondition condition) =>
    switch (condition) {
      UnitCondition.newUnit => l10n.conditionNew,
      UnitCondition.used => l10n.conditionUsed,
      UnitCondition.refurbished => l10n.conditionRefurbished,
    };

/// Тёмная витрина карточки телефона: фото этого аппарата листаются, первым
/// идёт снимок коробки. Пока фото нет — фото модели или рисунок.
class UnitHero extends StatefulWidget {
  const new({
    required this.unit,
    required this.photos,
    this.onAddPhoto,
    this.busy = false,
    super.key,
  });

  final SerialUnit unit;
  final List<UnitPhoto> photos;

  /// `null` — добавлять нельзя: телефон продан.
  final VoidCallback? onAddPhoto;

  /// Снимок читается и сохраняется.
  final bool busy;

  @override
  State<UnitHero> createState() => _UnitHeroState();
}

class _UnitHeroState extends State<UnitHero> {
  static const _height = 190.0;

  final _pages = PageController(viewportFraction: 0.7);
  int _page = 0;

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final photos = widget.photos;
    final count = photos.length;
    // Рисунок модели всегда последний: он есть у любого телефона.
    final total = count + 1;
    return ColoredBox(
      color: OrdoColors.graphite,
      child: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: OrdoSpacing.lg,
                vertical: OrdoSpacing.xs,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  OrdoCircleButton(
                    dark: true,
                    icon: OrdoIcons.chevronLeft,
                    semanticLabel: MaterialLocalizations.of(context)
                        .backButtonTooltip,
                    onPressed: () => Navigator.of(context).maybePop(),
                  ),
                  if (widget.onAddPhoto case final add?)
                    _AddPhoto(
                      label: count == 0
                          ? l10n.unitAddPhoto
                          : l10n.unitPhotoCount(count),
                      busy: widget.busy,
                      onTap: add,
                    ),
                ],
              ),
            ),
            SizedBox(
              height: _height,
              child: PageView.builder(
                controller: _pages,
                padEnds: total == 1,
                onPageChanged: (i) => setState(() => _page = i),
                itemCount: total,
                itemBuilder: (context, i) => Padding(
                  padding: EdgeInsets.only(
                    left: total == 1 ? 0 : OrdoSpacing.lg,
                  ),
                  child: ClipRRect(
                    borderRadius: OrdoRadii.lgAll,
                    child: i < count
                        ? Semantics(
                            image: true,
                            label: l10n.unitPhotoLabel(i + 1, count),
                            child: _Photo(photo: photos[i], height: _height),
                          )
                        : _Model(unit: widget.unit, alone: total == 1),
                  ),
                ),
              ),
            ),
            SizedBox(
              height: OrdoSpacing.xlg,
              child: total == 1 ? null : _Dots(count: total, selected: _page),
            ),
          ],
        ),
      ),
    );
  }
}

class _AddPhoto extends StatelessWidget {
  const new({required this.label, required this.busy, required this.onTap});

  final String label;
  final bool busy;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Pressable(
    onPressed: busy ? null : onTap,
    child: Container(
      height: OrdoSizes.controlSmall,
      padding: const EdgeInsets.symmetric(horizontal: OrdoSpacing.lg),
      decoration: const BoxDecoration(
        color: OrdoColors.glassOnDark,
        borderRadius: OrdoRadii.pillAll,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (busy)
            const SizedBox.square(
              dimension: 16,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: OrdoColors.onGraphite,
              ),
            )
          else
            const Icon(OrdoIcons.add, size: 18, color: OrdoColors.onGraphite),
          const SizedBox(width: OrdoSpacing.xs),
          Text(
            label,
            style: OrdoTypography.label.copyWith(color: OrdoColors.onGraphite),
          ),
        ],
      ),
    ),
  );
}

/// Снимок; на коробке подпись, что IMEI с неё совпал.
class _Photo extends StatelessWidget {
  const new({required this.photo, required this.height});

  final UnitPhoto photo;
  final double height;

  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.expand,
    children: [
      StoredPhoto(path: photo.path, shelf: PhotoShelf.unit, height: height),
      if (photo.isBox)
        Positioned(
          left: OrdoSpacing.sm,
          bottom: OrdoSpacing.sm,
          child: DecoratedBox(
            decoration: const BoxDecoration(
              color: OrdoColors.graphiteRaised,
              borderRadius: OrdoRadii.pillAll,
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: OrdoSpacing.md,
                vertical: OrdoSpacing.xs,
              ),
              child: Text(
                AppLocalizations.of(context).unitPhotoBox,
                style: OrdoTypography.caption.copyWith(
                  color: OrdoColors.assistantMint,
                  fontWeight: OrdoTypography.semibold,
                ),
              ),
            ),
          ),
        ),
    ],
  );
}

class _Model extends StatelessWidget {
  const new({required this.unit, required this.alone});

  final SerialUnit unit;

  /// Фото рядом нет: палец вращает телефон, а не листает страницы.
  final bool alone;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: const BoxDecoration(
      gradient: RadialGradient(
        // Свет гаснет до края плитки, иначе виден её прямоугольник.
        colors: [OrdoColors.assistantSurface, OrdoColors.graphite],
      ),
    ),
    child: Center(
      child: switch (unit.variant.photoPath) {
        final path? => ProductPhoto(path: path, size: 160),
        null when alone => PhoneModel(
          height: 164,
          finish:
              PhoneFinish.fromName(unit.variant.variantName) ??
              PhoneFinish.black,
        ),
        null => PhoneArt.named(unit.variant.variantName, height: 156),
      },
    ),
  );
}

class _Dots extends StatelessWidget {
  const new({required this.count, required this.selected});

  final int count;
  final int selected;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisAlignment: MainAxisAlignment.center,
    spacing: OrdoSpacing.sm - 2,
    children: [
      for (var i = 0; i < count; i++)
        AnimatedContainer(
          duration: OrdoMotion.of(context, OrdoMotion.fast),
          curve: OrdoMotion.curve,
          width: i == selected ? 18 : 6,
          height: 6,
          decoration: BoxDecoration(
            color: i == selected ? OrdoColors.accent : OrdoColors.offline,
            borderRadius: OrdoRadii.pillAll,
          ),
        ),
    ],
  );
}

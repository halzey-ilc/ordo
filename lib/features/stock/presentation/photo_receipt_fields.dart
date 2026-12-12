import 'dart:async';
import 'dart:io';
import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/features/stock/presentation/photo_receipt_view_model.dart';
import 'package:ordo/features/stock/presentation/stock_view_model.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';

/// Снимок коробки, прочитанное обведено: видно, откуда взялись поля.
class PhotoWithMarks extends StatefulWidget {
  const new({required this.path, required this.marks, super.key});

  final String path;
  final List<Rect> marks;

  @override
  State<PhotoWithMarks> createState() => _PhotoWithMarksState();
}

class _PhotoWithMarksState extends State<PhotoWithMarks> {
  // Снимок больше экрана в разы: в память берём меньший.
  late final ImageProvider _image = ResizeImage(
    FileImage(File(widget.path)),
    width: 1080,
  );
  ImageStream? _stream;
  late final _listener = ImageStreamListener((info, _) {
    final size = Size(
      info.image.width.toDouble(),
      info.image.height.toDouble(),
    );
    info.dispose();
    if (mounted) setState(() => _size = size);
  }, onError: (_, _) {});
  Size? _size;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _stream ??= _image.resolve(createLocalImageConfiguration(context))
      ..addListener(_listener);
  }

  @override
  void dispose() {
    _stream?.removeListener(_listener);
    super.dispose();
  }

  /// Наклейка стоит в середине окна, даже если снята у края кадра.
  Alignment _focus(Size box, Size image) {
    if (widget.marks.isEmpty) return Alignment.center;
    final area = widget.marks.reduce((a, b) => a.expandToInclude(b)).center;
    final scale = max(box.width / image.width, box.height / image.height);
    double axis(double share, double shown, double full) {
      final spare = full - shown;
      if (spare <= 0) return 0;
      return ((share * full - shown / 2) / spare * 2 - 1).clamp(-1, 1);
    }

    return Alignment(
      axis(area.dx, box.width, image.width * scale),
      axis(area.dy, box.height, image.height * scale),
    );
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final size = _size;
      final focus = size == null
          ? Alignment.center
          : _focus(constraints.biggest, size);
      return Stack(
        fit: StackFit.expand,
        children: [
          Image(
            image: _image,
            fit: BoxFit.cover,
            alignment: focus,
            errorBuilder: (_, _, _) => const SizedBox.shrink(),
          ),
          if (size != null && widget.marks.isNotEmpty)
            TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: 1),
              duration: OrdoMotion.of(context, OrdoMotion.slow),
              curve: OrdoMotion.curve,
              builder: (_, t, _) => CustomPaint(
                painter: _MarksPainter(widget.marks, size, focus, t),
              ),
            ),
        ],
      );
    },
  );
}

class _MarksPainter extends CustomPainter {
  const new(this.marks, this.image, this.focus, this.shown);

  final List<Rect> marks;
  final Size image;
  final Alignment focus;
  final double shown;

  @override
  void paint(Canvas canvas, Size size) {
    final scale = max(size.width / image.width, size.height / image.height);
    final full = image * scale;
    final origin = focus.inscribe(full, Offset.zero & size).topLeft;
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..color = OrdoColors.accent.withValues(alpha: shown);
    for (final m in marks) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTRB(
            m.left * full.width,
            m.top * full.height,
            m.right * full.width,
            m.bottom * full.height,
          ).shift(origin).inflate(3),
          const Radius.circular(4),
        ),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_MarksPainter old) =>
      old.shown != shown || old.image != image || old.focus != focus;
}

/// Прочитанные поля с галочками. Закупку на коробке не печатают, поэтому
/// её строка ждёт ввода и выделена.
class PhotoReceiptFields extends ConsumerWidget {
  const new({
    required this.state,
    required this.cost,
    required this.onPick,
    super.key,
  });

  final PhotoReceiptState state;
  final TextEditingController cost;
  final VoidCallback onPick;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final seesCosts = ref.watch(seesCostsProvider).value ?? false;
    final variant = state.variant;
    final ok = state.imeiState == PhotoImei.ok;
    final parts = [
      for (final p in (variant?.variantName ?? '').split(RegExp('[·,]')))
        if (p.trim().isNotEmpty) p.trim(),
    ];
    final fields = <(String, String?, VoidCallback?, bool)>[
      (l10n.photoReceiptModel, variant?.productName, onPick, variant != null),
      if (parts.length == 2) ...[
        (l10n.photoReceiptMemory, parts.first, onPick, true),
        (l10n.photoReceiptColor, parts.last, onPick, true),
      ] else if (parts.isNotEmpty)
        (l10n.photoReceiptVariant, parts.join(' · '), onPick, true),
      if (state.imeis.isEmpty)
        (l10n.unitImei, null, null, false)
      else
        for (final imei in state.imeis) (l10n.unitImei, imei.display, null, ok),
      if (variant != null)
        (l10n.photoReceiptPrice, variant.salePrice.format(), null, true),
    ];
    return ListView(
      padding: const EdgeInsets.all(OrdoSpacing.lg),
      children: [
        Text(
          l10n.photoReceiptFilled(
            fields.where((f) => f.$4).length,
            fields.length + (seesCosts ? 1 : 0),
          ),
          style: OrdoTypography.title1,
        ),
        Text(
          seesCosts ? l10n.photoReceiptCheck : l10n.photoReceiptCheckSeller,
          style: OrdoTypography.subhead.copyWith(color: OrdoColors.muted),
        ),
        const SizedBox(height: OrdoSpacing.md),
        OrdoCard(
          child: Column(
            children: [
              for (final (i, (label, value, tap, done)) in fields.indexed) ...[
                if (i > 0) const Divider(height: 1),
                _Field(
                  index: i,
                  label: label,
                  value: value ?? l10n.photoReceiptPick,
                  missing: value == null,
                  done: done,
                  onTap: tap,
                ),
              ],
              if (seesCosts) _Cost(controller: cost),
            ],
          ),
        ),
        const SizedBox(height: OrdoSpacing.md),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: OrdoSpacing.xs),
          child: Text(
            switch (state.imeiState) {
              PhotoImei.ok => l10n.photoReceiptImeiOk,
              PhotoImei.onHand => l10n.photoReceiptImeiBusy,
              PhotoImei.twice => l10n.photoReceiptImeiTwice,
              PhotoImei.missing => l10n.photoReceiptNoImei,
            },
            style: OrdoTypography.subhead.copyWith(
              color: ok ? OrdoColors.success : OrdoColors.danger,
            ),
          ),
        ),
      ],
    );
  }
}

class _Field extends StatelessWidget {
  const new({
    required this.index,
    required this.label,
    required this.value,
    required this.missing,
    required this.done,
    required this.onTap,
  });

  final int index;
  final String label;
  final String value;
  final bool missing;
  final bool done;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    child: ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 46),
      child: Row(
        children: [
          SizedBox(
            width: 112,
            child: Text(
              label,
              style: OrdoTypography.subhead.copyWith(color: OrdoColors.muted),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: OrdoTypography.head.copyWith(
                color: missing && onTap != null ? OrdoColors.primary : null,
              ),
            ),
          ),
          if (done) _Check(delay: index * 90),
        ],
      ),
    ),
  );
}

/// Галочки загораются одна за другой: взгляд проходит по всем полям.
class _Check extends StatefulWidget {
  const new({required this.delay});

  /// Миллисекунды до появления.
  final int delay;

  @override
  State<_Check> createState() => _CheckState();
}

class _CheckState extends State<_Check> {
  Timer? _timer;
  bool _shown = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (OrdoMotion.isReduced(context)) {
      _shown = true;
      return;
    }
    _timer ??= Timer(Duration(milliseconds: widget.delay), () {
      if (mounted) setState(() => _shown = true);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedScale(
    scale: _shown ? 1 : 0,
    duration: OrdoMotion.of(context, OrdoMotion.base),
    curve: OrdoMotion.curve,
    child: const DecoratedBox(
      decoration: BoxDecoration(
        color: OrdoColors.successContainer,
        shape: BoxShape.circle,
      ),
      child: SizedBox.square(
        dimension: 24,
        child: Icon(OrdoIcons.done, size: 16, color: OrdoColors.success),
      ),
    ),
  );
}

class _Cost extends StatelessWidget {
  const new({required this.controller});

  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      margin: const EdgeInsets.only(top: OrdoSpacing.sm),
      padding: const EdgeInsets.symmetric(horizontal: OrdoSpacing.md),
      decoration: BoxDecoration(
        color: OrdoColors.warningContainer,
        borderRadius: OrdoRadii.mdAll,
        border: Border.all(color: OrdoColors.accentBottom, width: 1.5),
      ),
      child: Row(
        children: [
          Text(l10n.photoReceiptCostShort, style: OrdoTypography.head),
          const SizedBox(width: OrdoSpacing.md),
          Expanded(
            child: TextField(
              controller: controller,
              textAlign: TextAlign.right,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              textAlignVertical: TextAlignVertical.center,
              style: OrdoTypography.head,
              decoration: InputDecoration(
                hintText: l10n.photoReceiptCostHint,
                hintStyle: OrdoTypography.callout.copyWith(
                  color: OrdoColors.muted,
                ),
                isCollapsed: true,
                filled: false,
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(
                  vertical: OrdoSpacing.md,
                  horizontal: OrdoSpacing.sm,
                ),
              ),
            ),
          ),
          Text(
            l10n.photoReceiptSom,
            style: OrdoTypography.callout.copyWith(color: OrdoColors.muted),
          ),
        ],
      ),
    );
  }
}

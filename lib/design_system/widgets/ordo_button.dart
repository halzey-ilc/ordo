import 'package:flutter/widgets.dart';
import 'package:ordo/design_system/tokens/colors.dart';
import 'package:ordo/design_system/tokens/gradients.dart';
import 'package:ordo/design_system/tokens/motion.dart';
import 'package:ordo/design_system/tokens/radii.dart';
import 'package:ordo/design_system/tokens/shadows.dart';
import 'package:ordo/design_system/tokens/spacing.dart';
import 'package:ordo/design_system/tokens/typography.dart';
import 'package:ordo/design_system/widgets/ordo_shine.dart';
import 'package:ordo/design_system/widgets/pressable.dart';

/// Вид кнопки.
enum OrdoButtonVariant {
  /// Главное действие экрана: шафран со свечением. Одна на экран.
  accent,

  /// Обычное тёмное действие: бирюза, белый текст. «Позвонить».
  primary,

  /// Тихое действие: светлая бирюза. «Напомнить».
  tonal,

  /// Самое тихое: белая подложка, бирюзовый текст. «Отложить».
  plain,

  /// Опасное: «Списать», «Отменить продажу».
  danger,
}

/// Размер кнопки.
enum OrdoButtonSize {
  /// 60: главные действия внизу экрана.
  regular,

  /// 48: кнопки в строке списка.
  small,
}

/// Кнопка Ordo с «пружинкой» при нажатии.
class OrdoButton extends StatelessWidget {
  const new({
    required this.label,
    required this.onPressed,
    this.variant = OrdoButtonVariant.accent,
    this.size = OrdoButtonSize.regular,
    this.icon,
    this.expand = true,
    this.loading = false,
    this.shine = false,
    super.key,
  });

  /// Второе действие рядом с главным.
  const new secondary({
    required this.label,
    required this.onPressed,
    this.icon,
    this.expand = true,
    this.size = OrdoButtonSize.regular,
    super.key,
  }) : variant = OrdoButtonVariant.plain,
       loading = false,
       shine = false;

  /// Малая кнопка в строке: «Позвонить», «Напомнить».
  const new small({
    required this.label,
    required this.onPressed,
    this.variant = OrdoButtonVariant.tonal,
    this.icon,
    this.loading = false,
    super.key,
    this.expand = false,
  }) : size = OrdoButtonSize.small,
       shine = false;

  final String label;

  /// `null` — кнопка неактивна.
  final VoidCallback? onPressed;

  final OrdoButtonVariant variant;

  final OrdoButtonSize size;

  final IconData? icon;

  /// Растянуть на всю ширину. Для кассы — да: в широкую кнопку проще попасть.
  final bool expand;

  /// Действие выполняется: вместо подписи крутится индикатор, нажать нельзя.
  final bool loading;

  /// По кнопке пробегает блик. Только там, где решается покупка: блик на
  /// каждом экране перестают замечать.
  final bool shine;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null && !loading;
    final (background, gradient, foreground) = _colors();
    final small = size == OrdoButtonSize.small;
    final height = small ? OrdoSizes.controlSmall : OrdoSizes.control;
    final style = (small ? OrdoTypography.label : OrdoTypography.head).copyWith(
      color: foreground,
    );
    final Widget content = loading
        ? SizedBox.square(
            dimension: OrdoSizes.icon,
            child: _Spinner(color: foreground),
          )
        : Row(
            mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icon != null) ...[
                Icon(icon, size: OrdoSizes.icon, color: foreground),
                const SizedBox(width: OrdoSpacing.sm),
              ],
              Flexible(
                // Сумму на кнопке нельзя обрезать: лучше чуть мельче.
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(label, style: style, maxLines: 1),
                ),
              ),
            ],
          );
    return Semantics(
      label: loading ? label : null,
      child: Pressable(
        onPressed: enabled ? onPressed : null,
        child: AnimatedOpacity(
          opacity: onPressed == null ? 0.38 : 1,
          duration: OrdoMotion.of(context, OrdoMotion.fast),
          child: OrdoShine(
            active: shine && enabled,
            child: AnimatedContainer(
              duration: OrdoMotion.of(context, OrdoMotion.fast),
              curve: OrdoMotion.curve,
              height: height,
              constraints: BoxConstraints(minWidth: height),
              padding: EdgeInsets.symmetric(
                horizontal: small ? 18 : OrdoSpacing.xl,
              ),
              decoration: BoxDecoration(
                color: background,
                gradient: gradient,
                borderRadius: OrdoRadii.pillAll,
                boxShadow: enabled ? _shadow : null,
              ),
              // Светлая кромка сверху: кнопка выглядит выпуклой.
              foregroundDecoration: _raised
                  ? const BoxDecoration(
                      gradient: OrdoGradients.buttonEdge,
                      borderRadius: OrdoRadii.pillAll,
                    )
                  : null,
              child: Center(widthFactor: expand ? null : 1, child: content),
            ),
          ),
        ),
      ),
    );
  }

  bool get _raised =>
      variant == OrdoButtonVariant.accent ||
      variant == OrdoButtonVariant.primary;

  List<BoxShadow>? get _shadow => switch (variant) {
    OrdoButtonVariant.accent => OrdoShadows.accent,
    OrdoButtonVariant.primary => OrdoShadows.primary,
    OrdoButtonVariant.plain => OrdoShadows.card,
    OrdoButtonVariant.tonal || OrdoButtonVariant.danger => null,
  };

  (Color?, Gradient?, Color) _colors() => switch (variant) {
    OrdoButtonVariant.accent => (
      null,
      OrdoGradients.accent,
      OrdoColors.graphite,
    ),
    OrdoButtonVariant.primary => (
      null,
      OrdoGradients.primary,
      OrdoColors.onGraphite,
    ),
    OrdoButtonVariant.tonal => (
      OrdoColors.primaryContainer,
      null,
      OrdoColors.primary,
    ),
    OrdoButtonVariant.plain => (OrdoColors.surface, null, OrdoColors.primary),
    OrdoButtonVariant.danger => (
      OrdoColors.dangerContainer,
      null,
      OrdoColors.danger,
    ),
  };
}

/// Индикатор «Проводим»: четверть кольца крутится по кругу.
class _Spinner extends StatefulWidget {
  const new({required this.color});

  final Color color;

  @override
  State<_Spinner> createState() => _SpinnerState();
}

class _SpinnerState extends State<_Spinner>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  )..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RotationTransition(
    turns: _controller,
    child: CustomPaint(painter: _SpinnerPainter(widget.color)),
  );
}

class _SpinnerPainter extends CustomPainter {
  new(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    canvas
      ..drawArc(
        rect.deflate(1.5),
        0,
        6.283,
        false,
        paint..color = color.withValues(alpha: 0.25),
      )
      ..drawArc(rect.deflate(1.5), -1.571, 1.571, false, paint..color = color);
  }

  @override
  bool shouldRepaint(_SpinnerPainter oldDelegate) => oldDelegate.color != color;
}

import 'package:flutter/widgets.dart';
import 'package:ordo/design_system/tokens/colors.dart';
import 'package:ordo/design_system/tokens/gradients.dart';
import 'package:ordo/design_system/tokens/radii.dart';
import 'package:ordo/design_system/tokens/spacing.dart';
import 'package:ordo/design_system/tokens/typography.dart';
import 'package:ordo/design_system/widgets/pressable.dart';

/// Подпись над группой: «ТРЕБУЕТ РЕШЕНИЯ · 2». Пишется заглавными сама.
class OrdoSectionHeader extends StatelessWidget {
  const new(this.text, {this.trailing, super.key});

  final String text;

  /// Ссылка справа: «Журнал», «Все строки».
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(
      OrdoSpacing.xxl,
      OrdoSpacing.xlg,
      OrdoSpacing.xxl,
      OrdoSpacing.sm,
    ),
    child: Row(
      children: [
        Expanded(
          child: Semantics(
            header: true,
            child: Text(
              text.toUpperCase(),
              style: OrdoTypography.caption.copyWith(
                color: OrdoColors.muted,
                letterSpacing: 0.2,
              ),
            ),
          ),
        ),
        ?trailing,
      ],
    ),
  );
}

/// Группа строк на белой подложке, как в настройках iOS. Разделители
/// начинаются от текста, а не от края.
class OrdoGroup extends StatelessWidget {
  const new({required this.children, this.margin, super.key});

  final List<Widget> children;

  /// По умолчанию — по 16 слева и справа.
  final EdgeInsetsGeometry? margin;

  /// Разделитель начинается там же, где текст следующей строки.
  static double _textStart(Widget row) => row is OrdoRow && row.leading != null
      ? OrdoSpacing.lg + OrdoSizes.leading + OrdoSpacing.md
      : OrdoSpacing.lg;

  @override
  Widget build(BuildContext context) {
    final rows = <Widget>[];
    for (var i = 0; i < children.length; i++) {
      rows.add(children[i]);
      if (i < children.length - 1) {
        rows.add(
          Container(
            height: 0.5,
            margin: EdgeInsets.only(left: _textStart(children[i + 1])),
            color: OrdoColors.border,
          ),
        );
      }
    }
    return Container(
      margin:
          margin ?? const EdgeInsets.symmetric(horizontal: OrdoSpacing.screen),
      decoration: const BoxDecoration(
        color: OrdoColors.surface,
        borderRadius: OrdoRadii.lgAll,
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(mainAxisSize: MainAxisSize.min, children: rows),
    );
  }
}

/// Строка длинной группы внутри ленивого списка: выглядит как часть
/// [OrdoGroup], но строится только видимая. Десятки строк — [OrdoGroup],
/// сотни и тысячи — `ListView.builder` с этой обёрткой.
class OrdoGroupItem extends StatelessWidget {
  const new({
    required this.index,
    required this.count,
    required this.child,
    super.key,
  });

  final int index;
  final int count;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    const radius = Radius.circular(OrdoRadii.lg);
    final last = index == count - 1;
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: OrdoSpacing.screen),
      decoration: BoxDecoration(
        color: OrdoColors.surface,
        borderRadius: BorderRadius.vertical(
          top: index == 0 ? radius : Radius.zero,
          bottom: last ? radius : Radius.zero,
        ),
      ),
      child: last
          ? child
          : Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                child,
                Container(
                  height: 0.5,
                  margin: const EdgeInsets.only(left: OrdoSpacing.lg),
                  color: OrdoColors.border,
                ),
              ],
            ),
    );
  }
}

/// Строка группы: значок, две строки текста, значение или кнопка справа.
class OrdoRow extends StatelessWidget {
  const new({
    required this.title,
    this.subtitle,
    this.leading,
    this.trailing,
    this.below,
    this.onTap,
    this.chevron,
    this.emphasized = false,
    super.key,
  });

  final String title;
  final String? subtitle;

  /// Значок [OrdoIconTile] или аватар [OrdoAvatar].
  final Widget? leading;

  /// Сумма, бейдж или малая кнопка.
  final Widget? trailing;

  /// Кнопки решения под текстом, во всю ширину: «Позвонить», «Всё в порядке».
  final Widget? below;

  final VoidCallback? onTap;

  /// Стрелка «дальше». По умолчанию есть, если строка нажимается и справа
  /// ничего нет.
  final bool? chevron;

  /// Заголовок жирнее: строка-тревога.
  final bool emphasized;

  @override
  Widget build(BuildContext context) {
    final showChevron = chevron ?? (onTap != null && trailing == null);
    final text = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          title,
          style: emphasized ? OrdoTypography.head : OrdoTypography.callout,
        ),
        if (subtitle != null)
          Text(
            subtitle!,
            style: OrdoTypography.footnote.copyWith(color: OrdoColors.muted),
          ),
      ],
    );
    final row = Padding(
      padding: const EdgeInsets.fromLTRB(
        OrdoSpacing.lg,
        OrdoSpacing.sm,
        OrdoSpacing.lg,
        OrdoSpacing.sm,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ConstrainedBox(
            constraints: const BoxConstraints(
              minHeight: OrdoSizes.row - OrdoSpacing.lg,
            ),
            child: Row(
              crossAxisAlignment: below == null
                  ? CrossAxisAlignment.center
                  : CrossAxisAlignment.start,
              children: [
                if (leading != null) ...[
                  // Узкий значок не сдвигает текст влево относительно соседей.
                  ConstrainedBox(
                    constraints: const BoxConstraints(
                      minWidth: OrdoSizes.leading,
                    ),
                    child: Center(widthFactor: 1, child: leading),
                  ),
                  const SizedBox(width: OrdoSpacing.md),
                ],
                Expanded(child: text),
                if (trailing != null) ...[
                  const SizedBox(width: OrdoSpacing.md),
                  trailing!,
                ],
                if (showChevron) ...[
                  const SizedBox(width: OrdoSpacing.sm),
                  const _Chevron(),
                ],
              ],
            ),
          ),
          if (below != null)
            Padding(
              padding: EdgeInsets.only(
                top: OrdoSpacing.sm,
                bottom: OrdoSpacing.xs,
                left: leading == null ? 0 : OrdoSizes.leading + OrdoSpacing.md,
              ),
              child: below,
            ),
        ],
      ),
    );
    if (onTap == null) return row;
    return Pressable(onPressed: onTap, child: row);
  }
}

class _Chevron extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) => const SizedBox(
    width: 9,
    height: 16,
    child: CustomPaint(painter: _ChevronPainter()),
  );
}

class _ChevronPainter extends CustomPainter {
  const new();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = OrdoColors.chevron
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(
      Path()
        ..moveTo(1, 1)
        ..lineTo(size.width - 1, size.height / 2)
        ..lineTo(1, size.height - 1),
      paint,
    );
  }

  @override
  bool shouldRepaint(_ChevronPainter oldDelegate) => false;
}

/// Цветной квадрат со значком в начале строки: 40 × 40, сверху чуть светлее.
class OrdoIconTile extends StatelessWidget {
  const new(
    this.icon, {
    this.color = OrdoColors.primary,
    this.iconColor = OrdoColors.onGraphite,
    super.key,
  });

  final IconData icon;
  final Color color;
  final Color iconColor;

  @override
  Widget build(BuildContext context) => Container(
    width: OrdoSizes.leading,
    height: OrdoSizes.leading,
    decoration: BoxDecoration(
      gradient: OrdoGradients.avatar(color),
      borderRadius: const BorderRadius.all(Radius.circular(12)),
    ),
    child: Icon(icon, size: 22, color: iconColor),
  );
}

/// Круглый аватар с инициалами: «ЭА».
class OrdoAvatar extends StatelessWidget {
  const new(
    this.name, {
    this.size = 40,
    this.accent = false,
    this.colorful = false,
    this.self = false,
    this.image,
    super.key,
  });

  /// Фото человека; пока его нет — инициалы.
  final ImageProvider? image;

  /// Вошедший человек: бирюзовый.
  final bool self;

  /// Полное имя: берутся первые буквы двух слов.
  final String name;

  final double size;

  /// Свой цвет у каждого имени: в длинном списке человека узнают по цвету.
  final bool colorful;

  /// Шафрановый — для себя, например продавец на смене в кассе.
  final bool accent;

  /// Своя свёртка, а не hashCode: цвет не меняется между запусками.
  static Color colorOf(String name) =>
      OrdoColors.avatars[name.codeUnits.fold(
            7,
            (a, b) => (a * 31 + b) & 0xFFFFFF,
          ) %
          OrdoColors.avatars.length];

  static String initials(String name) {
    final parts = name
        .trim()
        .split(RegExp(r'[\s()«»"]+'))
        .where((p) => p.isNotEmpty)
        .take(2);
    final letters = parts.map((p) => p.characters.first.toUpperCase()).join();
    return letters.isEmpty ? '?' : letters;
  }

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      gradient: colorful && !accent
          ? OrdoGradients.avatar(colorOf(name))
          : null,
      color: accent
          ? OrdoColors.accent
          : colorful
          ? null
          : self
          ? OrdoColors.primary
          : OrdoColors.primaryContainer,
      image: image == null
          ? null
          : DecorationImage(image: image!, fit: BoxFit.cover),
      shape: BoxShape.circle,
    ),
    child: ExcludeSemantics(
      child: Text(
        image == null ? initials(name) : '',
        style: OrdoTypography.label.copyWith(
          color: accent
              ? OrdoColors.graphite
              : colorful || self
              ? OrdoColors.onGraphite
              : OrdoColors.primary,
          fontSize: size * 0.375,
        ),
      ),
    ),
  );
}

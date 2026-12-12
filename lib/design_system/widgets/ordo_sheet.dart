import 'package:material_ui/material_ui.dart';
import 'package:ordo/design_system/tokens/colors.dart';
import 'package:ordo/design_system/tokens/radii.dart';
import 'package:ordo/design_system/tokens/spacing.dart';

/// Шторка Ordo. Ручка своя: системная занимает 48 px и оставляет над
/// заголовком пустую полосу.
Future<T?> showOrdoSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  Color? backgroundColor,
  ShapeBorder? shape,
  Clip? clipBehavior,
  bool isScrollControlled = false,
  bool useSafeArea = false,
  bool useRootNavigator = false,
}) => showModalBottomSheet<T>(
  context: context,
  backgroundColor: backgroundColor,
  shape: shape,
  clipBehavior: clipBehavior,
  isScrollControlled: isScrollControlled,
  useSafeArea: useSafeArea,
  useRootNavigator: useRootNavigator,
  showDragHandle: false,
  builder: (context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      const _Handle(),
      Flexible(child: Builder(builder: builder)),
    ],
  ),
);

class _Handle extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) => const ExcludeSemantics(
    child: Padding(
      padding: EdgeInsets.only(top: OrdoSpacing.sm, bottom: OrdoSpacing.md),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: OrdoColors.chevron,
          borderRadius: OrdoRadii.pillAll,
        ),
        child: SizedBox(width: 36, height: 5),
      ),
    ),
  );
}

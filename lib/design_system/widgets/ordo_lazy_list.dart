import 'package:material_ui/material_ui.dart';

/// Список с шапкой, где строки строятся лениво: на экране сотни товаров
/// или чеков, а в памяти и в кадре — только видимые. Шапка (итоги,
/// фильтры) строится сразу, она короткая.
class OrdoLazyList extends StatelessWidget {
  const new({
    required this.itemCount,
    required this.itemBuilder,
    this.header = const [],
    this.footer = const [],
    this.padding = EdgeInsets.zero,
    super.key,
  });

  final List<Widget> header;
  final int itemCount;
  final IndexedWidgetBuilder itemBuilder;
  final List<Widget> footer;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) => CustomScrollView(
    slivers: [
      SliverPadding(
        padding: padding,
        sliver: SliverMainAxisGroup(
          slivers: [
            if (header.isNotEmpty) SliverList.list(children: header),
            SliverList.builder(itemCount: itemCount, itemBuilder: itemBuilder),
            if (footer.isNotEmpty) SliverList.list(children: footer),
          ],
        ),
      ),
    ],
  );
}

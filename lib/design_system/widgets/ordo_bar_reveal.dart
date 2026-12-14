import 'dart:async';

import 'package:flutter/widgets.dart';

/// Прячет панель вкладок, пока листают вниз, и возвращает её при движении
/// вверх, касании или остановке. Место отдаётся содержимому, а главная
/// кнопка остаётся на виду.
class OrdoBarReveal extends StatefulWidget {
  const new({required this.builder, required this.child, super.key});

  /// Список под панелью.
  final Widget child;

  /// Экран вокруг списка: сюда приходит `true`, когда панель свёрнута.
  final Widget Function(
    BuildContext context,
    ValueNotifier<bool> collapsed,
    Widget body,
  )
  builder;

  @override
  State<OrdoBarReveal> createState() => _OrdoBarRevealState();
}

class _OrdoBarRevealState extends State<OrdoBarReveal> {
  /// Короткое дрожание пальца панель не трогает.
  static const double _slop = 24;
  static const _rest = Duration(milliseconds: 1400);

  final ValueNotifier<bool> _collapsed = ValueNotifier(false);
  Timer? _back;
  double _travel = 0;

  @override
  void dispose() {
    _back?.cancel();
    _collapsed.dispose();
    super.dispose();
  }

  bool get _locked =>
      // Экранному диктору и без анимаций панель нужна всегда.
      MediaQuery.accessibleNavigationOf(context) ||
      (MediaQuery.maybeDisableAnimationsOf(context) ?? false);

  void _show() {
    _back?.cancel();
    _travel = 0;
    _collapsed.value = false;
  }

  bool _onScroll(ScrollNotification n) {
    if (n.metrics.axis != Axis.vertical || _locked) return false;
    if (n is ScrollUpdateNotification) {
      final delta = n.scrollDelta ?? 0;
      if (delta.sign != _travel.sign) _travel = 0;
      _travel += delta;
      final atEdge =
          n.metrics.pixels <= 0 ||
          n.metrics.pixels >= n.metrics.maxScrollExtent;
      if (atEdge || _travel < -_slop) {
        _show();
      } else if (_travel > _slop) {
        _back?.cancel();
        _collapsed.value = true;
      }
    } else if (n is ScrollEndNotification && _collapsed.value) {
      _back?.cancel();
      _back = Timer(_rest, _show);
    }
    return false;
  }

  @override
  Widget build(BuildContext context) => widget.builder(
    context,
    _collapsed,
    NotificationListener<ScrollNotification>(
      onNotification: _onScroll,
      child: widget.child,
    ),
  );
}

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordo/features/onboarding/onboarding.dart';

/// Открывает поверх вкладок то, что владелец выбрал в конце регистрации:
/// кассу или приход. Без выбора ничего не делает.
class ShopStartLauncher extends ConsumerStatefulWidget {
  const new({
    required this.cashierPath,
    required this.receiptPath,
    required this.child,
    super.key,
  });

  final String cashierPath;
  final String receiptPath;
  final Widget child;

  @override
  ConsumerState<ShopStartLauncher> createState() => _ShopStartLauncherState();
}

class _ShopStartLauncherState extends ConsumerState<ShopStartLauncher> {
  @override
  void initState() {
    super.initState();
    // После первого кадра: маршрутизатор уже показал вкладки, касса
    // открывается над ними, и «назад» вернёт на «Сегодня».
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final start = ref.read(shopStartRequestProvider.notifier).take();
      final path = switch (start) {
        null => null,
        ShopStart.cashier => widget.cashierPath,
        ShopStart.receipt => widget.receiptPath,
      };
      if (path != null) context.push(path).ignore();
    });
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

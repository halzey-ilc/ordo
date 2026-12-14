import 'package:meta/meta.dart';
import 'package:ordo/core/money/money.dart';

/// Новая цена варианта рядом с прежней: человек видит обе до записи.
@immutable
final class PriceEdit {
  const new({
    required this.variantId,
    required this.title,
    required this.from,
    required this.to,
  });

  final String variantId;
  final String title;
  final Money from;
  final Money to;
}

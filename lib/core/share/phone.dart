import 'package:url_launcher/url_launcher.dart';

/// Открывает набор номера: звонит сам человек. `false` — открыть не удалось.
Future<bool> openDialer(String phone) => launchUrl(
  Uri(scheme: 'tel', path: phone.replaceAll(RegExp('[^0-9+]'), '')),
);

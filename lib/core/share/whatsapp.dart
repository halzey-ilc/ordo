import 'package:url_launcher/url_launcher.dart';

String _international(String phone) {
  final digits = phone.replaceAll(RegExp(r'\D'), '');
  if (digits.startsWith('0')) return '996${digits.substring(1)}';
  return digits.length == 9 ? '996$digits' : digits;
}

/// Открывает Telegram с человеком по номеру [phone], если он разрешил
/// находить себя по номеру.
Future<bool> openTelegramPhone(String phone) => launchUrl(
  Uri.parse('https://t.me/+${_international(phone)}'),
  mode: LaunchMode.externalApplication,
);

/// Открывает звонилку с набранным номером; звонит человек сам.
Future<bool> callPhone(String phone) =>
    launchUrl(Uri(scheme: 'tel', path: '+${_international(phone)}'));

/// Открывает WhatsApp с готовым текстом для номера [phone]. Номер без кода
/// страны считается киргизским. `false` — открыть не удалось.
Future<bool> openWhatsApp(String phone, String text) async {
  final uri = Uri.https('wa.me', '/${_international(phone)}', {'text': text});
  return await launchUrl(uri, mode: LaunchMode.externalApplication);
}

/// Готовый текст в WhatsApp без номера: получателя человек выбирает сам.
Future<bool> openWhatsAppText(String text) => launchUrl(
  Uri.https('wa.me', '/', {'text': text}),
  mode: LaunchMode.externalApplication,
);

/// Готовый текст в Telegram: получателя человек выбирает сам.
Future<bool> openTelegramText(String text) => launchUrl(
  // Telegram не понимает «+» вместо пробела, поэтому кодируем сами.
  Uri.parse('tg://msg?text=${Uri.encodeComponent(text)}'),
  mode: LaunchMode.externalApplication,
);

/// Открывает ссылку из переписки в браузере. Только http и https: чужое
/// сообщение не должно запускать другие программы.
Future<bool> openLink(String link) {
  final uri = Uri.tryParse(link.startsWith('http') ? link : 'https://$link');
  return uri == null
      ? Future.syncValue(false)
      : launchUrl(uri, mode: LaunchMode.externalApplication);
}

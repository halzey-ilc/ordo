import 'package:url_launcher/url_launcher.dart';

/// Открывает WhatsApp с готовым текстом для номера [phone]. Номер без кода
/// страны считается киргизским. `false` — открыть не удалось.
Future<bool> openWhatsApp(String phone, String text) async {
  var digits = phone.replaceAll(RegExp(r'\D'), '');
  if (digits.startsWith('0')) digits = '996${digits.substring(1)}';
  if (digits.length == 9) digits = '996$digits';
  final uri = Uri.https('wa.me', '/$digits', {'text': text});
  return await launchUrl(uri, mode: LaunchMode.externalApplication);
}

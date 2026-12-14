import 'package:ordo/features/profile/domain/profile.dart';

/// Похожие на имя ники: какие из них свободны, скажет сервер.
///
/// Первыми идут самые простые. [typed] — что человек уже набрал: занятый
/// «azamat» дополняем, а не предлагаем другой.
List<String> nicknameIdeas({String name = '', String typed = ''}) {
  final words = [
    for (final w in _latin(name).split(RegExp('[^a-z0-9]+')))
      if (w.startsWith(RegExp('[a-z]'))) w,
  ];
  final first = words.firstOrNull ?? '';
  final base = Nickname.clean(typed).replaceAll(RegExp(r'_+$'), '');
  final root = base.isNotEmpty ? base : first;
  if (root.isEmpty) return const [];
  // Пишут и «Имя Фамилия», и «Фамилия Имя»: берём то слово, которого в нике
  // ещё нет.
  final second = words.where((w) => !root.contains(w)).firstOrNull ?? '';
  return {
    if (base.isEmpty) first,
    if (second.isNotEmpty) ...[
      '${root}_$second',
      '$root${second[0]}',
      if (first == root) '${root[0]}_$second',
    ],
    '${root}_kg',
    // 312 — код Бишкека: узнаваемее случайных цифр.
    '${root}312',
    '${root}_shop',
    'the_$root',
    '${root}_tsum',
    '${root}01',
    '${root}7',
  }.where((n) => n != base && Nickname.isValid(n)).take(_most).toList();
}

/// Сколько вариантов сервер проверяет за раз, минус сам набранный ник.
const _most = 11;

/// Русские и кыргызские буквы латиницей, как их пишут в Telegram.
String _latin(String text) =>
    text.toLowerCase().split('').map((c) => _letters[c] ?? c).join();

const _letters = {
  'а': 'a', 'б': 'b', 'в': 'v', 'г': 'g', 'д': 'd', 'е': 'e', 'ё': 'e', //
  'ж': 'j', 'з': 'z', 'и': 'i', 'й': 'i', 'к': 'k', 'л': 'l', 'м': 'm',
  'н': 'n', 'ң': 'n', 'о': 'o', 'ө': 'o', 'п': 'p', 'р': 'r', 'с': 's',
  'т': 't', 'у': 'u', 'ү': 'u', 'ф': 'f', 'х': 'h', 'ц': 'ts', 'ч': 'ch',
  'ш': 'sh', 'щ': 'sh', 'ъ': '', 'ы': 'y', 'ь': '', 'э': 'e', 'ю': 'iu',
  'я': 'ia',
};

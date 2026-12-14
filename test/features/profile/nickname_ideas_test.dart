import 'package:flutter_test/flutter_test.dart';
import 'package:ordo/features/profile/domain/nickname_ideas.dart';
import 'package:ordo/features/profile/domain/profile.dart';

void main() {
  test('из имени: латиницей, сначала самые простые', () {
    final ideas = nicknameIdeas(name: 'Азамат Осмонов');
    expect(ideas.take(4), ['azamat', 'azamat_osmonov', 'azamato', 'a_osmonov']);
  });

  test('занятый ник дополняем, а не заменяем, и сам его не предлагаем', () {
    final ideas = nicknameIdeas(name: 'Айгуль', typed: '@Smart_');
    expect(ideas, isNot(contains('smart')));
    expect(ideas, everyElement(contains('smart')));
  });

  test('сначала фамилия: второе слово берётся из имени', () {
    expect(
      nicknameIdeas(name: 'Осмонов Азамат', typed: 'azamat').first,
      'azamat_osmonov',
    );
  });

  test('кыргызские буквы и короткие имена дают годные ники', () {
    for (final name in ['Үмүт Өмүрзаков', 'Ян', 'Жаңыл', 'Щ']) {
      final ideas = nicknameIdeas(name: name);
      expect(ideas, everyElement(predicate(Nickname.isValid)), reason: name);
      expect(ideas, isNotEmpty, reason: name);
    }
  });

  test('нечего предложить — пусто; больше одиннадцати не бывает', () {
    expect(nicknameIdeas(), isEmpty);
    expect(nicknameIdeas(name: '123 !'), isEmpty);
    expect(nicknameIdeas(name: 'Азамат Осмонов').length, lessThanOrEqualTo(11));
  });
}

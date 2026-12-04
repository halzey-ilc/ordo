// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class AppLocalizationsRu extends AppLocalizations {
  AppLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get appTitle => 'Ordo';

  @override
  String get placeholderMessage =>
      'Фундамент готов. Экраны появятся на следующих шагах.';

  @override
  String placeholderEnvironment(String environment) {
    return 'Окружение: $environment';
  }

  @override
  String get imeiErrorEmpty => 'Введите IMEI';

  @override
  String get imeiErrorNotDigits => 'В IMEI только цифры';

  @override
  String imeiErrorLength(int count) {
    return 'Нужно 15 цифр, сейчас $count';
  }

  @override
  String get imeiErrorCheckDigit => 'Номер с ошибкой: проверьте цифры';

  @override
  String get devShowcaseOpen => 'Витрина компонентов';

  @override
  String get devShowcaseTitle => 'Компоненты';

  @override
  String get devShowcaseBrand => 'Знак';

  @override
  String get devShowcaseReplay => 'Повторить анимацию';

  @override
  String get devShowcaseButtons => 'Кнопки';

  @override
  String get devShowcaseSell => 'Продать';

  @override
  String get devShowcaseHold => 'Отложить чек';

  @override
  String get devShowcaseReceive => 'Принять приход';

  @override
  String get devShowcaseDisabled => 'Недоступно';

  @override
  String get devShowcaseCards => 'Карточки';

  @override
  String get devShowcaseToday => 'Сегодня';

  @override
  String devShowcaseReceipts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count чека',
      many: '$count чеков',
      few: '$count чека',
      one: '$count чек',
    );
    return '$_temp0';
  }

  @override
  String get devShowcaseProduct => 'iPhone 15, 128 ГБ';

  @override
  String get devShowcaseProductDetails => 'Чёрный · новый · 3 шт.';

  @override
  String get devShowcaseChips => 'Фильтры';

  @override
  String get devShowcaseChipAll => 'Все';

  @override
  String get devShowcaseChipNew => 'Новые';

  @override
  String get devShowcaseChipUsed => 'Б/у';

  @override
  String get devShowcaseSegmented => 'Переключатель';

  @override
  String get devShowcaseDay => 'День';

  @override
  String get devShowcaseWeek => 'Неделя';

  @override
  String get devShowcaseMonth => 'Месяц';

  @override
  String get devShowcaseInput => 'Поле ввода';

  @override
  String get devShowcaseImeiLabel => 'IMEI';

  @override
  String get devShowcaseImeiHint => '15 цифр';

  @override
  String devShowcaseImeiOk(String masked) {
    return 'IMEI верный: $masked';
  }

  @override
  String get devShowcaseAmount => 'Сумма';

  @override
  String get devShowcaseAddItem => 'Добавить товар';

  @override
  String get devShowcaseColors => 'Цвета';
}

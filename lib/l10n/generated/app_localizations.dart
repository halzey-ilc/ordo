import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ru.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[Locale('ru')];

  /// Название приложения в заголовке окна и списке задач
  ///
  /// In ru, this message translates to:
  /// **'Ordo'**
  String get appTitle;

  /// Текст временного стартового экрана Фазы 0
  ///
  /// In ru, this message translates to:
  /// **'Фундамент готов. Экраны появятся на следующих шагах.'**
  String get placeholderMessage;

  /// Подпись с названием окружения сборки (dev или prod)
  ///
  /// In ru, this message translates to:
  /// **'Окружение: {environment}'**
  String placeholderEnvironment(String environment);

  /// Ошибка: поле IMEI пустое
  ///
  /// In ru, this message translates to:
  /// **'Введите IMEI'**
  String get imeiErrorEmpty;

  /// Ошибка: в IMEI есть буквы или символы
  ///
  /// In ru, this message translates to:
  /// **'В IMEI только цифры'**
  String get imeiErrorNotDigits;

  /// Ошибка: в IMEI не 15 цифр
  ///
  /// In ru, this message translates to:
  /// **'Нужно 15 цифр, сейчас {count}'**
  String imeiErrorLength(int count);

  /// Ошибка: контрольная цифра IMEI не сходится (опечатка или ошибка распознавания)
  ///
  /// In ru, this message translates to:
  /// **'Номер с ошибкой: проверьте цифры'**
  String get imeiErrorCheckDigit;

  /// Кнопка перехода на экран-витрину (только dev-сборка)
  ///
  /// In ru, this message translates to:
  /// **'Витрина компонентов'**
  String get devShowcaseOpen;

  /// Заголовок экрана-витрины компонентов (только dev-сборка)
  ///
  /// In ru, this message translates to:
  /// **'Компоненты'**
  String get devShowcaseTitle;

  /// Раздел витрины: знак Ordo
  ///
  /// In ru, this message translates to:
  /// **'Знак'**
  String get devShowcaseBrand;

  /// Кнопка витрины: проиграть появление знака заново
  ///
  /// In ru, this message translates to:
  /// **'Повторить анимацию'**
  String get devShowcaseReplay;

  /// Раздел витрины: кнопки
  ///
  /// In ru, this message translates to:
  /// **'Кнопки'**
  String get devShowcaseButtons;

  /// Пример основной кнопки
  ///
  /// In ru, this message translates to:
  /// **'Продать'**
  String get devShowcaseSell;

  /// Пример второстепенной кнопки
  ///
  /// In ru, this message translates to:
  /// **'Отложить чек'**
  String get devShowcaseHold;

  /// Пример тёмной кнопки
  ///
  /// In ru, this message translates to:
  /// **'Принять приход'**
  String get devShowcaseReceive;

  /// Пример неактивной кнопки
  ///
  /// In ru, this message translates to:
  /// **'Недоступно'**
  String get devShowcaseDisabled;

  /// Раздел витрины: карточки
  ///
  /// In ru, this message translates to:
  /// **'Карточки'**
  String get devShowcaseCards;

  /// Подпись тёмной карточки-сводки
  ///
  /// In ru, this message translates to:
  /// **'Сегодня'**
  String get devShowcaseToday;

  /// Количество чеков на карточке-сводке
  ///
  /// In ru, this message translates to:
  /// **'{count, plural, one{{count} чек} few{{count} чека} many{{count} чеков} other{{count} чека}}'**
  String devShowcaseReceipts(int count);

  /// Пример названия товара на карточке
  ///
  /// In ru, this message translates to:
  /// **'iPhone 15, 128 ГБ'**
  String get devShowcaseProduct;

  /// Пример подробностей товара на карточке
  ///
  /// In ru, this message translates to:
  /// **'Чёрный · новый · 3 шт.'**
  String get devShowcaseProductDetails;

  /// Раздел витрины: чипы-фильтры
  ///
  /// In ru, this message translates to:
  /// **'Фильтры'**
  String get devShowcaseChips;

  /// Пример чипа
  ///
  /// In ru, this message translates to:
  /// **'Все'**
  String get devShowcaseChipAll;

  /// Пример чипа
  ///
  /// In ru, this message translates to:
  /// **'Новые'**
  String get devShowcaseChipNew;

  /// Пример чипа
  ///
  /// In ru, this message translates to:
  /// **'Б/у'**
  String get devShowcaseChipUsed;

  /// Раздел витрины: сегментированный переключатель
  ///
  /// In ru, this message translates to:
  /// **'Переключатель'**
  String get devShowcaseSegmented;

  /// Пример сегмента
  ///
  /// In ru, this message translates to:
  /// **'День'**
  String get devShowcaseDay;

  /// Пример сегмента
  ///
  /// In ru, this message translates to:
  /// **'Неделя'**
  String get devShowcaseWeek;

  /// Пример сегмента
  ///
  /// In ru, this message translates to:
  /// **'Месяц'**
  String get devShowcaseMonth;

  /// Раздел витрины: поле ввода
  ///
  /// In ru, this message translates to:
  /// **'Поле ввода'**
  String get devShowcaseInput;

  /// Подпись поля IMEI
  ///
  /// In ru, this message translates to:
  /// **'IMEI'**
  String get devShowcaseImeiLabel;

  /// Подсказка в пустом поле IMEI
  ///
  /// In ru, this message translates to:
  /// **'15 цифр'**
  String get devShowcaseImeiHint;

  /// Подтверждение верного IMEI с маскированным номером
  ///
  /// In ru, this message translates to:
  /// **'IMEI верный: {masked}'**
  String devShowcaseImeiOk(String masked);

  /// Раздел витрины: сумма с досчётом
  ///
  /// In ru, this message translates to:
  /// **'Сумма'**
  String get devShowcaseAmount;

  /// Кнопка витрины: увеличить сумму
  ///
  /// In ru, this message translates to:
  /// **'Добавить товар'**
  String get devShowcaseAddItem;

  /// Раздел витрины: палитра
  ///
  /// In ru, this message translates to:
  /// **'Цвета'**
  String get devShowcaseColors;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ru'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ru':
      return AppLocalizationsRu();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}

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

  /// Индикатор: связь есть, всё отправлено
  ///
  /// In ru, this message translates to:
  /// **'Данные синхронизированы'**
  String get syncStatusSynced;

  /// Индикатор: первая загрузка данных с сервера
  ///
  /// In ru, this message translates to:
  /// **'Загружаем данные'**
  String get syncStatusLoading;

  /// Индикатор: нет сети, неотправленных изменений нет
  ///
  /// In ru, this message translates to:
  /// **'Нет связи, работаем локально'**
  String get syncStatusOffline;

  /// Индикатор: нет сети, есть неотправленные изменения
  ///
  /// In ru, this message translates to:
  /// **'Нет связи. Ждут отправки: {count}'**
  String syncStatusOfflinePending(int count);

  /// Индикатор: связь есть, изменения отправляются
  ///
  /// In ru, this message translates to:
  /// **'Отправляем изменения: {count}'**
  String syncStatusSending(int count);

  /// Заголовок экрана входа
  ///
  /// In ru, this message translates to:
  /// **'Вход'**
  String get signInTitle;

  /// Подпись поля номера телефона
  ///
  /// In ru, this message translates to:
  /// **'Номер телефона'**
  String get signInPhoneLabel;

  /// Пример номера в пустом поле
  ///
  /// In ru, this message translates to:
  /// **'0555 123 456'**
  String get signInPhoneHint;

  /// Кнопка: отправить SMS с кодом
  ///
  /// In ru, this message translates to:
  /// **'Получить код'**
  String get signInRequestCode;

  /// Подсказка на шаге ввода кода
  ///
  /// In ru, this message translates to:
  /// **'Код отправлен на {phone}'**
  String signInCodeSent(String phone);

  /// Подпись поля кода
  ///
  /// In ru, this message translates to:
  /// **'Код из SMS'**
  String get signInCodeLabel;

  /// Кнопка: проверить код и войти
  ///
  /// In ru, this message translates to:
  /// **'Войти'**
  String get signInSubmit;

  /// Кнопка: вернуться к вводу номера
  ///
  /// In ru, this message translates to:
  /// **'Изменить номер'**
  String get signInChangePhone;

  /// Ошибка: номер не введён
  ///
  /// In ru, this message translates to:
  /// **'Введите номер'**
  String get signInErrorPhoneEmpty;

  /// Ошибка: введённое не похоже на номер
  ///
  /// In ru, this message translates to:
  /// **'Номер Кыргызстана: +996 и 9 цифр'**
  String get signInErrorPhoneInvalid;

  /// Ошибка: код не подошёл или устарел
  ///
  /// In ru, this message translates to:
  /// **'Неверный код'**
  String get signInErrorInvalidCode;

  /// Ошибка: пользователя с таким номером нет
  ///
  /// In ru, this message translates to:
  /// **'Этот номер не зарегистрирован'**
  String get signInErrorUnknownPhone;

  /// Ошибка: сервер недоступен
  ///
  /// In ru, this message translates to:
  /// **'Нет связи. Для входа нужен интернет'**
  String get signInErrorNetwork;

  /// Ошибка: слишком много запросов кода
  ///
  /// In ru, this message translates to:
  /// **'Слишком часто. Подождите минуту'**
  String get signInErrorRateLimited;

  /// Ошибка: непредвиденный ответ сервера
  ///
  /// In ru, this message translates to:
  /// **'Не удалось войти. Попробуйте ещё раз'**
  String get signInErrorUnexpected;

  /// Заголовок экрана каталога
  ///
  /// In ru, this message translates to:
  /// **'Каталог'**
  String get catalogTitle;

  /// Пустой каталог
  ///
  /// In ru, this message translates to:
  /// **'Товаров пока нет'**
  String get catalogEmpty;

  /// Кнопка и заголовок формы нового товара
  ///
  /// In ru, this message translates to:
  /// **'Добавить товар'**
  String get catalogAddProduct;

  /// Подпись поля названия товара
  ///
  /// In ru, this message translates to:
  /// **'Название'**
  String get catalogProductName;

  /// Пример названия в пустом поле
  ///
  /// In ru, this message translates to:
  /// **'Чехол iPhone 15'**
  String get catalogProductNameHint;

  /// Подпись поля цены продажи
  ///
  /// In ru, this message translates to:
  /// **'Цена, сом'**
  String get catalogProductPrice;

  /// Учёт количеством (аксессуары)
  ///
  /// In ru, this message translates to:
  /// **'Штучный'**
  String get catalogTrackingQuantity;

  /// Учёт каждой единицы по IMEI (телефоны)
  ///
  /// In ru, this message translates to:
  /// **'По IMEI'**
  String get catalogTrackingSerial;

  /// Кнопка сохранения нового товара
  ///
  /// In ru, this message translates to:
  /// **'Сохранить'**
  String get catalogSave;

  /// Число вариантов товара
  ///
  /// In ru, this message translates to:
  /// **'{count, plural, one{{count} вариант} few{{count} варианта} many{{count} вариантов} other{{count} варианта}}'**
  String catalogVariants(int count);

  /// Минимальная цена среди вариантов
  ///
  /// In ru, this message translates to:
  /// **'от {price}'**
  String catalogPriceFrom(String price);

  /// Ошибка: пустое название товара
  ///
  /// In ru, this message translates to:
  /// **'Введите название'**
  String get catalogErrorNameEmpty;

  /// Ошибка: слишком длинное название
  ///
  /// In ru, this message translates to:
  /// **'Не длиннее {max} символов'**
  String catalogErrorNameTooLong(int max);

  /// Ошибка: цена не число или отрицательная
  ///
  /// In ru, this message translates to:
  /// **'Цена: целое число сом'**
  String get catalogErrorPriceInvalid;

  /// Ошибка: у пользователя нет организации на устройстве
  ///
  /// In ru, this message translates to:
  /// **'Нет доступа к магазину. Дождитесь синхронизации'**
  String get catalogErrorNoOrganization;

  /// Кнопка в dev-сборке: открыть витрину
  ///
  /// In ru, this message translates to:
  /// **'Витрина компонентов'**
  String get catalogOpenShowcase;

  /// Кнопка отмены в диалогах
  ///
  /// In ru, this message translates to:
  /// **'Отмена'**
  String get commonCancel;

  /// Выход из аккаунта
  ///
  /// In ru, this message translates to:
  /// **'Выйти'**
  String get signOut;

  /// Заголовок подтверждения выхода
  ///
  /// In ru, this message translates to:
  /// **'Выйти из аккаунта?'**
  String get signOutConfirmTitle;

  /// Пояснение при выходе
  ///
  /// In ru, this message translates to:
  /// **'Данные останутся на сервере. На этом телефоне они будут удалены.'**
  String get signOutConfirmBody;

  /// Выход запрещён, пока очередь не пуста
  ///
  /// In ru, this message translates to:
  /// **'Нельзя выйти: не отправлено изменений: {count}. Подключитесь к сети.'**
  String signOutBlocked(int count);

  /// Заголовок онбординга
  ///
  /// In ru, this message translates to:
  /// **'Ваш магазин'**
  String get onboardingTitle;

  /// Подзаголовок онбординга
  ///
  /// In ru, this message translates to:
  /// **'Пара полей, и можно работать'**
  String get onboardingSubtitle;

  /// Поле имени владельца
  ///
  /// In ru, this message translates to:
  /// **'Ваше имя'**
  String get onboardingOwnerName;

  /// Поле названия магазина
  ///
  /// In ru, this message translates to:
  /// **'Название магазина'**
  String get onboardingShopName;

  /// Пример названия магазина
  ///
  /// In ru, this message translates to:
  /// **'Мобильный мир'**
  String get onboardingShopNameHint;

  /// Подпись выбора ниши
  ///
  /// In ru, this message translates to:
  /// **'Чем торгуете'**
  String get onboardingNiche;

  /// Недоступная пока ниша
  ///
  /// In ru, this message translates to:
  /// **'{niche} — скоро'**
  String onboardingNicheSoon(String niche);

  /// Ниша: техника
  ///
  /// In ru, this message translates to:
  /// **'Техника и аксессуары'**
  String get nicheElectronics;

  /// Ниша: одежда
  ///
  /// In ru, this message translates to:
  /// **'Одежда'**
  String get nicheClothing;

  /// Ниша: рынок
  ///
  /// In ru, this message translates to:
  /// **'Рынок'**
  String get nicheMarket;

  /// Ниша: продукты
  ///
  /// In ru, this message translates to:
  /// **'Продукты'**
  String get nicheGrocery;

  /// Поле названия точки
  ///
  /// In ru, this message translates to:
  /// **'Первая точка'**
  String get onboardingLocationName;

  /// Пример точки
  ///
  /// In ru, this message translates to:
  /// **'ЦУМ, 2 этаж, место 45'**
  String get onboardingLocationNameHint;

  /// Поле адреса точки
  ///
  /// In ru, this message translates to:
  /// **'Адрес (необязательно)'**
  String get onboardingLocationAddress;

  /// Кнопка создания магазина
  ///
  /// In ru, this message translates to:
  /// **'Создать магазин'**
  String get onboardingCreate;

  /// Кнопка во время создания
  ///
  /// In ru, this message translates to:
  /// **'Создаём магазин'**
  String get onboardingCreating;

  /// Ошибка: нет названия магазина
  ///
  /// In ru, this message translates to:
  /// **'Введите название магазина'**
  String get onboardingErrorShopName;

  /// Ошибка: нет точки
  ///
  /// In ru, this message translates to:
  /// **'Введите название точки'**
  String get onboardingErrorLocationName;

  /// Ошибка: длинное название
  ///
  /// In ru, this message translates to:
  /// **'Название не длиннее 200 символов'**
  String get onboardingErrorTooLong;

  /// Ошибка: нет сети
  ///
  /// In ru, this message translates to:
  /// **'Нет связи. Для регистрации нужен интернет'**
  String get onboardingErrorNetwork;

  /// Ошибка: сервер не создал магазин
  ///
  /// In ru, this message translates to:
  /// **'Не удалось создать магазин. Попробуйте ещё раз'**
  String get onboardingErrorUnexpected;

  /// Ссылка на вход в чужой магазин по приглашению
  ///
  /// In ru, this message translates to:
  /// **'У меня есть код приглашения'**
  String get onboardingJoin;

  /// Заголовок экрана сотрудников
  ///
  /// In ru, this message translates to:
  /// **'Команда'**
  String get teamTitle;

  /// Роль: владелец
  ///
  /// In ru, this message translates to:
  /// **'Владелец'**
  String get teamRoleOwner;

  /// Роль: администратор
  ///
  /// In ru, this message translates to:
  /// **'Администратор'**
  String get teamRoleAdmin;

  /// Роль: продавец
  ///
  /// In ru, this message translates to:
  /// **'Продавец'**
  String get teamRoleSeller;

  /// Сотрудник без имени и телефона
  ///
  /// In ru, this message translates to:
  /// **'Без имени'**
  String get teamNoName;

  /// Кнопка приглашения
  ///
  /// In ru, this message translates to:
  /// **'Пригласить сотрудника'**
  String get teamInvite;

  /// Заголовок листа приглашения
  ///
  /// In ru, this message translates to:
  /// **'Приглашение'**
  String get teamInviteTitle;

  /// Выбор роли
  ///
  /// In ru, this message translates to:
  /// **'Роль'**
  String get teamInviteRole;

  /// Выбор точек продавца
  ///
  /// In ru, this message translates to:
  /// **'Точки, где работает'**
  String get teamInviteLocations;

  /// Пояснение к роли администратора
  ///
  /// In ru, this message translates to:
  /// **'Администратор видит все точки магазина'**
  String get teamInviteAdminHint;

  /// Кнопка создания кода
  ///
  /// In ru, this message translates to:
  /// **'Создать код'**
  String get teamInviteCreate;

  /// Кнопка во время создания кода
  ///
  /// In ru, this message translates to:
  /// **'Создаём код'**
  String get teamInviteCreating;

  /// Ошибка: нет точки
  ///
  /// In ru, this message translates to:
  /// **'Выберите хотя бы одну точку'**
  String get teamInviteErrorNoLocations;

  /// Ошибка: нет сети
  ///
  /// In ru, this message translates to:
  /// **'Нет связи. Для приглашения нужен интернет'**
  String get teamInviteErrorNetwork;

  /// Ошибка сервера
  ///
  /// In ru, this message translates to:
  /// **'Не удалось создать код. Попробуйте ещё раз'**
  String get teamInviteErrorUnexpected;

  /// Пояснение под кодом
  ///
  /// In ru, this message translates to:
  /// **'Сотрудник входит по своему номеру и вводит этот код. Код одноразовый, действует до {time} завтра'**
  String teamInviteHowTo(String time);

  /// Копировать текст приглашения
  ///
  /// In ru, this message translates to:
  /// **'Скопировать для WhatsApp'**
  String get teamInviteCopy;

  /// Текст скопирован
  ///
  /// In ru, this message translates to:
  /// **'Скопировано'**
  String get teamInviteCopied;

  /// Текст приглашения для отправки
  ///
  /// In ru, this message translates to:
  /// **'Приглашаю работать в Ordo. Установите приложение, войдите по своему номеру и введите код: {code}'**
  String teamInviteMessage(String code);

  /// Заголовок экрана входа по приглашению
  ///
  /// In ru, this message translates to:
  /// **'Код приглашения'**
  String get joinTitle;

  /// Пояснение на экране входа по приглашению
  ///
  /// In ru, this message translates to:
  /// **'Код даёт владелец магазина. Он действует сутки'**
  String get joinSubtitle;

  /// Поле имени сотрудника
  ///
  /// In ru, this message translates to:
  /// **'Ваше имя'**
  String get joinName;

  /// Поле кода
  ///
  /// In ru, this message translates to:
  /// **'Код'**
  String get joinCode;

  /// Кнопка вступления
  ///
  /// In ru, this message translates to:
  /// **'Присоединиться'**
  String get joinSubmit;

  /// Кнопка во время вступления
  ///
  /// In ru, this message translates to:
  /// **'Присоединяемся'**
  String get joinJoining;

  /// Ошибка: неверный формат кода
  ///
  /// In ru, this message translates to:
  /// **'Код из 10 букв и цифр'**
  String get joinErrorCodeFormat;

  /// Ошибка: код не найден
  ///
  /// In ru, this message translates to:
  /// **'Такого кода нет. Проверьте буквы и цифры'**
  String get joinErrorNotFound;

  /// Ошибка: код использован
  ///
  /// In ru, this message translates to:
  /// **'Код уже использован. Попросите новый'**
  String get joinErrorUsed;

  /// Ошибка: код истёк
  ///
  /// In ru, this message translates to:
  /// **'Срок кода истёк. Попросите новый'**
  String get joinErrorExpired;

  /// Ошибка: уже участник
  ///
  /// In ru, this message translates to:
  /// **'Вы уже работаете в магазине'**
  String get joinErrorAlreadyMember;

  /// Ошибка: нет сети
  ///
  /// In ru, this message translates to:
  /// **'Нет связи. Для входа по коду нужен интернет'**
  String get joinErrorNetwork;

  /// Ошибка сервера
  ///
  /// In ru, this message translates to:
  /// **'Не удалось присоединиться. Попробуйте ещё раз'**
  String get joinErrorUnexpected;

  /// Да
  ///
  /// In ru, this message translates to:
  /// **'Да'**
  String get commonYes;

  /// Нет
  ///
  /// In ru, this message translates to:
  /// **'Нет'**
  String get commonNo;

  /// Поле поиска товара
  ///
  /// In ru, this message translates to:
  /// **'Поиск'**
  String get catalogSearch;

  /// Подсказка поиска
  ///
  /// In ru, this message translates to:
  /// **'Название, штрихкод, артикул'**
  String get catalogSearchHint;

  /// Поиск без результатов
  ///
  /// In ru, this message translates to:
  /// **'Ничего не найдено'**
  String get catalogNothingFound;

  /// Фильтр: все категории
  ///
  /// In ru, this message translates to:
  /// **'Все'**
  String get catalogAllCategories;

  /// Создание категории
  ///
  /// In ru, this message translates to:
  /// **'Новая категория'**
  String get catalogNewCategory;

  /// Чип создания категории
  ///
  /// In ru, this message translates to:
  /// **'+ Категория'**
  String get catalogNewCategoryShort;

  /// Пример категории
  ///
  /// In ru, this message translates to:
  /// **'Смартфоны'**
  String get catalogCategoryHint;

  /// Выбор категории
  ///
  /// In ru, this message translates to:
  /// **'Категория'**
  String get catalogCategory;

  /// Поле бренда
  ///
  /// In ru, this message translates to:
  /// **'Бренд'**
  String get catalogBrand;

  /// Правка товара
  ///
  /// In ru, this message translates to:
  /// **'Изменить товар'**
  String get catalogEdit;

  /// Убрать товар в архив
  ///
  /// In ru, this message translates to:
  /// **'В архив'**
  String get catalogArchive;

  /// Подтверждение архива
  ///
  /// In ru, this message translates to:
  /// **'Убрать товар в архив?'**
  String get catalogArchiveTitle;

  /// Пояснение архива
  ///
  /// In ru, this message translates to:
  /// **'Товар пропадёт из каталога и кассы. Продажи по нему останутся в истории'**
  String get catalogArchiveBody;

  /// Заголовок вариантов
  ///
  /// In ru, this message translates to:
  /// **'Варианты'**
  String get catalogVariantsTitle;

  /// Название варианта
  ///
  /// In ru, this message translates to:
  /// **'Вариант'**
  String get catalogVariantName;

  /// Пример варианта
  ///
  /// In ru, this message translates to:
  /// **'128 ГБ, чёрный'**
  String get catalogVariantNameHint;

  /// Вариант без названия
  ///
  /// In ru, this message translates to:
  /// **'Основной'**
  String get catalogBaseVariant;

  /// Кнопка нового варианта
  ///
  /// In ru, this message translates to:
  /// **'Добавить вариант'**
  String get catalogAddVariant;

  /// Удаление варианта из формы
  ///
  /// In ru, this message translates to:
  /// **'Убрать вариант'**
  String get catalogRemoveVariant;

  /// Подпись минимальной цены
  ///
  /// In ru, this message translates to:
  /// **'Минимальная цена'**
  String get catalogMinPrice;

  /// Поле минимальной цены
  ///
  /// In ru, this message translates to:
  /// **'Мин. цена, сом'**
  String get catalogMinPriceInput;

  /// Подпись гарантии
  ///
  /// In ru, this message translates to:
  /// **'Гарантия'**
  String get catalogWarranty;

  /// Поле гарантии
  ///
  /// In ru, this message translates to:
  /// **'Гарантия, мес.'**
  String get catalogWarrantyInput;

  /// Срок гарантии
  ///
  /// In ru, this message translates to:
  /// **'{count} мес.'**
  String catalogWarrantyMonths(int count);

  /// Штрихкод
  ///
  /// In ru, this message translates to:
  /// **'Штрихкод'**
  String get catalogBarcode;

  /// Артикул
  ///
  /// In ru, this message translates to:
  /// **'Артикул'**
  String get catalogSku;

  /// Подсказка необязательного поля
  ///
  /// In ru, this message translates to:
  /// **'Необязательно'**
  String get catalogOptional;

  /// Ошибка минимальной цены
  ///
  /// In ru, this message translates to:
  /// **'Минимальная цена не может быть выше розничной'**
  String get catalogErrorMinPrice;

  /// Ошибка гарантии
  ///
  /// In ru, this message translates to:
  /// **'Гарантия от 0 до 120 месяцев'**
  String get catalogErrorWarranty;

  /// Ошибка: вариант без названия
  ///
  /// In ru, this message translates to:
  /// **'У каждого варианта должно быть название'**
  String get catalogErrorVariantName;

  /// Ошибка: повтор варианта
  ///
  /// In ru, this message translates to:
  /// **'Вариант «{name}» уже есть'**
  String catalogErrorVariantDuplicate(String name);

  /// Ошибка прав
  ///
  /// In ru, this message translates to:
  /// **'Каталог меняют владелец и администратор'**
  String get catalogErrorNotAllowed;

  /// Общая ошибка сохранения
  ///
  /// In ru, this message translates to:
  /// **'Не удалось сохранить товар'**
  String get catalogErrorSave;

  /// Закрыть экран
  ///
  /// In ru, this message translates to:
  /// **'Закрыть'**
  String get commonClose;

  /// Камера запрещена
  ///
  /// In ru, this message translates to:
  /// **'Нет доступа к камере. Разрешите его в настройках или введите код вручную'**
  String get scannerNoPermission;

  /// Камера не работает
  ///
  /// In ru, this message translates to:
  /// **'Камера недоступна. Введите код вручную'**
  String get scannerUnavailable;

  /// Кнопка фонарика
  ///
  /// In ru, this message translates to:
  /// **'Фонарик'**
  String get scannerTorch;

  /// Счётчик прихода
  ///
  /// In ru, this message translates to:
  /// **'Приход · добавлено {count}'**
  String receiptAddedCount(int count);

  /// Точка прихода
  ///
  /// In ru, this message translates to:
  /// **'Точка: {name}'**
  String receiptLocation(String name);

  /// Режим: штрихкод
  ///
  /// In ru, this message translates to:
  /// **'Штрихкод'**
  String get receiptModeBarcode;

  /// Режим: IMEI
  ///
  /// In ru, this message translates to:
  /// **'IMEI'**
  String get receiptModeImei;

  /// Ручной ввод штрихкода
  ///
  /// In ru, this message translates to:
  /// **'Штрихкод вручную'**
  String get receiptManualCode;

  /// Ручной ввод IMEI
  ///
  /// In ru, this message translates to:
  /// **'IMEI вручную'**
  String get receiptManualImei;

  /// Подпись модели серии
  ///
  /// In ru, this message translates to:
  /// **'Модель для IMEI'**
  String get receiptModel;

  /// Модель не выбрана
  ///
  /// In ru, this message translates to:
  /// **'Отсканируйте коробку или выберите модель'**
  String get receiptModelHint;

  /// Выбор модели
  ///
  /// In ru, this message translates to:
  /// **'Выбрать модель'**
  String get receiptPickModel;

  /// Смена модели
  ///
  /// In ru, this message translates to:
  /// **'Сменить'**
  String get receiptChangeModel;

  /// Товар найден
  ///
  /// In ru, this message translates to:
  /// **'Найдено в каталоге'**
  String get receiptFound;

  /// IMEI без модели
  ///
  /// In ru, this message translates to:
  /// **'Новый IMEI · выберите модель'**
  String get receiptNewImei;

  /// Неизвестный штрихкод
  ///
  /// In ru, this message translates to:
  /// **'Код не найден в каталоге'**
  String get receiptUnknown;

  /// Дубль IMEI
  ///
  /// In ru, this message translates to:
  /// **'IMEI {imei} уже на складе'**
  String receiptErrorImeiInStock(String imei);

  /// Дубль в приходе
  ///
  /// In ru, this message translates to:
  /// **'Этот IMEI уже в приходе'**
  String get receiptErrorImeiInBatch;

  /// Неверный IMEI
  ///
  /// In ru, this message translates to:
  /// **'Это не IMEI: 15 цифр с верной контрольной цифрой'**
  String get receiptErrorBadImei;

  /// Телефон без IMEI
  ///
  /// In ru, this message translates to:
  /// **'У телефона должен быть IMEI'**
  String get receiptErrorNeedsImei;

  /// Нет точки
  ///
  /// In ru, this message translates to:
  /// **'Нет точки для прихода. Дождитесь синхронизации'**
  String get receiptErrorNoLocation;

  /// Пустой приход
  ///
  /// In ru, this message translates to:
  /// **'Приход пустой'**
  String get receiptErrorEmpty;

  /// Розничная цена
  ///
  /// In ru, this message translates to:
  /// **'Розница {price}'**
  String receiptRetail(String price);

  /// Поле закупки
  ///
  /// In ru, this message translates to:
  /// **'Закупка, сом'**
  String get receiptCost;

  /// Кнопка добавления
  ///
  /// In ru, this message translates to:
  /// **'Добавить на склад'**
  String get receiptAddToStock;

  /// Новый товар из прихода
  ///
  /// In ru, this message translates to:
  /// **'Создать товар'**
  String get receiptCreateProduct;

  /// Закрыть карточку
  ///
  /// In ru, this message translates to:
  /// **'Сканировать дальше'**
  String get receiptContinue;

  /// Количество
  ///
  /// In ru, this message translates to:
  /// **'{count} шт.'**
  String receiptQty(int count);

  /// Убрать строку
  ///
  /// In ru, this message translates to:
  /// **'Убрать'**
  String get receiptRemove;

  /// Кнопка проведения
  ///
  /// In ru, this message translates to:
  /// **'Провести приход · {count}'**
  String receiptPost(int count);

  /// Идёт проведение
  ///
  /// In ru, this message translates to:
  /// **'Проводим'**
  String get receiptPosting;

  /// Приход проведён
  ///
  /// In ru, this message translates to:
  /// **'Приход проведён: {count} шт.'**
  String receiptPosted(int count);

  /// Заголовок выбора товара
  ///
  /// In ru, this message translates to:
  /// **'Выберите товар'**
  String get pickerTitle;

  /// Состояние: новый
  ///
  /// In ru, this message translates to:
  /// **'Новый'**
  String get conditionNew;

  /// Состояние: б/у
  ///
  /// In ru, this message translates to:
  /// **'Б/у'**
  String get conditionUsed;

  /// Состояние: восстановленный
  ///
  /// In ru, this message translates to:
  /// **'Восстановленный'**
  String get conditionRefurbished;

  /// Телефон на складе
  ///
  /// In ru, this message translates to:
  /// **'В наличии · {location}'**
  String unitOnHand(String location);

  /// Телефон продан
  ///
  /// In ru, this message translates to:
  /// **'Продан'**
  String get unitSold;

  /// Гарантия
  ///
  /// In ru, this message translates to:
  /// **'Гарантия {count} мес.'**
  String unitWarranty(int count);

  /// IMEI
  ///
  /// In ru, this message translates to:
  /// **'IMEI'**
  String get unitImei;

  /// Аккумулятор
  ///
  /// In ru, this message translates to:
  /// **'Аккумулятор'**
  String get unitBattery;

  /// Сколько на складе
  ///
  /// In ru, this message translates to:
  /// **'На складе'**
  String get unitDaysInStock;

  /// Дни
  ///
  /// In ru, this message translates to:
  /// **'{count, plural, one{{count} день} few{{count} дня} many{{count} дней} other{{count} дня}}'**
  String unitDays(int count);

  /// Блок цен
  ///
  /// In ru, this message translates to:
  /// **'Цены'**
  String get unitPrices;

  /// Пометка закрытых цен
  ///
  /// In ru, this message translates to:
  /// **'Видит только владелец'**
  String get unitOwnerOnly;

  /// Закупка
  ///
  /// In ru, this message translates to:
  /// **'Закупка'**
  String get unitCost;

  /// Розница
  ///
  /// In ru, this message translates to:
  /// **'Розница'**
  String get unitRetail;

  /// Минимальная цена
  ///
  /// In ru, this message translates to:
  /// **'мин. {price}'**
  String unitMin(String price);

  /// Маржа
  ///
  /// In ru, this message translates to:
  /// **'Маржа'**
  String get unitMargin;

  /// Продать телефон
  ///
  /// In ru, this message translates to:
  /// **'Продать'**
  String get unitSell;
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

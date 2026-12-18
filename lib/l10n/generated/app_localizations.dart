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

  /// Первая загрузка затянулась: заголовок
  ///
  /// In ru, this message translates to:
  /// **'Сервер пока не отвечает'**
  String get loadingSlowTitle;

  /// Первая загрузка затянулась: пояснение
  ///
  /// In ru, this message translates to:
  /// **'Данные магазина появятся сами, как только он ответит. Маркет работает уже сейчас.'**
  String get loadingSlowBody;

  /// Первая загрузка затянулась: уйти в Маркет
  ///
  /// In ru, this message translates to:
  /// **'Открыть Маркет'**
  String get loadingToMarket;

  /// Индикатор: нет сети, неотправленных изменений нет
  ///
  /// In ru, this message translates to:
  /// **'Без сети, всё сохраняется на телефоне'**
  String get syncStatusOffline;

  /// Индикатор: нет сети, есть неотправленные изменения
  ///
  /// In ru, this message translates to:
  /// **'Сохранено на телефоне: {count}. Отправим, когда появится связь'**
  String syncStatusOfflinePending(int count);

  /// Индикатор: связь есть, изменения отправляются
  ///
  /// In ru, this message translates to:
  /// **'Отправляем изменения: {count}'**
  String syncStatusSending(int count);

  /// Заголовок экрана входа
  ///
  /// In ru, this message translates to:
  /// **'Вход в Ordo'**
  String get signInTitle;

  /// Подпись поля номера телефона
  ///
  /// In ru, this message translates to:
  /// **'Номер телефона'**
  String get signInPhoneLabel;

  /// Пример номера в пустом поле
  ///
  /// In ru, this message translates to:
  /// **'555 12 34 56'**
  String get signInPhoneHint;

  /// Кнопка: отправить SMS с кодом
  ///
  /// In ru, this message translates to:
  /// **'Получить код в WhatsApp'**
  String get signInRequestCode;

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

  /// Поле названия магазина
  ///
  /// In ru, this message translates to:
  /// **'Название на витрине'**
  String get onboardingShopName;

  /// Пример названия магазина
  ///
  /// In ru, this message translates to:
  /// **'Smart Point'**
  String get onboardingShopNameHint;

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
  /// **'Название точки'**
  String get onboardingLocationName;

  /// Пример точки
  ///
  /// In ru, this message translates to:
  /// **'Дордой, контейнер 12'**
  String get onboardingLocationNameHint;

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
  /// **'Все категории'**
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

  /// Неизвестный штрихкод
  ///
  /// In ru, this message translates to:
  /// **'Этого кода нет в каталоге'**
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
  /// **'В IMEI ошибка: контрольная цифра не сошлась'**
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

  /// Новый товар из прихода
  ///
  /// In ru, this message translates to:
  /// **'Новый товар'**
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

  /// commonSave
  ///
  /// In ru, this message translates to:
  /// **'Сохранить'**
  String get commonSave;

  /// cashierHeld
  ///
  /// In ru, this message translates to:
  /// **'Отложенные чеки'**
  String get cashierHeld;

  /// cashierSearch
  ///
  /// In ru, this message translates to:
  /// **'Название, штрихкод или IMEI'**
  String get cashierSearch;

  /// cashierPickCustomer
  ///
  /// In ru, this message translates to:
  /// **'Выберите покупателя'**
  String get cashierPickCustomer;

  /// cashierDebt
  ///
  /// In ru, this message translates to:
  /// **'Долг'**
  String get cashierDebt;

  /// cashierInstallment
  ///
  /// In ru, this message translates to:
  /// **'Рассрочка'**
  String get cashierInstallment;

  /// cashierToPay
  ///
  /// In ru, this message translates to:
  /// **'К оплате'**
  String get cashierToPay;

  /// cashierNotFound
  ///
  /// In ru, this message translates to:
  /// **'Такого товара нет на складе. Сначала оформите приход'**
  String get cashierNotFound;

  /// cashierNotOnHand
  ///
  /// In ru, this message translates to:
  /// **'Этого телефона нет в точке'**
  String get cashierNotOnHand;

  /// cashierAlreadyInCart
  ///
  /// In ru, this message translates to:
  /// **'Телефон уже в чеке'**
  String get cashierAlreadyInCart;

  /// cashierNoUnits
  ///
  /// In ru, this message translates to:
  /// **'Нет телефонов этой модели в точке'**
  String get cashierNoUnits;

  /// cashierBelowMin
  ///
  /// In ru, this message translates to:
  /// **'ниже мин.'**
  String get cashierBelowMin;

  /// cashierToStock
  ///
  /// In ru, this message translates to:
  /// **'на склад'**
  String get cashierToStock;

  /// cashierRemove
  ///
  /// In ru, this message translates to:
  /// **'Убрать'**
  String get cashierRemove;

  /// cashierQtyLabel
  ///
  /// In ru, this message translates to:
  /// **'Количество'**
  String get cashierQtyLabel;

  /// cashierLess
  ///
  /// In ru, this message translates to:
  /// **'Меньше'**
  String get cashierLess;

  /// cashierMore
  ///
  /// In ru, this message translates to:
  /// **'Больше'**
  String get cashierMore;

  /// cashierPriceLabel
  ///
  /// In ru, this message translates to:
  /// **'Цена за штуку, сом'**
  String get cashierPriceLabel;

  /// cashierBelowMinOwner
  ///
  /// In ru, this message translates to:
  /// **'Ниже минимальной цены {min}. Вам можно, продавцу — нет'**
  String cashierBelowMinOwner(String min);

  /// cashierBelowMinSeller
  ///
  /// In ru, this message translates to:
  /// **'Ниже минимальной цены {min}. Нужно разрешение владельца'**
  String cashierBelowMinSeller(String min);

  /// cashierRetail
  ///
  /// In ru, this message translates to:
  /// **'Розничная цена: {price}'**
  String cashierRetail(String price);

  /// cashierQty
  ///
  /// In ru, this message translates to:
  /// **'{count} шт.'**
  String cashierQty(int count);

  /// cashierImei
  ///
  /// In ru, this message translates to:
  /// **'IMEI {imei}'**
  String cashierImei(String imei);

  /// cashierBattery
  ///
  /// In ru, this message translates to:
  /// **'АКБ {pct}%'**
  String cashierBattery(int pct);

  /// cashierTradeInLine
  ///
  /// In ru, this message translates to:
  /// **'Trade-in: {model}'**
  String cashierTradeInLine(String model);

  /// cashierMonths
  ///
  /// In ru, this message translates to:
  /// **'{count} мес.'**
  String cashierMonths(int count);

  /// cashierDays
  ///
  /// In ru, this message translates to:
  /// **'{count} дн.'**
  String cashierDays(int count);

  /// payCash
  ///
  /// In ru, this message translates to:
  /// **'Наличные'**
  String get payCash;

  /// payMbank
  ///
  /// In ru, this message translates to:
  /// **'МБанк'**
  String get payMbank;

  /// payOdengi
  ///
  /// In ru, this message translates to:
  /// **'О!Деньги'**
  String get payOdengi;

  /// payCard
  ///
  /// In ru, this message translates to:
  /// **'Карта'**
  String get payCard;

  /// payDebt
  ///
  /// In ru, this message translates to:
  /// **'В долг'**
  String get payDebt;

  /// saleErrorEmpty
  ///
  /// In ru, this message translates to:
  /// **'Чек пустой'**
  String get saleErrorEmpty;

  /// saleErrorBelowMin
  ///
  /// In ru, this message translates to:
  /// **'{item}: цена ниже минимальной ({min})'**
  String saleErrorBelowMin(String item, String min);

  /// saleErrorMismatch
  ///
  /// In ru, this message translates to:
  /// **'Оплата не сходится: разница {amount}'**
  String saleErrorMismatch(String amount);

  /// saleErrorDebtCustomer
  ///
  /// In ru, this message translates to:
  /// **'Для долга укажите покупателя'**
  String get saleErrorDebtCustomer;

  /// saleErrorUnitGone
  ///
  /// In ru, this message translates to:
  /// **'Телефон уже продан или не в этой точке'**
  String get saleErrorUnitGone;

  /// saleErrorTradeIn
  ///
  /// In ru, this message translates to:
  /// **'Trade-in больше суммы покупки'**
  String get saleErrorTradeIn;

  /// saleErrorNoLocation
  ///
  /// In ru, this message translates to:
  /// **'Нет точки продаж'**
  String get saleErrorNoLocation;

  /// saleErrorDebtPayment
  ///
  /// In ru, this message translates to:
  /// **'Неверная сумма платежа'**
  String get saleErrorDebtPayment;

  /// saleDoneWhatsApp
  ///
  /// In ru, this message translates to:
  /// **'Отправить чек в WhatsApp'**
  String get saleDoneWhatsApp;

  /// saleDoneNext
  ///
  /// In ru, this message translates to:
  /// **'Новая продажа'**
  String get saleDoneNext;

  /// saleReceiptTotal
  ///
  /// In ru, this message translates to:
  /// **'Итого: {amount}'**
  String saleReceiptTotal(String amount);

  /// saleReceiptDebt
  ///
  /// In ru, this message translates to:
  /// **'В долг: {amount}'**
  String saleReceiptDebt(String amount);

  /// saleReceiptWarranty
  ///
  /// In ru, this message translates to:
  /// **'Гарантия на {item}: {months} мес.'**
  String saleReceiptWarranty(String item, int months);

  /// tradeInTitle
  ///
  /// In ru, this message translates to:
  /// **'Trade-in'**
  String get tradeInTitle;

  /// tradeInPickModel
  ///
  /// In ru, this message translates to:
  /// **'Модель телефона'**
  String get tradeInPickModel;

  /// tradeInImei
  ///
  /// In ru, this message translates to:
  /// **'IMEI (необязательно)'**
  String get tradeInImei;

  /// tradeInImeiBad
  ///
  /// In ru, this message translates to:
  /// **'Неверный IMEI'**
  String get tradeInImeiBad;

  /// tradeInBattery
  ///
  /// In ru, this message translates to:
  /// **'Аккумулятор, %'**
  String get tradeInBattery;

  /// tradeInBatteryBad
  ///
  /// In ru, this message translates to:
  /// **'От 0 до 100'**
  String get tradeInBatteryBad;

  /// tradeInValuation
  ///
  /// In ru, this message translates to:
  /// **'Оценка, сом'**
  String get tradeInValuation;

  /// tradeInAccept
  ///
  /// In ru, this message translates to:
  /// **'Принять в счёт покупки'**
  String get tradeInAccept;

  /// customerTitle
  ///
  /// In ru, this message translates to:
  /// **'Покупатель'**
  String get customerTitle;

  /// customerName
  ///
  /// In ru, this message translates to:
  /// **'Имя'**
  String get customerName;

  /// customerPhone
  ///
  /// In ru, this message translates to:
  /// **'Телефон'**
  String get customerPhone;

  /// debtPayTitle
  ///
  /// In ru, this message translates to:
  /// **'Платёж: {name}'**
  String debtPayTitle(String name);

  /// debtRestOf
  ///
  /// In ru, this message translates to:
  /// **'Осталось {rest} из {total}'**
  String debtRestOf(String rest, String total);

  /// debtPayAmount
  ///
  /// In ru, this message translates to:
  /// **'Сумма, сом'**
  String get debtPayAmount;

  /// debtPayTooMuch
  ///
  /// In ru, this message translates to:
  /// **'Больше остатка долга'**
  String get debtPayTooMuch;

  /// debtPayAccept
  ///
  /// In ru, this message translates to:
  /// **'Принять платёж'**
  String get debtPayAccept;

  /// debtsClients
  ///
  /// In ru, this message translates to:
  /// **'{count, plural, one{{count} клиент} few{{count} клиента} many{{count} клиентов} other{{count} клиента}}'**
  String debtsClients(int count);

  /// debtsOverdue
  ///
  /// In ru, this message translates to:
  /// **'Просрочено'**
  String get debtsOverdue;

  /// debtsToday
  ///
  /// In ru, this message translates to:
  /// **'Платежи сегодня'**
  String get debtsToday;

  /// debtsTabAll
  ///
  /// In ru, this message translates to:
  /// **'Все'**
  String get debtsTabAll;

  /// debtsTabOverdue
  ///
  /// In ru, this message translates to:
  /// **'Просрочено'**
  String get debtsTabOverdue;

  /// debtsTabToday
  ///
  /// In ru, this message translates to:
  /// **'Сегодня'**
  String get debtsTabToday;

  /// debtsEmpty
  ///
  /// In ru, this message translates to:
  /// **'Долгов нет'**
  String get debtsEmpty;

  /// debtStatusOverdue
  ///
  /// In ru, this message translates to:
  /// **'Просрочен'**
  String get debtStatusOverdue;

  /// debtStatusToday
  ///
  /// In ru, this message translates to:
  /// **'Сегодня'**
  String get debtStatusToday;

  /// debtSteps
  ///
  /// In ru, this message translates to:
  /// **'{paid} из {total} платежей'**
  String debtSteps(int paid, int total);

  /// debtRemind
  ///
  /// In ru, this message translates to:
  /// **'Напомнить'**
  String get debtRemind;

  /// debtPaid
  ///
  /// In ru, this message translates to:
  /// **'Платёж принят'**
  String get debtPaid;

  /// debtNoPhone
  ///
  /// In ru, this message translates to:
  /// **'У покупателя нет телефона'**
  String get debtNoPhone;

  /// debtReminderText
  ///
  /// In ru, this message translates to:
  /// **'Здравствуйте, {name}! Напоминаем о платеже {amount}. Спасибо!'**
  String debtReminderText(String name, String amount);

  /// homeProfit
  ///
  /// In ru, this message translates to:
  /// **'Прибыль'**
  String get homeProfit;

  /// homeChecks
  ///
  /// In ru, this message translates to:
  /// **'Чеков'**
  String get homeChecks;

  /// homeAverage
  ///
  /// In ru, this message translates to:
  /// **'Ср. чек'**
  String get homeAverage;

  /// homeVsYesterday
  ///
  /// In ru, this message translates to:
  /// **'{pct} к вчера'**
  String homeVsYesterday(String pct);

  /// homeReceipt
  ///
  /// In ru, this message translates to:
  /// **'Приход'**
  String get homeReceipt;

  /// homeTradeIn
  ///
  /// In ru, this message translates to:
  /// **'Trade-in'**
  String get homeTradeIn;

  /// homeControlEmpty
  ///
  /// In ru, this message translates to:
  /// **'Всё спокойно: нарушений нет'**
  String get homeControlEmpty;

  /// alertSerialSoldTwice
  ///
  /// In ru, this message translates to:
  /// **'Телефон продан дважды'**
  String get alertSerialSoldTwice;

  /// alertSaleCancelled
  ///
  /// In ru, this message translates to:
  /// **'Чек отменён после оплаты'**
  String get alertSaleCancelled;

  /// alertDiscountOver
  ///
  /// In ru, this message translates to:
  /// **'Скидка выше лимита'**
  String get alertDiscountOver;

  /// alertBelowMin
  ///
  /// In ru, this message translates to:
  /// **'Продажа ниже минимальной цены'**
  String get alertBelowMin;

  /// alertCashMismatch
  ///
  /// In ru, this message translates to:
  /// **'Расхождение в кассе'**
  String get alertCashMismatch;

  /// alertOther
  ///
  /// In ru, this message translates to:
  /// **'Требует внимания'**
  String get alertOther;

  /// homeMarket
  ///
  /// In ru, this message translates to:
  /// **'Ordo Market'**
  String get homeMarket;

  /// homeMarketText
  ///
  /// In ru, this message translates to:
  /// **'Витрина, брони и Торг-запросы покупателей'**
  String get homeMarketText;

  /// navStock
  ///
  /// In ru, this message translates to:
  /// **'Склад'**
  String get navStock;

  /// navMore
  ///
  /// In ru, this message translates to:
  /// **'Ещё'**
  String get navMore;

  /// moreTeam
  ///
  /// In ru, this message translates to:
  /// **'Команда'**
  String get moreTeam;

  /// moreLocation
  ///
  /// In ru, this message translates to:
  /// **'Точка продаж'**
  String get moreLocation;

  /// moreSync
  ///
  /// In ru, this message translates to:
  /// **'Синхронизация'**
  String get moreSync;

  /// onboardingBuyer
  ///
  /// In ru, this message translates to:
  /// **'Я покупатель — открыть Ordo Market'**
  String get onboardingBuyer;

  /// moreMarket
  ///
  /// In ru, this message translates to:
  /// **'Ordo Market для покупателей'**
  String get moreMarket;

  /// marketTorg
  ///
  /// In ru, this message translates to:
  /// **'Торг'**
  String get marketTorg;

  /// marketMyShop
  ///
  /// In ru, this message translates to:
  /// **'Мой магазин'**
  String get marketMyShop;

  /// marketSearchHint
  ///
  /// In ru, this message translates to:
  /// **'Поиск во всех магазинах'**
  String get marketSearchHint;

  /// marketAll
  ///
  /// In ru, this message translates to:
  /// **'Всё'**
  String get marketAll;

  /// marketPhones
  ///
  /// In ru, this message translates to:
  /// **'Смартфоны'**
  String get marketPhones;

  /// marketAccessories
  ///
  /// In ru, this message translates to:
  /// **'Аксессуары'**
  String get marketAccessories;

  /// marketShops
  ///
  /// In ru, this message translates to:
  /// **'Магазины'**
  String get marketShops;

  /// marketNothing
  ///
  /// In ru, this message translates to:
  /// **'Ничего не нашли. Попробуйте Торг: магазины сами предложат цену'**
  String get marketNothing;

  /// marketItems
  ///
  /// In ru, this message translates to:
  /// **'{count} шт.'**
  String marketItems(int count);

  /// marketFrom
  ///
  /// In ru, this message translates to:
  /// **'от'**
  String get marketFrom;

  /// marketWarranty
  ///
  /// In ru, this message translates to:
  /// **'гарантия {months} мес.'**
  String marketWarranty(int months);

  /// marketInStock
  ///
  /// In ru, this message translates to:
  /// **'в наличии'**
  String get marketInStock;

  /// marketLeft
  ///
  /// In ru, this message translates to:
  /// **'осталось {count}'**
  String marketLeft(int count);

  /// marketRetry
  ///
  /// In ru, this message translates to:
  /// **'Повторить'**
  String get marketRetry;

  /// marketErrorNetwork
  ///
  /// In ru, this message translates to:
  /// **'Нет связи с интернетом'**
  String get marketErrorNetwork;

  /// marketErrorNotAvailable
  ///
  /// In ru, this message translates to:
  /// **'Товар уже купили. Посмотрите другие магазины'**
  String get marketErrorNotAvailable;

  /// marketErrorClosed
  ///
  /// In ru, this message translates to:
  /// **'Торг по этому запросу закрыт'**
  String get marketErrorClosed;

  /// marketErrorBelowMin
  ///
  /// In ru, this message translates to:
  /// **'Ниже минимальной цены: нужно разрешение владельца'**
  String get marketErrorBelowMin;

  /// marketErrorImei
  ///
  /// In ru, this message translates to:
  /// **'Неверный IMEI: 15 цифр, проверьте последнюю'**
  String get marketErrorImei;

  /// marketErrorNotAllowed
  ///
  /// In ru, this message translates to:
  /// **'Нет прав на это действие'**
  String get marketErrorNotAllowed;

  /// marketErrorUnexpected
  ///
  /// In ru, this message translates to:
  /// **'Что-то пошло не так. Попробуйте ещё раз'**
  String get marketErrorUnexpected;

  /// torgSubtitle
  ///
  /// In ru, this message translates to:
  /// **'Напишите, что нужно — магазины предложат цену'**
  String get torgSubtitle;

  /// torgListening
  ///
  /// In ru, this message translates to:
  /// **'СЛУШАЮ'**
  String get torgListening;

  /// torgUnderstood
  ///
  /// In ru, this message translates to:
  /// **'ПОНЯЛ ТАК'**
  String get torgUnderstood;

  /// torgHint
  ///
  /// In ru, this message translates to:
  /// **'iPhone 15, до 62 тысяч, нужен сегодня. Свой 12-й отдам в зачёт'**
  String get torgHint;

  /// torgModel
  ///
  /// In ru, this message translates to:
  /// **'Модель'**
  String get torgModel;

  /// torgBudget
  ///
  /// In ru, this message translates to:
  /// **'Бюджет'**
  String get torgBudget;

  /// torgWhen
  ///
  /// In ru, this message translates to:
  /// **'Когда'**
  String get torgWhen;

  /// torgUpTo
  ///
  /// In ru, this message translates to:
  /// **'до {amount}'**
  String torgUpTo(String amount);

  /// torgStart
  ///
  /// In ru, this message translates to:
  /// **'Запустить торг · 60 сек'**
  String get torgStart;

  /// torgMyRequests
  ///
  /// In ru, this message translates to:
  /// **'Мои запросы'**
  String get torgMyRequests;

  /// torgOffersCount
  ///
  /// In ru, this message translates to:
  /// **'Предложений: {count}'**
  String torgOffersCount(int count);

  /// torgRunning
  ///
  /// In ru, this message translates to:
  /// **'ИДЁТ ТОРГ'**
  String get torgRunning;

  /// torgDone
  ///
  /// In ru, this message translates to:
  /// **'ТОРГ ЗАВЕРШЁН'**
  String get torgDone;

  /// torgWaiting
  ///
  /// In ru, this message translates to:
  /// **'Магазины смотрят запрос…'**
  String get torgWaiting;

  /// torgNoOffers
  ///
  /// In ru, this message translates to:
  /// **'Пока нет предложений. Магазины могут ответить позже — загляните в «Мои запросы»'**
  String get torgNoOffers;

  /// torgByAgent
  ///
  /// In ru, this message translates to:
  /// **'ответил агент'**
  String get torgByAgent;

  /// torgBest
  ///
  /// In ru, this message translates to:
  /// **'лучшая'**
  String get torgBest;

  /// torgToPay
  ///
  /// In ru, this message translates to:
  /// **'К доплате с trade-in: {amount}'**
  String torgToPay(String amount);

  /// torgTake
  ///
  /// In ru, this message translates to:
  /// **'Забрать за {price}'**
  String torgTake(String price);

  /// tradeInOnlineTitle
  ///
  /// In ru, this message translates to:
  /// **'Оценить мой телефон'**
  String get tradeInOnlineTitle;

  /// tradeInOnlineSubtitle
  ///
  /// In ru, this message translates to:
  /// **'Магазины предложат цену за вашу модель'**
  String get tradeInOnlineSubtitle;

  /// tradeInCondition
  ///
  /// In ru, this message translates to:
  /// **'Состояние'**
  String get tradeInCondition;

  /// tradeInExcellent
  ///
  /// In ru, this message translates to:
  /// **'Как новый'**
  String get tradeInExcellent;

  /// tradeInGood
  ///
  /// In ru, this message translates to:
  /// **'Хорошее'**
  String get tradeInGood;

  /// tradeInWorn
  ///
  /// In ru, this message translates to:
  /// **'Есть следы'**
  String get tradeInWorn;

  /// tradeInBatteryLabel
  ///
  /// In ru, this message translates to:
  /// **'Аккумулятор'**
  String get tradeInBatteryLabel;

  /// tradeInAskShops
  ///
  /// In ru, this message translates to:
  /// **'Узнать цену у магазинов'**
  String get tradeInAskShops;

  /// tradeInLock
  ///
  /// In ru, this message translates to:
  /// **'Зафиксировать цену на 48 часов'**
  String get tradeInLock;

  /// tradeInLocked
  ///
  /// In ru, this message translates to:
  /// **'Цена зафиксирована: {shop} ждёт вас 48 часов'**
  String tradeInLocked(String shop);

  /// orderTitle
  ///
  /// In ru, this message translates to:
  /// **'Бронь'**
  String get orderTitle;

  /// orderStatusNew
  ///
  /// In ru, this message translates to:
  /// **'Оформлена'**
  String get orderStatusNew;

  /// orderStatusReady
  ///
  /// In ru, this message translates to:
  /// **'Можно забирать'**
  String get orderStatusReady;

  /// orderStatusCompleted
  ///
  /// In ru, this message translates to:
  /// **'Выдана'**
  String get orderStatusCompleted;

  /// orderStatusCancelled
  ///
  /// In ru, this message translates to:
  /// **'Отменена'**
  String get orderStatusCancelled;

  /// orderShowSeller
  ///
  /// In ru, this message translates to:
  /// **'Покажите продавцу'**
  String get orderShowSeller;

  /// orderPayHint
  ///
  /// In ru, this message translates to:
  /// **'Оплата при получении: наличными, МБанком, О!Деньгами или картой'**
  String get orderPayHint;

  /// orderWarrantyUntil
  ///
  /// In ru, this message translates to:
  /// **'Гарантия до {date}'**
  String orderWarrantyUntil(String date);

  /// orderCancel
  ///
  /// In ru, this message translates to:
  /// **'Отменить'**
  String get orderCancel;

  /// orderCodeLine
  ///
  /// In ru, this message translates to:
  /// **'Код {code}'**
  String orderCodeLine(String code);

  /// purchasesEmpty
  ///
  /// In ru, this message translates to:
  /// **'Пока нет покупок'**
  String get purchasesEmpty;

  /// passportTitle
  ///
  /// In ru, this message translates to:
  /// **'Паспорт вещи'**
  String get passportTitle;

  /// passportHint
  ///
  /// In ru, this message translates to:
  /// **'История телефона по IMEI'**
  String get passportHint;

  /// passportIntro
  ///
  /// In ru, this message translates to:
  /// **'Проверьте телефон перед покупкой с рук: где продавался, есть ли гарантия и не висит ли на нём рассрочка'**
  String get passportIntro;

  /// passportImeiHint
  ///
  /// In ru, this message translates to:
  /// **'*#06# покажет IMEI'**
  String get passportImeiHint;

  /// passportCheck
  ///
  /// In ru, this message translates to:
  /// **'Проверить'**
  String get passportCheck;

  /// passportNotFound
  ///
  /// In ru, this message translates to:
  /// **'Этот телефон не проходил через магазины Ordo'**
  String get passportNotFound;

  /// passportNoDebt
  ///
  /// In ru, this message translates to:
  /// **'Без долга и рассрочки'**
  String get passportNoDebt;

  /// passportHasDebt
  ///
  /// In ru, this message translates to:
  /// **'Есть непогашенная рассрочка'**
  String get passportHasDebt;

  /// passportNoWarranty
  ///
  /// In ru, this message translates to:
  /// **'Гарантия закончилась или не было'**
  String get passportNoWarranty;

  /// passportHistory
  ///
  /// In ru, this message translates to:
  /// **'История'**
  String get passportHistory;

  /// passportSold
  ///
  /// In ru, this message translates to:
  /// **'Продан'**
  String get passportSold;

  /// passportReceived
  ///
  /// In ru, this message translates to:
  /// **'Принят магазином'**
  String get passportReceived;

  /// passportTradeIn
  ///
  /// In ru, this message translates to:
  /// **'Сдан в trade-in'**
  String get passportTradeIn;

  /// shopMarketTitle
  ///
  /// In ru, this message translates to:
  /// **'Магазин в Market'**
  String get shopMarketTitle;

  /// shopMarketNoOrders
  ///
  /// In ru, this message translates to:
  /// **'Броней пока нет'**
  String get shopMarketNoOrders;

  /// shopMarketReady
  ///
  /// In ru, this message translates to:
  /// **'Собрали'**
  String get shopMarketReady;

  /// shopMarketIssued
  ///
  /// In ru, this message translates to:
  /// **'Выдали'**
  String get shopMarketIssued;

  /// shopMarketWrite
  ///
  /// In ru, this message translates to:
  /// **'Написать'**
  String get shopMarketWrite;

  /// shopMarketMessage
  ///
  /// In ru, this message translates to:
  /// **'Здравствуйте! Ваша бронь «{item}» готова, ждём вас.'**
  String shopMarketMessage(String item);

  /// shopMarketNoRequests
  ///
  /// In ru, this message translates to:
  /// **'Открытых запросов нет'**
  String get shopMarketNoRequests;

  /// shopMarketOurPrice
  ///
  /// In ru, this message translates to:
  /// **'наша {amount}'**
  String shopMarketOurPrice(String amount);

  /// shopMarketBest
  ///
  /// In ru, this message translates to:
  /// **'лучшая {amount}'**
  String shopMarketBest(String amount);

  /// shopMarketPerk
  ///
  /// In ru, this message translates to:
  /// **'Бонус (необязательно)'**
  String get shopMarketPerk;

  /// shopMarketSend
  ///
  /// In ru, this message translates to:
  /// **'Предложить'**
  String get shopMarketSend;

  /// shopMarketShowcaseOn
  ///
  /// In ru, this message translates to:
  /// **'Витрина видна покупателям'**
  String get shopMarketShowcaseOn;

  /// shopMarketShowcaseOff
  ///
  /// In ru, this message translates to:
  /// **'Витрина скрыта'**
  String get shopMarketShowcaseOff;

  /// shopMarketAutoHint
  ///
  /// In ru, this message translates to:
  /// **'На витрине всё, что есть на складе. Продали на кассе — товар исчезает с маркета сам'**
  String get shopMarketAutoHint;

  /// shopMarketAgent
  ///
  /// In ru, this message translates to:
  /// **'Агент отвечает в Торге сам'**
  String get shopMarketAgent;

  /// shopMarketAgentHint
  ///
  /// In ru, this message translates to:
  /// **'Сразу предлагает цену на запросы покупателей'**
  String get shopMarketAgentHint;

  /// shiftOpen
  ///
  /// In ru, this message translates to:
  /// **'Открыть смену'**
  String get shiftOpen;

  /// shiftOpenTitle
  ///
  /// In ru, this message translates to:
  /// **'Открытие смены'**
  String get shiftOpenTitle;

  /// shiftOpeningCash
  ///
  /// In ru, this message translates to:
  /// **'Размен в кассе, сом'**
  String get shiftOpeningCash;

  /// shiftAlreadyOpen
  ///
  /// In ru, this message translates to:
  /// **'Смена в этой точке уже открыта'**
  String get shiftAlreadyOpen;

  /// shiftClosed
  ///
  /// In ru, this message translates to:
  /// **'Смена не открыта'**
  String get shiftClosed;

  /// shiftClosedCashier
  ///
  /// In ru, this message translates to:
  /// **'Смена не открыта: продавать можно, но наличные не попадут в сверку'**
  String get shiftClosedCashier;

  /// shiftOpenSince
  ///
  /// In ru, this message translates to:
  /// **'Смена с {time}'**
  String shiftOpenSince(String time);

  /// shiftCashInTill
  ///
  /// In ru, this message translates to:
  /// **'Наличных в кассе'**
  String get shiftCashInTill;

  /// shiftClose
  ///
  /// In ru, this message translates to:
  /// **'Закрыть смену'**
  String get shiftClose;

  /// shiftCloseTitle
  ///
  /// In ru, this message translates to:
  /// **'Закрытие смены'**
  String get shiftCloseTitle;

  /// shiftExpected
  ///
  /// In ru, this message translates to:
  /// **'Должно быть'**
  String get shiftExpected;

  /// shiftOwnerNotified
  ///
  /// In ru, this message translates to:
  /// **'Владелец получит уведомление о расхождении.'**
  String get shiftOwnerNotified;

  /// salesHistory
  ///
  /// In ru, this message translates to:
  /// **'Чеки'**
  String get salesHistory;

  /// salesHistoryEmpty
  ///
  /// In ru, this message translates to:
  /// **'Чеков за неделю нет'**
  String get salesHistoryEmpty;

  /// saleRefunded
  ///
  /// In ru, this message translates to:
  /// **'возврат {amount}'**
  String saleRefunded(String amount);

  /// refundReturned
  ///
  /// In ru, this message translates to:
  /// **'возвращено {count}'**
  String refundReturned(int count);

  /// refundTotal
  ///
  /// In ru, this message translates to:
  /// **'Возвращено'**
  String get refundTotal;

  /// refundHow
  ///
  /// In ru, this message translates to:
  /// **'Как вернуть деньги'**
  String get refundHow;

  /// refundPick
  ///
  /// In ru, this message translates to:
  /// **'Отметьте, что возвращают'**
  String get refundPick;

  /// refundAction
  ///
  /// In ru, this message translates to:
  /// **'Оформить возврат'**
  String get refundAction;

  /// refundConfirmTitle
  ///
  /// In ru, this message translates to:
  /// **'Вернуть {amount}?'**
  String refundConfirmTitle(String amount);

  /// refundConfirmBody
  ///
  /// In ru, this message translates to:
  /// **'Деньги: {method}. Товар вернётся на склад.'**
  String refundConfirmBody(String method);

  /// refundDone
  ///
  /// In ru, this message translates to:
  /// **'Возврат оформлен: {amount}'**
  String refundDone(String amount);

  /// refundEmpty
  ///
  /// In ru, this message translates to:
  /// **'Отметьте товар для возврата'**
  String get refundEmpty;

  /// refundTooMany
  ///
  /// In ru, this message translates to:
  /// **'Нельзя вернуть больше, чем продали'**
  String get refundTooMany;

  /// expenseInvalid
  ///
  /// In ru, this message translates to:
  /// **'Укажите сумму расхода'**
  String get expenseInvalid;

  /// expenseSaved
  ///
  /// In ru, this message translates to:
  /// **'Расход записан'**
  String get expenseSaved;

  /// expenseTitle
  ///
  /// In ru, this message translates to:
  /// **'Расход'**
  String get expenseTitle;

  /// expenseAdd
  ///
  /// In ru, this message translates to:
  /// **'Расход'**
  String get expenseAdd;

  /// expenseNote
  ///
  /// In ru, this message translates to:
  /// **'Комментарий (необязательно)'**
  String get expenseNote;

  /// expenseFromTill
  ///
  /// In ru, this message translates to:
  /// **'Если смена открыта, сумма вычтется из наличных кассы.'**
  String get expenseFromTill;

  /// expenseRent
  ///
  /// In ru, this message translates to:
  /// **'Аренда'**
  String get expenseRent;

  /// expenseSalary
  ///
  /// In ru, this message translates to:
  /// **'Зарплата'**
  String get expenseSalary;

  /// expenseTaxi
  ///
  /// In ru, this message translates to:
  /// **'Такси'**
  String get expenseTaxi;

  /// expenseUtilities
  ///
  /// In ru, this message translates to:
  /// **'Коммуналка'**
  String get expenseUtilities;

  /// expenseSupplies
  ///
  /// In ru, this message translates to:
  /// **'Хозтовары'**
  String get expenseSupplies;

  /// expenseOther
  ///
  /// In ru, this message translates to:
  /// **'Другое'**
  String get expenseOther;

  /// expensesTitle
  ///
  /// In ru, this message translates to:
  /// **'Расходы'**
  String get expensesTitle;

  /// expensesMonth
  ///
  /// In ru, this message translates to:
  /// **'За 30 дней'**
  String get expensesMonth;

  /// opsTitle
  ///
  /// In ru, this message translates to:
  /// **'Склад'**
  String get opsTitle;

  /// opsTransfer
  ///
  /// In ru, this message translates to:
  /// **'Перемещение'**
  String get opsTransfer;

  /// opsTransferHint
  ///
  /// In ru, this message translates to:
  /// **'Отправить товар в другую точку'**
  String get opsTransferHint;

  /// opsWriteOff
  ///
  /// In ru, this message translates to:
  /// **'Списание'**
  String get opsWriteOff;

  /// opsWriteOffHint
  ///
  /// In ru, this message translates to:
  /// **'Брак, бой, потеря'**
  String get opsWriteOffHint;

  /// opsCount
  ///
  /// In ru, this message translates to:
  /// **'Ревизия'**
  String get opsCount;

  /// opsCountHint
  ///
  /// In ru, this message translates to:
  /// **'Пересчитать полку и выровнять остатки'**
  String get opsCountHint;

  /// opsIncomingFrom
  ///
  /// In ru, this message translates to:
  /// **'{from} → {to}'**
  String opsIncomingFrom(String from, String to);

  /// opsItems
  ///
  /// In ru, this message translates to:
  /// **'{count} шт.'**
  String opsItems(int count);

  /// opsReceive
  ///
  /// In ru, this message translates to:
  /// **'Принять'**
  String get opsReceive;

  /// opsReceived
  ///
  /// In ru, this message translates to:
  /// **'Товар принят'**
  String get opsReceived;

  /// opsTo
  ///
  /// In ru, this message translates to:
  /// **'Куда'**
  String get opsTo;

  /// opsReason
  ///
  /// In ru, this message translates to:
  /// **'Причина'**
  String get opsReason;

  /// opsScan
  ///
  /// In ru, this message translates to:
  /// **'Сканировать'**
  String get opsScan;

  /// opsPick
  ///
  /// In ru, this message translates to:
  /// **'Из каталога'**
  String get opsPick;

  /// opsEmpty
  ///
  /// In ru, this message translates to:
  /// **'Отсканируйте или выберите товар'**
  String get opsEmpty;

  /// opsSend
  ///
  /// In ru, this message translates to:
  /// **'Отправить'**
  String get opsSend;

  /// opsSent
  ///
  /// In ru, this message translates to:
  /// **'Перемещение отправлено'**
  String get opsSent;

  /// opsPostWriteOff
  ///
  /// In ru, this message translates to:
  /// **'Списать'**
  String get opsPostWriteOff;

  /// opsWrittenOff
  ///
  /// In ru, this message translates to:
  /// **'Списано'**
  String get opsWrittenOff;

  /// opsUnitNotHere
  ///
  /// In ru, this message translates to:
  /// **'Этого телефона нет на складе точки'**
  String get opsUnitNotHere;

  /// opsSameLocation
  ///
  /// In ru, this message translates to:
  /// **'Выберите другую точку'**
  String get opsSameLocation;

  /// opsNotAllowed
  ///
  /// In ru, this message translates to:
  /// **'Только владелец или администратор'**
  String get opsNotAllowed;

  /// opsUnknownCode
  ///
  /// In ru, this message translates to:
  /// **'Код не найден'**
  String get opsUnknownCode;

  /// opsNoUnits
  ///
  /// In ru, this message translates to:
  /// **'В точке нет телефонов этой модели'**
  String get opsNoUnits;

  /// opsReasonDamaged
  ///
  /// In ru, this message translates to:
  /// **'Бой'**
  String get opsReasonDamaged;

  /// opsReasonDefective
  ///
  /// In ru, this message translates to:
  /// **'Брак'**
  String get opsReasonDefective;

  /// opsReasonLost
  ///
  /// In ru, this message translates to:
  /// **'Потеря'**
  String get opsReasonLost;

  /// opsReasonPersonal
  ///
  /// In ru, this message translates to:
  /// **'Для себя'**
  String get opsReasonPersonal;

  /// opsReasonOther
  ///
  /// In ru, this message translates to:
  /// **'Другое'**
  String get opsReasonOther;

  /// opsNote
  ///
  /// In ru, this message translates to:
  /// **'Комментарий'**
  String get opsNote;

  /// opsCountProgress
  ///
  /// In ru, this message translates to:
  /// **'{counted} из {expected}'**
  String opsCountProgress(int counted, int expected);

  /// opsCountFinish
  ///
  /// In ru, this message translates to:
  /// **'Завершить ревизию'**
  String get opsCountFinish;

  /// opsCountMatches
  ///
  /// In ru, this message translates to:
  /// **'Расхождений нет'**
  String get opsCountMatches;

  /// opsCountShortage
  ///
  /// In ru, this message translates to:
  /// **'Недостача: {count} шт. на {amount}'**
  String opsCountShortage(String amount, int count);

  /// opsCountSurplus
  ///
  /// In ru, this message translates to:
  /// **'Излишек: {count} шт. на {amount}'**
  String opsCountSurplus(String amount, int count);

  /// opsCountDone
  ///
  /// In ru, this message translates to:
  /// **'Ревизия проведена'**
  String get opsCountDone;

  /// opsCountEmpty
  ///
  /// In ru, this message translates to:
  /// **'В точке нет товара'**
  String get opsCountEmpty;

  /// opsCountConfirm
  ///
  /// In ru, this message translates to:
  /// **'Провести'**
  String get opsCountConfirm;

  /// opsOnlyManagers
  ///
  /// In ru, this message translates to:
  /// **'Списание и ревизию проводят владелец и администратор'**
  String get opsOnlyManagers;

  /// excelTitle
  ///
  /// In ru, this message translates to:
  /// **'Excel'**
  String get excelTitle;

  /// excelExport
  ///
  /// In ru, this message translates to:
  /// **'Выгрузить'**
  String get excelExport;

  /// excelStock
  ///
  /// In ru, this message translates to:
  /// **'Остатки'**
  String get excelStock;

  /// excelStockHint
  ///
  /// In ru, this message translates to:
  /// **'Товары, цены, количество и IMEI телефонов'**
  String get excelStockHint;

  /// excelSales
  ///
  /// In ru, this message translates to:
  /// **'Продажи за 30 дней'**
  String get excelSales;

  /// excelSalesHint
  ///
  /// In ru, this message translates to:
  /// **'Каждая позиция чека с оплатой и продавцом'**
  String get excelSalesHint;

  /// excelImport
  ///
  /// In ru, this message translates to:
  /// **'Загрузить'**
  String get excelImport;

  /// excelTemplate
  ///
  /// In ru, this message translates to:
  /// **'Шаблон для загрузки'**
  String get excelTemplate;

  /// excelTemplateHint
  ///
  /// In ru, this message translates to:
  /// **'Пустая таблица с нужными колонками'**
  String get excelTemplateHint;

  /// excelPick
  ///
  /// In ru, this message translates to:
  /// **'Выбрать файл .xlsx'**
  String get excelPick;

  /// excelPickHint
  ///
  /// In ru, this message translates to:
  /// **'Новые товары и приход: количество или IMEI телефонов'**
  String get excelPickHint;

  /// excelAllLocations
  ///
  /// In ru, this message translates to:
  /// **'Все точки'**
  String get excelAllLocations;

  /// excelNotXlsx
  ///
  /// In ru, this message translates to:
  /// **'Это не файл Excel (.xlsx)'**
  String get excelNotXlsx;

  /// excelNoProductColumn
  ///
  /// In ru, this message translates to:
  /// **'В первой строке нет колонки «Товар»'**
  String get excelNoProductColumn;

  /// excelNothing
  ///
  /// In ru, this message translates to:
  /// **'В файле нет новых товаров и количества'**
  String get excelNothing;

  /// excelPreview
  ///
  /// In ru, this message translates to:
  /// **'Проверьте перед загрузкой'**
  String get excelPreview;

  /// excelNewProducts
  ///
  /// In ru, this message translates to:
  /// **'Новых товаров: {count}'**
  String excelNewProducts(int count);

  /// excelMatched
  ///
  /// In ru, this message translates to:
  /// **'Уже в каталоге: {count}'**
  String excelMatched(int count);

  /// excelIncoming
  ///
  /// In ru, this message translates to:
  /// **'Придёт на склад: {count} шт.'**
  String excelIncoming(int count);

  /// excelSkipped
  ///
  /// In ru, this message translates to:
  /// **'IMEI уже на складе, пропущено: {count}'**
  String excelSkipped(int count);

  /// excelErrorCount
  ///
  /// In ru, this message translates to:
  /// **'Строк с ошибками: {count}'**
  String excelErrorCount(int count);

  /// excelErrorLine
  ///
  /// In ru, this message translates to:
  /// **'Строка {line}: {reason}'**
  String excelErrorLine(String reason, int line);

  /// excelIssueNoProduct
  ///
  /// In ru, this message translates to:
  /// **'нет названия товара'**
  String get excelIssueNoProduct;

  /// excelIssueBadPrice
  ///
  /// In ru, this message translates to:
  /// **'нет цены или цена не число'**
  String get excelIssueBadPrice;

  /// excelIssueBadQty
  ///
  /// In ru, this message translates to:
  /// **'количество не целое число'**
  String get excelIssueBadQty;

  /// excelIssueBadImei
  ///
  /// In ru, this message translates to:
  /// **'неверный IMEI'**
  String get excelIssueBadImei;

  /// excelIssueDuplicateImei
  ///
  /// In ru, this message translates to:
  /// **'IMEI повторяется в файле'**
  String get excelIssueDuplicateImei;

  /// excelIssueNewVariant
  ///
  /// In ru, this message translates to:
  /// **'новый вариант у товара из каталога: добавьте в карточке товара'**
  String get excelIssueNewVariant;

  /// excelApply
  ///
  /// In ru, this message translates to:
  /// **'Загрузить'**
  String get excelApply;

  /// excelDone
  ///
  /// In ru, this message translates to:
  /// **'Готово: товаров {products}, на склад {received} шт.'**
  String excelDone(int products, int received);

  /// excelReceiptFailed
  ///
  /// In ru, this message translates to:
  /// **'Товары созданы, но приход не проведён: проверьте IMEI'**
  String get excelReceiptFailed;

  /// excelNoCatalogRights
  ///
  /// In ru, this message translates to:
  /// **'Загружать товары может владелец или администратор'**
  String get excelNoCatalogRights;

  /// photoCamera
  ///
  /// In ru, this message translates to:
  /// **'Снять на камеру'**
  String get photoCamera;

  /// photoGallery
  ///
  /// In ru, this message translates to:
  /// **'Выбрать из галереи'**
  String get photoGallery;

  /// photoAdd
  ///
  /// In ru, this message translates to:
  /// **'Добавить фото'**
  String get photoAdd;

  /// photoChange
  ///
  /// In ru, this message translates to:
  /// **'Сменить фото'**
  String get photoChange;

  /// ocrFailed
  ///
  /// In ru, this message translates to:
  /// **'Не удалось распознать снимок'**
  String get ocrFailed;

  /// receiptCostIn
  ///
  /// In ru, this message translates to:
  /// **'Закупка, {symbol}'**
  String receiptCostIn(String symbol);

  /// receiptInSom
  ///
  /// In ru, this message translates to:
  /// **'В сомах'**
  String get receiptInSom;

  /// receiptInUsd
  ///
  /// In ru, this message translates to:
  /// **'В долларах'**
  String get receiptInUsd;

  /// receiptRate
  ///
  /// In ru, this message translates to:
  /// **'Курс доллара'**
  String get receiptRate;

  /// receiptRateInvalid
  ///
  /// In ru, this message translates to:
  /// **'Курс числом: 87,45'**
  String get receiptRateInvalid;

  /// cashierByPrice
  ///
  /// In ru, this message translates to:
  /// **'Цена'**
  String get cashierByPrice;

  /// cashierByPercent
  ///
  /// In ru, this message translates to:
  /// **'Скидка %'**
  String get cashierByPercent;

  /// cashierPercentLabel
  ///
  /// In ru, this message translates to:
  /// **'Скидка, %'**
  String get cashierPercentLabel;

  /// cashierPriceAfterPercent
  ///
  /// In ru, this message translates to:
  /// **'Цена за штуку: {price}'**
  String cashierPriceAfterPercent(String price);

  /// cashierCartDiscount
  ///
  /// In ru, this message translates to:
  /// **'Скидка на весь чек'**
  String get cashierCartDiscount;

  /// cashierClearDiscount
  ///
  /// In ru, this message translates to:
  /// **'Убрать скидки'**
  String get cashierClearDiscount;

  /// cashierDiscountClamped
  ///
  /// In ru, this message translates to:
  /// **'Часть товаров — по минимальной цене: ниже нельзя'**
  String get cashierDiscountClamped;

  /// exchangeAction
  ///
  /// In ru, this message translates to:
  /// **'Обменять на другой товар'**
  String get exchangeAction;

  /// exchangeBanner
  ///
  /// In ru, this message translates to:
  /// **'Обмен: возврат {count} шт. в зачёт {amount}'**
  String exchangeBanner(String amount, int count);

  /// exchangeChange
  ///
  /// In ru, this message translates to:
  /// **'Сдача покупателю наличными: {amount}'**
  String exchangeChange(String amount);

  /// exchangeHint
  ///
  /// In ru, this message translates to:
  /// **'Добавьте новый товар: зачёт уменьшит сумму к оплате'**
  String get exchangeHint;

  /// alertsTitle
  ///
  /// In ru, this message translates to:
  /// **'Тревоги'**
  String get alertsTitle;

  /// alertResolve
  ///
  /// In ru, this message translates to:
  /// **'Решено'**
  String get alertResolve;

  /// alertInventoryShortage
  ///
  /// In ru, this message translates to:
  /// **'Недостача при ревизии'**
  String get alertInventoryShortage;

  /// alertCashDetails
  ///
  /// In ru, this message translates to:
  /// **'Ожидалось {expected}, в кассе {counted}'**
  String alertCashDetails(String expected, String counted);

  /// alertBelowMinDetails
  ///
  /// In ru, this message translates to:
  /// **'Продано за {total}, минимум {min}'**
  String alertBelowMinDetails(String total, String min);

  /// alertSumDetails
  ///
  /// In ru, this message translates to:
  /// **'Сумма {amount}'**
  String alertSumDetails(String amount);

  /// alertShortageDetails
  ///
  /// In ru, this message translates to:
  /// **'На {amount}, не хватает {qty} шт.'**
  String alertShortageDetails(String amount, int qty);

  /// auditTitle
  ///
  /// In ru, this message translates to:
  /// **'Журнал действий'**
  String get auditTitle;

  /// auditSale
  ///
  /// In ru, this message translates to:
  /// **'Продажа'**
  String get auditSale;

  /// auditSaleLine
  ///
  /// In ru, this message translates to:
  /// **'Строка чека'**
  String get auditSaleLine;

  /// auditPayment
  ///
  /// In ru, this message translates to:
  /// **'Оплата'**
  String get auditPayment;

  /// auditRefund
  ///
  /// In ru, this message translates to:
  /// **'Возврат'**
  String get auditRefund;

  /// auditTradeIn
  ///
  /// In ru, this message translates to:
  /// **'Trade-in'**
  String get auditTradeIn;

  /// auditUnit
  ///
  /// In ru, this message translates to:
  /// **'Телефон'**
  String get auditUnit;

  /// auditCost
  ///
  /// In ru, this message translates to:
  /// **'Себестоимость'**
  String get auditCost;

  /// auditProduct
  ///
  /// In ru, this message translates to:
  /// **'Товар'**
  String get auditProduct;

  /// auditMember
  ///
  /// In ru, this message translates to:
  /// **'Сотрудник'**
  String get auditMember;

  /// auditShift
  ///
  /// In ru, this message translates to:
  /// **'Смена'**
  String get auditShift;

  /// auditDebt
  ///
  /// In ru, this message translates to:
  /// **'Долг'**
  String get auditDebt;

  /// auditExpense
  ///
  /// In ru, this message translates to:
  /// **'Расход'**
  String get auditExpense;

  /// auditReceipt
  ///
  /// In ru, this message translates to:
  /// **'Приход'**
  String get auditReceipt;

  /// auditTransfer
  ///
  /// In ru, this message translates to:
  /// **'Перемещение'**
  String get auditTransfer;

  /// auditWriteOff
  ///
  /// In ru, this message translates to:
  /// **'Списание'**
  String get auditWriteOff;

  /// auditInventory
  ///
  /// In ru, this message translates to:
  /// **'Ревизия'**
  String get auditInventory;

  /// auditRate
  ///
  /// In ru, this message translates to:
  /// **'Курс'**
  String get auditRate;

  /// auditInsert
  ///
  /// In ru, this message translates to:
  /// **'создано'**
  String get auditInsert;

  /// auditUpdate
  ///
  /// In ru, this message translates to:
  /// **'изменено'**
  String get auditUpdate;

  /// auditDelete
  ///
  /// In ru, this message translates to:
  /// **'удалено'**
  String get auditDelete;

  /// auditSystem
  ///
  /// In ru, this message translates to:
  /// **'Система'**
  String get auditSystem;

  /// auditOffline
  ///
  /// In ru, this message translates to:
  /// **'Журнал открывается только с интернетом'**
  String get auditOffline;

  /// auditNotAllowed
  ///
  /// In ru, this message translates to:
  /// **'Журнал видит только владелец и администратор'**
  String get auditNotAllowed;

  /// auditEmpty
  ///
  /// In ru, this message translates to:
  /// **'Записей пока нет'**
  String get auditEmpty;

  /// commonRetry
  ///
  /// In ru, this message translates to:
  /// **'Повторить'**
  String get commonRetry;

  /// catalogFoundInBase
  ///
  /// In ru, this message translates to:
  /// **'Название из общей базы штрихкодов — проверьте и добавьте цену'**
  String get catalogFoundInBase;

  /// exchangeReplaceTitle
  ///
  /// In ru, this message translates to:
  /// **'В кассе уже идёт обмен'**
  String get exchangeReplaceTitle;

  /// exchangeReplaceBody
  ///
  /// In ru, this message translates to:
  /// **'Начатый обмен и его новый чек будут сброшены. Начать новый обмен?'**
  String get exchangeReplaceBody;

  /// exchangeReplace
  ///
  /// In ru, this message translates to:
  /// **'Начать новый'**
  String get exchangeReplace;

  /// refundDebtBody
  ///
  /// In ru, this message translates to:
  /// **'Чек был в долг: {debt} гасит долг покупателя. Выдать {cash} ({method}). Товар вернётся на склад.'**
  String refundDebtBody(String debt, String cash, String method);

  /// syncRejected
  ///
  /// In ru, this message translates to:
  /// **'Сервер не принял операций: {count}'**
  String syncRejected(int count);

  /// rejectedTitle
  ///
  /// In ru, this message translates to:
  /// **'Не принято сервером'**
  String get rejectedTitle;

  /// rejectedBody
  ///
  /// In ru, this message translates to:
  /// **'Эти операции не попали в учёт: сервер их отклонил. Проверьте и проведите заново, если нужно.'**
  String get rejectedBody;

  /// rejectedClear
  ///
  /// In ru, this message translates to:
  /// **'Понятно, скрыть'**
  String get rejectedClear;

  /// rejectedSale
  ///
  /// In ru, this message translates to:
  /// **'Продажа'**
  String get rejectedSale;

  /// rejectedRefund
  ///
  /// In ru, this message translates to:
  /// **'Возврат'**
  String get rejectedRefund;

  /// rejectedExchange
  ///
  /// In ru, this message translates to:
  /// **'Обмен'**
  String get rejectedExchange;

  /// rejectedDebt
  ///
  /// In ru, this message translates to:
  /// **'Оплата долга'**
  String get rejectedDebt;

  /// rejectedShift
  ///
  /// In ru, this message translates to:
  /// **'Смена'**
  String get rejectedShift;

  /// rejectedStock
  ///
  /// In ru, this message translates to:
  /// **'Складской документ'**
  String get rejectedStock;

  /// rejectedOther
  ///
  /// In ru, this message translates to:
  /// **'Изменение данных'**
  String get rejectedOther;

  /// navToday
  ///
  /// In ru, this message translates to:
  /// **'Сегодня'**
  String get navToday;

  /// navMoney
  ///
  /// In ru, this message translates to:
  /// **'Деньги'**
  String get navMoney;

  /// navNewSale
  ///
  /// In ru, this message translates to:
  /// **'Новая продажа'**
  String get navNewSale;

  /// homeAllGood
  ///
  /// In ru, this message translates to:
  /// **'Всё сходится'**
  String get homeAllGood;

  /// homeAllGoodButOne
  ///
  /// In ru, this message translates to:
  /// **'Всё сходится, кроме одного'**
  String get homeAllGoodButOne;

  /// homeQuestions
  ///
  /// In ru, this message translates to:
  /// **'Требует решения: {count}'**
  String homeQuestions(int count);

  /// homeRevenueToday
  ///
  /// In ru, this message translates to:
  /// **'Выручка сегодня'**
  String get homeRevenueToday;

  /// homeProfitShort
  ///
  /// In ru, this message translates to:
  /// **'прибыль'**
  String get homeProfitShort;

  /// homeChecksShort
  ///
  /// In ru, this message translates to:
  /// **'продаж'**
  String get homeChecksShort;

  /// homeCashOk
  ///
  /// In ru, this message translates to:
  /// **'Касса сходится до сома'**
  String get homeCashOk;

  /// homeCashExpected
  ///
  /// In ru, this message translates to:
  /// **'в кассе должно быть {amount}'**
  String homeCashExpected(String amount);

  /// homeNoShiftHint
  ///
  /// In ru, this message translates to:
  /// **'Откройте смену в кассе: Ordo будет сверять наличные вживую'**
  String get homeNoShiftHint;

  /// homeDecide
  ///
  /// In ru, this message translates to:
  /// **'Требует решения'**
  String get homeDecide;

  /// homeOk
  ///
  /// In ru, this message translates to:
  /// **'Всё в порядке'**
  String get homeOk;

  /// homeCall
  ///
  /// In ru, this message translates to:
  /// **'Позвонить'**
  String get homeCall;

  /// homeActions
  ///
  /// In ru, this message translates to:
  /// **'Быстрые действия'**
  String get homeActions;

  /// spaceTitle
  ///
  /// In ru, this message translates to:
  /// **'Куда перейти'**
  String get spaceTitle;

  /// spaceMyShops
  ///
  /// In ru, this message translates to:
  /// **'Мои магазины · Ordo CRM'**
  String get spaceMyShops;

  /// spaceForMe
  ///
  /// In ru, this message translates to:
  /// **'Для себя'**
  String get spaceForMe;

  /// spaceMarket
  ///
  /// In ru, this message translates to:
  /// **'Ordo Market'**
  String get spaceMarket;

  /// spaceMarketHint
  ///
  /// In ru, this message translates to:
  /// **'купить, забронировать, гарантия'**
  String get spaceMarketHint;

  /// spaceTorg
  ///
  /// In ru, this message translates to:
  /// **'Ordo Торг'**
  String get spaceTorg;

  /// spaceTorgHint
  ///
  /// In ru, this message translates to:
  /// **'скажите, что нужно — магазины поборются'**
  String get spaceTorgHint;

  /// spaceOwner
  ///
  /// In ru, this message translates to:
  /// **'владелец'**
  String get spaceOwner;

  /// spaceStaff
  ///
  /// In ru, this message translates to:
  /// **'сотрудник'**
  String get spaceStaff;

  /// peopleTitle
  ///
  /// In ru, this message translates to:
  /// **'Люди'**
  String get peopleTitle;

  /// peopleTeam
  ///
  /// In ru, this message translates to:
  /// **'Команда'**
  String get peopleTeam;

  /// peopleAlerts
  ///
  /// In ru, this message translates to:
  /// **'Тревоги'**
  String get peopleAlerts;

  /// peopleTools
  ///
  /// In ru, this message translates to:
  /// **'Склад и инструменты'**
  String get peopleTools;

  /// peopleSettings
  ///
  /// In ru, this message translates to:
  /// **'Настройки'**
  String get peopleSettings;

  /// moneyTitle
  ///
  /// In ru, this message translates to:
  /// **'Деньги'**
  String get moneyTitle;

  /// moneyReports
  ///
  /// In ru, this message translates to:
  /// **'Отчёты'**
  String get moneyReports;

  /// moneyOwedToYou
  ///
  /// In ru, this message translates to:
  /// **'Вам должны'**
  String get moneyOwedToYou;

  /// currencySom
  ///
  /// In ru, this message translates to:
  /// **'сом'**
  String get currencySom;

  /// cashierChange
  ///
  /// In ru, this message translates to:
  /// **'сдача {amount}'**
  String cashierChange(String amount);

  /// cashierCustomerChip
  ///
  /// In ru, this message translates to:
  /// **'Клиент'**
  String get cashierCustomerChip;

  /// cashierDiscountChip
  ///
  /// In ru, this message translates to:
  /// **'Скидка'**
  String get cashierDiscountChip;

  /// cashierSubmit
  ///
  /// In ru, this message translates to:
  /// **'Провести'**
  String get cashierSubmit;

  /// saleDoneSold
  ///
  /// In ru, this message translates to:
  /// **'Продано'**
  String get saleDoneSold;

  /// saleReceiptTo
  ///
  /// In ru, this message translates to:
  /// **'Чек покупателю'**
  String get saleReceiptTo;

  /// saleUndoHint
  ///
  /// In ru, this message translates to:
  /// **'Ошиблись? Продажу можно вернуть'**
  String get saleUndoHint;

  /// saleUndo
  ///
  /// In ru, this message translates to:
  /// **'Вернуть'**
  String get saleUndo;

  /// saleUndone
  ///
  /// In ru, this message translates to:
  /// **'Продажа возвращена, чек снова в кассе'**
  String get saleUndone;

  /// saleWarrantyUntil
  ///
  /// In ru, this message translates to:
  /// **'Гарантия {title} до {date}'**
  String saleWarrantyUntil(String title, String date);

  /// goodsTitle
  ///
  /// In ru, this message translates to:
  /// **'Склад'**
  String get goodsTitle;

  /// goodsFilterInStock
  ///
  /// In ru, this message translates to:
  /// **'В наличии'**
  String get goodsFilterInStock;

  /// goodsFilterLow
  ///
  /// In ru, this message translates to:
  /// **'Мало'**
  String get goodsFilterLow;

  /// goodsFilterStale
  ///
  /// In ru, this message translates to:
  /// **'Залежался'**
  String get goodsFilterStale;

  /// goodsFilterTradeIn
  ///
  /// In ru, this message translates to:
  /// **'Trade-in'**
  String get goodsFilterTradeIn;

  /// goodsBadgeLow
  ///
  /// In ru, this message translates to:
  /// **'Мало'**
  String get goodsBadgeLow;

  /// goodsDaysOnShelf
  ///
  /// In ru, this message translates to:
  /// **'лежит {count} дн.'**
  String goodsDaysOnShelf(int count);

  /// goodsFromTradeIn
  ///
  /// In ru, this message translates to:
  /// **'из trade-in: {count}'**
  String goodsFromTradeIn(int count);

  /// goodsOutOfStock
  ///
  /// In ru, this message translates to:
  /// **'нет в наличии'**
  String get goodsOutOfStock;

  /// goodsEmptyTitle
  ///
  /// In ru, this message translates to:
  /// **'Склад пока пуст'**
  String get goodsEmptyTitle;

  /// goodsEmptyText
  ///
  /// In ru, this message translates to:
  /// **'Примите партию: отсканируйте коробки или сфотографируйте накладную'**
  String get goodsEmptyText;

  /// reportsTitle
  ///
  /// In ru, this message translates to:
  /// **'Отчёты'**
  String get reportsTitle;

  /// reportsDay
  ///
  /// In ru, this message translates to:
  /// **'День'**
  String get reportsDay;

  /// reportsWeek
  ///
  /// In ru, this message translates to:
  /// **'Неделя'**
  String get reportsWeek;

  /// reportsMonth
  ///
  /// In ru, this message translates to:
  /// **'Месяц'**
  String get reportsMonth;

  /// reportsRevenue
  ///
  /// In ru, this message translates to:
  /// **'Выручка'**
  String get reportsRevenue;

  /// reportsVsPrevious
  ///
  /// In ru, this message translates to:
  /// **'{change} к прошлому периоду'**
  String reportsVsPrevious(String change);

  /// reportsNoPrevious
  ///
  /// In ru, this message translates to:
  /// **'Прошлого периода для сравнения нет'**
  String get reportsNoPrevious;

  /// moneyNextDue
  ///
  /// In ru, this message translates to:
  /// **'следующий {date}'**
  String moneyNextDue(String date);

  /// closeCountLabel
  ///
  /// In ru, this message translates to:
  /// **'Насчитали наличными'**
  String get closeCountLabel;

  /// closeReasonTitle
  ///
  /// In ru, this message translates to:
  /// **'Почему не сошлось?'**
  String get closeReasonTitle;

  /// closeReasonChange
  ///
  /// In ru, this message translates to:
  /// **'Сдача'**
  String get closeReasonChange;

  /// Строка расчёта «Должно быть» при закрытии смены
  ///
  /// In ru, this message translates to:
  /// **'Размен утром'**
  String get closeFromOpening;

  /// Строка расчёта «Должно быть» при закрытии смены
  ///
  /// In ru, this message translates to:
  /// **'Продажи наличными'**
  String get closeFromSales;

  /// Строка расчёта «Должно быть» при закрытии смены
  ///
  /// In ru, this message translates to:
  /// **'Долги наличными'**
  String get closeFromDebts;

  /// Строка расчёта «Должно быть» при закрытии смены
  ///
  /// In ru, this message translates to:
  /// **'Возвраты'**
  String get closeFromRefunds;

  /// Строка расчёта «Должно быть» при закрытии смены
  ///
  /// In ru, this message translates to:
  /// **'Расходы'**
  String get closeFromExpenses;

  /// telegramTitle
  ///
  /// In ru, this message translates to:
  /// **'Отчёт в Telegram'**
  String get telegramTitle;

  /// telegramOn
  ///
  /// In ru, this message translates to:
  /// **'подключён'**
  String get telegramOn;

  /// telegramConnect
  ///
  /// In ru, this message translates to:
  /// **'Подключить'**
  String get telegramConnect;

  /// telegramHint
  ///
  /// In ru, this message translates to:
  /// **'Тревоги сразу, итог дня в 21:00: выручка, прибыль, касса, долги.'**
  String get telegramHint;

  /// telegramOpenBot
  ///
  /// In ru, this message translates to:
  /// **'Откроется бот Ordo. Нажмите в нём «Start» — через минуту здесь будет «подключён».'**
  String get telegramOpenBot;

  /// telegramDisconnect
  ///
  /// In ru, this message translates to:
  /// **'Отключить'**
  String get telegramDisconnect;

  /// telegramNotConfigured
  ///
  /// In ru, this message translates to:
  /// **'Бот Ordo ещё не запущен. Скоро заработает.'**
  String get telegramNotConfigured;

  /// telegramNotAllowed
  ///
  /// In ru, this message translates to:
  /// **'Отчёт с прибылью подключает только владелец'**
  String get telegramNotAllowed;

  /// telegramOffline
  ///
  /// In ru, this message translates to:
  /// **'Нет связи. Подключить Telegram можно только онлайн'**
  String get telegramOffline;

  /// closeReasonExpense
  ///
  /// In ru, this message translates to:
  /// **'Расход без чека'**
  String get closeReasonExpense;

  /// closeReasonReceipt
  ///
  /// In ru, this message translates to:
  /// **'Ошибка в чеке'**
  String get closeReasonReceipt;

  /// closeReasonUnknown
  ///
  /// In ru, this message translates to:
  /// **'Не знаю'**
  String get closeReasonUnknown;

  /// closeNoteHint
  ///
  /// In ru, this message translates to:
  /// **'Пара слов для владельца'**
  String get closeNoteHint;

  /// closeShort
  ///
  /// In ru, this message translates to:
  /// **'Не хватает {amount}'**
  String closeShort(String amount);

  /// closeOver
  ///
  /// In ru, this message translates to:
  /// **'Лишние {amount}'**
  String closeOver(String amount);

  /// closeDone
  ///
  /// In ru, this message translates to:
  /// **'Смена закрыта'**
  String get closeDone;

  /// closeDoneMismatch
  ///
  /// In ru, this message translates to:
  /// **'Смена закрыта. Владелец увидит расхождение и причину'**
  String get closeDoneMismatch;

  /// closeByMethod
  ///
  /// In ru, this message translates to:
  /// **'Оплаты за смену'**
  String get closeByMethod;

  /// unitHistory
  ///
  /// In ru, this message translates to:
  /// **'История'**
  String get unitHistory;

  /// unitEventReceived
  ///
  /// In ru, this message translates to:
  /// **'Пришёл на склад'**
  String get unitEventReceived;

  /// unitEventTradeIn
  ///
  /// In ru, this message translates to:
  /// **'Принят в trade-in'**
  String get unitEventTradeIn;

  /// unitEventTransferSent
  ///
  /// In ru, this message translates to:
  /// **'Отправлен в другую точку'**
  String get unitEventTransferSent;

  /// unitEventTransferReceived
  ///
  /// In ru, this message translates to:
  /// **'Принят в точке'**
  String get unitEventTransferReceived;

  /// unitEventSold
  ///
  /// In ru, this message translates to:
  /// **'Продан'**
  String get unitEventSold;

  /// unitEventReturned
  ///
  /// In ru, this message translates to:
  /// **'Возврат'**
  String get unitEventReturned;

  /// Подзаголовок входа
  ///
  /// In ru, this message translates to:
  /// **'Пришлём код в WhatsApp. Пароль не нужен.'**
  String get signInSubtitle;

  /// Подсказка под клетками кода
  ///
  /// In ru, this message translates to:
  /// **'Код вставится сам из SMS'**
  String get signInCodeAutofill;

  /// Таймер до повторной отправки кода
  ///
  /// In ru, this message translates to:
  /// **'Ещё раз через {time}'**
  String signInResendIn(String time);

  /// Повторная отправка кода
  ///
  /// In ru, this message translates to:
  /// **'Отправить ещё раз'**
  String get signInResend;

  /// Согласие с условиями
  ///
  /// In ru, this message translates to:
  /// **'Продолжая, вы принимаете условия и политику данных'**
  String get signInTerms;

  /// Ошибка: код не полный
  ///
  /// In ru, this message translates to:
  /// **'Введите все 6 цифр'**
  String get signInErrorCodeIncomplete;

  /// Назад на шаг
  ///
  /// In ru, this message translates to:
  /// **'Назад'**
  String get onboardingBack;

  /// Номер шага
  ///
  /// In ru, this message translates to:
  /// **'Шаг {step} из {total}'**
  String onboardingStepOf(int step, int total);

  /// Заголовок выбора ниши
  ///
  /// In ru, this message translates to:
  /// **'Что вы продаёте?'**
  String get onboardingNicheTitle;

  /// Пояснение выбора ниши
  ///
  /// In ru, this message translates to:
  /// **'От этого зависят поля товара и касса. Поменять можно потом.'**
  String get onboardingNicheSubtitle;

  /// Значок недоступной ниши
  ///
  /// In ru, this message translates to:
  /// **'Скоро'**
  String get onboardingNicheSoon;

  /// Пояснение ниши техники
  ///
  /// In ru, this message translates to:
  /// **'Учёт по IMEI, trade-in, гарантия, рассрочка'**
  String get nicheElectronicsHint;

  /// Пояснение ниши одежды
  ///
  /// In ru, this message translates to:
  /// **'Размеры, цвета, сезонность'**
  String get nicheClothingHint;

  /// Пояснение ниши рынка
  ///
  /// In ru, this message translates to:
  /// **'Опт и розница, долги поставщиков'**
  String get nicheMarketHint;

  /// Пояснение ниши продуктов
  ///
  /// In ru, this message translates to:
  /// **'Сроки годности, весовой товар'**
  String get nicheGroceryHint;

  /// Переход к следующему шагу
  ///
  /// In ru, this message translates to:
  /// **'Дальше'**
  String get onboardingNext;

  /// Подпись выбора места
  ///
  /// In ru, this message translates to:
  /// **'Где находится'**
  String get onboardingPlace;

  /// Чип ЦУМ
  ///
  /// In ru, this message translates to:
  /// **'ЦУМ'**
  String get onboardingPlaceTsum;

  /// Чип Old Bishkek
  ///
  /// In ru, this message translates to:
  /// **'Old Bishkek'**
  String get onboardingPlaceOldBishkek;

  /// Чип другого места
  ///
  /// In ru, this message translates to:
  /// **'Другое'**
  String get onboardingPlaceOther;

  /// Поле этажа и бутика
  ///
  /// In ru, this message translates to:
  /// **'Этаж и бутик'**
  String get onboardingSpot;

  /// Пример этажа и бутика
  ///
  /// In ru, this message translates to:
  /// **'3 этаж, бутик 314'**
  String get onboardingSpotHint;

  /// Подсказка под этажом
  ///
  /// In ru, this message translates to:
  /// **'По этому адресу покупатели найдут вас на схеме этажа в Market'**
  String get onboardingSpotHelper;

  /// Подсказка о приглашении продавца
  ///
  /// In ru, this message translates to:
  /// **'Продавца пригласите в разделе «Люди»: он войдёт по номеру и сразу увидит кассу. Закупочные цены и прибыль ему не видны.'**
  String get onboardingInviteLater;

  /// Создать магазин и открыть кассу
  ///
  /// In ru, this message translates to:
  /// **'Открыть кассу'**
  String get onboardingOpenCashier;

  /// Создать магазин и открыть приход
  ///
  /// In ru, this message translates to:
  /// **'Сначала принять товар'**
  String get onboardingReceiveFirst;

  /// Сколько штук продано
  ///
  /// In ru, this message translates to:
  /// **'{count} шт'**
  String reportsQty(int count);

  /// Число чеков продавца
  ///
  /// In ru, this message translates to:
  /// **'{count, plural, one{{count} чек} few{{count} чека} other{{count} чеков}}'**
  String reportsChecks(int count);

  /// Отмены продавца за день
  ///
  /// In ru, this message translates to:
  /// **'{count, plural, one{{count} отмена за день} few{{count} отмены за день} other{{count} отмен за день}}'**
  String reportsRefundsDay(int count);

  /// Отмены продавца за неделю
  ///
  /// In ru, this message translates to:
  /// **'{count, plural, one{{count} отмена за неделю} few{{count} отмены за неделю} other{{count} отмен за неделю}}'**
  String reportsRefundsWeek(int count);

  /// Отмены продавца за месяц
  ///
  /// In ru, this message translates to:
  /// **'{count, plural, one{{count} отмена за месяц} few{{count} отмены за месяц} other{{count} отмен за месяц}}'**
  String reportsRefundsMonth(int count);

  /// Продавец без имени в профиле
  ///
  /// In ru, this message translates to:
  /// **'Без имени'**
  String get reportsNoName;

  /// Товар без названия
  ///
  /// In ru, this message translates to:
  /// **'Товар без названия'**
  String get reportsUnknownItem;

  /// Пустой список прихода
  ///
  /// In ru, this message translates to:
  /// **'Наведите на коробку: модель и IMEI встанут в список сами'**
  String get receiptEmptyHint;

  /// Ручной ввод кода
  ///
  /// In ru, this message translates to:
  /// **'Вручную'**
  String get receiptManualEntry;

  /// Перейти к проверке прихода
  ///
  /// In ru, this message translates to:
  /// **'Дальше · {count}'**
  String receiptDone(int count);

  /// Повторный IMEI
  ///
  /// In ru, this message translates to:
  /// **'Уже на складе'**
  String get receiptRepeatTitle;

  /// Ошибка скана
  ///
  /// In ru, this message translates to:
  /// **'Не добавлено'**
  String get receiptErrorTitle;

  /// Назад к сканеру
  ///
  /// In ru, this message translates to:
  /// **'Сканер'**
  String get receiptBackToScanner;

  /// Заголовок проверки прихода
  ///
  /// In ru, this message translates to:
  /// **'Проверьте приход'**
  String get receiptReviewTitle;

  /// Число строк прихода
  ///
  /// In ru, this message translates to:
  /// **'{count, plural, one{{count} строка} few{{count} строки} other{{count} строк}}'**
  String receiptReviewLines(int count);

  /// Раздел строк без цены
  ///
  /// In ru, this message translates to:
  /// **'Нужен взгляд · {count}'**
  String receiptReviewNeedsLook(int count);

  /// Раздел готовых строк
  ///
  /// In ru, this message translates to:
  /// **'Всё верно · {count}'**
  String receiptReviewAllGood(int count);

  /// Количество и цена
  ///
  /// In ru, this message translates to:
  /// **'{count} шт · по {price}'**
  String receiptReviewQtyAt(int count, String price);

  /// Строка без цены
  ///
  /// In ru, this message translates to:
  /// **'Нет закупочной цены · {count} шт'**
  String receiptReviewNoCost(int count);

  /// Итог прихода
  ///
  /// In ru, this message translates to:
  /// **'Итого по закупке'**
  String get receiptReviewTotal;

  /// Провести приход
  ///
  /// In ru, this message translates to:
  /// **'Принять {count} шт'**
  String receiptAccept(int count);

  /// IMEI повторно в текущей пачке
  ///
  /// In ru, this message translates to:
  /// **'Уже в приходе'**
  String get receiptRepeatBatchTitle;

  /// Назад
  ///
  /// In ru, this message translates to:
  /// **'Назад'**
  String get opsBack;

  /// Хвост IMEI
  ///
  /// In ru, this message translates to:
  /// **'IMEI …{tail}'**
  String opsImeiTail(String tail);

  /// Уменьшить количество
  ///
  /// In ru, this message translates to:
  /// **'Меньше'**
  String get opsLess;

  /// Увеличить количество
  ///
  /// In ru, this message translates to:
  /// **'Больше'**
  String get opsMore;

  /// Счётчик в шторке сканера
  ///
  /// In ru, this message translates to:
  /// **'Добавлено · {count}'**
  String opsScannedCount(int count);

  /// Подсказка в шторке сканера
  ///
  /// In ru, this message translates to:
  /// **'Наводите на штрихкоды и IMEI подряд'**
  String get opsScanHint;

  /// Раздел входящих перемещений
  ///
  /// In ru, this message translates to:
  /// **'Ждут приёмки · {count}'**
  String opsIncomingCount(int count);

  /// Раздел действий склада
  ///
  /// In ru, this message translates to:
  /// **'Что сделать'**
  String get opsActions;

  /// Откуда перемещение или списание
  ///
  /// In ru, this message translates to:
  /// **'Из точки: {name}'**
  String opsFrom(String name);

  /// Отправить перемещение
  ///
  /// In ru, this message translates to:
  /// **'Отправить {count} шт'**
  String opsSendCount(int count);

  /// Провести списание
  ///
  /// In ru, this message translates to:
  /// **'Списать {count} шт'**
  String opsWriteOffCount(int count);

  /// Нет точки назначения
  ///
  /// In ru, this message translates to:
  /// **'Других точек нет. Добавьте точку в «Люди»'**
  String get opsNoTargets;

  /// Раздел строк документа
  ///
  /// In ru, this message translates to:
  /// **'Товары · {count}'**
  String opsItemsSection(int count);

  /// Скан коробки вместо IMEI
  ///
  /// In ru, this message translates to:
  /// **'Это коробка телефона. Сканируйте IMEI'**
  String get opsScanImei;

  /// Фильтр ревизии: все
  ///
  /// In ru, this message translates to:
  /// **'Все'**
  String get opsCountFilterAll;

  /// Фильтр ревизии: не найдено
  ///
  /// In ru, this message translates to:
  /// **'Не найдено'**
  String get opsCountFilterMissing;

  /// Фильтр ревизии: расхождения
  ///
  /// In ru, this message translates to:
  /// **'Расхождения'**
  String get opsCountFilterDiff;

  /// Пустой фильтр ревизии
  ///
  /// In ru, this message translates to:
  /// **'Здесь пусто: всё найдено'**
  String get opsCountFilterEmpty;

  /// Подпись прогресса ревизии
  ///
  /// In ru, this message translates to:
  /// **'Отмечено'**
  String get opsCountMarked;

  /// Недостача в плите
  ///
  /// In ru, this message translates to:
  /// **'Не хватает'**
  String get opsCountShort;

  /// Излишек в плите
  ///
  /// In ru, this message translates to:
  /// **'Лишнее'**
  String get opsCountExtra;

  /// Количество и сумма
  ///
  /// In ru, this message translates to:
  /// **'{count} шт · {amount}'**
  String opsCountQtySum(int count, String amount);

  /// Отмечено из ожидаемого в строке
  ///
  /// In ru, this message translates to:
  /// **'{counted} из {expected}'**
  String opsCountOf(int counted, int expected);

  /// Пояснение итога ревизии
  ///
  /// In ru, this message translates to:
  /// **'Остатки выровняются по пересчёту. Суммы — по цене продажи.'**
  String get opsCountConfirmHint;

  /// Вернуться к ревизии
  ///
  /// In ru, this message translates to:
  /// **'Считать дальше'**
  String get opsCountKeepGoing;

  /// Надзаголовок маркета
  ///
  /// In ru, this message translates to:
  /// **'Market · Бишкек'**
  String get marketCity;

  /// Вкладка и заголовок поиска
  ///
  /// In ru, this message translates to:
  /// **'Найти'**
  String get marketFind;

  /// Вкладка и заголовок «Мои»
  ///
  /// In ru, this message translates to:
  /// **'Мои'**
  String get marketMine;

  /// Кнопка назад в маркете
  ///
  /// In ru, this message translates to:
  /// **'Назад'**
  String get marketBack;

  /// Раздел популярного
  ///
  /// In ru, this message translates to:
  /// **'Чаще всего ищут'**
  String get marketPopular;

  /// Раздел результатов поиска
  ///
  /// In ru, this message translates to:
  /// **'Нашли'**
  String get marketResults;

  /// Раздел trade-in на главной
  ///
  /// In ru, this message translates to:
  /// **'Продать свой'**
  String get marketSellOwn;

  /// Сколько магазинов
  ///
  /// In ru, this message translates to:
  /// **'{count, plural, one{{count} магазин} few{{count} магазина} other{{count} магазинов}}'**
  String marketShopsCount(int count);

  /// Товар и цена брони
  ///
  /// In ru, this message translates to:
  /// **'{title} · {price}'**
  String marketOrderLine(String title, String price);

  /// Подпись кода брони
  ///
  /// In ru, this message translates to:
  /// **'код'**
  String get marketCode;

  /// Сортировка по цене
  ///
  /// In ru, this message translates to:
  /// **'Дешевле'**
  String get marketSortCheaper;

  /// Сортировка по количеству
  ///
  /// In ru, this message translates to:
  /// **'Больше в наличии'**
  String get marketSortInStock;

  /// Бейдж лучшей цены
  ///
  /// In ru, this message translates to:
  /// **'Лучшая'**
  String get marketBest;

  /// Ссылка на магазин
  ///
  /// In ru, this message translates to:
  /// **'О магазине {name}'**
  String marketAboutShop(String name);

  /// Пояснение наличия
  ///
  /// In ru, this message translates to:
  /// **'Наличие обновляется с кассы магазина.'**
  String get marketLiveHint;

  /// Раздел витрины магазина
  ///
  /// In ru, this message translates to:
  /// **'Что есть сейчас · {count} шт'**
  String marketShopNow(int count);

  /// Строка оплаты брони
  ///
  /// In ru, this message translates to:
  /// **'Оплата при получении'**
  String get orderPayTitle;

  /// Пустые «Мои»
  ///
  /// In ru, this message translates to:
  /// **'Здесь появятся брони, гарантии и покупки'**
  String get marketMineEmptyHint;

  /// Раздел гарантий
  ///
  /// In ru, this message translates to:
  /// **'Гарантии'**
  String get marketWarranties;

  /// Строка гарантии
  ///
  /// In ru, this message translates to:
  /// **'{name} · IMEI …{tail}'**
  String marketWarrantyItem(String name, String tail);

  /// Срок гарантии
  ///
  /// In ru, this message translates to:
  /// **'до {date} · {shop}'**
  String marketWarrantyTill(String date, String shop);

  /// Раздел истории
  ///
  /// In ru, this message translates to:
  /// **'Покупки'**
  String get marketHistory;

  /// Заголовок списка чатов
  ///
  /// In ru, this message translates to:
  /// **'Сообщения'**
  String get chatTitle;

  /// Назад из чатов
  ///
  /// In ru, this message translates to:
  /// **'Назад'**
  String get chatBack;

  /// Новый чат
  ///
  /// In ru, this message translates to:
  /// **'Новый чат'**
  String get chatNew;

  /// Пустой список чатов
  ///
  /// In ru, this message translates to:
  /// **'Пока нет переписки'**
  String get chatEmpty;

  /// Подсказка пустых чатов
  ///
  /// In ru, this message translates to:
  /// **'Напишите коллеге или дождитесь покупателя из Market'**
  String get chatEmptyHint;

  /// Подсказка покупателю
  ///
  /// In ru, this message translates to:
  /// **'Напишите магазину с его страницы или найдите человека по номеру телефона'**
  String get chatEmptyBuyerHint;

  /// Пояснение про клиентов
  ///
  /// In ru, this message translates to:
  /// **'Клиенты пишут вам из Ordo Market. Их номер виден только после покупки.'**
  String get chatClientsNote;

  /// Покупатель без имени
  ///
  /// In ru, this message translates to:
  /// **'Покупатель'**
  String get chatBuyer;

  /// Группа
  ///
  /// In ru, this message translates to:
  /// **'Группа'**
  String get chatGroup;

  /// Участник без имени
  ///
  /// In ru, this message translates to:
  /// **'Без имени'**
  String get chatNoName;

  /// Подзаголовок у покупателя
  ///
  /// In ru, this message translates to:
  /// **'Магазин ответит здесь'**
  String get chatShopReplies;

  /// Подзаголовок клиента
  ///
  /// In ru, this message translates to:
  /// **'Пишет из Market'**
  String get chatFromMarket;

  /// Участники группы
  ///
  /// In ru, this message translates to:
  /// **'{count, plural, one{{count} участник} few{{count} участника} other{{count} участников}}'**
  String chatMembers(int count);

  /// Подзаголовок личного чата
  ///
  /// In ru, this message translates to:
  /// **'Коллега'**
  String get chatColleague;

  /// Вчера
  ///
  /// In ru, this message translates to:
  /// **'вчера'**
  String get chatYesterday;

  /// Своё последнее сообщение
  ///
  /// In ru, this message translates to:
  /// **'Вы: {text}'**
  String chatYou(String text);

  /// Бейдж клиента
  ///
  /// In ru, this message translates to:
  /// **'Market'**
  String get chatMarketBadge;

  /// Ошибка сети
  ///
  /// In ru, this message translates to:
  /// **'Нет связи. Попробуйте, когда появится интернет'**
  String get chatErrorOffline;

  /// Нет прав
  ///
  /// In ru, this message translates to:
  /// **'Нет доступа к этому чату'**
  String get chatErrorNotAllowed;

  /// Другая ошибка
  ///
  /// In ru, this message translates to:
  /// **'Не получилось. Попробуйте ещё раз'**
  String get chatErrorOther;

  /// Пустая переписка
  ///
  /// In ru, this message translates to:
  /// **'Напишите первое сообщение'**
  String get chatNoMessages;

  /// Поле сообщения
  ///
  /// In ru, this message translates to:
  /// **'Сообщение'**
  String get chatMessageHint;

  /// Кнопка отправки
  ///
  /// In ru, this message translates to:
  /// **'Отправить'**
  String get chatSend;

  /// Поле названия
  ///
  /// In ru, this message translates to:
  /// **'Название группы'**
  String get chatGroupName;

  /// Пример названия
  ///
  /// In ru, this message translates to:
  /// **'Например, Смена ЦУМ'**
  String get chatGroupNameHint;

  /// Раздел контактов
  ///
  /// In ru, this message translates to:
  /// **'Моя команда'**
  String get chatMyTeam;

  /// Нет коллег
  ///
  /// In ru, this message translates to:
  /// **'В команде пока никого'**
  String get chatNoContacts;

  /// Подсказка без коллег
  ///
  /// In ru, this message translates to:
  /// **'Наберите номер телефона вверху, чтобы написать человеку'**
  String get chatNoContactsHint;

  /// Пояснение про группы
  ///
  /// In ru, this message translates to:
  /// **'Клиентов в группы добавить нельзя — они пишут вам лично из Ordo Market.'**
  String get chatNoClientsInGroups;

  /// Кнопка группы
  ///
  /// In ru, this message translates to:
  /// **'Создать группу · {count, plural, one{{count} человек} few{{count} человека} other{{count} человек}}'**
  String chatCreateGroup(int count);

  /// Роль
  ///
  /// In ru, this message translates to:
  /// **'владелец'**
  String get chatRoleOwner;

  /// Роль
  ///
  /// In ru, this message translates to:
  /// **'администратор'**
  String get chatRoleAdmin;

  /// Роль
  ///
  /// In ru, this message translates to:
  /// **'продавец'**
  String get chatRoleSeller;

  /// Написать магазину
  ///
  /// In ru, this message translates to:
  /// **'Написать'**
  String get marketWrite;

  /// Строка сообщений в «Мои»
  ///
  /// In ru, this message translates to:
  /// **'Переписка с магазинами'**
  String get marketChatsHint;

  /// Раздел в «Мои»
  ///
  /// In ru, this message translates to:
  /// **'Ещё'**
  String get marketMore;

  /// Вид нового чата: группа продавцов этажа
  ///
  /// In ru, this message translates to:
  /// **'Этаж'**
  String get chatFloor;

  /// Поле
  ///
  /// In ru, this message translates to:
  /// **'Название группы этажа'**
  String get chatFloorName;

  /// Подсказка поля
  ///
  /// In ru, this message translates to:
  /// **'Например, 3 этаж ЦУМ'**
  String get chatFloorNameHint;

  /// Пояснение
  ///
  /// In ru, this message translates to:
  /// **'Продавцы разных магазинов на этаже. Соседи входят по коду — вы делитесь им сами.'**
  String get chatFloorHelp;

  /// Кнопка
  ///
  /// In ru, this message translates to:
  /// **'Создать группу этажа'**
  String get chatFloorCreate;

  /// Кнопка и заголовок
  ///
  /// In ru, this message translates to:
  /// **'Войти по коду'**
  String get chatFloorJoin;

  /// Поле кода
  ///
  /// In ru, this message translates to:
  /// **'Код группы'**
  String get chatFloorCodeHint;

  /// Код группы этажа
  ///
  /// In ru, this message translates to:
  /// **'Код для входа: {code}'**
  String chatFloorCode(String code);

  /// Сообщение
  ///
  /// In ru, this message translates to:
  /// **'Код скопирован'**
  String get chatFloorCodeCopied;

  /// Ошибка входа
  ///
  /// In ru, this message translates to:
  /// **'Такого кода нет. Проверьте у соседа'**
  String get chatFloorUnknownCode;

  /// Плашка в группе этажа
  ///
  /// In ru, this message translates to:
  /// **'Закреплено'**
  String get chatFloorPinned;

  /// Правило группы этажа
  ///
  /// In ru, this message translates to:
  /// **'Обмен между своими — только карточкой товара, долг считается сам'**
  String get chatFloorRule;

  /// Кнопка выложить карточку
  ///
  /// In ru, this message translates to:
  /// **'Товар для своих'**
  String get chatOfferAdd;

  /// Кнопка
  ///
  /// In ru, this message translates to:
  /// **'Выбрать товар'**
  String get chatOfferPick;

  /// Поле
  ///
  /// In ru, this message translates to:
  /// **'Сколько штук'**
  String get chatOfferQty;

  /// Поле
  ///
  /// In ru, this message translates to:
  /// **'Цена для своих, сом'**
  String get chatOfferPrice;

  /// Кнопка
  ///
  /// In ru, this message translates to:
  /// **'Выложить в группу'**
  String get chatOfferPost;

  /// Остаток и точка в карточке
  ///
  /// In ru, this message translates to:
  /// **'{qty} шт · {place}'**
  String chatOfferPlace(int qty, String place);

  /// Метка цены
  ///
  /// In ru, this message translates to:
  /// **'для своих'**
  String get chatOfferForOwn;

  /// Автор карточки
  ///
  /// In ru, this message translates to:
  /// **'{shop} · со склада'**
  String chatOfferFrom(String shop);

  /// Кнопка
  ///
  /// In ru, this message translates to:
  /// **'Забрать'**
  String get chatOfferTake;

  /// Метка
  ///
  /// In ru, this message translates to:
  /// **'Разобрали'**
  String get chatOfferSoldOut;

  /// Метка
  ///
  /// In ru, this message translates to:
  /// **'Ваш товар'**
  String get chatOfferYours;

  /// Заголовок шторки
  ///
  /// In ru, this message translates to:
  /// **'Забрать у {shop}'**
  String chatTakeTitle(String shop);

  /// Кнопка
  ///
  /// In ru, this message translates to:
  /// **'Забрать {count} шт · {amount}'**
  String chatTakeConfirm(int count, String amount);

  /// Пояснение
  ///
  /// In ru, this message translates to:
  /// **'Товар придёт к вам приходом по этой цене, а долг {shop} запишется сам.'**
  String chatTakeNote(String shop);

  /// Сделка в чате
  ///
  /// In ru, this message translates to:
  /// **'{name} забрал {qty} шт'**
  String chatDealTaken(String name, int qty);

  /// Имя, если неизвестно
  ///
  /// In ru, this message translates to:
  /// **'Сосед'**
  String get chatDealSomeone;

  /// Сделка в чате
  ///
  /// In ru, this message translates to:
  /// **'Перемещение оформлено: {qty} шт → {shop}.'**
  String chatDealDone(int qty, String shop);

  /// Долг по сделке
  ///
  /// In ru, this message translates to:
  /// **'{buyer} должен {seller} {amount}'**
  String chatDealOwes(String buyer, String seller, String amount);

  /// Сделка оплачена
  ///
  /// In ru, this message translates to:
  /// **'{buyer} рассчитался с {seller}'**
  String chatDealPaid(String buyer, String seller);

  /// Ошибка
  ///
  /// In ru, this message translates to:
  /// **'Столько уже нет: карточку разобрали или товар продан'**
  String get chatErrorNotInStock;

  /// Ошибка
  ///
  /// In ru, this message translates to:
  /// **'Это товар вашего магазина'**
  String get chatErrorOwnShop;

  /// Ошибка
  ///
  /// In ru, this message translates to:
  /// **'Проверьте количество и цену'**
  String get chatErrorInvalid;

  /// Раздел в «Деньгах»
  ///
  /// In ru, this message translates to:
  /// **'Мы должны магазинам'**
  String get moneyOweShops;

  /// Строка долга магазину
  ///
  /// In ru, this message translates to:
  /// **'{title} · {qty} шт'**
  String moneyOweShopLine(String title, int qty);

  /// Кнопка: витрина глазами покупателя
  ///
  /// In ru, this message translates to:
  /// **'Как видят'**
  String get shopMarketHowSeen;

  /// Статистика витрины
  ///
  /// In ru, this message translates to:
  /// **'{items, plural, one{{items} товар} few{{items} товара} other{{items} товаров}} · броней за сутки: {orders}'**
  String shopMarketItems(int items, int orders);

  /// Строка
  ///
  /// In ru, this message translates to:
  /// **'Брони покупателей'**
  String get shopMarketOrdersRow;

  /// Раздел
  ///
  /// In ru, this message translates to:
  /// **'Запросы Торга · {count}'**
  String shopMarketRequests(int count);

  /// Запрос с бюджетом
  ///
  /// In ru, this message translates to:
  /// **'{model} · потолок {amount}'**
  String shopMarketCeiling(String model, String amount);

  /// Цена агента
  ///
  /// In ru, this message translates to:
  /// **'агент предлагает {amount}'**
  String shopMarketAgentOffers(String amount);

  /// Таймер раунда
  ///
  /// In ru, this message translates to:
  /// **'осталось {time}'**
  String shopMarketTimeLeft(String time);

  /// Кнопка одобрить цену агента
  ///
  /// In ru, this message translates to:
  /// **'Отдать за {amount}'**
  String shopMarketGive(String amount);

  /// Кнопка
  ///
  /// In ru, this message translates to:
  /// **'Своя цена'**
  String get shopMarketOwnPrice;

  /// Выигранный запрос
  ///
  /// In ru, this message translates to:
  /// **'продано за {amount}'**
  String shopMarketSoldFor(String amount);

  /// Метка
  ///
  /// In ru, this message translates to:
  /// **'Выиграли'**
  String get shopMarketWonBadge;

  /// Раздел
  ///
  /// In ru, this message translates to:
  /// **'Правила агента'**
  String get shopMarketRules;

  /// Правило
  ///
  /// In ru, this message translates to:
  /// **'Минимальная маржа'**
  String get shopMarketMinMargin;

  /// Правило
  ///
  /// In ru, this message translates to:
  /// **'Скидка не больше'**
  String get shopMarketMaxDiscount;

  /// Правило
  ///
  /// In ru, this message translates to:
  /// **'Подарки'**
  String get shopMarketGifts;

  /// Правило
  ///
  /// In ru, this message translates to:
  /// **'Спрашивать меня от'**
  String get shopMarketAskFrom;

  /// Значение правила
  ///
  /// In ru, this message translates to:
  /// **'нет'**
  String get shopMarketNone;

  /// Значение правила
  ///
  /// In ru, this message translates to:
  /// **'никогда'**
  String get shopMarketNever;

  /// Процент
  ///
  /// In ru, this message translates to:
  /// **'{pct}%'**
  String shopMarketPct(int pct);

  /// Пояснение
  ///
  /// In ru, this message translates to:
  /// **'Агент не опустится ниже закупки плюс этот процент. Закупку видит только сервер.'**
  String get shopMarketMarginHint;

  /// Пояснение
  ///
  /// In ru, this message translates to:
  /// **'Сколько сом можно уступить от ценника. Ниже минимальной цены — никогда.'**
  String get shopMarketDiscountHint;

  /// Подсказка
  ///
  /// In ru, this message translates to:
  /// **'чехол, стекло'**
  String get shopMarketGiftsHint;

  /// Пояснение
  ///
  /// In ru, this message translates to:
  /// **'С этой цены агент не отвечает сам, а ждёт вашего «Отдать за». Пусто — отвечает всегда.'**
  String get shopMarketAskHint;

  /// Кнопка
  ///
  /// In ru, this message translates to:
  /// **'Сохранить'**
  String get shopMarketSave;

  /// Кнопка
  ///
  /// In ru, this message translates to:
  /// **'Проверить агента на пробном торге'**
  String get shopMarketTry;

  /// Поле
  ///
  /// In ru, this message translates to:
  /// **'Модель, например iPhone 15 Pro 256'**
  String get shopMarketTryHint;

  /// Кнопка
  ///
  /// In ru, this message translates to:
  /// **'Проверить'**
  String get shopMarketTryRun;

  /// Результат
  ///
  /// In ru, this message translates to:
  /// **'Такого товара нет в наличии — агент промолчит'**
  String get shopMarketTryNone;

  /// Результат
  ///
  /// In ru, this message translates to:
  /// **'Агент ответит {amount}'**
  String shopMarketTryResult(String amount);

  /// Результат
  ///
  /// In ru, this message translates to:
  /// **'{product} · ценник {sale}'**
  String shopMarketTryFrom(String product, String sale);

  /// Результат
  ///
  /// In ru, this message translates to:
  /// **'Это выше порога: агент спросит вас'**
  String get shopMarketTryAsk;

  /// aiTitle
  ///
  /// In ru, this message translates to:
  /// **'Помощник'**
  String get aiTitle;

  /// aiShort
  ///
  /// In ru, this message translates to:
  /// **'ИИ'**
  String get aiShort;

  /// aiIntroTitle
  ///
  /// In ru, this message translates to:
  /// **'Скажите, что сделать.\nЯ сделаю'**
  String get aiIntroTitle;

  /// aiIntroText
  ///
  /// In ru, this message translates to:
  /// **'Найду товар, положу в чек, посчитаю выручку и подготовлю сообщение должнику'**
  String get aiIntroText;

  /// aiIntroNote
  ///
  /// In ru, this message translates to:
  /// **'Работаю без интернета. Деньги и сообщения подтверждаете только вы'**
  String get aiIntroNote;

  /// aiStart
  ///
  /// In ru, this message translates to:
  /// **'Начать'**
  String get aiStart;

  /// aiHomeText
  ///
  /// In ru, this message translates to:
  /// **'Что сделать?'**
  String get aiHomeText;

  /// aiHint
  ///
  /// In ru, this message translates to:
  /// **'Поручите что угодно'**
  String get aiHint;

  /// aiSend
  ///
  /// In ru, this message translates to:
  /// **'Отправить поручение'**
  String get aiSend;

  /// aiAskSell
  ///
  /// In ru, this message translates to:
  /// **'Оформить продажу'**
  String get aiAskSell;

  /// aiAskReceipt
  ///
  /// In ru, this message translates to:
  /// **'Принять партию по фото'**
  String get aiAskReceipt;

  /// aiAskDebts
  ///
  /// In ru, this message translates to:
  /// **'Кто просрочил долг?'**
  String get aiAskDebts;

  /// aiAskWeek
  ///
  /// In ru, this message translates to:
  /// **'Как прошла неделя?'**
  String get aiAskWeek;

  /// aiSellPrefix
  ///
  /// In ru, this message translates to:
  /// **'Оформи продажу '**
  String get aiSellPrefix;

  /// aiWorking
  ///
  /// In ru, this message translates to:
  /// **'Ищу на складе и в кассе'**
  String get aiWorking;

  /// aiFoundSell
  ///
  /// In ru, this message translates to:
  /// **'Что положить в чек?'**
  String get aiFoundSell;

  /// aiFound
  ///
  /// In ru, this message translates to:
  /// **'Вот что есть'**
  String get aiFound;

  /// aiOpenReceipt
  ///
  /// In ru, this message translates to:
  /// **'Приход по фото'**
  String get aiOpenReceipt;

  /// aiOpenReceiptText
  ///
  /// In ru, this message translates to:
  /// **'Наведите камеру на коробку: модель и IMEI впишу сам'**
  String get aiOpenReceiptText;

  /// aiOpenCamera
  ///
  /// In ru, this message translates to:
  /// **'Открыть камеру'**
  String get aiOpenCamera;

  /// aiNoDebts
  ///
  /// In ru, this message translates to:
  /// **'Долгов нет'**
  String get aiNoDebts;

  /// aiRemind
  ///
  /// In ru, this message translates to:
  /// **'Написать'**
  String get aiRemind;

  /// aiUnknown
  ///
  /// In ru, this message translates to:
  /// **'Пока так не умею'**
  String get aiUnknown;

  /// aiUnknownText
  ///
  /// In ru, this message translates to:
  /// **'Умею найти товар, положить его в чек, посчитать выручку, показать долги и принять партию'**
  String get aiUnknownText;

  /// aiNotReady
  ///
  /// In ru, this message translates to:
  /// **'Данные магазина ещё загружаются'**
  String get aiNotReady;

  /// aiAgain
  ///
  /// In ru, this message translates to:
  /// **'Другое поручение'**
  String get aiAgain;

  /// aiDetails
  ///
  /// In ru, this message translates to:
  /// **'Посмотреть подробно'**
  String get aiDetails;

  /// aiNoLeft
  ///
  /// In ru, this message translates to:
  /// **'нет в наличии'**
  String get aiNoLeft;

  /// analyticsTitle
  ///
  /// In ru, this message translates to:
  /// **'Аналитика'**
  String get analyticsTitle;

  /// analyticsEmpty
  ///
  /// In ru, this message translates to:
  /// **'Продаж за этот период ещё нет'**
  String get analyticsEmpty;

  /// analyticsOther
  ///
  /// In ru, this message translates to:
  /// **'Остальное'**
  String get analyticsOther;

  /// analyticsReport
  ///
  /// In ru, this message translates to:
  /// **'Подробный отчёт'**
  String get analyticsReport;

  /// homeProfile
  ///
  /// In ru, this message translates to:
  /// **'Люди и настройки'**
  String get homeProfile;

  /// marketPhotoOpen
  ///
  /// In ru, this message translates to:
  /// **'Открыть фото'**
  String get marketPhotoOpen;

  /// marketPhotoClose
  ///
  /// In ru, this message translates to:
  /// **'Закрыть фото'**
  String get marketPhotoClose;

  /// aiPeriod
  ///
  /// In ru, this message translates to:
  /// **'{days, select, 1{сегодня} 7{неделю} other{месяц}}'**
  String aiPeriod(String days);

  /// aiRevenue
  ///
  /// In ru, this message translates to:
  /// **'За {period} продали на {amount}'**
  String aiRevenue(String period, String amount);

  /// aiNotFound
  ///
  /// In ru, this message translates to:
  /// **'Не нашёл «{query}» в этой точке'**
  String aiNotFound(String query);

  /// aiImei
  ///
  /// In ru, this message translates to:
  /// **'IMEI …{tail}'**
  String aiImei(String tail);

  /// aiDebtsTitle
  ///
  /// In ru, this message translates to:
  /// **'Должны {amount}'**
  String aiDebtsTitle(String amount);

  /// analyticsTip
  ///
  /// In ru, this message translates to:
  /// **'Продано {qty} шт, в среднем по {price}'**
  String analyticsTip(String qty, String price);

  /// marketPhotoOf
  ///
  /// In ru, this message translates to:
  /// **'{index} из {count}'**
  String marketPhotoOf(String index, String count);

  /// auditFine
  ///
  /// In ru, this message translates to:
  /// **'Штраф'**
  String get auditFine;

  /// finesTitle
  ///
  /// In ru, this message translates to:
  /// **'Штрафы'**
  String get finesTitle;

  /// finesMine
  ///
  /// In ru, this message translates to:
  /// **'Мои штрафы'**
  String get finesMine;

  /// finesMonth
  ///
  /// In ru, this message translates to:
  /// **'За этот месяц'**
  String get finesMonth;

  /// finesNone
  ///
  /// In ru, this message translates to:
  /// **'Штрафов нет'**
  String get finesNone;

  /// finesAdd
  ///
  /// In ru, this message translates to:
  /// **'Назначить штраф'**
  String get finesAdd;

  /// finesWho
  ///
  /// In ru, this message translates to:
  /// **'Кого'**
  String get finesWho;

  /// finesReason
  ///
  /// In ru, this message translates to:
  /// **'За что'**
  String get finesReason;

  /// finesAmount
  ///
  /// In ru, this message translates to:
  /// **'Сумма, сом'**
  String get finesAmount;

  /// finesNote
  ///
  /// In ru, this message translates to:
  /// **'Комментарий для продавца'**
  String get finesNote;

  /// finesNoSellers
  ///
  /// In ru, this message translates to:
  /// **'В команде пока нет продавцов'**
  String get finesNoSellers;

  /// finesKeep
  ///
  /// In ru, this message translates to:
  /// **'Запись для учёта. Из кассы и зарплаты ничего не списывается'**
  String get finesKeep;

  /// finesSaved
  ///
  /// In ru, this message translates to:
  /// **'Штраф назначен, тревога закрыта'**
  String get finesSaved;

  /// finesSavedPlain
  ///
  /// In ru, this message translates to:
  /// **'Штраф назначен'**
  String get finesSavedPlain;

  /// finesFailed
  ///
  /// In ru, this message translates to:
  /// **'Не получилось сохранить штраф'**
  String get finesFailed;

  /// finesCancel
  ///
  /// In ru, this message translates to:
  /// **'Отменить'**
  String get finesCancel;

  /// finesCancelAsk
  ///
  /// In ru, this message translates to:
  /// **'Отменить штраф?'**
  String get finesCancelAsk;

  /// finesCancelText
  ///
  /// In ru, this message translates to:
  /// **'Запись останется в истории с пометкой «Отменён»'**
  String get finesCancelText;

  /// finesCancelled
  ///
  /// In ru, this message translates to:
  /// **'Отменён'**
  String get finesCancelled;

  /// finesShort
  ///
  /// In ru, this message translates to:
  /// **'Оштрафовать'**
  String get finesShort;

  /// finesKeepFine
  ///
  /// In ru, this message translates to:
  /// **'Оставить'**
  String get finesKeepFine;

  /// fineCash
  ///
  /// In ru, this message translates to:
  /// **'Недостача в кассе'**
  String get fineCash;

  /// fineBelowMin
  ///
  /// In ru, this message translates to:
  /// **'Продал ниже минимума'**
  String get fineBelowMin;

  /// fineCancelledSale
  ///
  /// In ru, this message translates to:
  /// **'Отмена чека'**
  String get fineCancelledSale;

  /// fineShortage
  ///
  /// In ru, this message translates to:
  /// **'Недостача товара'**
  String get fineShortage;

  /// fineLate
  ///
  /// In ru, this message translates to:
  /// **'Опоздание'**
  String get fineLate;

  /// fineOther
  ///
  /// In ru, this message translates to:
  /// **'Другое'**
  String get fineOther;

  /// aiNoFines
  ///
  /// In ru, this message translates to:
  /// **'Штрафов за месяц нет'**
  String get aiNoFines;

  /// aiFinesTitle
  ///
  /// In ru, this message translates to:
  /// **'Штрафы за месяц: {amount}'**
  String aiFinesTitle(String amount);

  /// goodsOperations
  ///
  /// In ru, this message translates to:
  /// **'Операции'**
  String get goodsOperations;

  /// goodsInvoice
  ///
  /// In ru, this message translates to:
  /// **'Накладная'**
  String get goodsInvoice;

  /// Вкладка чатов: коротко, чтобы помещалось
  ///
  /// In ru, this message translates to:
  /// **'Чаты'**
  String get navChats;

  /// goodsAnalytics
  ///
  /// In ru, this message translates to:
  /// **'Аналитика'**
  String get goodsAnalytics;

  /// goodsSearchHint
  ///
  /// In ru, this message translates to:
  /// **'Модель, IMEI или штрихкод'**
  String get goodsSearchHint;

  /// goodsRunsOut
  ///
  /// In ru, this message translates to:
  /// **'{days, plural, one{Закончится через {days} день} few{Закончится через {days} дня} many{Закончится через {days} дней} other{Закончится через {days} дня}}'**
  String goodsRunsOut(int days);

  /// goodsRunsOutToday
  ///
  /// In ru, this message translates to:
  /// **'Закончится сегодня'**
  String get goodsRunsOutToday;

  /// goodsPace
  ///
  /// In ru, this message translates to:
  /// **'За 30 дней продано {sold} · осталось {left}'**
  String goodsPace(int sold, int left);

  /// goodsOrder
  ///
  /// In ru, this message translates to:
  /// **'Заказать {count}'**
  String goodsOrder(int count);

  /// goodsOrderText
  ///
  /// In ru, this message translates to:
  /// **'Здравствуйте! Нужен товар: {name}, {count} шт. Есть в наличии и по какой цене?'**
  String goodsOrderText(String name, int count);

  /// goodsStaleTitle
  ///
  /// In ru, this message translates to:
  /// **'Залежалось {days}+ дней'**
  String goodsStaleTitle(int days);

  /// goodsStaleCount
  ///
  /// In ru, this message translates to:
  /// **'{count, plural, one{{count} товар} few{{count} товара} many{{count} товаров} other{{count} товара}}'**
  String goodsStaleCount(int count);

  /// goodsStaleHint
  ///
  /// In ru, this message translates to:
  /// **'Уценить или выставить в Маркете'**
  String get goodsStaleHint;

  /// goodsStaleOpen
  ///
  /// In ru, this message translates to:
  /// **'Разобрать'**
  String get goodsStaleOpen;

  /// goodsListTitle
  ///
  /// In ru, this message translates to:
  /// **'Товары'**
  String get goodsListTitle;

  /// goodsListValue
  ///
  /// In ru, this message translates to:
  /// **'Товары · {amount}'**
  String goodsListValue(String amount);

  /// goodsPieces
  ///
  /// In ru, this message translates to:
  /// **'шт'**
  String get goodsPieces;

  /// cashierInCart
  ///
  /// In ru, this message translates to:
  /// **'В чеке · {count}'**
  String cashierInCart(int count);

  /// cashierTotal
  ///
  /// In ru, this message translates to:
  /// **'Итого'**
  String get cashierTotal;

  /// cashierTotalDiscount
  ///
  /// In ru, this message translates to:
  /// **'Итого · скидка {amount}'**
  String cashierTotalDiscount(String amount);

  /// cashierAccept
  ///
  /// In ru, this message translates to:
  /// **'Принять {amount}'**
  String cashierAccept(String amount);

  /// cashierTakeTradeIn
  ///
  /// In ru, this message translates to:
  /// **'Принять старый в trade-in'**
  String get cashierTakeTradeIn;

  /// cashierSplit
  ///
  /// In ru, this message translates to:
  /// **'Две оплаты'**
  String get cashierSplit;

  /// cashierHoldShort
  ///
  /// In ru, this message translates to:
  /// **'Отложить'**
  String get cashierHoldShort;

  /// scanSale
  ///
  /// In ru, this message translates to:
  /// **'Продажа'**
  String get scanSale;

  /// scanReceipt
  ///
  /// In ru, this message translates to:
  /// **'Приход'**
  String get scanReceipt;

  /// unitCopy
  ///
  /// In ru, this message translates to:
  /// **'Копировать'**
  String get unitCopy;

  /// unitCopied
  ///
  /// In ru, this message translates to:
  /// **'IMEI скопирован'**
  String get unitCopied;

  /// unitImeiValid
  ///
  /// In ru, this message translates to:
  /// **'IMEI верный'**
  String get unitImeiValid;

  /// unitNeverSold
  ///
  /// In ru, this message translates to:
  /// **'Не продавался'**
  String get unitNeverSold;

  /// unitPriceTag
  ///
  /// In ru, this message translates to:
  /// **'Ценник'**
  String get unitPriceTag;

  /// unitSellFor
  ///
  /// In ru, this message translates to:
  /// **'Продать · {price}'**
  String unitSellFor(String price);

  /// priceTagTitle
  ///
  /// In ru, this message translates to:
  /// **'Ценник'**
  String get priceTagTitle;

  /// priceTagShare
  ///
  /// In ru, this message translates to:
  /// **'Напечатать или отправить'**
  String get priceTagShare;

  /// priceTagHint
  ///
  /// In ru, this message translates to:
  /// **'Картинка уйдёт в приложение принтера, WhatsApp или галерею'**
  String get priceTagHint;

  /// reportsCustom
  ///
  /// In ru, this message translates to:
  /// **'Свой'**
  String get reportsCustom;

  /// reportsBetter
  ///
  /// In ru, this message translates to:
  /// **'{period}: на {percent}% лучше прошлого периода'**
  String reportsBetter(String period, int percent);

  /// reportsWorse
  ///
  /// In ru, this message translates to:
  /// **'{period}: на {percent}% слабее прошлого периода'**
  String reportsWorse(String period, int percent);

  /// reportsSame
  ///
  /// In ru, this message translates to:
  /// **'{period}: на уровне прошлого периода'**
  String reportsSame(String period);

  /// reportsPeriodDay
  ///
  /// In ru, this message translates to:
  /// **'День'**
  String get reportsPeriodDay;

  /// reportsPeriodWeek
  ///
  /// In ru, this message translates to:
  /// **'Семь дней'**
  String get reportsPeriodWeek;

  /// reportsPeriodMonth
  ///
  /// In ru, this message translates to:
  /// **'Месяц'**
  String get reportsPeriodMonth;

  /// reportsPeriodCustom
  ///
  /// In ru, this message translates to:
  /// **'Период'**
  String get reportsPeriodCustom;

  /// reportsNoBefore
  ///
  /// In ru, this message translates to:
  /// **'Сравнить пока не с чем: прошлый период пуст'**
  String get reportsNoBefore;

  /// reportsBestDay
  ///
  /// In ru, this message translates to:
  /// **'Лучший день: {day}'**
  String reportsBestDay(String day);

  /// reportsThis
  ///
  /// In ru, this message translates to:
  /// **'этот период'**
  String get reportsThis;

  /// reportsPast
  ///
  /// In ru, this message translates to:
  /// **'прошлый'**
  String get reportsPast;

  /// reportsTabProducts
  ///
  /// In ru, this message translates to:
  /// **'Товары'**
  String get reportsTabProducts;

  /// reportsTabSellers
  ///
  /// In ru, this message translates to:
  /// **'Продавцы'**
  String get reportsTabSellers;

  /// reportsTabPayments
  ///
  /// In ru, this message translates to:
  /// **'Оплата'**
  String get reportsTabPayments;

  /// reportsEmpty
  ///
  /// In ru, this message translates to:
  /// **'Продаж за период нет'**
  String get reportsEmpty;

  /// reportsExportTitle
  ///
  /// In ru, this message translates to:
  /// **'Выгрузить период'**
  String get reportsExportTitle;

  /// reportsExportHint
  ///
  /// In ru, this message translates to:
  /// **'Чеки, товары, IMEI и продавцы. Закупки в файле нет'**
  String get reportsExportHint;

  /// reportsExcel
  ///
  /// In ru, this message translates to:
  /// **'Excel'**
  String get reportsExcel;

  /// reportsShare
  ///
  /// In ru, this message translates to:
  /// **'Отправить итоги'**
  String get reportsShare;

  /// reportsShareText
  ///
  /// In ru, this message translates to:
  /// **'Итоги: {period}\nВыручка: {revenue}\nЧеков: {checks}'**
  String reportsShareText(String period, String revenue, int checks);

  /// reportsShareProfit
  ///
  /// In ru, this message translates to:
  /// **'Прибыль: {profit}'**
  String reportsShareProfit(String profit);

  /// reportsShareTop
  ///
  /// In ru, this message translates to:
  /// **'Лучший товар: {name}, {qty} шт'**
  String reportsShareTop(String name, int qty);

  /// aiAskHold
  ///
  /// In ru, this message translates to:
  /// **'Отложить товар клиенту'**
  String get aiAskHold;

  /// aiHoldPrefix
  ///
  /// In ru, this message translates to:
  /// **'Отложи '**
  String get aiHoldPrefix;

  /// aiStepFound
  ///
  /// In ru, this message translates to:
  /// **'{count, plural, one{Нашёл {count} вариант} few{Нашёл {count} варианта} other{Нашёл {count} вариантов}} · {place}'**
  String aiStepFound(int count, String place);

  /// aiStepHeld
  ///
  /// In ru, this message translates to:
  /// **'Отложил чек на этом телефоне'**
  String get aiStepHeld;

  /// aiStepMessage
  ///
  /// In ru, this message translates to:
  /// **'Подготовил сообщение'**
  String get aiStepMessage;

  /// aiStepCounted
  ///
  /// In ru, this message translates to:
  /// **'Посчитал продажи'**
  String get aiStepCounted;

  /// aiStepStock
  ///
  /// In ru, this message translates to:
  /// **'Проверил запасы'**
  String get aiStepStock;

  /// aiHoldPick
  ///
  /// In ru, this message translates to:
  /// **'Что отложить?'**
  String get aiHoldPick;

  /// aiHeld
  ///
  /// In ru, this message translates to:
  /// **'Отложил: {item}'**
  String aiHeld(String item);

  /// aiHeldFor
  ///
  /// In ru, this message translates to:
  /// **'Отложил {item}. Клиент: {name}'**
  String aiHeldFor(String item, String name);

  /// aiHoldText
  ///
  /// In ru, this message translates to:
  /// **'Здравствуйте! Отложили для вас {item}. Цена {price}. Ждём вас: {place}'**
  String aiHoldText(String item, String place, String price);

  /// aiHoldTextNamed
  ///
  /// In ru, this message translates to:
  /// **'Здравствуйте, {name}! Отложили для вас {item}. Цена {price}. Ждём вас: {place}'**
  String aiHoldTextNamed(String item, String name, String place, String price);

  /// aiHoldHint
  ///
  /// In ru, this message translates to:
  /// **'Чек лежит в кассе, в отложенных. Сообщение отправляете вы'**
  String get aiHoldHint;

  /// aiSendWhatsApp
  ///
  /// In ru, this message translates to:
  /// **'Отправить в WhatsApp'**
  String get aiSendWhatsApp;

  /// aiSendTelegram
  ///
  /// In ru, this message translates to:
  /// **'Отправить в Telegram'**
  String get aiSendTelegram;

  /// aiOpenHeld
  ///
  /// In ru, this message translates to:
  /// **'Открыть кассу'**
  String get aiOpenHeld;

  /// aiReviewLead
  ///
  /// In ru, this message translates to:
  /// **'{name} — {percent}% выручки'**
  String aiReviewLead(String name, int percent);

  /// aiReviewOrder
  ///
  /// In ru, this message translates to:
  /// **'Закажите {qty} шт «{name}»: остатка хватит дней на {days}'**
  String aiReviewOrder(int days, String name, int qty);

  /// aiReviewOrderSend
  ///
  /// In ru, this message translates to:
  /// **'Отправить заказ'**
  String get aiReviewOrderSend;

  /// aiReviewNumbers
  ///
  /// In ru, this message translates to:
  /// **'Откуда цифры'**
  String get aiReviewNumbers;

  /// aiReviewText
  ///
  /// In ru, this message translates to:
  /// **'Готовый текст клиентам'**
  String get aiReviewText;

  /// aiReviewClient
  ///
  /// In ru, this message translates to:
  /// **'Здравствуйте! {name} в наличии, цена от {price}. Отложить для вас?'**
  String aiReviewClient(String name, String price);

  /// aiPilotOpen
  ///
  /// In ru, this message translates to:
  /// **'Открываю продажу'**
  String get aiPilotOpen;

  /// aiPilotSearch
  ///
  /// In ru, this message translates to:
  /// **'Ищу {name}'**
  String aiPilotSearch(String name);

  /// aiPilotAdd
  ///
  /// In ru, this message translates to:
  /// **'Кладу в чек: {name}'**
  String aiPilotAdd(String name);

  /// aiPilotPay
  ///
  /// In ru, this message translates to:
  /// **'Ставлю наличные'**
  String get aiPilotPay;

  /// aiPilotCheck
  ///
  /// In ru, this message translates to:
  /// **'Проверьте и примите'**
  String get aiPilotCheck;

  /// aiPilotTouch
  ///
  /// In ru, this message translates to:
  /// **'Коснитесь экрана, чтобы прервать'**
  String get aiPilotTouch;

  /// aiPilotMoney
  ///
  /// In ru, this message translates to:
  /// **'Деньги принимаете только вы'**
  String get aiPilotMoney;

  /// aiPilotStop
  ///
  /// In ru, this message translates to:
  /// **'Стоп'**
  String get aiPilotStop;

  /// aiPhoto
  ///
  /// In ru, this message translates to:
  /// **'Фото коробки'**
  String get aiPhoto;

  /// photoReceiptTitle
  ///
  /// In ru, this message translates to:
  /// **'Приход по фото'**
  String get photoReceiptTitle;

  /// photoReceiptFilled
  ///
  /// In ru, this message translates to:
  /// **'{count, plural, one{Заполнил {count} поле из {total}} few{Заполнил {count} поля из {total}} other{Заполнил {count} полей из {total}}}'**
  String photoReceiptFilled(int count, int total);

  /// photoReceiptCheck
  ///
  /// In ru, this message translates to:
  /// **'Проверьте и впишите закупку: её на фото нет'**
  String get photoReceiptCheck;

  /// photoReceiptCheckSeller
  ///
  /// In ru, this message translates to:
  /// **'Проверьте перед приёмкой'**
  String get photoReceiptCheckSeller;

  /// photoReceiptEmpty
  ///
  /// In ru, this message translates to:
  /// **'Снимите наклейку на коробке: модель, память и IMEI прочитаю сам'**
  String get photoReceiptEmpty;

  /// photoReceiptTake
  ///
  /// In ru, this message translates to:
  /// **'Снять'**
  String get photoReceiptTake;

  /// photoReceiptGallery
  ///
  /// In ru, this message translates to:
  /// **'Из галереи'**
  String get photoReceiptGallery;

  /// photoReceiptRetake
  ///
  /// In ru, this message translates to:
  /// **'Переснять'**
  String get photoReceiptRetake;

  /// photoReceiptMore
  ///
  /// In ru, this message translates to:
  /// **'Ещё фото'**
  String get photoReceiptMore;

  /// photoReceiptPost
  ///
  /// In ru, this message translates to:
  /// **'Принять на склад'**
  String get photoReceiptPost;

  /// photoReceiptPostCount
  ///
  /// In ru, this message translates to:
  /// **'Принять на склад · {count}'**
  String photoReceiptPostCount(int count);

  /// photoReceiptModel
  ///
  /// In ru, this message translates to:
  /// **'Модель'**
  String get photoReceiptModel;

  /// photoReceiptVariant
  ///
  /// In ru, this message translates to:
  /// **'Память и цвет'**
  String get photoReceiptVariant;

  /// photoReceiptPrice
  ///
  /// In ru, this message translates to:
  /// **'Цена продажи'**
  String get photoReceiptPrice;

  /// photoReceiptPick
  ///
  /// In ru, this message translates to:
  /// **'Выбрать'**
  String get photoReceiptPick;

  /// photoReceiptImeiOk
  ///
  /// In ru, this message translates to:
  /// **'IMEI верный, на складе такого ещё нет. Цену взял из каталога.'**
  String get photoReceiptImeiOk;

  /// photoReceiptImeiBusy
  ///
  /// In ru, this message translates to:
  /// **'Этот IMEI уже на складе'**
  String get photoReceiptImeiBusy;

  /// photoReceiptImeiTwice
  ///
  /// In ru, this message translates to:
  /// **'Этот IMEI уже есть в этом приходе'**
  String get photoReceiptImeiTwice;

  /// photoReceiptNoImei
  ///
  /// In ru, this message translates to:
  /// **'IMEI не прочитался. Переснимите ближе и без бликов'**
  String get photoReceiptNoImei;

  /// chatSearch
  ///
  /// In ru, this message translates to:
  /// **'Имя, ник или сообщение'**
  String get chatSearch;

  /// chatTabAll
  ///
  /// In ru, this message translates to:
  /// **'Все'**
  String get chatTabAll;

  /// chatTabDirect
  ///
  /// In ru, this message translates to:
  /// **'Личные'**
  String get chatTabDirect;

  /// chatTabGroups
  ///
  /// In ru, this message translates to:
  /// **'Группы'**
  String get chatTabGroups;

  /// chatTabClients
  ///
  /// In ru, this message translates to:
  /// **'Покупатели'**
  String get chatTabClients;

  /// chatTorg
  ///
  /// In ru, this message translates to:
  /// **'Торг'**
  String get chatTorg;

  /// chatTorgHint
  ///
  /// In ru, this message translates to:
  /// **'Запросы покупателей: ответьте ценой'**
  String get chatTorgHint;

  /// chatNothingFound
  ///
  /// In ru, this message translates to:
  /// **'Ничего не нашлось'**
  String get chatNothingFound;

  /// chatToday
  ///
  /// In ru, this message translates to:
  /// **'Сегодня'**
  String get chatToday;

  /// chatAttach
  ///
  /// In ru, this message translates to:
  /// **'Прикрепить'**
  String get chatAttach;

  /// chatAttachProduct
  ///
  /// In ru, this message translates to:
  /// **'Товар'**
  String get chatAttachProduct;

  /// chatAttachPlace
  ///
  /// In ru, this message translates to:
  /// **'Где мы'**
  String get chatAttachPlace;

  /// chatAttachContact
  ///
  /// In ru, this message translates to:
  /// **'Контакт'**
  String get chatAttachContact;

  /// chatAttachOffer
  ///
  /// In ru, this message translates to:
  /// **'Для своих'**
  String get chatAttachOffer;

  /// chatAttachProductText
  ///
  /// In ru, this message translates to:
  /// **'{title}\nЦена: {price}'**
  String chatAttachProductText(String title, String price);

  /// chatAttachPlaceText
  ///
  /// In ru, this message translates to:
  /// **'Мы здесь: {place}'**
  String chatAttachPlaceText(String place);

  /// chatAttachContactText
  ///
  /// In ru, this message translates to:
  /// **'{name}, {phone}'**
  String chatAttachContactText(String name, String phone);

  /// chatNoPhone
  ///
  /// In ru, this message translates to:
  /// **'У клиента нет номера'**
  String get chatNoPhone;

  /// chatOrderBanner
  ///
  /// In ru, this message translates to:
  /// **'Бронь {code}'**
  String chatOrderBanner(String code);

  /// chatOrderCollected
  ///
  /// In ru, this message translates to:
  /// **'Собрали'**
  String get chatOrderCollected;

  /// chatOrderReady
  ///
  /// In ru, this message translates to:
  /// **'Собрана'**
  String get chatOrderReady;

  /// newChatGroupHint
  ///
  /// In ru, this message translates to:
  /// **'Смена, точка или свои люди'**
  String get newChatGroupHint;

  /// newChatFloorHint
  ///
  /// In ru, this message translates to:
  /// **'Соседи-магазины, сделки «для своих»'**
  String get newChatFloorHint;

  /// newChatSearch
  ///
  /// In ru, this message translates to:
  /// **'Имя, @ник или номер'**
  String get newChatSearch;

  /// newChatGroup
  ///
  /// In ru, this message translates to:
  /// **'Новая группа'**
  String get newChatGroup;

  /// marketHomeTitle
  ///
  /// In ru, this message translates to:
  /// **'Маркет'**
  String get marketHomeTitle;

  /// marketOpenShops
  ///
  /// In ru, this message translates to:
  /// **'{count, plural, one{Бишкек · {count} магазин с живым наличием} few{Бишкек · {count} магазина с живым наличием} other{Бишкек · {count} магазинов с живым наличием}}'**
  String marketOpenShops(int count);

  /// marketBestPrice
  ///
  /// In ru, this message translates to:
  /// **'Лучшая цена'**
  String get marketBestPrice;

  /// marketHeroShops
  ///
  /// In ru, this message translates to:
  /// **'{count, plural, one{в {count} магазине} few{в {count} магазинах} other{в {count} магазинах}}'**
  String marketHeroShops(int count);

  /// marketTorgTile
  ///
  /// In ru, this message translates to:
  /// **'Назовите свою цену'**
  String get marketTorgTile;

  /// marketSellTile
  ///
  /// In ru, this message translates to:
  /// **'Оценка за минуту'**
  String get marketSellTile;

  /// marketPickToday
  ///
  /// In ru, this message translates to:
  /// **'Забрать сегодня'**
  String get marketPickToday;

  /// marketFromPrice
  ///
  /// In ru, this message translates to:
  /// **'от {price}'**
  String marketFromPrice(String price);

  /// marketWhere
  ///
  /// In ru, this message translates to:
  /// **'Где забрать'**
  String get marketWhere;

  /// marketContact
  ///
  /// In ru, this message translates to:
  /// **'Связаться'**
  String get marketContact;

  /// marketContactAsk
  ///
  /// In ru, this message translates to:
  /// **'Спросить в чате Ordo'**
  String get marketContactAsk;

  /// marketContactNote
  ///
  /// In ru, this message translates to:
  /// **'В чате Ordo ваш номер скрыт'**
  String get marketContactNote;

  /// marketContactText
  ///
  /// In ru, this message translates to:
  /// **'Здравствуйте! {item} за {price} ещё есть?'**
  String marketContactText(String item, String price);

  /// marketTorgShort
  ///
  /// In ru, this message translates to:
  /// **'Торг'**
  String get marketTorgShort;

  /// marketBookShort
  ///
  /// In ru, this message translates to:
  /// **'Забронировать · {price}'**
  String marketBookShort(String price);

  /// marketCheaperThan
  ///
  /// In ru, this message translates to:
  /// **'На {amount} дешевле самой дорогой'**
  String marketCheaperThan(String amount);

  /// torgBestNow
  ///
  /// In ru, this message translates to:
  /// **'Лучшая цена прямо сейчас'**
  String get torgBestNow;

  /// torgUnderBudget
  ///
  /// In ru, this message translates to:
  /// **'−{amount} от вашего потолка'**
  String torgUnderBudget(String amount);

  /// torgOverBudget
  ///
  /// In ru, this message translates to:
  /// **'+{amount} к вашему потолку'**
  String torgOverBudget(String amount);

  /// accountTitle
  ///
  /// In ru, this message translates to:
  /// **'Аккаунт'**
  String get accountTitle;

  /// accountDone
  ///
  /// In ru, this message translates to:
  /// **'Готово'**
  String get accountDone;

  /// accountWhere
  ///
  /// In ru, this message translates to:
  /// **'Где работаем'**
  String get accountWhere;

  /// accountShopNow
  ///
  /// In ru, this message translates to:
  /// **'Магазин · сейчас'**
  String get accountShopNow;

  /// accountMarket
  ///
  /// In ru, this message translates to:
  /// **'Маркет'**
  String get accountMarket;

  /// accountMarketTitle
  ///
  /// In ru, this message translates to:
  /// **'Купить как покупатель'**
  String get accountMarketTitle;

  /// accountMarketHint
  ///
  /// In ru, this message translates to:
  /// **'Цены всех магазинов'**
  String get accountMarketHint;

  /// accountSwitch
  ///
  /// In ru, this message translates to:
  /// **'Переключить точку'**
  String get accountSwitch;

  /// accountManage
  ///
  /// In ru, this message translates to:
  /// **'Управление'**
  String get accountManage;

  /// accountPeople
  ///
  /// In ru, this message translates to:
  /// **'Люди и смены'**
  String get accountPeople;

  /// accountShowcase
  ///
  /// In ru, this message translates to:
  /// **'Витрина и агент Торга'**
  String get accountShowcase;

  /// accountSettings
  ///
  /// In ru, this message translates to:
  /// **'Настройки'**
  String get accountSettings;

  /// chatYouShort
  ///
  /// In ru, this message translates to:
  /// **'Вы'**
  String get chatYouShort;

  /// chatPending
  ///
  /// In ru, this message translates to:
  /// **'Ждёт связи'**
  String get chatPending;

  /// chatSent
  ///
  /// In ru, this message translates to:
  /// **'Отправлено'**
  String get chatSent;

  /// chatRead
  ///
  /// In ru, this message translates to:
  /// **'Прочитано'**
  String get chatRead;

  /// chatReply
  ///
  /// In ru, this message translates to:
  /// **'Ответить'**
  String get chatReply;

  /// chatReplyCancel
  ///
  /// In ru, this message translates to:
  /// **'Не отвечать'**
  String get chatReplyCancel;

  /// chatCopy
  ///
  /// In ru, this message translates to:
  /// **'Скопировать'**
  String get chatCopy;

  /// chatAttachPicked
  ///
  /// In ru, this message translates to:
  /// **'{count, plural, one{Выбрано {count} фото} other{Выбрано {count} фото}}'**
  String chatAttachPicked(int count);

  /// chatAttachCamera
  ///
  /// In ru, this message translates to:
  /// **'Камера'**
  String get chatAttachCamera;

  /// chatAttachGallery
  ///
  /// In ru, this message translates to:
  /// **'Галерея'**
  String get chatAttachGallery;

  /// chatAttachRemove
  ///
  /// In ru, this message translates to:
  /// **'Убрать фото {number}'**
  String chatAttachRemove(int number);

  /// chatAttachCaption
  ///
  /// In ru, this message translates to:
  /// **'Подпись к фото'**
  String get chatAttachCaption;

  /// chatAttachSend
  ///
  /// In ru, this message translates to:
  /// **'Отправить {count}'**
  String chatAttachSend(int count);

  /// chatAttachOrder
  ///
  /// In ru, this message translates to:
  /// **'Бронь'**
  String get chatAttachOrder;

  /// chatNoOrders
  ///
  /// In ru, this message translates to:
  /// **'Открытых броней нет'**
  String get chatNoOrders;

  /// chatWhatsApp
  ///
  /// In ru, this message translates to:
  /// **'Написать в WhatsApp: {name}'**
  String chatWhatsApp(String name);

  /// chatCall
  ///
  /// In ru, this message translates to:
  /// **'Позвонить: {name}'**
  String chatCall(String name);

  /// chatTabIncognito
  ///
  /// In ru, this message translates to:
  /// **'Инкогнито'**
  String get chatTabIncognito;

  /// chatIncognito
  ///
  /// In ru, this message translates to:
  /// **'Инкогнито-чат'**
  String get chatIncognito;

  /// chatIncognitoHint
  ///
  /// In ru, this message translates to:
  /// **'Сообщения исчезают по таймеру'**
  String get chatIncognitoHint;

  /// chatIncognitoLine
  ///
  /// In ru, this message translates to:
  /// **'инкогнито · исчезают через {time}'**
  String chatIncognitoLine(String time);

  /// chatIncognitoRules
  ///
  /// In ru, this message translates to:
  /// **'Сообщения исчезают по таймеру\nНельзя переслать и скопировать\nНе попадает в журнал и отчёты'**
  String get chatIncognitoRules;

  /// chatIncognitoTimer
  ///
  /// In ru, this message translates to:
  /// **'Через сколько исчезают сообщения'**
  String get chatIncognitoTimer;

  /// chatIncognitoPreview
  ///
  /// In ru, this message translates to:
  /// **'Инкогнито · исчезают через {time}'**
  String chatIncognitoPreview(String time);

  /// chatTtlHours
  ///
  /// In ru, this message translates to:
  /// **'{count} ч'**
  String chatTtlHours(int count);

  /// chatTtlDays
  ///
  /// In ru, this message translates to:
  /// **'{count} дн'**
  String chatTtlDays(int count);

  /// chatPhoto
  ///
  /// In ru, this message translates to:
  /// **'Фото'**
  String get chatPhoto;

  /// chatBroadcast
  ///
  /// In ru, this message translates to:
  /// **'Рассылка покупателям'**
  String get chatBroadcast;

  /// chatBroadcastHint
  ///
  /// In ru, this message translates to:
  /// **'Новинки и скидки тем, кто писал или брал у вас'**
  String get chatBroadcastHint;

  /// chatBroadcastText
  ///
  /// In ru, this message translates to:
  /// **'Что написать'**
  String get chatBroadcastText;

  /// chatBroadcastExample
  ///
  /// In ru, this message translates to:
  /// **'Например: привезли iPhone 16, в эту неделю чехол в подарок'**
  String get chatBroadcastExample;

  /// chatBroadcastNote
  ///
  /// In ru, this message translates to:
  /// **'Сообщение придёт каждому в личный чат с магазином. Не чаще одного раза в сутки'**
  String get chatBroadcastNote;

  /// chatBroadcastSend
  ///
  /// In ru, this message translates to:
  /// **'{count, plural, one{Отправить {count} покупателю} other{Отправить {count} покупателям}}'**
  String chatBroadcastSend(int count);

  /// chatBroadcastNobody
  ///
  /// In ru, this message translates to:
  /// **'Пока некому: покупатели появятся, когда напишут или заберут бронь'**
  String get chatBroadcastNobody;

  /// chatBroadcastDone
  ///
  /// In ru, this message translates to:
  /// **'{count, plural, one{Отправлено {count} покупателю} other{Отправлено {count} покупателям}}'**
  String chatBroadcastDone(int count);

  /// chatBroadcastTooOften
  ///
  /// In ru, this message translates to:
  /// **'Рассылка уже была сегодня. Следующая — через сутки'**
  String get chatBroadcastTooOften;

  /// chatInvite
  ///
  /// In ru, this message translates to:
  /// **'Пригласить продавца'**
  String get chatInvite;

  /// chatInviteHint
  ///
  /// In ru, this message translates to:
  /// **'Код или QR, сразу в команду'**
  String get chatInviteHint;

  /// chatCancel
  ///
  /// In ru, this message translates to:
  /// **'Отмена'**
  String get chatCancel;

  /// marketPriceDrop
  ///
  /// In ru, this message translates to:
  /// **'−{amount} за месяц'**
  String marketPriceDrop(String amount);

  /// marketPhotoMore
  ///
  /// In ru, this message translates to:
  /// **'Увеличить'**
  String get marketPhotoMore;

  /// marketPhotoLess
  ///
  /// In ru, this message translates to:
  /// **'Уменьшить'**
  String get marketPhotoLess;

  /// marketReplies
  ///
  /// In ru, this message translates to:
  /// **'{minutes, plural, one{Отвечает за {minutes} минуту} few{Отвечает за {minutes} минуты} other{Отвечает за {minutes} минут}}'**
  String marketReplies(int minutes);

  /// marketAsked
  ///
  /// In ru, this message translates to:
  /// **'Вопрос отправлен'**
  String get marketAsked;

  /// marketAskedHint
  ///
  /// In ru, this message translates to:
  /// **'{shop} видит товар и цену. Ответ придёт в чаты'**
  String marketAskedHint(String shop);

  /// marketOpenChat
  ///
  /// In ru, this message translates to:
  /// **'Открыть чат'**
  String get marketOpenChat;

  /// marketWhatsApp
  ///
  /// In ru, this message translates to:
  /// **'WhatsApp'**
  String get marketWhatsApp;

  /// marketTelegram
  ///
  /// In ru, this message translates to:
  /// **'Telegram'**
  String get marketTelegram;

  /// marketCall
  ///
  /// In ru, this message translates to:
  /// **'Позвонить'**
  String get marketCall;

  /// marketPhoneNote
  ///
  /// In ru, this message translates to:
  /// **'В чате Ordo номер скрыт. В WhatsApp, Telegram и по звонку магазин его увидит'**
  String get marketPhoneNote;

  /// mallTitle
  ///
  /// In ru, this message translates to:
  /// **'Карта магазинов'**
  String get mallTitle;

  /// mallMap
  ///
  /// In ru, this message translates to:
  /// **'Карта'**
  String get mallMap;

  /// mallOpen
  ///
  /// In ru, this message translates to:
  /// **'Открыть карту магазинов'**
  String get mallOpen;

  /// mallSearch
  ///
  /// In ru, this message translates to:
  /// **'Магазин или номер бутика'**
  String get mallSearch;

  /// mallSchemeNote
  ///
  /// In ru, this message translates to:
  /// **'Схема по номерам бутиков, не точный план'**
  String get mallSchemeNote;

  /// mallFloor
  ///
  /// In ru, this message translates to:
  /// **'{floor} этаж'**
  String mallFloor(int floor);

  /// mallUnit
  ///
  /// In ru, this message translates to:
  /// **'бутик {unit}'**
  String mallUnit(int unit);

  /// mallFrom
  ///
  /// In ru, this message translates to:
  /// **'{product} от {price}'**
  String mallFrom(String product, String price);

  /// mallEmpty
  ///
  /// In ru, this message translates to:
  /// **'Магазинов с адресом пока нет'**
  String get mallEmpty;

  /// mallFloorEmpty
  ///
  /// In ru, this message translates to:
  /// **'{floor}: магазинов Ordo пока нет'**
  String mallFloorEmpty(String floor);

  /// mallRoute
  ///
  /// In ru, this message translates to:
  /// **'Путь до здания'**
  String get mallRoute;

  /// mallWrite
  ///
  /// In ru, this message translates to:
  /// **'Написать: {shop}'**
  String mallWrite(String shop);

  /// shopMarketPhone
  ///
  /// In ru, this message translates to:
  /// **'Телефон для покупателей'**
  String get shopMarketPhone;

  /// shopMarketPhoneHint
  ///
  /// In ru, this message translates to:
  /// **'Не указан: пишут только в чат Ordo'**
  String get shopMarketPhoneHint;

  /// shopMarketPhoneOff
  ///
  /// In ru, this message translates to:
  /// **'Включите витрину, чтобы указать номер'**
  String get shopMarketPhoneOff;

  /// shopMarketPhoneNote
  ///
  /// In ru, this message translates to:
  /// **'Номер увидят все покупатели на ваших товарах: WhatsApp, Telegram и звонок. Чтобы убрать, сотрите его'**
  String get shopMarketPhoneNote;

  /// shopMarketPhoneSave
  ///
  /// In ru, this message translates to:
  /// **'Сохранить номер'**
  String get shopMarketPhoneSave;

  /// marketTabHome
  ///
  /// In ru, this message translates to:
  /// **'Главная'**
  String get marketTabHome;

  /// marketTabCatalog
  ///
  /// In ru, this message translates to:
  /// **'Каталог'**
  String get marketTabCatalog;

  /// marketTabOrders
  ///
  /// In ru, this message translates to:
  /// **'Брони'**
  String get marketTabOrders;

  /// marketEventQty
  ///
  /// In ru, this message translates to:
  /// **'+{count} шт'**
  String marketEventQty(int count);

  /// torgLive
  ///
  /// In ru, this message translates to:
  /// **'ТОРГ LIVE'**
  String get torgLive;

  /// torgPick
  ///
  /// In ru, this message translates to:
  /// **'Запрос открыт 48 часов'**
  String get torgPick;

  /// torgWaitMore
  ///
  /// In ru, this message translates to:
  /// **'Ждём ещё предложения · запрос открыт 48 часов'**
  String get torgWaitMore;

  /// accountSwitchTo
  ///
  /// In ru, this message translates to:
  /// **'Переключить точку: {name}'**
  String accountSwitchTo(String name);

  /// accountOn
  ///
  /// In ru, this message translates to:
  /// **'вкл'**
  String get accountOn;

  /// accountOff
  ///
  /// In ru, this message translates to:
  /// **'выкл'**
  String get accountOff;

  /// cashierTotalMore
  ///
  /// In ru, this message translates to:
  /// **'Итого · скидка, клиент'**
  String get cashierTotalMore;

  /// marketPriceDropped
  ///
  /// In ru, this message translates to:
  /// **'Цена упала'**
  String get marketPriceDropped;

  /// chatEdit
  ///
  /// In ru, this message translates to:
  /// **'Изм.'**
  String get chatEdit;

  /// chatEditDone
  ///
  /// In ru, this message translates to:
  /// **'Готово'**
  String get chatEditDone;

  /// chatEditRead
  ///
  /// In ru, this message translates to:
  /// **'Прочитано'**
  String get chatEditRead;

  /// chatEditHide
  ///
  /// In ru, this message translates to:
  /// **'Убрать из списка'**
  String get chatEditHide;

  /// chatEditHint
  ///
  /// In ru, this message translates to:
  /// **'Чат вернётся, когда в нём напишут'**
  String get chatEditHint;

  /// chatOnline
  ///
  /// In ru, this message translates to:
  /// **'в сети'**
  String get chatOnline;

  /// chatSeenMinutes
  ///
  /// In ru, this message translates to:
  /// **'в сети {minutes} мин назад'**
  String chatSeenMinutes(int minutes);

  /// chatSeenHours
  ///
  /// In ru, this message translates to:
  /// **'в сети {hours} ч назад'**
  String chatSeenHours(int hours);

  /// chatSeenYesterday
  ///
  /// In ru, this message translates to:
  /// **'в сети вчера'**
  String get chatSeenYesterday;

  /// chatSeenDate
  ///
  /// In ru, this message translates to:
  /// **'в сети {date}'**
  String chatSeenDate(String date);

  /// chatOnlineMarket
  ///
  /// In ru, this message translates to:
  /// **'{status}, из Маркета'**
  String chatOnlineMarket(String status);

  /// chatVoiceRecord
  ///
  /// In ru, this message translates to:
  /// **'Записать голосовое'**
  String get chatVoiceRecord;

  /// chatVoiceSend
  ///
  /// In ru, this message translates to:
  /// **'Отправить голосовое'**
  String get chatVoiceSend;

  /// chatVoiceCancel
  ///
  /// In ru, this message translates to:
  /// **'Удалить запись'**
  String get chatVoiceCancel;

  /// chatVoicePlay
  ///
  /// In ru, this message translates to:
  /// **'Слушать голосовое'**
  String get chatVoicePlay;

  /// chatVoicePause
  ///
  /// In ru, this message translates to:
  /// **'Пауза'**
  String get chatVoicePause;

  /// chatVoiceFailed
  ///
  /// In ru, this message translates to:
  /// **'Не удалось записать. Разрешите доступ к микрофону в настройках телефона'**
  String get chatVoiceFailed;

  /// chatCircleRecord
  ///
  /// In ru, this message translates to:
  /// **'Видео-кружок'**
  String get chatCircleRecord;

  /// chatCircleStart
  ///
  /// In ru, this message translates to:
  /// **'Снимать'**
  String get chatCircleStart;

  /// chatCircleStop
  ///
  /// In ru, this message translates to:
  /// **'Готово, отправить'**
  String get chatCircleStop;

  /// chatCircleFlip
  ///
  /// In ru, this message translates to:
  /// **'Другая камера'**
  String get chatCircleFlip;

  /// chatCirclePlay
  ///
  /// In ru, this message translates to:
  /// **'Смотреть видео'**
  String get chatCirclePlay;

  /// chatCircleFailed
  ///
  /// In ru, this message translates to:
  /// **'Камера недоступна. Разрешите доступ в настройках телефона'**
  String get chatCircleFailed;

  /// chatMediaOffline
  ///
  /// In ru, this message translates to:
  /// **'Файл ещё не пришёл. Откроется, когда будет связь'**
  String get chatMediaOffline;

  /// chatAttachFile
  ///
  /// In ru, this message translates to:
  /// **'Файл'**
  String get chatAttachFile;

  /// chatAttachInvoice
  ///
  /// In ru, this message translates to:
  /// **'Счёт'**
  String get chatAttachInvoice;

  /// chatAttachPassport
  ///
  /// In ru, this message translates to:
  /// **'Паспорт'**
  String get chatAttachPassport;

  /// chatFileTooBig
  ///
  /// In ru, this message translates to:
  /// **'Файл больше 20 МБ, такой не отправить'**
  String get chatFileTooBig;

  /// chatFileSize
  ///
  /// In ru, this message translates to:
  /// **'{size} МБ'**
  String chatFileSize(String size);

  /// chatFileSizeKb
  ///
  /// In ru, this message translates to:
  /// **'{size} КБ'**
  String chatFileSizeKb(int size);

  /// chatInvoiceTitle
  ///
  /// In ru, this message translates to:
  /// **'За что'**
  String get chatInvoiceTitle;

  /// chatInvoiceTitleHint
  ///
  /// In ru, this message translates to:
  /// **'Например: iPhone 13, чехол'**
  String get chatInvoiceTitleHint;

  /// chatInvoiceAmount
  ///
  /// In ru, this message translates to:
  /// **'Сумма, сом'**
  String get chatInvoiceAmount;

  /// chatInvoiceSend
  ///
  /// In ru, this message translates to:
  /// **'Отправить счёт'**
  String get chatInvoiceSend;

  /// chatInvoiceLabel
  ///
  /// In ru, this message translates to:
  /// **'Счёт'**
  String get chatInvoiceLabel;

  /// chatPassportLabel
  ///
  /// In ru, this message translates to:
  /// **'Паспорт телефона'**
  String get chatPassportLabel;

  /// chatPassportAttach
  ///
  /// In ru, this message translates to:
  /// **'Приложить к сообщению'**
  String get chatPassportAttach;

  /// chatTorgWaiting
  ///
  /// In ru, this message translates to:
  /// **'{count, plural, one{{count} покупатель ждёт цену} few{{count} покупателя ждут цену} many{{count} покупателей ждут цену} other{{count} покупателя ждут цену}}'**
  String chatTorgWaiting(int count);

  /// chatTorgUpTo
  ///
  /// In ru, this message translates to:
  /// **'{text} до {price}'**
  String chatTorgUpTo(String text, String price);

  /// unitAddPhoto
  ///
  /// In ru, this message translates to:
  /// **'Фото'**
  String get unitAddPhoto;

  /// unitPhotoCount
  ///
  /// In ru, this message translates to:
  /// **'Фото · {count}'**
  String unitPhotoCount(int count);

  /// unitPhotoBox
  ///
  /// In ru, this message translates to:
  /// **'IMEI считан с коробки'**
  String get unitPhotoBox;

  /// unitPhotoSaved
  ///
  /// In ru, this message translates to:
  /// **'Фото добавлено'**
  String get unitPhotoSaved;

  /// unitPhotoBoxSaved
  ///
  /// In ru, this message translates to:
  /// **'Фото добавлено: IMEI на коробке совпал'**
  String get unitPhotoBoxSaved;

  /// unitPhotoLabel
  ///
  /// In ru, this message translates to:
  /// **'Фото {index} из {count}'**
  String unitPhotoLabel(int index, int count);

  /// unitEventReceivedFrom
  ///
  /// In ru, this message translates to:
  /// **'Приход от «{supplier}»'**
  String unitEventReceivedFrom(String supplier);

  /// unitEventInvoice
  ///
  /// In ru, this message translates to:
  /// **'накладная {number}'**
  String unitEventInvoice(String number);

  /// unitEventBoxPhoto
  ///
  /// In ru, this message translates to:
  /// **'фото коробки'**
  String get unitEventBoxPhoto;

  /// unitEventMoved
  ///
  /// In ru, this message translates to:
  /// **'Перемещён: {route}'**
  String unitEventMoved(String route);

  /// unitEventBooked
  ///
  /// In ru, this message translates to:
  /// **'Забронирован в Маркете'**
  String get unitEventBooked;

  /// unitEventBookedModel
  ///
  /// In ru, this message translates to:
  /// **'Ждут такую модель из Маркета'**
  String get unitEventBookedModel;

  /// unitEventBookingCode
  ///
  /// In ru, this message translates to:
  /// **'бронь {code}'**
  String unitEventBookingCode(String code);

  /// unitLife
  ///
  /// In ru, this message translates to:
  /// **'Жизнь телефона'**
  String get unitLife;

  /// receiptSupplier
  ///
  /// In ru, this message translates to:
  /// **'Поставщик'**
  String get receiptSupplier;

  /// receiptSupplierHint
  ///
  /// In ru, this message translates to:
  /// **'Например: Мобайл Опт'**
  String get receiptSupplierHint;

  /// receiptInvoice
  ///
  /// In ru, this message translates to:
  /// **'Накладная №'**
  String get receiptInvoice;

  /// receiptPickModelMore
  ///
  /// In ru, this message translates to:
  /// **'Ещё {count} IMEI с фото: добавятся к этой модели'**
  String receiptPickModelMore(int count);

  /// receiptImported
  ///
  /// In ru, this message translates to:
  /// **'Добавлено с фото: {added}. Уже были: {skipped}'**
  String receiptImported(int added, int skipped);

  /// goodsPacePerDay
  ///
  /// In ru, this message translates to:
  /// **'Продаёте {perDay} в день · осталось {left}'**
  String goodsPacePerDay(int perDay, int left);

  /// goodsSoldPerDay
  ///
  /// In ru, this message translates to:
  /// **'в продаже {perDay} в день'**
  String goodsSoldPerDay(int perDay);

  /// goodsSoldMonth
  ///
  /// In ru, this message translates to:
  /// **'{count} за месяц'**
  String goodsSoldMonth(int count);

  /// homeToday
  ///
  /// In ru, this message translates to:
  /// **'Сегодня'**
  String get homeToday;

  /// homeOverdue
  ///
  /// In ru, this message translates to:
  /// **'Просроченные долги'**
  String get homeOverdue;

  /// homeOverdueHint
  ///
  /// In ru, this message translates to:
  /// **'{clients} · {amount}'**
  String homeOverdueHint(String clients, String amount);

  /// homeAlertOpen
  ///
  /// In ru, this message translates to:
  /// **'Решить'**
  String get homeAlertOpen;

  /// reportsHeadDay
  ///
  /// In ru, this message translates to:
  /// **'День лучше вчерашнего'**
  String get reportsHeadDay;

  /// reportsHeadWeek
  ///
  /// In ru, this message translates to:
  /// **'Неделя лучше прошлой'**
  String get reportsHeadWeek;

  /// reportsHeadMonth
  ///
  /// In ru, this message translates to:
  /// **'Месяц лучше прошлого'**
  String get reportsHeadMonth;

  /// reportsHeadCustom
  ///
  /// In ru, this message translates to:
  /// **'Период лучше прошлого'**
  String get reportsHeadCustom;

  /// reportsHeadDayWorse
  ///
  /// In ru, this message translates to:
  /// **'День слабее вчерашнего'**
  String get reportsHeadDayWorse;

  /// reportsHeadWeekWorse
  ///
  /// In ru, this message translates to:
  /// **'Неделя слабее прошлой'**
  String get reportsHeadWeekWorse;

  /// reportsHeadMonthWorse
  ///
  /// In ru, this message translates to:
  /// **'Месяц слабее прошлого'**
  String get reportsHeadMonthWorse;

  /// reportsHeadCustomWorse
  ///
  /// In ru, this message translates to:
  /// **'Период слабее прошлого'**
  String get reportsHeadCustomWorse;

  /// reportsHeadPercent
  ///
  /// In ru, this message translates to:
  /// **'на {percent}%'**
  String reportsHeadPercent(int percent);

  /// reportsRecord
  ///
  /// In ru, this message translates to:
  /// **'{day} — рекорд.'**
  String reportsRecord(String day);

  /// reportsBest
  ///
  /// In ru, this message translates to:
  /// **'Лучший день: {day}.'**
  String reportsBest(String day);

  /// reportsExportDay
  ///
  /// In ru, this message translates to:
  /// **'Выгрузить день'**
  String get reportsExportDay;

  /// reportsExportWeek
  ///
  /// In ru, this message translates to:
  /// **'Выгрузить неделю'**
  String get reportsExportWeek;

  /// reportsExportMonth
  ///
  /// In ru, this message translates to:
  /// **'Выгрузить месяц'**
  String get reportsExportMonth;

  /// reportsExportSheets
  ///
  /// In ru, this message translates to:
  /// **'4 листа · закупки в файле нет'**
  String get reportsExportSheets;

  /// reportsPdf
  ///
  /// In ru, this message translates to:
  /// **'PDF'**
  String get reportsPdf;

  /// reportsTelegram
  ///
  /// In ru, this message translates to:
  /// **'Telegram'**
  String get reportsTelegram;

  /// reportsExportFailed
  ///
  /// In ru, this message translates to:
  /// **'Не получилось собрать файл. Попробуйте ещё раз'**
  String get reportsExportFailed;

  /// reportsBase
  ///
  /// In ru, this message translates to:
  /// **'База: {count} записей · на телефоне и в облаке'**
  String reportsBase(String count);

  /// reportsBaseWaiting
  ///
  /// In ru, this message translates to:
  /// **'База: {count} записей · ждут отправки: {waiting}'**
  String reportsBaseWaiting(String count, int waiting);

  /// reportsColName
  ///
  /// In ru, this message translates to:
  /// **'Название'**
  String get reportsColName;

  /// reportsColQty
  ///
  /// In ru, this message translates to:
  /// **'Штук'**
  String get reportsColQty;

  /// reportsColSum
  ///
  /// In ru, this message translates to:
  /// **'Сумма'**
  String get reportsColSum;

  /// reportsColChecks
  ///
  /// In ru, this message translates to:
  /// **'Чеков'**
  String get reportsColChecks;

  /// reportsColRefunds
  ///
  /// In ru, this message translates to:
  /// **'Отмен'**
  String get reportsColRefunds;

  /// aiNext
  ///
  /// In ru, this message translates to:
  /// **'Дальше'**
  String get aiNext;

  /// aiModeTitle
  ///
  /// In ru, this message translates to:
  /// **'Как мне думать?'**
  String get aiModeTitle;

  /// aiModeText
  ///
  /// In ru, this message translates to:
  /// **'Сменить можно в любой момент'**
  String get aiModeText;

  /// aiModeNormal
  ///
  /// In ru, this message translates to:
  /// **'Обычный'**
  String get aiModeNormal;

  /// aiModeNormalText
  ///
  /// In ru, this message translates to:
  /// **'Отвечаю сразу. На каждый день'**
  String get aiModeNormalText;

  /// aiModeTurbo
  ///
  /// In ru, this message translates to:
  /// **'Турбо'**
  String get aiModeTurbo;

  /// aiModeTurboText
  ///
  /// In ru, this message translates to:
  /// **'Управляю магазином сам: обход, цены, расходы, несколько дел подряд. Деньги и запись — после вашего «да»'**
  String get aiModeTurboText;

  /// aiModeChange
  ///
  /// In ru, this message translates to:
  /// **'Режим: {mode}. Сменить'**
  String aiModeChange(String mode);

  /// aiCashOk
  ///
  /// In ru, this message translates to:
  /// **'касса сошлась'**
  String get aiCashOk;

  /// aiCashBad
  ///
  /// In ru, this message translates to:
  /// **'касса не сошлась'**
  String get aiCashBad;

  /// aiGreet
  ///
  /// In ru, this message translates to:
  /// **'{name}, {what}'**
  String aiGreet(String name, String what);

  /// aiGreetCash
  ///
  /// In ru, this message translates to:
  /// **'Касса сошлась'**
  String get aiGreetCash;

  /// aiGreetCashBad
  ///
  /// In ru, this message translates to:
  /// **'Касса не сошлась'**
  String get aiGreetCashBad;

  /// aiGreetName
  ///
  /// In ru, this message translates to:
  /// **'{name}, что сделать?'**
  String aiGreetName(String name);

  /// aiBriefOrder
  ///
  /// In ru, this message translates to:
  /// **'{name}: запаса на {days, plural, one{{days} день} few{{days} дня} other{{days} дней}}. Я собрал заказ на {qty} шт —'**
  String aiBriefOrder(String name, int days, int qty);

  /// aiBriefOrderToday
  ///
  /// In ru, this message translates to:
  /// **'{name}: кончается сегодня. Я собрал заказ на {qty} шт —'**
  String aiBriefOrderToday(String name, int qty);

  /// aiBriefOpen
  ///
  /// In ru, this message translates to:
  /// **'посмотрите'**
  String get aiBriefOpen;

  /// aiBriefReleased
  ///
  /// In ru, this message translates to:
  /// **'{name}: срок брони вышел, убрал отложенный чек «{item}»'**
  String aiBriefReleased(String name, String item);

  /// aiListening
  ///
  /// In ru, this message translates to:
  /// **'Слушаю'**
  String get aiListening;

  /// aiListeningHint
  ///
  /// In ru, this message translates to:
  /// **'Нажмите на микрофон, когда закончите'**
  String get aiListeningHint;

  /// aiMic
  ///
  /// In ru, this message translates to:
  /// **'Сказать голосом'**
  String get aiMic;

  /// aiMicStop
  ///
  /// In ru, this message translates to:
  /// **'Закончить'**
  String get aiMicStop;

  /// aiMicDenied
  ///
  /// In ru, this message translates to:
  /// **'Нет доступа к микрофону или распознаванию речи. Напишите поручение текстом'**
  String get aiMicDenied;

  /// aiMicSilent
  ///
  /// In ru, this message translates to:
  /// **'Ничего не расслышал. Скажите ещё раз или напишите'**
  String get aiMicSilent;

  /// aiStepHeldUntil
  ///
  /// In ru, this message translates to:
  /// **'Отложил до {time}'**
  String aiStepHeldUntil(String time);

  /// aiHoldTextUntil
  ///
  /// In ru, this message translates to:
  /// **'Здравствуйте! Отложил для вас {item}. {price}. Ждём до {time}: {place}.'**
  String aiHoldTextUntil(String item, String price, String time, String place);

  /// aiHoldTextNamedUntil
  ///
  /// In ru, this message translates to:
  /// **'Здравствуйте, {name}! Отложил для вас {item}. {price}. Ждём до {time}: {place}.'**
  String aiHoldTextNamedUntil(
    String name,
    String item,
    String price,
    String time,
    String place,
  );

  /// aiHoldCancel
  ///
  /// In ru, this message translates to:
  /// **'Отменить бронь'**
  String get aiHoldCancel;

  /// aiHoldCancelled
  ///
  /// In ru, this message translates to:
  /// **'Бронь отменена'**
  String get aiHoldCancelled;

  /// aiViaTelegram
  ///
  /// In ru, this message translates to:
  /// **'В Telegram'**
  String get aiViaTelegram;

  /// aiSentWhatsApp
  ///
  /// In ru, this message translates to:
  /// **'Сообщение открыто в WhatsApp'**
  String get aiSentWhatsApp;

  /// aiSentTelegram
  ///
  /// In ru, this message translates to:
  /// **'Сообщение открыто в Telegram'**
  String get aiSentTelegram;

  /// aiSentHint
  ///
  /// In ru, this message translates to:
  /// **'Если {name} не придёт до {time}, я уберу отложенный чек и скажу вам'**
  String aiSentHint(String name, String time);

  /// aiSentHintNoName
  ///
  /// In ru, this message translates to:
  /// **'Если клиент не придёт до {time}, я уберу отложенный чек и скажу вам'**
  String aiSentHintNoName(String time);

  /// aiSentOk
  ///
  /// In ru, this message translates to:
  /// **'Хорошо'**
  String get aiSentOk;

  /// aiReportDay
  ///
  /// In ru, this message translates to:
  /// **'Разбор за день'**
  String get aiReportDay;

  /// aiReportWeek
  ///
  /// In ru, this message translates to:
  /// **'Разбор недели'**
  String get aiReportWeek;

  /// aiReportMonth
  ///
  /// In ru, this message translates to:
  /// **'Разбор месяца'**
  String get aiReportMonth;

  /// aiReportPlaces
  ///
  /// In ru, this message translates to:
  /// **'Все точки, {days, plural, one{{days} день} few{{days} дня} other{{days} дней}}'**
  String aiReportPlaces(int days);

  /// aiReportProfit
  ///
  /// In ru, this message translates to:
  /// **'Прибыль {amount}.'**
  String aiReportProfit(String amount);

  /// aiReportRevenue
  ///
  /// In ru, this message translates to:
  /// **'Выручка {amount}.'**
  String aiReportRevenue(String amount);

  /// aiReportLeadHalf
  ///
  /// In ru, this message translates to:
  /// **'Больше половины выручки дал {name}.'**
  String aiReportLeadHalf(String name);

  /// aiReportLeadNearHalf
  ///
  /// In ru, this message translates to:
  /// **'Почти половину выручки дал {name}.'**
  String aiReportLeadNearHalf(String name);

  /// aiReportLead
  ///
  /// In ru, this message translates to:
  /// **'{percent}% выручки дал {name}.'**
  String aiReportLead(int percent, String name);

  /// aiReportOrder
  ///
  /// In ru, this message translates to:
  /// **'Закажите {qty} шт {name}: остатка хватит на {days, plural, one{{days} день} few{{days} дня} other{{days} дней}}.'**
  String aiReportOrder(int qty, String name, int days);

  /// aiReportMore
  ///
  /// In ru, this message translates to:
  /// **'И ещё {count} поз. заканчиваются.'**
  String aiReportMore(int count);

  /// aiReportStale
  ///
  /// In ru, this message translates to:
  /// **'Залежались: {names}. Уцените или выставьте в Маркет.'**
  String aiReportStale(String names);

  /// aiReportOpenOrder
  ///
  /// In ru, this message translates to:
  /// **'Открыть заказ'**
  String get aiReportOpenOrder;

  /// aiReportEdit
  ///
  /// In ru, this message translates to:
  /// **'Изменить'**
  String get aiReportEdit;

  /// aiReportEditDone
  ///
  /// In ru, this message translates to:
  /// **'Готово'**
  String get aiReportEditDone;

  /// aiReportAsk
  ///
  /// In ru, this message translates to:
  /// **'Уточнить или спросить ещё'**
  String get aiReportAsk;

  /// aiOrderTitle
  ///
  /// In ru, this message translates to:
  /// **'Заказ поставщику'**
  String get aiOrderTitle;

  /// aiOrderEmpty
  ///
  /// In ru, this message translates to:
  /// **'Заказывать пока нечего: запасов хватает'**
  String get aiOrderEmpty;

  /// aiOrderHello
  ///
  /// In ru, this message translates to:
  /// **'Здравствуйте! Нужен товар:'**
  String get aiOrderHello;

  /// aiOrderAsk
  ///
  /// In ru, this message translates to:
  /// **'Есть в наличии и по какой цене?'**
  String get aiOrderAsk;

  /// aiOrderLeft
  ///
  /// In ru, this message translates to:
  /// **'хватит на {days, plural, one{{days} день} few{{days} дня} other{{days} дней}}'**
  String aiOrderLeft(int days);

  /// aiOrderSend
  ///
  /// In ru, this message translates to:
  /// **'Отправить поставщику'**
  String get aiOrderSend;

  /// aiOrderFound
  ///
  /// In ru, this message translates to:
  /// **'Что заказать'**
  String get aiOrderFound;

  /// aiOrderLess
  ///
  /// In ru, this message translates to:
  /// **'Меньше'**
  String get aiOrderLess;

  /// aiOrderMore
  ///
  /// In ru, this message translates to:
  /// **'Больше'**
  String get aiOrderMore;

  /// cashierHeldUntil
  ///
  /// In ru, this message translates to:
  /// **'ждём до {time}'**
  String cashierHeldUntil(String time);

  /// marketHint1
  ///
  /// In ru, this message translates to:
  /// **'iPhone 15 Pro'**
  String get marketHint1;

  /// marketHint2
  ///
  /// In ru, this message translates to:
  /// **'AirPods до 20 000'**
  String get marketHint2;

  /// marketHint3
  ///
  /// In ru, this message translates to:
  /// **'Б/у Samsung с гарантией'**
  String get marketHint3;

  /// marketHint4
  ///
  /// In ru, this message translates to:
  /// **'Чехол на 15 Pro'**
  String get marketHint4;

  /// mallSummary
  ///
  /// In ru, this message translates to:
  /// **'{floors, plural, one{{floors} этаж} few{{floors} этажа} other{{floors} этажей}} · {shops, plural, one{{shops} магазин} few{{shops} магазина} other{{shops} магазинов}} в Ordo. Схема, не точный план'**
  String mallSummary(int floors, int shops);

  /// mallFloorShops
  ///
  /// In ru, this message translates to:
  /// **'{shops, plural, one{{shops} магазин} few{{shops} магазина} other{{shops} магазинов}} · {goods}'**
  String mallFloorShops(String goods, int shops);

  /// mallOpenTill
  ///
  /// In ru, this message translates to:
  /// **'Открыто до {time}'**
  String mallOpenTill(String time);

  /// mallClosedTill
  ///
  /// In ru, this message translates to:
  /// **'Закрыто до {time}'**
  String mallClosedTill(String time);

  /// shopHours
  ///
  /// In ru, this message translates to:
  /// **'Часы работы'**
  String get shopHours;

  /// shopHoursHint
  ///
  /// In ru, this message translates to:
  /// **'Укажите, чтобы покупатели видели, открыты ли вы'**
  String get shopHoursHint;

  /// shopHoursOpens
  ///
  /// In ru, this message translates to:
  /// **'Открываемся'**
  String get shopHoursOpens;

  /// shopHoursCloses
  ///
  /// In ru, this message translates to:
  /// **'Закрываемся'**
  String get shopHoursCloses;

  /// shopHoursClear
  ///
  /// In ru, this message translates to:
  /// **'Убрать часы'**
  String get shopHoursClear;

  /// shopHoursValue
  ///
  /// In ru, this message translates to:
  /// **'{opens} – {closes}'**
  String shopHoursValue(String opens, String closes);

  /// accountShop
  ///
  /// In ru, this message translates to:
  /// **'Магазин'**
  String get accountShop;

  /// accountMarketNow
  ///
  /// In ru, this message translates to:
  /// **'Маркет · сейчас'**
  String get accountMarketNow;

  /// accountShopBack
  ///
  /// In ru, this message translates to:
  /// **'Вернуться к своим товарам'**
  String get accountShopBack;

  /// mallMap3d
  ///
  /// In ru, this message translates to:
  /// **'3D-карта'**
  String get mallMap3d;

  /// mallShopsOf
  ///
  /// In ru, this message translates to:
  /// **'{here} из {total}'**
  String mallShopsOf(int here, int total);

  /// productOnHand
  ///
  /// In ru, this message translates to:
  /// **'На складе {count} шт'**
  String productOnHand(int count);

  /// productVariants
  ///
  /// In ru, this message translates to:
  /// **'Варианты'**
  String get productVariants;

  /// productPhones
  ///
  /// In ru, this message translates to:
  /// **'Телефоны на складе · {count}'**
  String productPhones(int count);

  /// productPhoneTail
  ///
  /// In ru, this message translates to:
  /// **'IMEI ···{tail}'**
  String productPhoneTail(String tail);

  /// productPhoneNoImei
  ///
  /// In ru, this message translates to:
  /// **'Без IMEI'**
  String get productPhoneNoImei;

  /// productSell
  ///
  /// In ru, this message translates to:
  /// **'Продать · {price}'**
  String productSell(String price);

  /// moneyToday
  ///
  /// In ru, this message translates to:
  /// **'Сегодня'**
  String get moneyToday;

  /// moneyWeek
  ///
  /// In ru, this message translates to:
  /// **'7 дней'**
  String get moneyWeek;

  /// moneyMonth
  ///
  /// In ru, this message translates to:
  /// **'30 дней'**
  String get moneyMonth;

  /// moneyNet
  ///
  /// In ru, this message translates to:
  /// **'Осталось после расходов'**
  String get moneyNet;

  /// moneyIn
  ///
  /// In ru, this message translates to:
  /// **'Пришло'**
  String get moneyIn;

  /// moneyOut
  ///
  /// In ru, this message translates to:
  /// **'Ушло'**
  String get moneyOut;

  /// moneyAccounts
  ///
  /// In ru, this message translates to:
  /// **'Счета'**
  String get moneyAccounts;

  /// moneyNoMoves
  ///
  /// In ru, this message translates to:
  /// **'Движений нет'**
  String get moneyNoMoves;

  /// moneyMovesCount
  ///
  /// In ru, this message translates to:
  /// **'{count, plural, one{{count} операция} few{{count} операции} many{{count} операций} other{{count} операции}}'**
  String moneyMovesCount(int count);

  /// moneyUpcoming
  ///
  /// In ru, this message translates to:
  /// **'Ближайшие платежи'**
  String get moneyUpcoming;

  /// moneyCalendar
  ///
  /// In ru, this message translates to:
  /// **'Календарь'**
  String get moneyCalendar;

  /// moneyDebtors
  ///
  /// In ru, this message translates to:
  /// **'Должники'**
  String get moneyDebtors;

  /// moneyAllDebtors
  ///
  /// In ru, this message translates to:
  /// **'Все должники'**
  String get moneyAllDebtors;

  /// moneyOverdueShort
  ///
  /// In ru, this message translates to:
  /// **'Просрочено'**
  String get moneyOverdueShort;

  /// moneyWeekDue
  ///
  /// In ru, this message translates to:
  /// **'На этой неделе'**
  String get moneyWeekDue;

  /// moneyNoDebts
  ///
  /// In ru, this message translates to:
  /// **'Вам никто не должен'**
  String get moneyNoDebts;

  /// moneyNoDebtsHint
  ///
  /// In ru, this message translates to:
  /// **'Продажа «в долг» или в рассрочку появится здесь сама.'**
  String get moneyNoDebtsHint;

  /// moneyExpensesPeriod
  ///
  /// In ru, this message translates to:
  /// **'Расходы'**
  String get moneyExpensesPeriod;

  /// moneyExpensesNone
  ///
  /// In ru, this message translates to:
  /// **'За период расходов нет'**
  String get moneyExpensesNone;

  /// moneyReportsHint
  ///
  /// In ru, this message translates to:
  /// **'Выручка, прибыль, выгрузка в Excel'**
  String get moneyReportsHint;

  /// moneyAccountNote
  ///
  /// In ru, this message translates to:
  /// **'Это движение денег по кассе Ordo. Остаток на счёте в банке знает только банк.'**
  String get moneyAccountNote;

  /// moneyFlowSale
  ///
  /// In ru, this message translates to:
  /// **'Продажа'**
  String get moneyFlowSale;

  /// moneyFlowDebt
  ///
  /// In ru, this message translates to:
  /// **'Платёж по долгу'**
  String get moneyFlowDebt;

  /// moneyFlowRefund
  ///
  /// In ru, this message translates to:
  /// **'Возврат'**
  String get moneyFlowRefund;

  /// moneyFlowExpense
  ///
  /// In ru, this message translates to:
  /// **'Расход'**
  String get moneyFlowExpense;

  /// moneyFlowAll
  ///
  /// In ru, this message translates to:
  /// **'Все'**
  String get moneyFlowAll;

  /// moneyFlowIn
  ///
  /// In ru, this message translates to:
  /// **'Приход'**
  String get moneyFlowIn;

  /// moneyFlowOut
  ///
  /// In ru, this message translates to:
  /// **'Расход'**
  String get moneyFlowOut;

  /// debtLate
  ///
  /// In ru, this message translates to:
  /// **'{days, plural, one{Опоздание {days} день} few{Опоздание {days} дня} many{Опоздание {days} дней} other{Опоздание {days} дня}}'**
  String debtLate(int days);

  /// debtDueToday
  ///
  /// In ru, this message translates to:
  /// **'Платёж сегодня'**
  String get debtDueToday;

  /// debtDueTomorrow
  ///
  /// In ru, this message translates to:
  /// **'Платёж завтра'**
  String get debtDueTomorrow;

  /// debtDueOn
  ///
  /// In ru, this message translates to:
  /// **'Платёж {date}'**
  String debtDueOn(String date);

  /// debtNoDue
  ///
  /// In ru, this message translates to:
  /// **'Без срока'**
  String get debtNoDue;

  /// debtSearch
  ///
  /// In ru, this message translates to:
  /// **'Имя, телефон или товар'**
  String get debtSearch;

  /// debtTabWeek
  ///
  /// In ru, this message translates to:
  /// **'Неделя'**
  String get debtTabWeek;

  /// debtFilterInstallment
  ///
  /// In ru, this message translates to:
  /// **'Рассрочка'**
  String get debtFilterInstallment;

  /// debtInstallment
  ///
  /// In ru, this message translates to:
  /// **'Рассрочка'**
  String get debtInstallment;

  /// debtSimple
  ///
  /// In ru, this message translates to:
  /// **'Долг'**
  String get debtSimple;

  /// debtLeft
  ///
  /// In ru, this message translates to:
  /// **'Осталось'**
  String get debtLeft;

  /// debtPaidOf
  ///
  /// In ru, this message translates to:
  /// **'Оплачено {paid} из {total}'**
  String debtPaidOf(String paid, String total);

  /// debtWrite
  ///
  /// In ru, this message translates to:
  /// **'WhatsApp'**
  String get debtWrite;

  /// debtCall
  ///
  /// In ru, this message translates to:
  /// **'Позвонить'**
  String get debtCall;

  /// debtSchedule
  ///
  /// In ru, this message translates to:
  /// **'График платежей'**
  String get debtSchedule;

  /// debtStepPaid
  ///
  /// In ru, this message translates to:
  /// **'Оплачен'**
  String get debtStepPaid;

  /// debtStepPart
  ///
  /// In ru, this message translates to:
  /// **'Внесено {amount}'**
  String debtStepPart(String amount);

  /// debtStepLate
  ///
  /// In ru, this message translates to:
  /// **'Просрочен'**
  String get debtStepLate;

  /// debtStepNext
  ///
  /// In ru, this message translates to:
  /// **'Следующий'**
  String get debtStepNext;

  /// debtHistory
  ///
  /// In ru, this message translates to:
  /// **'История платежей'**
  String get debtHistory;

  /// debtHistoryEmpty
  ///
  /// In ru, this message translates to:
  /// **'Платежей ещё не было'**
  String get debtHistoryEmpty;

  /// debtSince
  ///
  /// In ru, this message translates to:
  /// **'Продажа {date}'**
  String debtSince(String date);

  /// debtClosed
  ///
  /// In ru, this message translates to:
  /// **'Долг закрыт'**
  String get debtClosed;

  /// debtClosedHint
  ///
  /// In ru, this message translates to:
  /// **'Всё оплачено. Платежи остались в истории денег.'**
  String get debtClosedHint;

  /// debtSearchEmpty
  ///
  /// In ru, this message translates to:
  /// **'Никого не нашли'**
  String get debtSearchEmpty;

  /// debtPayStep
  ///
  /// In ru, this message translates to:
  /// **'Платёж по графику'**
  String get debtPayStep;

  /// debtPayAll
  ///
  /// In ru, this message translates to:
  /// **'Весь остаток'**
  String get debtPayAll;

  /// debtPayMethod
  ///
  /// In ru, this message translates to:
  /// **'Куда поступили деньги'**
  String get debtPayMethod;

  /// calendarTitle
  ///
  /// In ru, this message translates to:
  /// **'Календарь платежей'**
  String get calendarTitle;

  /// calendarMonthDue
  ///
  /// In ru, this message translates to:
  /// **'Ждём за месяц'**
  String get calendarMonthDue;

  /// calendarDayEmpty
  ///
  /// In ru, this message translates to:
  /// **'В этот день платежей нет'**
  String get calendarDayEmpty;

  /// calendarOverdue
  ///
  /// In ru, this message translates to:
  /// **'Просрочено раньше'**
  String get calendarOverdue;

  /// calendarPrev
  ///
  /// In ru, this message translates to:
  /// **'Предыдущий месяц'**
  String get calendarPrev;

  /// calendarNext
  ///
  /// In ru, this message translates to:
  /// **'Следующий месяц'**
  String get calendarNext;

  /// expensesEmpty
  ///
  /// In ru, this message translates to:
  /// **'Расходов пока нет'**
  String get expensesEmpty;

  /// expensesEmptyHint
  ///
  /// In ru, this message translates to:
  /// **'Аренда, такси, зарплата: запишите — и «Деньги» покажут чистый остаток.'**
  String get expensesEmptyHint;

  /// expensesByKind
  ///
  /// In ru, this message translates to:
  /// **'По видам'**
  String get expensesByKind;

  /// stockMenuTitle
  ///
  /// In ru, this message translates to:
  /// **'Что сделать'**
  String get stockMenuTitle;

  /// stockMenuOpen
  ///
  /// In ru, this message translates to:
  /// **'Действия на складе'**
  String get stockMenuOpen;

  /// stockPhotoHint
  ///
  /// In ru, this message translates to:
  /// **'Снимите коробки, модель и IMEI впишутся сами'**
  String get stockPhotoHint;

  /// stockExcel
  ///
  /// In ru, this message translates to:
  /// **'Накладная Excel'**
  String get stockExcel;

  /// stockExcelHint
  ///
  /// In ru, this message translates to:
  /// **'Загрузить файл или выгрузить остатки'**
  String get stockExcelHint;

  /// stockIncomingHint
  ///
  /// In ru, this message translates to:
  /// **'Откройте, чтобы принять на точку'**
  String get stockIncomingHint;

  /// opsIncomingTitle
  ///
  /// In ru, this message translates to:
  /// **'Приёмка'**
  String get opsIncomingTitle;

  /// opsIncomingEmpty
  ///
  /// In ru, this message translates to:
  /// **'Всё принято'**
  String get opsIncomingEmpty;

  /// opsIncomingEmptyHint
  ///
  /// In ru, this message translates to:
  /// **'Когда другая точка отправит товар, он появится здесь.'**
  String get opsIncomingEmptyHint;

  /// pickPeopleTitle
  ///
  /// In ru, this message translates to:
  /// **'Кого добавить'**
  String get pickPeopleTitle;

  /// pickPeopleOne
  ///
  /// In ru, this message translates to:
  /// **'С кем чат'**
  String get pickPeopleOne;

  /// pickPeopleCount
  ///
  /// In ru, this message translates to:
  /// **'Выбрано: {count}'**
  String pickPeopleCount(int count);

  /// pickPeopleNext
  ///
  /// In ru, this message translates to:
  /// **'Далее'**
  String get pickPeopleNext;

  /// pickPeopleAdd
  ///
  /// In ru, this message translates to:
  /// **'Добавить в группу'**
  String get pickPeopleAdd;

  /// pickPeopleAllIn
  ///
  /// In ru, this message translates to:
  /// **'Все коллеги уже в группе'**
  String get pickPeopleAllIn;

  /// pickPeopleNotFound
  ///
  /// In ru, this message translates to:
  /// **'Никого не нашли'**
  String get pickPeopleNotFound;

  /// pickPeopleRemove
  ///
  /// In ru, this message translates to:
  /// **'Убрать из выбранных: {name}'**
  String pickPeopleRemove(String name);

  /// incognitoPickHint
  ///
  /// In ru, this message translates to:
  /// **'Сообщения исчезнут сами. Срок меняется прямо в чате.'**
  String get incognitoPickHint;

  /// groupNewTitle
  ///
  /// In ru, this message translates to:
  /// **'Новая группа'**
  String get groupNewTitle;

  /// groupEditTitle
  ///
  /// In ru, this message translates to:
  /// **'Название и фото'**
  String get groupEditTitle;

  /// groupPhotoAdd
  ///
  /// In ru, this message translates to:
  /// **'Поставить фото'**
  String get groupPhotoAdd;

  /// groupPhotoChange
  ///
  /// In ru, this message translates to:
  /// **'Сменить фото'**
  String get groupPhotoChange;

  /// groupCreate
  ///
  /// In ru, this message translates to:
  /// **'Создать группу'**
  String get groupCreate;

  /// groupPeople
  ///
  /// In ru, this message translates to:
  /// **'{count, plural, one{{count} участник} few{{count} участника} many{{count} участников} other{{count} участника}}'**
  String groupPeople(int count);

  /// infoGroup
  ///
  /// In ru, this message translates to:
  /// **'О группе'**
  String get infoGroup;

  /// infoChat
  ///
  /// In ru, this message translates to:
  /// **'О чате'**
  String get infoChat;

  /// infoEdit
  ///
  /// In ru, this message translates to:
  /// **'Изменить'**
  String get infoEdit;

  /// infoAddPerson
  ///
  /// In ru, this message translates to:
  /// **'Добавить участника'**
  String get infoAddPerson;

  /// infoYou
  ///
  /// In ru, this message translates to:
  /// **'Вы'**
  String get infoYou;

  /// infoCreator
  ///
  /// In ru, this message translates to:
  /// **'автор группы'**
  String get infoCreator;

  /// infoRemove
  ///
  /// In ru, this message translates to:
  /// **'Убрать из группы'**
  String get infoRemove;

  /// infoRemoveAsk
  ///
  /// In ru, this message translates to:
  /// **'Убрать {name} из группы?'**
  String infoRemoveAsk(String name);

  /// infoRemoveText
  ///
  /// In ru, this message translates to:
  /// **'Новых сообщений этот человек больше не увидит.'**
  String get infoRemoveText;

  /// infoLeave
  ///
  /// In ru, this message translates to:
  /// **'Выйти из группы'**
  String get infoLeave;

  /// infoLeaveAsk
  ///
  /// In ru, this message translates to:
  /// **'Выйти из группы?'**
  String get infoLeaveAsk;

  /// infoLeaveText
  ///
  /// In ru, this message translates to:
  /// **'Переписка пропадёт с вашего телефона. Вернуть вас сможет любой участник.'**
  String get infoLeaveText;

  /// infoWrite
  ///
  /// In ru, this message translates to:
  /// **'Написать'**
  String get infoWrite;

  /// infoHide
  ///
  /// In ru, this message translates to:
  /// **'Убрать из списка'**
  String get infoHide;

  /// infoCode
  ///
  /// In ru, this message translates to:
  /// **'Код для соседей'**
  String get infoCode;

  /// infoCodeHint
  ///
  /// In ru, this message translates to:
  /// **'{code} · нажмите, чтобы скопировать'**
  String infoCodeHint(String code);

  /// infoMembers
  ///
  /// In ru, this message translates to:
  /// **'Участники'**
  String get infoMembers;

  /// floorCreateTab
  ///
  /// In ru, this message translates to:
  /// **'Создать'**
  String get floorCreateTab;

  /// floorJoinTab
  ///
  /// In ru, this message translates to:
  /// **'Войти по коду'**
  String get floorJoinTab;

  /// chatToBottom
  ///
  /// In ru, this message translates to:
  /// **'К последним сообщениям'**
  String get chatToBottom;

  /// chatCirclePause
  ///
  /// In ru, this message translates to:
  /// **'Остановить кружок'**
  String get chatCirclePause;

  /// chatSwipeRead
  ///
  /// In ru, this message translates to:
  /// **'Прочитано'**
  String get chatSwipeRead;

  /// chatSwipeHide
  ///
  /// In ru, this message translates to:
  /// **'Убрать'**
  String get chatSwipeHide;

  /// profileTitle
  ///
  /// In ru, this message translates to:
  /// **'Мой профиль'**
  String get profileTitle;

  /// profileName
  ///
  /// In ru, this message translates to:
  /// **'Имя и фамилия'**
  String get profileName;

  /// profileNameHint
  ///
  /// In ru, this message translates to:
  /// **'Как вас видят коллеги и клиенты'**
  String get profileNameHint;

  /// profilePhone
  ///
  /// In ru, this message translates to:
  /// **'Номер для входа'**
  String get profilePhone;

  /// profilePhotoAdd
  ///
  /// In ru, this message translates to:
  /// **'Поставить фото'**
  String get profilePhotoAdd;

  /// profilePhotoChange
  ///
  /// In ru, this message translates to:
  /// **'Сменить фото'**
  String get profilePhotoChange;

  /// profilePhotoNew
  ///
  /// In ru, this message translates to:
  /// **'Снять или выбрать'**
  String get profilePhotoNew;

  /// profilePhotoOpen
  ///
  /// In ru, this message translates to:
  /// **'Посмотреть'**
  String get profilePhotoOpen;

  /// profilePhotoDelete
  ///
  /// In ru, this message translates to:
  /// **'Убрать фото'**
  String get profilePhotoDelete;

  /// profileAsBuyer
  ///
  /// In ru, this message translates to:
  /// **'Когда я покупатель'**
  String get profileAsBuyer;

  /// profileShow
  ///
  /// In ru, this message translates to:
  /// **'Показывать магазинам имя и фото'**
  String get profileShow;

  /// profileShowOn
  ///
  /// In ru, this message translates to:
  /// **'Продавцы видят, кто им пишет'**
  String get profileShowOn;

  /// profileShowOff
  ///
  /// In ru, this message translates to:
  /// **'Для продавцов вы «Покупатель»'**
  String get profileShowOff;

  /// profileSaved
  ///
  /// In ru, this message translates to:
  /// **'Сохранено'**
  String get profileSaved;

  /// profileOpen
  ///
  /// In ru, this message translates to:
  /// **'Имя, фото и видимость'**
  String get profileOpen;

  /// chatAttachCancel
  ///
  /// In ru, this message translates to:
  /// **'Отмена'**
  String get chatAttachCancel;

  /// chatAttachAlbum
  ///
  /// In ru, this message translates to:
  /// **'Альбом'**
  String get chatAttachAlbum;

  /// chatAttachSelected
  ///
  /// In ru, this message translates to:
  /// **'{count, plural, other{Выбрано {count}}}'**
  String chatAttachSelected(int count);

  /// chatAttachPhoto
  ///
  /// In ru, this message translates to:
  /// **'Фото {number}'**
  String chatAttachPhoto(int number);

  /// chatAttachAccess
  ///
  /// In ru, this message translates to:
  /// **'Открыть доступ'**
  String get chatAttachAccess;

  /// chatAttachAccessHint
  ///
  /// In ru, this message translates to:
  /// **'Последние фото появятся здесь'**
  String get chatAttachAccessHint;

  /// chatAttachSendPhotos
  ///
  /// In ru, this message translates to:
  /// **'{count, plural, one{Отправить {count} фото} other{Отправить {count} фото}}'**
  String chatAttachSendPhotos(int count);

  /// chatAttachMax
  ///
  /// In ru, this message translates to:
  /// **'За раз можно отправить {count} фото'**
  String chatAttachMax(int count);

  /// chatAttachFailed
  ///
  /// In ru, this message translates to:
  /// **'Не получилось прочитать фото. Выберите другое.'**
  String get chatAttachFailed;

  /// marketOnline
  ///
  /// In ru, this message translates to:
  /// **'На связи'**
  String get marketOnline;

  /// marketOnlineReplies
  ///
  /// In ru, this message translates to:
  /// **'{minutes, plural, one{На связи, отвечает за {minutes} минуту} few{На связи, отвечает за {minutes} минуты} other{На связи, отвечает за {minutes} минут}}'**
  String marketOnlineReplies(int minutes);

  /// shopMarketPhoneName
  ///
  /// In ru, this message translates to:
  /// **'Кто отвечает, например Нурлан'**
  String get shopMarketPhoneName;

  /// analyticsOut
  ///
  /// In ru, this message translates to:
  /// **'Закончился. Закажите {order} шт: хватит на две недели.'**
  String analyticsOut(int order);

  /// analyticsEnough
  ///
  /// In ru, this message translates to:
  /// **'Осталось {left} шт, хватит на {days, plural, one{{days} день} few{{days} дня} other{{days} дней}}.'**
  String analyticsEnough(int left, int days);

  /// analyticsOrder
  ///
  /// In ru, this message translates to:
  /// **'Осталось {left} шт, хватит на {days, plural, =0{несколько часов} one{{days} день} few{{days} дня} other{{days} дней}}. Закажите {order} шт.'**
  String analyticsOrder(int left, int order, int days);

  /// photoReceiptMemory
  ///
  /// In ru, this message translates to:
  /// **'Память'**
  String get photoReceiptMemory;

  /// photoReceiptColor
  ///
  /// In ru, this message translates to:
  /// **'Цвет'**
  String get photoReceiptColor;

  /// photoReceiptCostShort
  ///
  /// In ru, this message translates to:
  /// **'Закупка'**
  String get photoReceiptCostShort;

  /// photoReceiptCostHint
  ///
  /// In ru, this message translates to:
  /// **'Впишите сумму'**
  String get photoReceiptCostHint;

  /// photoReceiptSom
  ///
  /// In ru, this message translates to:
  /// **'сом'**
  String get photoReceiptSom;

  /// chatAttachAll
  ///
  /// In ru, this message translates to:
  /// **'Все фото'**
  String get chatAttachAll;

  /// homeMarketHint
  ///
  /// In ru, this message translates to:
  /// **'Цены всех магазинов'**
  String get homeMarketHint;

  /// homeTorgHint
  ///
  /// In ru, this message translates to:
  /// **'Магазины предлагают цену'**
  String get homeTorgHint;

  /// homePhotoShort
  ///
  /// In ru, this message translates to:
  /// **'По фото'**
  String get homePhotoShort;

  /// onboardingPersonTitle
  ///
  /// In ru, this message translates to:
  /// **'Как вас зовут?'**
  String get onboardingPersonTitle;

  /// onboardingPersonSubtitle
  ///
  /// In ru, this message translates to:
  /// **'Имя и фото увидят те, с кем вы переписываетесь. Магазинам покупатель их не показывает, пока сам не разрешит.'**
  String get onboardingPersonSubtitle;

  /// onboardingRoleTitle
  ///
  /// In ru, this message translates to:
  /// **'Зачем вам Ordo?'**
  String get onboardingRoleTitle;

  /// onboardingRoleBuyer
  ///
  /// In ru, this message translates to:
  /// **'Я покупаю'**
  String get onboardingRoleBuyer;

  /// onboardingRoleBuyerHint
  ///
  /// In ru, this message translates to:
  /// **'Телефоны из магазинов рядом, торг за цену и чаты'**
  String get onboardingRoleBuyerHint;

  /// onboardingRoleShop
  ///
  /// In ru, this message translates to:
  /// **'У меня магазин'**
  String get onboardingRoleShop;

  /// onboardingRoleShopHint
  ///
  /// In ru, this message translates to:
  /// **'Касса, склад по IMEI, долги и команда'**
  String get onboardingRoleShopHint;

  /// onboardingRoleNote
  ///
  /// In ru, this message translates to:
  /// **'Склад и кассу видят только владелец и те, кого он пригласил. Магазин можно открыть и позже.'**
  String get onboardingRoleNote;

  /// profileFindable
  ///
  /// In ru, this message translates to:
  /// **'Находить меня по номеру'**
  String get profileFindable;

  /// profileFindableOn
  ///
  /// In ru, this message translates to:
  /// **'Кто знает ваш номер, может написать'**
  String get profileFindableOn;

  /// profileFindableOff
  ///
  /// In ru, this message translates to:
  /// **'По номеру вас никто не найдёт'**
  String get profileFindableOff;

  /// chatPhoneNotFound
  ///
  /// In ru, this message translates to:
  /// **'{phone} в Ordo не нашли'**
  String chatPhoneNotFound(Object phone);

  /// chatPhoneSearching
  ///
  /// In ru, this message translates to:
  /// **'Ищем {phone}'**
  String chatPhoneSearching(Object phone);

  /// chatLookupTooOften
  ///
  /// In ru, this message translates to:
  /// **'Слишком много поисков. Попробуйте через час'**
  String get chatLookupTooOften;

  /// chatRolePerson
  ///
  /// In ru, this message translates to:
  /// **'Знакомый'**
  String get chatRolePerson;

  /// chatPeople
  ///
  /// In ru, this message translates to:
  /// **'Люди'**
  String get chatPeople;

  /// accountOpenShop
  ///
  /// In ru, this message translates to:
  /// **'Открыть свой магазин'**
  String get accountOpenShop;

  /// accountOpenShopHint
  ///
  /// In ru, this message translates to:
  /// **'Касса и склад'**
  String get accountOpenShopHint;

  /// mallTurnHint
  ///
  /// In ru, this message translates to:
  /// **'Крутите пальцем, двумя — ближе'**
  String get mallTurnHint;

  /// aiYesExpense
  ///
  /// In ru, this message translates to:
  /// **'Да, записать расход'**
  String get aiYesExpense;

  /// aiYesPrices
  ///
  /// In ru, this message translates to:
  /// **'{count, plural, one{Да, сменить {count} цену} few{Да, сменить {count} цены} other{Да, сменить {count} цен}}'**
  String aiYesPrices(int count);

  /// aiNo
  ///
  /// In ru, this message translates to:
  /// **'Нет, не менять'**
  String get aiNo;

  /// aiPriceWas
  ///
  /// In ru, this message translates to:
  /// **'Было {price}'**
  String aiPriceWas(Object price);

  /// aiConfirmTitle
  ///
  /// In ru, this message translates to:
  /// **'Записать?'**
  String get aiConfirmTitle;

  /// aiConfirmPrices
  ///
  /// In ru, this message translates to:
  /// **'Новые цены. Менять?'**
  String get aiConfirmPrices;

  /// aiConfirmHint
  ///
  /// In ru, this message translates to:
  /// **'Пока вы не нажали «Да», ничего не изменилось'**
  String get aiConfirmHint;

  /// aiDone
  ///
  /// In ru, this message translates to:
  /// **'Готово, записал'**
  String get aiDone;

  /// aiStaleNone
  ///
  /// In ru, this message translates to:
  /// **'Залежавшихся телефонов, которые можно уценить, нет'**
  String get aiStaleNone;

  /// aiNotAllowed
  ///
  /// In ru, this message translates to:
  /// **'Это может только владелец или администратор'**
  String get aiNotAllowed;

  /// aiTurboOnly
  ///
  /// In ru, this message translates to:
  /// **'Это я делаю в Турбо'**
  String get aiTurboOnly;

  /// aiTurboOnlyText
  ///
  /// In ru, this message translates to:
  /// **'В Турбо я сам меняю цены, записываю расходы и обхожу магазин. Перед записью всегда спрошу'**
  String get aiTurboOnlyText;

  /// aiTurboOn
  ///
  /// In ru, this message translates to:
  /// **'Включить Турбо'**
  String get aiTurboOn;

  /// aiCheckupTitle
  ///
  /// In ru, this message translates to:
  /// **'Обошёл магазин. Вот что требует внимания'**
  String get aiCheckupTitle;

  /// aiCheckupGood
  ///
  /// In ru, this message translates to:
  /// **'Обошёл магазин. Всё в порядке'**
  String get aiCheckupGood;

  /// aiCheckNoShift
  ///
  /// In ru, this message translates to:
  /// **'Смену с вчерашнего дня не закрывали'**
  String get aiCheckNoShift;

  /// aiCheckCashHint
  ///
  /// In ru, this message translates to:
  /// **'Откройте смену и сверьте'**
  String get aiCheckCashHint;

  /// aiCheckAlerts
  ///
  /// In ru, this message translates to:
  /// **'{count, plural, =0{Тревог нет} one{{count} тревога} few{{count} тревоги} other{{count} тревог}}'**
  String aiCheckAlerts(int count);

  /// aiCheckAlertsHint
  ///
  /// In ru, this message translates to:
  /// **'Посмотрите, что случилось'**
  String get aiCheckAlertsHint;

  /// aiCheckDebts
  ///
  /// In ru, this message translates to:
  /// **'{count, plural, =0{Просроченных долгов нет} one{{count} просроченный долг} few{{count} просроченных долга} other{{count} просроченных долгов}}'**
  String aiCheckDebts(int count);

  /// aiCheckDebtsHint
  ///
  /// In ru, this message translates to:
  /// **'{amount}. Подготовлю напоминания'**
  String aiCheckDebtsHint(Object amount);

  /// aiCheckOrders
  ///
  /// In ru, this message translates to:
  /// **'{count, plural, =0{Запасов хватает} one{{count} товар кончается} few{{count} товара кончаются} other{{count} товаров кончаются}}'**
  String aiCheckOrders(int count);

  /// aiCheckOrdersHint
  ///
  /// In ru, this message translates to:
  /// **'Соберу заказ поставщику'**
  String get aiCheckOrdersHint;

  /// aiCheckStale
  ///
  /// In ru, this message translates to:
  /// **'{count, plural, =0{Ничего не залежалось} one{{count} товар залежался} few{{count} товара залежались} other{{count} товаров залежались}}'**
  String aiCheckStale(int count);

  /// aiCheckStaleHint
  ///
  /// In ru, this message translates to:
  /// **'Подготовлю уценку на 5%'**
  String get aiCheckStaleHint;

  /// aiAskOrder
  ///
  /// In ru, this message translates to:
  /// **'Что заказать?'**
  String get aiAskOrder;

  /// aiAskStale
  ///
  /// In ru, this message translates to:
  /// **'Уцени залежавшееся на 5%'**
  String get aiAskStale;

  /// aiAskCheckup
  ///
  /// In ru, this message translates to:
  /// **'Проверь магазин'**
  String get aiAskCheckup;

  /// aiTileCheckup
  ///
  /// In ru, this message translates to:
  /// **'Обойти магазин'**
  String get aiTileCheckup;

  /// aiTileStale
  ///
  /// In ru, this message translates to:
  /// **'Уценить залежавшееся'**
  String get aiTileStale;

  /// aiTileExpense
  ///
  /// In ru, this message translates to:
  /// **'Записать расход'**
  String get aiTileExpense;

  /// aiTilePrice
  ///
  /// In ru, this message translates to:
  /// **'Сменить цену'**
  String get aiTilePrice;

  /// aiExpensePrefix
  ///
  /// In ru, this message translates to:
  /// **'Запиши расход '**
  String get aiExpensePrefix;

  /// aiPricePrefix
  ///
  /// In ru, this message translates to:
  /// **'Поставь цену '**
  String get aiPricePrefix;

  /// aiNextTask
  ///
  /// In ru, this message translates to:
  /// **'Дальше: {phrase}'**
  String aiNextTask(Object phrase);

  /// aiStepCash
  ///
  /// In ru, this message translates to:
  /// **'Сверил кассу'**
  String get aiStepCash;

  /// aiStepDebts
  ///
  /// In ru, this message translates to:
  /// **'Проверил долги'**
  String get aiStepDebts;

  /// aiTurboHint
  ///
  /// In ru, this message translates to:
  /// **'Можно сразу несколько дел: «проверь магазин и открой склад»'**
  String get aiTurboHint;

  /// torgTooManyAsks
  ///
  /// In ru, this message translates to:
  /// **'В этом магазине вы просили скидку уже пять раз. Берите по последней цене или выберите другой'**
  String get torgTooManyAsks;

  /// torgAskCheaper
  ///
  /// In ru, this message translates to:
  /// **'Попросить дешевле'**
  String get torgAskCheaper;

  /// torgAskMore
  ///
  /// In ru, this message translates to:
  /// **'Попросить дороже'**
  String get torgAskMore;

  /// torgAskTitle
  ///
  /// In ru, this message translates to:
  /// **'Сколько предложите?'**
  String get torgAskTitle;

  /// torgAskHint
  ///
  /// In ru, this message translates to:
  /// **'{shop} держит {price} за вами: эта цена не пропадёт, пока ждёте ответ'**
  String torgAskHint(String shop, String price);

  /// torgAskSend
  ///
  /// In ru, this message translates to:
  /// **'Попросить {price}'**
  String torgAskSend(String price);

  /// torgAskWaiting
  ///
  /// In ru, this message translates to:
  /// **'просите {price} · ждём ответа'**
  String torgAskWaiting(String price);

  /// torgGaveIn
  ///
  /// In ru, this message translates to:
  /// **'{shop} ответил: {price}'**
  String torgGaveIn(String shop, String price);

  /// torgSaved
  ///
  /// In ru, this message translates to:
  /// **'−{amount} с ценника'**
  String torgSaved(String amount);

  /// torgOwnPrice
  ///
  /// In ru, this message translates to:
  /// **'Другая'**
  String get torgOwnPrice;

  /// torgPriceField
  ///
  /// In ru, this message translates to:
  /// **'Цена, сом'**
  String get torgPriceField;

  /// torgPriceDone
  ///
  /// In ru, this message translates to:
  /// **'Готово'**
  String get torgPriceDone;

  /// dealTitle
  ///
  /// In ru, this message translates to:
  /// **'Договорились!'**
  String get dealTitle;

  /// dealNext
  ///
  /// In ru, this message translates to:
  /// **'Отлично'**
  String get dealNext;

  /// dealSaved
  ///
  /// In ru, this message translates to:
  /// **'Вы сторговали {amount}'**
  String dealSaved(String amount);

  /// dealTradeIn
  ///
  /// In ru, this message translates to:
  /// **'Телефон приняли в зачёт'**
  String get dealTradeIn;

  /// orderDoneTitle
  ///
  /// In ru, this message translates to:
  /// **'Поздравляем с покупкой!'**
  String get orderDoneTitle;

  /// orderDoneNote
  ///
  /// In ru, this message translates to:
  /// **'Забронировано. Покажите код продавцу'**
  String get orderDoneNote;

  /// dealShopTitle
  ///
  /// In ru, this message translates to:
  /// **'Сделка! Покупатель согласился'**
  String get dealShopTitle;

  /// dealShopNote
  ///
  /// In ru, this message translates to:
  /// **'Бронь уже в «Бронях покупателей»'**
  String get dealShopNote;

  /// haggleTurnOurs
  ///
  /// In ru, this message translates to:
  /// **'ПОКУПАТЕЛЬ ЖДЁТ'**
  String get haggleTurnOurs;

  /// haggleTurnTheirs
  ///
  /// In ru, this message translates to:
  /// **'ЖДЁМ ПОКУПАТЕЛЯ'**
  String get haggleTurnTheirs;

  /// haggleClosed
  ///
  /// In ru, this message translates to:
  /// **'ТОРГ ЗАКРЫТ'**
  String get haggleClosed;

  /// haggleAsks
  ///
  /// In ru, this message translates to:
  /// **'Покупатель просит'**
  String get haggleAsks;

  /// haggleBudget
  ///
  /// In ru, this message translates to:
  /// **'Бюджет покупателя'**
  String get haggleBudget;

  /// haggleNoBudget
  ///
  /// In ru, this message translates to:
  /// **'Бюджет не назвал'**
  String get haggleNoBudget;

  /// haggleOurs
  ///
  /// In ru, this message translates to:
  /// **'Наша цена'**
  String get haggleOurs;

  /// haggleBest
  ///
  /// In ru, this message translates to:
  /// **'Лучшая в Торге'**
  String get haggleBest;

  /// haggleYours
  ///
  /// In ru, this message translates to:
  /// **'Сколько ответим'**
  String get haggleYours;

  /// haggleGive
  ///
  /// In ru, this message translates to:
  /// **'Отдать за {price}'**
  String haggleGive(String price);

  /// haggleOffer
  ///
  /// In ru, this message translates to:
  /// **'Предложить {price}'**
  String haggleOffer(String price);

  /// haggleHold
  ///
  /// In ru, this message translates to:
  /// **'Оставить {price}'**
  String haggleHold(String price);

  /// haggleDiscount
  ///
  /// In ru, this message translates to:
  /// **'−{amount} с ценника'**
  String haggleDiscount(String amount);

  /// haggleFloor
  ///
  /// In ru, this message translates to:
  /// **'Ниже {price} отпускает только владелец'**
  String haggleFloor(String price);

  /// haggleFull
  ///
  /// In ru, this message translates to:
  /// **'цена с ценника'**
  String get haggleFull;

  /// haggleEditPrice
  ///
  /// In ru, this message translates to:
  /// **'Ввести цену'**
  String get haggleEditPrice;

  /// haggleGift
  ///
  /// In ru, this message translates to:
  /// **'+ {gift}'**
  String haggleGift(String gift);

  /// haggleSent
  ///
  /// In ru, this message translates to:
  /// **'Ответили: {price}. Покупатель уже видит цену'**
  String haggleSent(String price);

  /// hagglePickItem
  ///
  /// In ru, this message translates to:
  /// **'Выбрать товар'**
  String get hagglePickItem;

  /// hagglePickHint
  ///
  /// In ru, this message translates to:
  /// **'Покупатель написал своими словами. Выберите, что ему предложить'**
  String get hagglePickHint;

  /// haggleGone
  ///
  /// In ru, this message translates to:
  /// **'Этот торг уже закрыт'**
  String get haggleGone;

  /// haggleOpen
  ///
  /// In ru, this message translates to:
  /// **'Торговаться'**
  String get haggleOpen;

  /// haggleCardAsks
  ///
  /// In ru, this message translates to:
  /// **'просит {price}'**
  String haggleCardAsks(String price);

  /// torgNoticeNew
  ///
  /// In ru, this message translates to:
  /// **'Новый покупатель в Торге'**
  String get torgNoticeNew;

  /// torgNoticeAgent
  ///
  /// In ru, this message translates to:
  /// **'Агент ждёт вашего решения'**
  String get torgNoticeAgent;

  /// torgNoticeTradeIn
  ///
  /// In ru, this message translates to:
  /// **'Покупатель сдаёт телефон'**
  String get torgNoticeTradeIn;

  /// homeHaggles
  ///
  /// In ru, this message translates to:
  /// **'{count, plural, one{{count} покупатель торгуется} few{{count} покупателя торгуются} other{{count} покупателей торгуются}}'**
  String homeHaggles(int count);

  /// torgNoticeLater
  ///
  /// In ru, this message translates to:
  /// **'Позже'**
  String get torgNoticeLater;

  /// haggleTag
  ///
  /// In ru, this message translates to:
  /// **'ценник {price}'**
  String haggleTag(String price);

  /// haggleLess
  ///
  /// In ru, this message translates to:
  /// **'Меньше на 500 сом'**
  String get haggleLess;

  /// haggleMore
  ///
  /// In ru, this message translates to:
  /// **'Больше на 500 сом'**
  String get haggleMore;

  /// goodsCategoryTitle
  ///
  /// In ru, this message translates to:
  /// **'Категория'**
  String get goodsCategoryTitle;

  /// goodsCategoryCount
  ///
  /// In ru, this message translates to:
  /// **'{count, plural, one{{count} товар} few{{count} товара} other{{count} товаров}}'**
  String goodsCategoryCount(int count);

  /// haggleGiveShort
  ///
  /// In ru, this message translates to:
  /// **'Отдать'**
  String get haggleGiveShort;

  /// scanSourceCodes
  ///
  /// In ru, this message translates to:
  /// **'Штрихкод'**
  String get scanSourceCodes;

  /// scanSourceDigits
  ///
  /// In ru, this message translates to:
  /// **'Цифры'**
  String get scanSourceDigits;

  /// scanCodesHint
  ///
  /// In ru, this message translates to:
  /// **'Штрихкод, IMEI или экран *#06#'**
  String get scanCodesHint;

  /// scanDigitsHint
  ///
  /// In ru, this message translates to:
  /// **'Наведите на цифры IMEI'**
  String get scanDigitsHint;

  /// scanTryDigits
  ///
  /// In ru, this message translates to:
  /// **'Не читается? Нажмите «Цифры»'**
  String get scanTryDigits;

  /// scanCollapse
  ///
  /// In ru, this message translates to:
  /// **'Свернуть камеру'**
  String get scanCollapse;

  /// scanOpenCamera
  ///
  /// In ru, this message translates to:
  /// **'Открыть камеру'**
  String get scanOpenCamera;

  /// receiptNewPhone
  ///
  /// In ru, this message translates to:
  /// **'IMEI прочитан. Что это за телефон?'**
  String get receiptNewPhone;

  /// receiptFromCatalog
  ///
  /// In ru, this message translates to:
  /// **'Из каталога'**
  String get receiptFromCatalog;

  /// receiptErrorManyPhones
  ///
  /// In ru, this message translates to:
  /// **'В кадре несколько телефонов. Наведите на один'**
  String get receiptErrorManyPhones;

  /// goodsFormTitle
  ///
  /// In ru, this message translates to:
  /// **'Товар вручную'**
  String get goodsFormTitle;

  /// goodsPhone
  ///
  /// In ru, this message translates to:
  /// **'Телефон'**
  String get goodsPhone;

  /// goodsOther
  ///
  /// In ru, this message translates to:
  /// **'Другой товар'**
  String get goodsOther;

  /// goodsPhoneHint
  ///
  /// In ru, this message translates to:
  /// **'iPhone 15 128 ГБ'**
  String get goodsPhoneHint;

  /// goodsOtherHint
  ///
  /// In ru, this message translates to:
  /// **'Чехол iPhone 15'**
  String get goodsOtherHint;

  /// goodsImei
  ///
  /// In ru, this message translates to:
  /// **'IMEI'**
  String get goodsImei;

  /// goodsImei2
  ///
  /// In ru, this message translates to:
  /// **'IMEI 2'**
  String get goodsImei2;

  /// goodsImeiHint
  ///
  /// In ru, this message translates to:
  /// **'15 цифр'**
  String get goodsImeiHint;

  /// goodsPrice
  ///
  /// In ru, this message translates to:
  /// **'Цена продажи'**
  String get goodsPrice;

  /// goodsCost
  ///
  /// In ru, this message translates to:
  /// **'Закупка'**
  String get goodsCost;

  /// goodsLater
  ///
  /// In ru, this message translates to:
  /// **'можно позже'**
  String get goodsLater;

  /// goodsSom
  ///
  /// In ru, this message translates to:
  /// **'сом'**
  String get goodsSom;

  /// goodsMemory
  ///
  /// In ru, this message translates to:
  /// **'Память и цвет'**
  String get goodsMemory;

  /// goodsVariantHint
  ///
  /// In ru, this message translates to:
  /// **'чёрный, XL'**
  String get goodsVariantHint;

  /// goodsMore
  ///
  /// In ru, this message translates to:
  /// **'Подробнее'**
  String get goodsMore;

  /// goodsLess
  ///
  /// In ru, this message translates to:
  /// **'Свернуть'**
  String get goodsLess;

  /// goodsAdd
  ///
  /// In ru, this message translates to:
  /// **'Добавить'**
  String get goodsAdd;

  /// goodsToStock
  ///
  /// In ru, this message translates to:
  /// **'Добавить на склад'**
  String get goodsToStock;

  /// goodsErrorImei
  ///
  /// In ru, this message translates to:
  /// **'Проверьте IMEI: в цифрах ошибка'**
  String get goodsErrorImei;

  /// goodsErrorPrice
  ///
  /// In ru, this message translates to:
  /// **'Введите цену числом'**
  String get goodsErrorPrice;

  /// goodsErrorNotAllowed
  ///
  /// In ru, this message translates to:
  /// **'Новый товар заводит владелец. Выберите из подсказок'**
  String get goodsErrorNotAllowed;

  /// receiptReviewDetails
  ///
  /// In ru, this message translates to:
  /// **'Поставщик и накладная'**
  String get receiptReviewDetails;

  /// receiptHintModel
  ///
  /// In ru, this message translates to:
  /// **'{model} · следующий'**
  String receiptHintModel(String model);

  /// receiptImei
  ///
  /// In ru, this message translates to:
  /// **'IMEI {imei}'**
  String receiptImei(String imei);

  /// receiptImeiTwoSim
  ///
  /// In ru, this message translates to:
  /// **'IMEI {imei} · 2 SIM'**
  String receiptImeiTwoSim(String imei);

  /// goodsAdded
  ///
  /// In ru, this message translates to:
  /// **'Добавлено: {title}'**
  String goodsAdded(String title);

  /// goodsPriceHint
  ///
  /// In ru, this message translates to:
  /// **'0 сом'**
  String get goodsPriceHint;

  /// scanAnswerBelow
  ///
  /// In ru, this message translates to:
  /// **'Готово. Ответьте ниже'**
  String get scanAnswerBelow;

  /// No description provided for @reactionHeart.
  ///
  /// In ru, this message translates to:
  /// **'Сердце'**
  String get reactionHeart;

  /// No description provided for @reactionLike.
  ///
  /// In ru, this message translates to:
  /// **'Нравится'**
  String get reactionLike;

  /// No description provided for @reactionDone.
  ///
  /// In ru, this message translates to:
  /// **'Сделано'**
  String get reactionDone;

  /// No description provided for @reactionFire.
  ///
  /// In ru, this message translates to:
  /// **'Огонь'**
  String get reactionFire;

  /// No description provided for @reactionSmile.
  ///
  /// In ru, this message translates to:
  /// **'Улыбка'**
  String get reactionSmile;

  /// No description provided for @reactionQuestion.
  ///
  /// In ru, this message translates to:
  /// **'Вопрос'**
  String get reactionQuestion;

  /// No description provided for @chatEdited.
  ///
  /// In ru, this message translates to:
  /// **'изм.'**
  String get chatEdited;

  /// No description provided for @chatNewMessages.
  ///
  /// In ru, this message translates to:
  /// **'Новые сообщения'**
  String get chatNewMessages;

  /// No description provided for @chatEditMessage.
  ///
  /// In ru, this message translates to:
  /// **'Исправить'**
  String get chatEditMessage;

  /// No description provided for @chatEditing.
  ///
  /// In ru, this message translates to:
  /// **'Исправить сообщение'**
  String get chatEditing;

  /// No description provided for @chatPinMessage.
  ///
  /// In ru, this message translates to:
  /// **'Закрепить'**
  String get chatPinMessage;

  /// No description provided for @chatUnpinMessage.
  ///
  /// In ru, this message translates to:
  /// **'Открепить'**
  String get chatUnpinMessage;

  /// No description provided for @chatDeleteMessage.
  ///
  /// In ru, this message translates to:
  /// **'Удалить у всех'**
  String get chatDeleteMessage;

  /// No description provided for @chatPinned.
  ///
  /// In ru, this message translates to:
  /// **'Закреплено'**
  String get chatPinned;

  /// No description provided for @chatPinnedOld.
  ///
  /// In ru, this message translates to:
  /// **'Перейти к сообщению'**
  String get chatPinnedOld;

  /// No description provided for @chatFind.
  ///
  /// In ru, this message translates to:
  /// **'Поиск по переписке'**
  String get chatFind;

  /// No description provided for @chatFindHint.
  ///
  /// In ru, this message translates to:
  /// **'Найти в переписке'**
  String get chatFindHint;

  /// No description provided for @chatFindNone.
  ///
  /// In ru, this message translates to:
  /// **'Нет'**
  String get chatFindNone;

  /// No description provided for @chatFindOlder.
  ///
  /// In ru, this message translates to:
  /// **'Раньше'**
  String get chatFindOlder;

  /// No description provided for @chatFindNewer.
  ///
  /// In ru, this message translates to:
  /// **'Позже'**
  String get chatFindNewer;

  /// No description provided for @chatMessageGone.
  ///
  /// In ru, this message translates to:
  /// **'Сообщения уже нет'**
  String get chatMessageGone;

  /// No description provided for @chatAdminsOnlyNote.
  ///
  /// In ru, this message translates to:
  /// **'Здесь пишут только администраторы'**
  String get chatAdminsOnlyNote;

  /// No description provided for @chatMentioned.
  ///
  /// In ru, this message translates to:
  /// **'Вас позвали'**
  String get chatMentioned;

  /// No description provided for @chatMuted.
  ///
  /// In ru, this message translates to:
  /// **'Без звука'**
  String get chatMuted;

  /// No description provided for @chatDraft.
  ///
  /// In ru, this message translates to:
  /// **'Черновик'**
  String get chatDraft;

  /// No description provided for @chatPin.
  ///
  /// In ru, this message translates to:
  /// **'Закрепить вверху'**
  String get chatPin;

  /// No description provided for @chatUnpin.
  ///
  /// In ru, this message translates to:
  /// **'Открепить'**
  String get chatUnpin;

  /// No description provided for @chatMute.
  ///
  /// In ru, this message translates to:
  /// **'Без звука'**
  String get chatMute;

  /// No description provided for @chatUnmute.
  ///
  /// In ru, this message translates to:
  /// **'Включить звук'**
  String get chatUnmute;

  /// No description provided for @chatMuteHint.
  ///
  /// In ru, this message translates to:
  /// **'Считаем, только если позвали вас'**
  String get chatMuteHint;

  /// No description provided for @chatSelectMany.
  ///
  /// In ru, this message translates to:
  /// **'Выбрать несколько'**
  String get chatSelectMany;

  /// No description provided for @quickReplyInStock.
  ///
  /// In ru, this message translates to:
  /// **'Здравствуйте! Да, есть в наличии'**
  String get quickReplyInStock;

  /// No description provided for @quickReplyHold.
  ///
  /// In ru, this message translates to:
  /// **'Отложу для вас до вечера'**
  String get quickReplyHold;

  /// No description provided for @quickReplyPrice.
  ///
  /// In ru, this message translates to:
  /// **'Цена окончательная, с гарантией магазина'**
  String get quickReplyPrice;

  /// No description provided for @quickReplyTradeIn.
  ///
  /// In ru, this message translates to:
  /// **'Можно сдать старый телефон в зачёт. Какая у вас модель?'**
  String get quickReplyTradeIn;

  /// No description provided for @quickReplyHours.
  ///
  /// In ru, this message translates to:
  /// **'Работаем каждый день с 10 до 20'**
  String get quickReplyHours;

  /// No description provided for @quickRepliesTitle.
  ///
  /// In ru, this message translates to:
  /// **'Быстрые ответы'**
  String get quickRepliesTitle;

  /// No description provided for @quickRepliesEdit.
  ///
  /// In ru, this message translates to:
  /// **'Настроить быстрые ответы'**
  String get quickRepliesEdit;

  /// No description provided for @quickRepliesHint.
  ///
  /// In ru, this message translates to:
  /// **'Стоят над полем ввода в чатах с покупателями. Касание вставляет текст, отправляете вы сами.'**
  String get quickRepliesHint;

  /// No description provided for @quickRepliesNew.
  ///
  /// In ru, this message translates to:
  /// **'Новый ответ'**
  String get quickRepliesNew;

  /// No description provided for @quickRepliesAdd.
  ///
  /// In ru, this message translates to:
  /// **'Добавить'**
  String get quickRepliesAdd;

  /// No description provided for @quickRepliesRemove.
  ///
  /// In ru, this message translates to:
  /// **'Убрать ответ'**
  String get quickRepliesRemove;

  /// No description provided for @lookTitle.
  ///
  /// In ru, this message translates to:
  /// **'Оформление чатов'**
  String get lookTitle;

  /// No description provided for @lookReset.
  ///
  /// In ru, this message translates to:
  /// **'Сбросить'**
  String get lookReset;

  /// No description provided for @lookAllChats.
  ///
  /// In ru, this message translates to:
  /// **'Все чаты'**
  String get lookAllChats;

  /// No description provided for @lookThisChat.
  ///
  /// In ru, this message translates to:
  /// **'Только этот'**
  String get lookThisChat;

  /// No description provided for @lookTint.
  ///
  /// In ru, this message translates to:
  /// **'Цвет'**
  String get lookTint;

  /// No description provided for @lookPattern.
  ///
  /// In ru, this message translates to:
  /// **'Фон'**
  String get lookPattern;

  /// No description provided for @lookText.
  ///
  /// In ru, this message translates to:
  /// **'Размер текста'**
  String get lookText;

  /// No description provided for @lookCorners.
  ///
  /// In ru, this message translates to:
  /// **'Форма сообщений'**
  String get lookCorners;

  /// No description provided for @lookTintMint.
  ///
  /// In ru, this message translates to:
  /// **'Мята'**
  String get lookTintMint;

  /// No description provided for @lookTintSky.
  ///
  /// In ru, this message translates to:
  /// **'Небо'**
  String get lookTintSky;

  /// No description provided for @lookTintLavender.
  ///
  /// In ru, this message translates to:
  /// **'Лаванда'**
  String get lookTintLavender;

  /// No description provided for @lookTintRose.
  ///
  /// In ru, this message translates to:
  /// **'Роза'**
  String get lookTintRose;

  /// No description provided for @lookTintApricot.
  ///
  /// In ru, this message translates to:
  /// **'Абрикос'**
  String get lookTintApricot;

  /// No description provided for @lookTintSand.
  ///
  /// In ru, this message translates to:
  /// **'Песок'**
  String get lookTintSand;

  /// No description provided for @lookTintNight.
  ///
  /// In ru, this message translates to:
  /// **'Ночь'**
  String get lookTintNight;

  /// No description provided for @lookPatternThings.
  ///
  /// In ru, this message translates to:
  /// **'Вещи'**
  String get lookPatternThings;

  /// No description provided for @lookPatternOrnament.
  ///
  /// In ru, this message translates to:
  /// **'Орнамент'**
  String get lookPatternOrnament;

  /// No description provided for @lookPatternWaves.
  ///
  /// In ru, this message translates to:
  /// **'Волны'**
  String get lookPatternWaves;

  /// No description provided for @lookPatternStars.
  ///
  /// In ru, this message translates to:
  /// **'Звёзды'**
  String get lookPatternStars;

  /// No description provided for @lookPatternDots.
  ///
  /// In ru, this message translates to:
  /// **'Точки'**
  String get lookPatternDots;

  /// No description provided for @lookPatternPlain.
  ///
  /// In ru, this message translates to:
  /// **'Чистый'**
  String get lookPatternPlain;

  /// No description provided for @lookCornersSoft.
  ///
  /// In ru, this message translates to:
  /// **'Мягкая'**
  String get lookCornersSoft;

  /// No description provided for @lookCornersMedium.
  ///
  /// In ru, this message translates to:
  /// **'Средняя'**
  String get lookCornersMedium;

  /// No description provided for @lookCornersStrict.
  ///
  /// In ru, this message translates to:
  /// **'Строгая'**
  String get lookCornersStrict;

  /// No description provided for @lookNote.
  ///
  /// In ru, this message translates to:
  /// **'Видите только вы. У собеседника своё оформление. Инкогнито всегда выглядит ночью, чтобы его не спутать.'**
  String get lookNote;

  /// No description provided for @lookSampleAsk.
  ///
  /// In ru, this message translates to:
  /// **'Здравствуйте! iPhone 15 ещё есть?'**
  String get lookSampleAsk;

  /// No description provided for @lookSampleAnswer.
  ///
  /// In ru, this message translates to:
  /// **'Да, чёрный и синий, на 256 ГБ'**
  String get lookSampleAnswer;

  /// No description provided for @lookSampleHold.
  ///
  /// In ru, this message translates to:
  /// **'Отложить для вас до вечера?'**
  String get lookSampleHold;

  /// No description provided for @incognitoRuleTimer.
  ///
  /// In ru, this message translates to:
  /// **'Сообщения исчезают у обоих по таймеру, в списке чатов текста не видно'**
  String get incognitoRuleTimer;

  /// No description provided for @incognitoRuleScreen.
  ///
  /// In ru, this message translates to:
  /// **'Снимок экрана на Android закрыт, текст не копируется'**
  String get incognitoRuleScreen;

  /// No description provided for @infoFindPerson.
  ///
  /// In ru, this message translates to:
  /// **'Имя или ник'**
  String get infoFindPerson;

  /// No description provided for @infoWhatsApp.
  ///
  /// In ru, this message translates to:
  /// **'WhatsApp'**
  String get infoWhatsApp;

  /// No description provided for @infoSoundOn.
  ///
  /// In ru, this message translates to:
  /// **'Звук'**
  String get infoSoundOn;

  /// No description provided for @infoSoundOff.
  ///
  /// In ru, this message translates to:
  /// **'Без звука'**
  String get infoSoundOff;

  /// No description provided for @infoSearch.
  ///
  /// In ru, this message translates to:
  /// **'Поиск'**
  String get infoSearch;

  /// No description provided for @infoLook.
  ///
  /// In ru, this message translates to:
  /// **'Вид'**
  String get infoLook;

  /// No description provided for @infoInvite.
  ///
  /// In ru, this message translates to:
  /// **'Код приглашения'**
  String get infoInvite;

  /// No description provided for @infoInviteHint.
  ///
  /// In ru, this message translates to:
  /// **'Создать код, по которому входят в группу'**
  String get infoInviteHint;

  /// No description provided for @infoCodeReset.
  ///
  /// In ru, this message translates to:
  /// **'Сменить'**
  String get infoCodeReset;

  /// No description provided for @infoAdminsOnly.
  ///
  /// In ru, this message translates to:
  /// **'Пишут только администраторы'**
  String get infoAdminsOnly;

  /// No description provided for @infoAdminsOnlyHint.
  ///
  /// In ru, this message translates to:
  /// **'Остальные читают: для объявлений'**
  String get infoAdminsOnlyHint;

  /// No description provided for @infoAdmin.
  ///
  /// In ru, this message translates to:
  /// **'Админ'**
  String get infoAdmin;

  /// No description provided for @infoAdminMake.
  ///
  /// In ru, this message translates to:
  /// **'Назначить администратором'**
  String get infoAdminMake;

  /// No description provided for @infoAdminRemove.
  ///
  /// In ru, this message translates to:
  /// **'Снять администратора'**
  String get infoAdminRemove;

  /// No description provided for @infoAdminHint.
  ///
  /// In ru, this message translates to:
  /// **'Сможет добавлять людей, закреплять и убирать сообщения'**
  String get infoAdminHint;

  /// No description provided for @nicknameTitle.
  ///
  /// In ru, this message translates to:
  /// **'Ваш ник'**
  String get nicknameTitle;

  /// No description provided for @nicknameAbout.
  ///
  /// In ru, this message translates to:
  /// **'По нику вас найдут, не зная номера телефона.'**
  String get nicknameAbout;

  /// No description provided for @nicknameLabel.
  ///
  /// In ru, this message translates to:
  /// **'Ник'**
  String get nicknameLabel;

  /// No description provided for @nicknameRules.
  ///
  /// In ru, this message translates to:
  /// **'Латинские буквы, цифры и _, от 4 знаков, начинается с буквы'**
  String get nicknameRules;

  /// No description provided for @nicknameTaken.
  ///
  /// In ru, this message translates to:
  /// **'Этот ник уже занят'**
  String get nicknameTaken;

  /// No description provided for @nicknameOffline.
  ///
  /// In ru, this message translates to:
  /// **'Нет связи. Ник сохраняется только с интернетом'**
  String get nicknameOffline;

  /// No description provided for @nicknameRemove.
  ///
  /// In ru, this message translates to:
  /// **'Убрать ник'**
  String get nicknameRemove;

  /// No description provided for @nicknameAdd.
  ///
  /// In ru, this message translates to:
  /// **'Добавить ник'**
  String get nicknameAdd;

  /// No description provided for @nicknameAddHint.
  ///
  /// In ru, this message translates to:
  /// **'Чтобы вас находили без номера'**
  String get nicknameAddHint;

  /// No description provided for @nicknameCopy.
  ///
  /// In ru, this message translates to:
  /// **'Скопировать ник'**
  String get nicknameCopy;

  /// No description provided for @nicknameCopied.
  ///
  /// In ru, this message translates to:
  /// **'Ник скопирован'**
  String get nicknameCopied;

  /// No description provided for @joinCodeHint.
  ///
  /// In ru, this message translates to:
  /// **'Вас пригласили в группу'**
  String get joinCodeHint;

  /// No description provided for @joinCodeHelp.
  ///
  /// In ru, this message translates to:
  /// **'Код даёт администратор группы. Регистр букв не важен.'**
  String get joinCodeHelp;

  /// No description provided for @chatPicked.
  ///
  /// In ru, this message translates to:
  /// **'Выбрано: {count}'**
  String chatPicked(int count);

  /// No description provided for @chatTtlMinutes.
  ///
  /// In ru, this message translates to:
  /// **'{minutes} мин'**
  String chatTtlMinutes(int minutes);

  /// No description provided for @chatCopied.
  ///
  /// In ru, this message translates to:
  /// **'Скопировано'**
  String get chatCopied;

  /// No description provided for @incognitoRuleJournal.
  ///
  /// In ru, this message translates to:
  /// **'Не попадает в журнал и отчёты'**
  String get incognitoRuleJournal;

  /// signInCodeWhatsapp
  ///
  /// In ru, this message translates to:
  /// **'Код из WhatsApp'**
  String get signInCodeWhatsapp;

  /// signInCodeFromWhatsapp
  ///
  /// In ru, this message translates to:
  /// **'Код пришёл в чат WhatsApp'**
  String get signInCodeFromWhatsapp;

  /// signInOr
  ///
  /// In ru, this message translates to:
  /// **'или'**
  String get signInOr;

  /// signInClose
  ///
  /// In ru, this message translates to:
  /// **'Закрыть вход'**
  String get signInClose;

  /// signInErrorPhoneTaken
  ///
  /// In ru, this message translates to:
  /// **'Этот номер уже есть в Ordo. Войдите по нему'**
  String get signInErrorPhoneTaken;

  /// signInShopTitle
  ///
  /// In ru, this message translates to:
  /// **'Откройте магазин'**
  String get signInShopTitle;

  /// signInShopSubtitle
  ///
  /// In ru, this message translates to:
  /// **'Войдите удобным способом. Дальше — ваши данные и название магазина.'**
  String get signInShopSubtitle;

  /// phoneLinkTitle
  ///
  /// In ru, this message translates to:
  /// **'Ваш телефон'**
  String get phoneLinkTitle;

  /// phoneLinkAbout
  ///
  /// In ru, this message translates to:
  /// **'По нему вам пишут покупатели и входит команда. Подтвердите номер кодом.'**
  String get phoneLinkAbout;

  /// phoneLinkSend
  ///
  /// In ru, this message translates to:
  /// **'Получить код'**
  String get phoneLinkSend;

  /// phoneLinkConfirm
  ///
  /// In ru, this message translates to:
  /// **'Подтвердить'**
  String get phoneLinkConfirm;

  /// gateBook
  ///
  /// In ru, this message translates to:
  /// **'Чтобы забронировать'**
  String get gateBook;

  /// gateTorg
  ///
  /// In ru, this message translates to:
  /// **'Чтобы начать торг'**
  String get gateTorg;

  /// gateSell
  ///
  /// In ru, this message translates to:
  /// **'Чтобы продать телефон'**
  String get gateSell;

  /// gateChat
  ///
  /// In ru, this message translates to:
  /// **'Чтобы написать магазину'**
  String get gateChat;

  /// gateOrders
  ///
  /// In ru, this message translates to:
  /// **'Ваши брони и покупки'**
  String get gateOrders;

  /// gatePassport
  ///
  /// In ru, this message translates to:
  /// **'Чтобы проверить телефон'**
  String get gatePassport;

  /// gateSubtitle
  ///
  /// In ru, this message translates to:
  /// **'Войдите за минуту — и вернётесь ровно сюда.'**
  String get gateSubtitle;

  /// gateSignIn
  ///
  /// In ru, this message translates to:
  /// **'Войти'**
  String get gateSignIn;

  /// guestAccount
  ///
  /// In ru, this message translates to:
  /// **'Войти или открыть магазин'**
  String get guestAccount;

  /// guestShopTitle
  ///
  /// In ru, this message translates to:
  /// **'Откройте свой магазин'**
  String get guestShopTitle;

  /// guestShopStock
  ///
  /// In ru, this message translates to:
  /// **'Склад и касса по IMEI, работают без интернета'**
  String get guestShopStock;

  /// guestShopMarket
  ///
  /// In ru, this message translates to:
  /// **'Ваши товары сразу видны в Маркете'**
  String get guestShopMarket;

  /// guestShopTeam
  ///
  /// In ru, this message translates to:
  /// **'Продавцы, долги и отчёт за день'**
  String get guestShopTeam;

  /// guestShopOpen
  ///
  /// In ru, this message translates to:
  /// **'Открыть магазин'**
  String get guestShopOpen;

  /// guestSignIn
  ///
  /// In ru, this message translates to:
  /// **'Войти'**
  String get guestSignIn;

  /// guestSignInHint
  ///
  /// In ru, this message translates to:
  /// **'Уже есть магазин или хотите покупать — вход один.'**
  String get guestSignInHint;

  /// guestChatsTitle
  ///
  /// In ru, this message translates to:
  /// **'Чаты с магазинами'**
  String get guestChatsTitle;

  /// guestChatsHint
  ///
  /// In ru, this message translates to:
  /// **'Спросите о товаре — ответ придёт сюда'**
  String get guestChatsHint;

  /// guestOrdersTitle
  ///
  /// In ru, this message translates to:
  /// **'Брони и покупки'**
  String get guestOrdersTitle;

  /// nicknameFree
  ///
  /// In ru, this message translates to:
  /// **'Свободен'**
  String get nicknameFree;

  /// nicknameIdeas
  ///
  /// In ru, this message translates to:
  /// **'Свободны:'**
  String get nicknameIdeas;

  /// sellerPersonTitle
  ///
  /// In ru, this message translates to:
  /// **'О вас'**
  String get sellerPersonTitle;

  /// sellerPersonSubtitle
  ///
  /// In ru, this message translates to:
  /// **'Так вас увидят покупатели и команда.'**
  String get sellerPersonSubtitle;

  /// sellerFullName
  ///
  /// In ru, this message translates to:
  /// **'Фамилия, имя, отчество'**
  String get sellerFullName;

  /// sellerFullNameHint
  ///
  /// In ru, this message translates to:
  /// **'Осмонов Азамат Бакытович'**
  String get sellerFullNameHint;

  /// sellerPhoneAdd
  ///
  /// In ru, this message translates to:
  /// **'Добавить номер'**
  String get sellerPhoneAdd;

  /// sellerPhoneConfirmed
  ///
  /// In ru, this message translates to:
  /// **'Номер подтверждён'**
  String get sellerPhoneConfirmed;

  /// sellerNicknameLater
  ///
  /// In ru, this message translates to:
  /// **'Ник не обязателен: добавите и поменяете в настройках.'**
  String get sellerNicknameLater;

  /// welcomeSkip
  ///
  /// In ru, this message translates to:
  /// **'Пропустить'**
  String get welcomeSkip;

  /// welcomeStart
  ///
  /// In ru, this message translates to:
  /// **'Смотреть Маркет'**
  String get welcomeStart;

  /// welcomeShop
  ///
  /// In ru, this message translates to:
  /// **'У меня магазин'**
  String get welcomeShop;

  /// welcomeBrandText
  ///
  /// In ru, this message translates to:
  /// **'Магазины техники Бишкека — в одном телефоне'**
  String get welcomeBrandText;

  /// welcomeMarketTitle
  ///
  /// In ru, this message translates to:
  /// **'Цены рядом'**
  String get welcomeMarketTitle;

  /// welcomeMarketText
  ///
  /// In ru, this message translates to:
  /// **'Один и тот же телефон в разных магазинах. Видно, где дешевле и где он есть сейчас.'**
  String get welcomeMarketText;

  /// welcomeTorgTitle
  ///
  /// In ru, this message translates to:
  /// **'Назовите свою цену'**
  String get welcomeTorgTitle;

  /// welcomeTorgText
  ///
  /// In ru, this message translates to:
  /// **'В Ordo Торге магазины отвечают вам сами. Остаётся выбрать.'**
  String get welcomeTorgText;

  /// welcomeShopA
  ///
  /// In ru, this message translates to:
  /// **'ЦУМ'**
  String get welcomeShopA;

  /// welcomePriceA
  ///
  /// In ru, this message translates to:
  /// **'52 900 сом'**
  String get welcomePriceA;

  /// welcomeShopB
  ///
  /// In ru, this message translates to:
  /// **'Old Bishkek'**
  String get welcomeShopB;

  /// welcomePriceB
  ///
  /// In ru, this message translates to:
  /// **'51 500 сом'**
  String get welcomePriceB;

  /// welcomeYou
  ///
  /// In ru, this message translates to:
  /// **'Вы'**
  String get welcomeYou;

  /// welcomeAsk
  ///
  /// In ru, this message translates to:
  /// **'Возьму за 50 000'**
  String get welcomeAsk;

  /// welcomeAnswer
  ///
  /// In ru, this message translates to:
  /// **'Отдам за 50 500'**
  String get welcomeAnswer;

  /// signInWith
  ///
  /// In ru, this message translates to:
  /// **'Войти через {name}'**
  String signInWith(String name);

  /// signInErrorProviderOff
  ///
  /// In ru, this message translates to:
  /// **'Вход через {name} ещё не подключён'**
  String signInErrorProviderOff(String name);

  /// Демо-вход: signInDemoCode
  ///
  /// In ru, this message translates to:
  /// **'Демо-код'**
  String get signInDemoCode;

  /// Демо-вход: signInDemoHint
  ///
  /// In ru, this message translates to:
  /// **'Нажмите на код, чтобы войти'**
  String get signInDemoHint;

  /// Демо-вход: signInDemoSubtitle
  ///
  /// In ru, this message translates to:
  /// **'Введите свой номер. Код появится прямо под ним.'**
  String get signInDemoSubtitle;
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

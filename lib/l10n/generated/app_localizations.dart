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
  /// **'Вход по номеру'**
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
  /// **'Получить код'**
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

  /// commonSave
  ///
  /// In ru, this message translates to:
  /// **'Сохранить'**
  String get commonSave;

  /// cashierTitle
  ///
  /// In ru, this message translates to:
  /// **'Новая продажа'**
  String get cashierTitle;

  /// cashierHold
  ///
  /// In ru, this message translates to:
  /// **'Отложить чек'**
  String get cashierHold;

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

  /// cashierScan
  ///
  /// In ru, this message translates to:
  /// **'Сканировать'**
  String get cashierScan;

  /// cashierEmpty
  ///
  /// In ru, this message translates to:
  /// **'Отсканируйте товар или найдите его поиском'**
  String get cashierEmpty;

  /// cashierAddTradeIn
  ///
  /// In ru, this message translates to:
  /// **'Добавить trade-in'**
  String get cashierAddTradeIn;

  /// cashierEditTradeIn
  ///
  /// In ru, this message translates to:
  /// **'Изменить trade-in'**
  String get cashierEditTradeIn;

  /// cashierPayment
  ///
  /// In ru, this message translates to:
  /// **'Способ оплаты'**
  String get cashierPayment;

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

  /// cashierComplete
  ///
  /// In ru, this message translates to:
  /// **'Провести продажу'**
  String get cashierComplete;

  /// cashierNotFound
  ///
  /// In ru, this message translates to:
  /// **'Товар не найден'**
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

  /// cashierTradeInSum
  ///
  /// In ru, this message translates to:
  /// **'Trade-in {amount}'**
  String cashierTradeInSum(String amount);

  /// cashierGoods
  ///
  /// In ru, this message translates to:
  /// **'Товары {amount}'**
  String cashierGoods(String amount);

  /// cashierDiscount
  ///
  /// In ru, this message translates to:
  /// **'Скидка {amount}'**
  String cashierDiscount(String amount);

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

  /// saleDoneTitle
  ///
  /// In ru, this message translates to:
  /// **'Продажа проведена'**
  String get saleDoneTitle;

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

  /// debtsTitle
  ///
  /// In ru, this message translates to:
  /// **'Долги и рассрочки'**
  String get debtsTitle;

  /// debtsClients
  ///
  /// In ru, this message translates to:
  /// **'{count, plural, one{{count} клиент} few{{count} клиента} many{{count} клиентов} other{{count} клиента}}'**
  String debtsClients(int count);

  /// debtsToReceive
  ///
  /// In ru, this message translates to:
  /// **'К получению'**
  String get debtsToReceive;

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

  /// debtStatusOk
  ///
  /// In ru, this message translates to:
  /// **'В графике'**
  String get debtStatusOk;

  /// debtSteps
  ///
  /// In ru, this message translates to:
  /// **'{paid} из {total} платежей'**
  String debtSteps(int paid, int total);

  /// debtNextDue
  ///
  /// In ru, this message translates to:
  /// **'Следующий платёж {date}'**
  String debtNextDue(String date);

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

  /// homeMorning
  ///
  /// In ru, this message translates to:
  /// **'Доброе утро'**
  String get homeMorning;

  /// homeDay
  ///
  /// In ru, this message translates to:
  /// **'Добрый день'**
  String get homeDay;

  /// homeEvening
  ///
  /// In ru, this message translates to:
  /// **'Добрый вечер'**
  String get homeEvening;

  /// homeToday
  ///
  /// In ru, this message translates to:
  /// **'Сегодня'**
  String get homeToday;

  /// homeWeek
  ///
  /// In ru, this message translates to:
  /// **'Неделя'**
  String get homeWeek;

  /// homeRevenue
  ///
  /// In ru, this message translates to:
  /// **'Выручка'**
  String get homeRevenue;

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

  /// homeVsLastWeek
  ///
  /// In ru, this message translates to:
  /// **'{pct} к прошлой неделе'**
  String homeVsLastWeek(String pct);

  /// homeSale
  ///
  /// In ru, this message translates to:
  /// **'Продажа'**
  String get homeSale;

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

  /// homeDebts
  ///
  /// In ru, this message translates to:
  /// **'Долги'**
  String get homeDebts;

  /// homeControl
  ///
  /// In ru, this message translates to:
  /// **'Контроль смены'**
  String get homeControl;

  /// homeControlEmpty
  ///
  /// In ru, this message translates to:
  /// **'Всё спокойно: нарушений нет'**
  String get homeControlEmpty;

  /// homeAllLocations
  ///
  /// In ru, this message translates to:
  /// **'Все точки'**
  String get homeAllLocations;

  /// alertSerialSoldTwice
  ///
  /// In ru, this message translates to:
  /// **'Телефон продан дважды'**
  String get alertSerialSoldTwice;

  /// alertSaleCancelled
  ///
  /// In ru, this message translates to:
  /// **'Отмена чека после оплаты'**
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

  /// navHome
  ///
  /// In ru, this message translates to:
  /// **'Главная'**
  String get navHome;

  /// navCashier
  ///
  /// In ru, this message translates to:
  /// **'Касса'**
  String get navCashier;

  /// navStock
  ///
  /// In ru, this message translates to:
  /// **'Склад'**
  String get navStock;

  /// navDebts
  ///
  /// In ru, this message translates to:
  /// **'Долги'**
  String get navDebts;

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

  /// torgOffersShort
  ///
  /// In ru, this message translates to:
  /// **'предл.'**
  String get torgOffersShort;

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
  /// **'Забронировать · {price}'**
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

  /// shiftCounted
  ///
  /// In ru, this message translates to:
  /// **'Насчитали наличных'**
  String get shiftCounted;

  /// shiftCountHint
  ///
  /// In ru, this message translates to:
  /// **'Пересчитайте наличные в кассе. Сумму, которая должна быть, приложение посчитает само.'**
  String get shiftCountHint;

  /// shiftExpected
  ///
  /// In ru, this message translates to:
  /// **'Должно быть'**
  String get shiftExpected;

  /// shiftBalanced
  ///
  /// In ru, this message translates to:
  /// **'Касса сошлась'**
  String get shiftBalanced;

  /// shiftMismatch
  ///
  /// In ru, this message translates to:
  /// **'Расхождение в кассе'**
  String get shiftMismatch;

  /// shiftShort
  ///
  /// In ru, this message translates to:
  /// **'Недостача'**
  String get shiftShort;

  /// shiftOver
  ///
  /// In ru, this message translates to:
  /// **'Излишек'**
  String get shiftOver;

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

  /// ocrButton
  ///
  /// In ru, this message translates to:
  /// **'IMEI камерой: наклейка или экран *#06#'**
  String get ocrButton;

  /// ocrNotFound
  ///
  /// In ru, this message translates to:
  /// **'IMEI не найден. Снимите наклейку ближе и ровнее'**
  String get ocrNotFound;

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

  /// ocrFromPhoto
  ///
  /// In ru, this message translates to:
  /// **'Сфотографировать'**
  String get ocrFromPhoto;

  /// ocrLiveHint
  ///
  /// In ru, this message translates to:
  /// **'Наведите на наклейку, коробку или экран телефона с *#06#'**
  String get ocrLiveHint;

  /// ocrLiveFound
  ///
  /// In ru, this message translates to:
  /// **'Найдено. Второй IMEI ищу — или нажмите «Готово»'**
  String get ocrLiveFound;

  /// ocrLiveDone
  ///
  /// In ru, this message translates to:
  /// **'Готово: {count} IMEI'**
  String ocrLiveDone(int count);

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

  /// navGoods
  ///
  /// In ru, this message translates to:
  /// **'Товары'**
  String get navGoods;

  /// navMoney
  ///
  /// In ru, this message translates to:
  /// **'Деньги'**
  String get navMoney;

  /// navPeople
  ///
  /// In ru, this message translates to:
  /// **'Люди'**
  String get navPeople;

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

  /// homeRevenueWeek
  ///
  /// In ru, this message translates to:
  /// **'Выручка за 7 дней'**
  String get homeRevenueWeek;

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

  /// homeAverageShort
  ///
  /// In ru, this message translates to:
  /// **'чек'**
  String get homeAverageShort;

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

  /// homeShiftSince
  ///
  /// In ru, this message translates to:
  /// **'{name} на смене с {time}'**
  String homeShiftSince(String name, String time);

  /// homeShiftNobody
  ///
  /// In ru, this message translates to:
  /// **'Смена открыта'**
  String get homeShiftNobody;

  /// homeNoShift
  ///
  /// In ru, this message translates to:
  /// **'Смена не открыта'**
  String get homeNoShift;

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

  /// homeDetails
  ///
  /// In ru, this message translates to:
  /// **'Подробнее'**
  String get homeDetails;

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

  /// peopleCloseShift
  ///
  /// In ru, this message translates to:
  /// **'Закрыть смену'**
  String get peopleCloseShift;

  /// peopleOpenShift
  ///
  /// In ru, this message translates to:
  /// **'Открыть смену'**
  String get peopleOpenShift;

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

  /// peopleJournal
  ///
  /// In ru, this message translates to:
  /// **'Журнал'**
  String get peopleJournal;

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

  /// homeShiftOpenSince
  ///
  /// In ru, this message translates to:
  /// **'смена с {time}'**
  String homeShiftOpenSince(String time);

  /// homeSwitchWeek
  ///
  /// In ru, this message translates to:
  /// **'Показать за 7 дней'**
  String get homeSwitchWeek;

  /// homeSwitchToday
  ///
  /// In ru, this message translates to:
  /// **'Показать за сегодня'**
  String get homeSwitchToday;

  /// currencySom
  ///
  /// In ru, this message translates to:
  /// **'сом'**
  String get currencySom;

  /// cashierLinesCount
  ///
  /// In ru, this message translates to:
  /// **'Чек · {count} поз.'**
  String cashierLinesCount(int count);

  /// cashierAim
  ///
  /// In ru, this message translates to:
  /// **'Наведите на штрихкод или IMEI'**
  String get cashierAim;

  /// cashierPayDrag
  ///
  /// In ru, this message translates to:
  /// **'Оплата · тяните разделитель'**
  String get cashierPayDrag;

  /// cashierChange
  ///
  /// In ru, this message translates to:
  /// **'сдача {amount}'**
  String cashierChange(String amount);

  /// cashierActionHint
  ///
  /// In ru, this message translates to:
  /// **'Товар или действие'**
  String get cashierActionHint;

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

  /// cashierDebtChip
  ///
  /// In ru, this message translates to:
  /// **'В долг'**
  String get cashierDebtChip;

  /// cashierTradeInChip
  ///
  /// In ru, this message translates to:
  /// **'Trade-in'**
  String get cashierTradeInChip;

  /// cashierSubmit
  ///
  /// In ru, this message translates to:
  /// **'Провести'**
  String get cashierSubmit;

  /// cashierClose
  ///
  /// In ru, this message translates to:
  /// **'Закрыть кассу'**
  String get cashierClose;

  /// cashierCameraOff
  ///
  /// In ru, this message translates to:
  /// **'Камера выключена. Нажмите, чтобы включить'**
  String get cashierCameraOff;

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

  /// salePrint
  ///
  /// In ru, this message translates to:
  /// **'Распечатать'**
  String get salePrint;

  /// goodsTitle
  ///
  /// In ru, this message translates to:
  /// **'Товары'**
  String get goodsTitle;

  /// goodsSummary
  ///
  /// In ru, this message translates to:
  /// **'{count} шт. · на {amount}'**
  String goodsSummary(String count, String amount);

  /// goodsCount
  ///
  /// In ru, this message translates to:
  /// **'{count} шт.'**
  String goodsCount(int count);

  /// goodsFilterAll
  ///
  /// In ru, this message translates to:
  /// **'Все'**
  String get goodsFilterAll;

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

  /// goodsBadgeOut
  ///
  /// In ru, this message translates to:
  /// **'Ноль'**
  String get goodsBadgeOut;

  /// goodsBadgeStale
  ///
  /// In ru, this message translates to:
  /// **'Залежался'**
  String get goodsBadgeStale;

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

  /// reportsByDay
  ///
  /// In ru, this message translates to:
  /// **'По дням'**
  String get reportsByDay;

  /// moneyPaymentsDue
  ///
  /// In ru, this message translates to:
  /// **'Платежи'**
  String get moneyPaymentsDue;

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
  /// **'Пришлём код в SMS. Пароль не нужен — ни вам, ни продавцам.'**
  String get signInSubtitle;

  /// Слово-знак рядом с логотипом
  ///
  /// In ru, this message translates to:
  /// **'ordo'**
  String get signInWordmark;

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
  /// **'Нажимая «Войти», вы принимаете условия и политику данных'**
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

  /// Раздел отчёта: топ товаров
  ///
  /// In ru, this message translates to:
  /// **'Что продаётся'**
  String get reportsTopProducts;

  /// Раздел отчёта: продавцы
  ///
  /// In ru, this message translates to:
  /// **'Продавцы'**
  String get reportsTopSellers;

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

  /// Счётчик пачки над камерой
  ///
  /// In ru, this message translates to:
  /// **'Пачка · {count} шт'**
  String receiptBatchCount(int count);

  /// Подсказка после удачного скана
  ///
  /// In ru, this message translates to:
  /// **'Считано. Наводите на следующую коробку'**
  String get receiptScannedNext;

  /// Подсказка в режиме IMEI
  ///
  /// In ru, this message translates to:
  /// **'Наведите на IMEI на коробке'**
  String get receiptAimImei;

  /// Подсказка в режиме штрихкода
  ///
  /// In ru, this message translates to:
  /// **'Наведите на штрихкод товара'**
  String get receiptAimBarcode;

  /// Заголовок шторки прихода
  ///
  /// In ru, this message translates to:
  /// **'Приход'**
  String get receiptTitle;

  /// Заголовок шторки в режиме IMEI
  ///
  /// In ru, this message translates to:
  /// **'Приход по IMEI'**
  String get receiptTitleImei;

  /// Пустой список прихода
  ///
  /// In ru, this message translates to:
  /// **'Сканируйте коробки подряд: каждая встанет в список'**
  String get receiptEmptyHint;

  /// Скрытые строки прихода
  ///
  /// In ru, this message translates to:
  /// **'и ещё {count} · все на проверке'**
  String receiptMore(int count);

  /// Ручной ввод кода
  ///
  /// In ru, this message translates to:
  /// **'Ввести вручную'**
  String get receiptManualEntry;

  /// Кнопка ручного ввода
  ///
  /// In ru, this message translates to:
  /// **'Добавить'**
  String get receiptManualAdd;

  /// Перейти к проверке прихода
  ///
  /// In ru, this message translates to:
  /// **'Готово · {count}'**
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

  /// Значок повторного IMEI
  ///
  /// In ru, this message translates to:
  /// **'Повтор'**
  String get receiptRepeat;

  /// Хвост IMEI
  ///
  /// In ru, this message translates to:
  /// **'…{tail}'**
  String receiptImeiTail(String tail);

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

  /// Плитка готовых строк
  ///
  /// In ru, this message translates to:
  /// **'Всё верно'**
  String get receiptReviewReady;

  /// Плитка строк на проверку
  ///
  /// In ru, this message translates to:
  /// **'Проверить'**
  String get receiptReviewCheck;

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

  /// Подпись под поиском
  ///
  /// In ru, this message translates to:
  /// **'Живое наличие в {count, plural, one{{count} магазине} other{{count} магазинах}}'**
  String marketLiveStock(int count);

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

  /// Строка trade-in
  ///
  /// In ru, this message translates to:
  /// **'Оценить телефон для trade-in'**
  String get marketTradeInTitle;

  /// Подсказка trade-in
  ///
  /// In ru, this message translates to:
  /// **'Магазины назовут цену, без поездки'**
  String get marketTradeInHint;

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

  /// Диапазон цен
  ///
  /// In ru, this message translates to:
  /// **'{from} – {to}'**
  String marketPriceRange(String from, String to);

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

  /// Кнопка брони
  ///
  /// In ru, this message translates to:
  /// **'Забронировать за {price}'**
  String marketBookFor(String price);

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

  /// Фильтр чатов
  ///
  /// In ru, this message translates to:
  /// **'Все'**
  String get chatFilterAll;

  /// Фильтр чатов
  ///
  /// In ru, this message translates to:
  /// **'Клиенты'**
  String get chatFilterClients;

  /// Фильтр чатов
  ///
  /// In ru, this message translates to:
  /// **'Команда'**
  String get chatFilterTeam;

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
  /// **'Напишите магазину со страницы магазина или брони'**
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

  /// Режим нового чата
  ///
  /// In ru, this message translates to:
  /// **'Личный'**
  String get chatDirect;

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
  /// **'Пригласите продавца в «Люди»'**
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

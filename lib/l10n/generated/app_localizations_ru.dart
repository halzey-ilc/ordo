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

  @override
  String get syncStatusSynced => 'Данные синхронизированы';

  @override
  String get syncStatusLoading => 'Загружаем данные';

  @override
  String get loadingSlowTitle => 'Сервер пока не отвечает';

  @override
  String get loadingSlowBody =>
      'Данные магазина появятся сами, как только он ответит. Маркет работает уже сейчас.';

  @override
  String get loadingToMarket => 'Открыть Маркет';

  @override
  String get syncStatusOffline => 'Без сети, всё сохраняется на телефоне';

  @override
  String syncStatusOfflinePending(int count) {
    return 'Сохранено на телефоне: $count. Отправим, когда появится связь';
  }

  @override
  String syncStatusSending(int count) {
    return 'Отправляем изменения: $count';
  }

  @override
  String get signInTitle => 'Вход в Ordo';

  @override
  String get signInPhoneLabel => 'Номер телефона';

  @override
  String get signInPhoneHint => '555 12 34 56';

  @override
  String get signInRequestCode => 'Получить код в WhatsApp';

  @override
  String get signInCodeLabel => 'Код из SMS';

  @override
  String get signInSubmit => 'Войти';

  @override
  String get signInErrorPhoneEmpty => 'Введите номер';

  @override
  String get signInErrorPhoneInvalid => 'Номер Кыргызстана: +996 и 9 цифр';

  @override
  String get signInErrorInvalidCode => 'Неверный код';

  @override
  String get signInErrorUnknownPhone => 'Этот номер не зарегистрирован';

  @override
  String get signInErrorNetwork => 'Нет связи. Для входа нужен интернет';

  @override
  String get signInErrorRateLimited => 'Слишком часто. Подождите минуту';

  @override
  String get signInErrorUnexpected => 'Не удалось войти. Попробуйте ещё раз';

  @override
  String get catalogAddProduct => 'Добавить товар';

  @override
  String get catalogProductName => 'Название';

  @override
  String get catalogProductNameHint => 'Чехол iPhone 15';

  @override
  String get catalogProductPrice => 'Цена, сом';

  @override
  String get catalogTrackingQuantity => 'Штучный';

  @override
  String get catalogTrackingSerial => 'По IMEI';

  @override
  String get catalogSave => 'Сохранить';

  @override
  String catalogPriceFrom(String price) {
    return 'от $price';
  }

  @override
  String get catalogErrorNameEmpty => 'Введите название';

  @override
  String catalogErrorNameTooLong(int max) {
    return 'Не длиннее $max символов';
  }

  @override
  String get catalogErrorPriceInvalid => 'Цена: целое число сом';

  @override
  String get catalogErrorNoOrganization =>
      'Нет доступа к магазину. Дождитесь синхронизации';

  @override
  String get catalogOpenShowcase => 'Витрина компонентов';

  @override
  String get commonCancel => 'Отмена';

  @override
  String get signOut => 'Выйти';

  @override
  String get signOutConfirmTitle => 'Выйти из аккаунта?';

  @override
  String get signOutConfirmBody =>
      'Данные останутся на сервере. На этом телефоне они будут удалены.';

  @override
  String signOutBlocked(int count) {
    return 'Нельзя выйти: не отправлено изменений: $count. Подключитесь к сети.';
  }

  @override
  String get onboardingTitle => 'Ваш магазин';

  @override
  String get onboardingShopName => 'Название на витрине';

  @override
  String get onboardingShopNameHint => 'Smart Point';

  @override
  String get nicheElectronics => 'Техника и аксессуары';

  @override
  String get nicheClothing => 'Одежда';

  @override
  String get nicheMarket => 'Рынок';

  @override
  String get nicheGrocery => 'Продукты';

  @override
  String get onboardingLocationName => 'Название точки';

  @override
  String get onboardingLocationNameHint => 'Дордой, контейнер 12';

  @override
  String get onboardingErrorShopName => 'Введите название магазина';

  @override
  String get onboardingErrorLocationName => 'Введите название точки';

  @override
  String get onboardingErrorTooLong => 'Название не длиннее 200 символов';

  @override
  String get onboardingErrorNetwork =>
      'Нет связи. Для регистрации нужен интернет';

  @override
  String get onboardingErrorUnexpected =>
      'Не удалось создать магазин. Попробуйте ещё раз';

  @override
  String get onboardingJoin => 'У меня есть код приглашения';

  @override
  String get teamTitle => 'Команда';

  @override
  String get teamRoleOwner => 'Владелец';

  @override
  String get teamRoleAdmin => 'Администратор';

  @override
  String get teamRoleSeller => 'Продавец';

  @override
  String get teamNoName => 'Без имени';

  @override
  String get teamInvite => 'Пригласить сотрудника';

  @override
  String get teamInviteTitle => 'Приглашение';

  @override
  String get teamInviteRole => 'Роль';

  @override
  String get teamInviteLocations => 'Точки, где работает';

  @override
  String get teamInviteAdminHint => 'Администратор видит все точки магазина';

  @override
  String get teamInviteCreate => 'Создать код';

  @override
  String get teamInviteCreating => 'Создаём код';

  @override
  String get teamInviteErrorNoLocations => 'Выберите хотя бы одну точку';

  @override
  String get teamInviteErrorNetwork =>
      'Нет связи. Для приглашения нужен интернет';

  @override
  String get teamInviteErrorUnexpected =>
      'Не удалось создать код. Попробуйте ещё раз';

  @override
  String teamInviteHowTo(String time) {
    return 'Сотрудник входит по своему номеру и вводит этот код. Код одноразовый, действует до $time завтра';
  }

  @override
  String get teamInviteCopy => 'Скопировать для WhatsApp';

  @override
  String get teamInviteCopied => 'Скопировано';

  @override
  String teamInviteMessage(String code) {
    return 'Приглашаю работать в Ordo. Установите приложение, войдите по своему номеру и введите код: $code';
  }

  @override
  String get joinTitle => 'Код приглашения';

  @override
  String get joinSubtitle => 'Код даёт владелец магазина. Он действует сутки';

  @override
  String get joinName => 'Ваше имя';

  @override
  String get joinCode => 'Код';

  @override
  String get joinSubmit => 'Присоединиться';

  @override
  String get joinJoining => 'Присоединяемся';

  @override
  String get joinErrorCodeFormat => 'Код из 10 букв и цифр';

  @override
  String get joinErrorNotFound => 'Такого кода нет. Проверьте буквы и цифры';

  @override
  String get joinErrorUsed => 'Код уже использован. Попросите новый';

  @override
  String get joinErrorExpired => 'Срок кода истёк. Попросите новый';

  @override
  String get joinErrorAlreadyMember => 'Вы уже работаете в магазине';

  @override
  String get joinErrorNetwork => 'Нет связи. Для входа по коду нужен интернет';

  @override
  String get joinErrorUnexpected =>
      'Не удалось присоединиться. Попробуйте ещё раз';

  @override
  String get commonYes => 'Да';

  @override
  String get commonNo => 'Нет';

  @override
  String get catalogSearch => 'Поиск';

  @override
  String get catalogSearchHint => 'Название, штрихкод, артикул';

  @override
  String get catalogNothingFound => 'Ничего не найдено';

  @override
  String get catalogAllCategories => 'Все категории';

  @override
  String get catalogNewCategory => 'Новая категория';

  @override
  String get catalogNewCategoryShort => '+ Категория';

  @override
  String get catalogCategoryHint => 'Смартфоны';

  @override
  String get catalogCategory => 'Категория';

  @override
  String get catalogBrand => 'Бренд';

  @override
  String get catalogEdit => 'Изменить товар';

  @override
  String get catalogArchive => 'В архив';

  @override
  String get catalogArchiveTitle => 'Убрать товар в архив?';

  @override
  String get catalogArchiveBody =>
      'Товар пропадёт из каталога и кассы. Продажи по нему останутся в истории';

  @override
  String get catalogVariantsTitle => 'Варианты';

  @override
  String get catalogVariantName => 'Вариант';

  @override
  String get catalogVariantNameHint => '128 ГБ, чёрный';

  @override
  String get catalogBaseVariant => 'Основной';

  @override
  String get catalogAddVariant => 'Добавить вариант';

  @override
  String get catalogRemoveVariant => 'Убрать вариант';

  @override
  String get catalogMinPrice => 'Минимальная цена';

  @override
  String get catalogMinPriceInput => 'Мин. цена, сом';

  @override
  String get catalogWarranty => 'Гарантия';

  @override
  String get catalogWarrantyInput => 'Гарантия, мес.';

  @override
  String catalogWarrantyMonths(int count) {
    return '$count мес.';
  }

  @override
  String get catalogBarcode => 'Штрихкод';

  @override
  String get catalogSku => 'Артикул';

  @override
  String get catalogOptional => 'Необязательно';

  @override
  String get catalogErrorMinPrice =>
      'Минимальная цена не может быть выше розничной';

  @override
  String get catalogErrorWarranty => 'Гарантия от 0 до 120 месяцев';

  @override
  String get catalogErrorVariantName =>
      'У каждого варианта должно быть название';

  @override
  String catalogErrorVariantDuplicate(String name) {
    return 'Вариант «$name» уже есть';
  }

  @override
  String get catalogErrorNotAllowed =>
      'Каталог меняют владелец и администратор';

  @override
  String get catalogErrorSave => 'Не удалось сохранить товар';

  @override
  String get commonClose => 'Закрыть';

  @override
  String get scannerNoPermission =>
      'Нет доступа к камере. Разрешите его в настройках или введите код вручную';

  @override
  String get scannerUnavailable => 'Камера недоступна. Введите код вручную';

  @override
  String get scannerTorch => 'Фонарик';

  @override
  String get receiptUnknown => 'Этого кода нет в каталоге';

  @override
  String receiptErrorImeiInStock(String imei) {
    return 'IMEI $imei уже на складе';
  }

  @override
  String get receiptErrorImeiInBatch => 'Этот IMEI уже в приходе';

  @override
  String get receiptErrorBadImei =>
      'В IMEI ошибка: контрольная цифра не сошлась';

  @override
  String get receiptErrorNeedsImei => 'У телефона должен быть IMEI';

  @override
  String get receiptErrorNoLocation =>
      'Нет точки для прихода. Дождитесь синхронизации';

  @override
  String get receiptErrorEmpty => 'Приход пустой';

  @override
  String get receiptCreateProduct => 'Новый товар';

  @override
  String get receiptContinue => 'Сканировать дальше';

  @override
  String receiptQty(int count) {
    return '$count шт.';
  }

  @override
  String get receiptRemove => 'Убрать';

  @override
  String receiptPosted(int count) {
    return 'Приход проведён: $count шт.';
  }

  @override
  String get pickerTitle => 'Выберите товар';

  @override
  String get conditionNew => 'Новый';

  @override
  String get conditionUsed => 'Б/у';

  @override
  String get conditionRefurbished => 'Восстановленный';

  @override
  String unitOnHand(String location) {
    return 'В наличии · $location';
  }

  @override
  String get unitSold => 'Продан';

  @override
  String unitWarranty(int count) {
    return 'Гарантия $count мес.';
  }

  @override
  String get unitImei => 'IMEI';

  @override
  String get unitBattery => 'Аккумулятор';

  @override
  String get unitDaysInStock => 'На складе';

  @override
  String unitDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count дня',
      many: '$count дней',
      few: '$count дня',
      one: '$count день',
    );
    return '$_temp0';
  }

  @override
  String get unitPrices => 'Цены';

  @override
  String get unitOwnerOnly => 'Видит только владелец';

  @override
  String get unitCost => 'Закупка';

  @override
  String get unitRetail => 'Розница';

  @override
  String unitMin(String price) {
    return 'мин. $price';
  }

  @override
  String get unitMargin => 'Маржа';

  @override
  String get commonSave => 'Сохранить';

  @override
  String get cashierHeld => 'Отложенные чеки';

  @override
  String get cashierSearch => 'Название, штрихкод или IMEI';

  @override
  String get cashierPickCustomer => 'Выберите покупателя';

  @override
  String get cashierDebt => 'Долг';

  @override
  String get cashierInstallment => 'Рассрочка';

  @override
  String get cashierToPay => 'К оплате';

  @override
  String get cashierNotFound =>
      'Такого товара нет на складе. Сначала оформите приход';

  @override
  String get cashierNotOnHand => 'Этого телефона нет в точке';

  @override
  String get cashierAlreadyInCart => 'Телефон уже в чеке';

  @override
  String get cashierNoUnits => 'Нет телефонов этой модели в точке';

  @override
  String get cashierBelowMin => 'ниже мин.';

  @override
  String get cashierToStock => 'на склад';

  @override
  String get cashierRemove => 'Убрать';

  @override
  String get cashierQtyLabel => 'Количество';

  @override
  String get cashierLess => 'Меньше';

  @override
  String get cashierMore => 'Больше';

  @override
  String get cashierPriceLabel => 'Цена за штуку, сом';

  @override
  String cashierBelowMinOwner(String min) {
    return 'Ниже минимальной цены $min. Вам можно, продавцу — нет';
  }

  @override
  String cashierBelowMinSeller(String min) {
    return 'Ниже минимальной цены $min. Нужно разрешение владельца';
  }

  @override
  String cashierRetail(String price) {
    return 'Розничная цена: $price';
  }

  @override
  String cashierQty(int count) {
    return '$count шт.';
  }

  @override
  String cashierImei(String imei) {
    return 'IMEI $imei';
  }

  @override
  String cashierBattery(int pct) {
    return 'АКБ $pct%';
  }

  @override
  String cashierTradeInLine(String model) {
    return 'Trade-in: $model';
  }

  @override
  String cashierMonths(int count) {
    return '$count мес.';
  }

  @override
  String cashierDays(int count) {
    return '$count дн.';
  }

  @override
  String get payCash => 'Наличные';

  @override
  String get payMbank => 'МБанк';

  @override
  String get payOdengi => 'О!Деньги';

  @override
  String get payCard => 'Карта';

  @override
  String get payDebt => 'В долг';

  @override
  String get saleErrorEmpty => 'Чек пустой';

  @override
  String saleErrorBelowMin(String item, String min) {
    return '$item: цена ниже минимальной ($min)';
  }

  @override
  String saleErrorMismatch(String amount) {
    return 'Оплата не сходится: разница $amount';
  }

  @override
  String get saleErrorDebtCustomer => 'Для долга укажите покупателя';

  @override
  String get saleErrorUnitGone => 'Телефон уже продан или не в этой точке';

  @override
  String get saleErrorTradeIn => 'Trade-in больше суммы покупки';

  @override
  String get saleErrorNoLocation => 'Нет точки продаж';

  @override
  String get saleErrorDebtPayment => 'Неверная сумма платежа';

  @override
  String get saleDoneWhatsApp => 'Отправить чек в WhatsApp';

  @override
  String get saleDoneNext => 'Новая продажа';

  @override
  String saleReceiptTotal(String amount) {
    return 'Итого: $amount';
  }

  @override
  String saleReceiptDebt(String amount) {
    return 'В долг: $amount';
  }

  @override
  String saleReceiptWarranty(String item, int months) {
    return 'Гарантия на $item: $months мес.';
  }

  @override
  String get tradeInTitle => 'Trade-in';

  @override
  String get tradeInPickModel => 'Модель телефона';

  @override
  String get tradeInImei => 'IMEI (необязательно)';

  @override
  String get tradeInImeiBad => 'Неверный IMEI';

  @override
  String get tradeInBattery => 'Аккумулятор, %';

  @override
  String get tradeInBatteryBad => 'От 0 до 100';

  @override
  String get tradeInValuation => 'Оценка, сом';

  @override
  String get tradeInAccept => 'Принять в счёт покупки';

  @override
  String get customerTitle => 'Покупатель';

  @override
  String get customerName => 'Имя';

  @override
  String get customerPhone => 'Телефон';

  @override
  String debtPayTitle(String name) {
    return 'Платёж: $name';
  }

  @override
  String debtRestOf(String rest, String total) {
    return 'Осталось $rest из $total';
  }

  @override
  String get debtPayAmount => 'Сумма, сом';

  @override
  String get debtPayTooMuch => 'Больше остатка долга';

  @override
  String get debtPayAccept => 'Принять платёж';

  @override
  String debtsClients(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count клиента',
      many: '$count клиентов',
      few: '$count клиента',
      one: '$count клиент',
    );
    return '$_temp0';
  }

  @override
  String get debtsOverdue => 'Просрочено';

  @override
  String get debtsToday => 'Платежи сегодня';

  @override
  String get debtsTabAll => 'Все';

  @override
  String get debtsTabOverdue => 'Просрочено';

  @override
  String get debtsTabToday => 'Сегодня';

  @override
  String get debtsEmpty => 'Долгов нет';

  @override
  String get debtStatusOverdue => 'Просрочен';

  @override
  String get debtStatusToday => 'Сегодня';

  @override
  String debtSteps(int paid, int total) {
    return '$paid из $total платежей';
  }

  @override
  String get debtRemind => 'Напомнить';

  @override
  String get debtPaid => 'Платёж принят';

  @override
  String get debtNoPhone => 'У покупателя нет телефона';

  @override
  String debtReminderText(String name, String amount) {
    return 'Здравствуйте, $name! Напоминаем о платеже $amount. Спасибо!';
  }

  @override
  String get homeProfit => 'Прибыль';

  @override
  String get homeChecks => 'Чеков';

  @override
  String get homeAverage => 'Ср. чек';

  @override
  String homeVsYesterday(String pct) {
    return '$pct к вчера';
  }

  @override
  String get homeReceipt => 'Приход';

  @override
  String get homeTradeIn => 'Trade-in';

  @override
  String get homeControlEmpty => 'Всё спокойно: нарушений нет';

  @override
  String get alertSerialSoldTwice => 'Телефон продан дважды';

  @override
  String get alertSaleCancelled => 'Чек отменён после оплаты';

  @override
  String get alertDiscountOver => 'Скидка выше лимита';

  @override
  String get alertBelowMin => 'Продажа ниже минимальной цены';

  @override
  String get alertCashMismatch => 'Расхождение в кассе';

  @override
  String get alertOther => 'Требует внимания';

  @override
  String get homeMarket => 'Ordo Market';

  @override
  String get homeMarketText => 'Витрина, брони и Торг-запросы покупателей';

  @override
  String get navStock => 'Склад';

  @override
  String get navMore => 'Ещё';

  @override
  String get moreTeam => 'Команда';

  @override
  String get moreLocation => 'Точка продаж';

  @override
  String get moreSync => 'Синхронизация';

  @override
  String get onboardingBuyer => 'Я покупатель — открыть Ordo Market';

  @override
  String get moreMarket => 'Ordo Market для покупателей';

  @override
  String get marketTorg => 'Торг';

  @override
  String get marketMyShop => 'Мой магазин';

  @override
  String get marketSearchHint => 'Поиск во всех магазинах';

  @override
  String get marketAll => 'Всё';

  @override
  String get marketPhones => 'Смартфоны';

  @override
  String get marketAccessories => 'Аксессуары';

  @override
  String get marketShops => 'Магазины';

  @override
  String get marketNothing =>
      'Ничего не нашли. Попробуйте Торг: магазины сами предложат цену';

  @override
  String marketItems(int count) {
    return '$count шт.';
  }

  @override
  String get marketFrom => 'от';

  @override
  String marketWarranty(int months) {
    return 'гарантия $months мес.';
  }

  @override
  String get marketInStock => 'в наличии';

  @override
  String marketLeft(int count) {
    return 'осталось $count';
  }

  @override
  String get marketRetry => 'Повторить';

  @override
  String get marketErrorNetwork => 'Нет связи с интернетом';

  @override
  String get marketErrorNotAvailable =>
      'Товар уже купили. Посмотрите другие магазины';

  @override
  String get marketErrorClosed => 'Торг по этому запросу закрыт';

  @override
  String get marketErrorBelowMin =>
      'Ниже минимальной цены: нужно разрешение владельца';

  @override
  String get marketErrorImei => 'Неверный IMEI: 15 цифр, проверьте последнюю';

  @override
  String get marketErrorNotAllowed => 'Нет прав на это действие';

  @override
  String get marketErrorUnexpected => 'Что-то пошло не так. Попробуйте ещё раз';

  @override
  String get torgSubtitle => 'Напишите, что нужно — магазины предложат цену';

  @override
  String get torgListening => 'СЛУШАЮ';

  @override
  String get torgUnderstood => 'ПОНЯЛ ТАК';

  @override
  String get torgHint =>
      'iPhone 15, до 62 тысяч, нужен сегодня. Свой 12-й отдам в зачёт';

  @override
  String get torgModel => 'Модель';

  @override
  String get torgBudget => 'Бюджет';

  @override
  String get torgWhen => 'Когда';

  @override
  String torgUpTo(String amount) {
    return 'до $amount';
  }

  @override
  String get torgStart => 'Запустить торг · 60 сек';

  @override
  String get torgMyRequests => 'Мои запросы';

  @override
  String torgOffersCount(int count) {
    return 'Предложений: $count';
  }

  @override
  String get torgRunning => 'ИДЁТ ТОРГ';

  @override
  String get torgDone => 'ТОРГ ЗАВЕРШЁН';

  @override
  String get torgWaiting => 'Магазины смотрят запрос…';

  @override
  String get torgNoOffers =>
      'Пока нет предложений. Магазины могут ответить позже — загляните в «Мои запросы»';

  @override
  String get torgByAgent => 'ответил агент';

  @override
  String get torgBest => 'лучшая';

  @override
  String torgToPay(String amount) {
    return 'К доплате с trade-in: $amount';
  }

  @override
  String torgTake(String price) {
    return 'Забрать за $price';
  }

  @override
  String get tradeInOnlineTitle => 'Оценить мой телефон';

  @override
  String get tradeInOnlineSubtitle => 'Магазины предложат цену за вашу модель';

  @override
  String get tradeInCondition => 'Состояние';

  @override
  String get tradeInExcellent => 'Как новый';

  @override
  String get tradeInGood => 'Хорошее';

  @override
  String get tradeInWorn => 'Есть следы';

  @override
  String get tradeInBatteryLabel => 'Аккумулятор';

  @override
  String get tradeInAskShops => 'Узнать цену у магазинов';

  @override
  String get tradeInLock => 'Зафиксировать цену на 48 часов';

  @override
  String tradeInLocked(String shop) {
    return 'Цена зафиксирована: $shop ждёт вас 48 часов';
  }

  @override
  String get orderTitle => 'Бронь';

  @override
  String get orderStatusNew => 'Оформлена';

  @override
  String get orderStatusReady => 'Можно забирать';

  @override
  String get orderStatusCompleted => 'Выдана';

  @override
  String get orderStatusCancelled => 'Отменена';

  @override
  String get orderShowSeller => 'Покажите продавцу';

  @override
  String get orderPayHint =>
      'Оплата при получении: наличными, МБанком, О!Деньгами или картой';

  @override
  String orderWarrantyUntil(String date) {
    return 'Гарантия до $date';
  }

  @override
  String get orderCancel => 'Отменить';

  @override
  String orderCodeLine(String code) {
    return 'Код $code';
  }

  @override
  String get purchasesEmpty => 'Пока нет покупок';

  @override
  String get passportTitle => 'Паспорт вещи';

  @override
  String get passportHint => 'История телефона по IMEI';

  @override
  String get passportIntro =>
      'Проверьте телефон перед покупкой с рук: где продавался, есть ли гарантия и не висит ли на нём рассрочка';

  @override
  String get passportImeiHint => '*#06# покажет IMEI';

  @override
  String get passportCheck => 'Проверить';

  @override
  String get passportNotFound => 'Этот телефон не проходил через магазины Ordo';

  @override
  String get passportNoDebt => 'Без долга и рассрочки';

  @override
  String get passportHasDebt => 'Есть непогашенная рассрочка';

  @override
  String get passportNoWarranty => 'Гарантия закончилась или не было';

  @override
  String get passportHistory => 'История';

  @override
  String get passportSold => 'Продан';

  @override
  String get passportReceived => 'Принят магазином';

  @override
  String get passportTradeIn => 'Сдан в trade-in';

  @override
  String get shopMarketTitle => 'Магазин в Market';

  @override
  String get shopMarketNoOrders => 'Броней пока нет';

  @override
  String get shopMarketReady => 'Собрали';

  @override
  String get shopMarketIssued => 'Выдали';

  @override
  String get shopMarketWrite => 'Написать';

  @override
  String shopMarketMessage(String item) {
    return 'Здравствуйте! Ваша бронь «$item» готова, ждём вас.';
  }

  @override
  String get shopMarketNoRequests => 'Открытых запросов нет';

  @override
  String shopMarketOurPrice(String amount) {
    return 'наша $amount';
  }

  @override
  String shopMarketBest(String amount) {
    return 'лучшая $amount';
  }

  @override
  String get shopMarketPerk => 'Бонус (необязательно)';

  @override
  String get shopMarketSend => 'Предложить';

  @override
  String get shopMarketShowcaseOn => 'Витрина видна покупателям';

  @override
  String get shopMarketShowcaseOff => 'Витрина скрыта';

  @override
  String get shopMarketAutoHint =>
      'На витрине всё, что есть на складе. Продали на кассе — товар исчезает с маркета сам';

  @override
  String get shopMarketAgent => 'Агент отвечает в Торге сам';

  @override
  String get shopMarketAgentHint =>
      'Сразу предлагает цену на запросы покупателей';

  @override
  String get shiftOpen => 'Открыть смену';

  @override
  String get shiftOpenTitle => 'Открытие смены';

  @override
  String get shiftOpeningCash => 'Размен в кассе, сом';

  @override
  String get shiftAlreadyOpen => 'Смена в этой точке уже открыта';

  @override
  String get shiftClosed => 'Смена не открыта';

  @override
  String get shiftClosedCashier =>
      'Смена не открыта: продавать можно, но наличные не попадут в сверку';

  @override
  String shiftOpenSince(String time) {
    return 'Смена с $time';
  }

  @override
  String get shiftCashInTill => 'Наличных в кассе';

  @override
  String get shiftClose => 'Закрыть смену';

  @override
  String get shiftCloseTitle => 'Закрытие смены';

  @override
  String get shiftExpected => 'Должно быть';

  @override
  String get shiftOwnerNotified =>
      'Владелец получит уведомление о расхождении.';

  @override
  String get salesHistory => 'Чеки';

  @override
  String get salesHistoryEmpty => 'Чеков за неделю нет';

  @override
  String saleRefunded(String amount) {
    return 'возврат $amount';
  }

  @override
  String refundReturned(int count) {
    return 'возвращено $count';
  }

  @override
  String get refundTotal => 'Возвращено';

  @override
  String get refundHow => 'Как вернуть деньги';

  @override
  String get refundPick => 'Отметьте, что возвращают';

  @override
  String get refundAction => 'Оформить возврат';

  @override
  String refundConfirmTitle(String amount) {
    return 'Вернуть $amount?';
  }

  @override
  String refundConfirmBody(String method) {
    return 'Деньги: $method. Товар вернётся на склад.';
  }

  @override
  String refundDone(String amount) {
    return 'Возврат оформлен: $amount';
  }

  @override
  String get refundEmpty => 'Отметьте товар для возврата';

  @override
  String get refundTooMany => 'Нельзя вернуть больше, чем продали';

  @override
  String get expenseInvalid => 'Укажите сумму расхода';

  @override
  String get expenseSaved => 'Расход записан';

  @override
  String get expenseTitle => 'Расход';

  @override
  String get expenseAdd => 'Расход';

  @override
  String get expenseNote => 'Комментарий (необязательно)';

  @override
  String get expenseFromTill =>
      'Если смена открыта, сумма вычтется из наличных кассы.';

  @override
  String get expenseRent => 'Аренда';

  @override
  String get expenseSalary => 'Зарплата';

  @override
  String get expenseTaxi => 'Такси';

  @override
  String get expenseUtilities => 'Коммуналка';

  @override
  String get expenseSupplies => 'Хозтовары';

  @override
  String get expenseOther => 'Другое';

  @override
  String get expensesTitle => 'Расходы';

  @override
  String get expensesMonth => 'За 30 дней';

  @override
  String get opsTitle => 'Склад';

  @override
  String get opsTransfer => 'Перемещение';

  @override
  String get opsTransferHint => 'Отправить товар в другую точку';

  @override
  String get opsWriteOff => 'Списание';

  @override
  String get opsWriteOffHint => 'Брак, бой, потеря';

  @override
  String get opsCount => 'Ревизия';

  @override
  String get opsCountHint => 'Пересчитать полку и выровнять остатки';

  @override
  String opsIncomingFrom(String from, String to) {
    return '$from → $to';
  }

  @override
  String opsItems(int count) {
    return '$count шт.';
  }

  @override
  String get opsReceive => 'Принять';

  @override
  String get opsReceived => 'Товар принят';

  @override
  String get opsTo => 'Куда';

  @override
  String get opsReason => 'Причина';

  @override
  String get opsScan => 'Сканировать';

  @override
  String get opsPick => 'Из каталога';

  @override
  String get opsEmpty => 'Отсканируйте или выберите товар';

  @override
  String get opsSend => 'Отправить';

  @override
  String get opsSent => 'Перемещение отправлено';

  @override
  String get opsPostWriteOff => 'Списать';

  @override
  String get opsWrittenOff => 'Списано';

  @override
  String get opsUnitNotHere => 'Этого телефона нет на складе точки';

  @override
  String get opsSameLocation => 'Выберите другую точку';

  @override
  String get opsNotAllowed => 'Только владелец или администратор';

  @override
  String get opsUnknownCode => 'Код не найден';

  @override
  String get opsNoUnits => 'В точке нет телефонов этой модели';

  @override
  String get opsReasonDamaged => 'Бой';

  @override
  String get opsReasonDefective => 'Брак';

  @override
  String get opsReasonLost => 'Потеря';

  @override
  String get opsReasonPersonal => 'Для себя';

  @override
  String get opsReasonOther => 'Другое';

  @override
  String get opsNote => 'Комментарий';

  @override
  String opsCountProgress(int counted, int expected) {
    return '$counted из $expected';
  }

  @override
  String get opsCountFinish => 'Завершить ревизию';

  @override
  String get opsCountMatches => 'Расхождений нет';

  @override
  String opsCountShortage(String amount, int count) {
    return 'Недостача: $count шт. на $amount';
  }

  @override
  String opsCountSurplus(String amount, int count) {
    return 'Излишек: $count шт. на $amount';
  }

  @override
  String get opsCountDone => 'Ревизия проведена';

  @override
  String get opsCountEmpty => 'В точке нет товара';

  @override
  String get opsCountConfirm => 'Провести';

  @override
  String get opsOnlyManagers =>
      'Списание и ревизию проводят владелец и администратор';

  @override
  String get excelTitle => 'Excel';

  @override
  String get excelExport => 'Выгрузить';

  @override
  String get excelStock => 'Остатки';

  @override
  String get excelStockHint => 'Товары, цены, количество и IMEI телефонов';

  @override
  String get excelSales => 'Продажи за 30 дней';

  @override
  String get excelSalesHint => 'Каждая позиция чека с оплатой и продавцом';

  @override
  String get excelImport => 'Загрузить';

  @override
  String get excelTemplate => 'Шаблон для загрузки';

  @override
  String get excelTemplateHint => 'Пустая таблица с нужными колонками';

  @override
  String get excelPick => 'Выбрать файл .xlsx';

  @override
  String get excelPickHint =>
      'Новые товары и приход: количество или IMEI телефонов';

  @override
  String get excelAllLocations => 'Все точки';

  @override
  String get excelNotXlsx => 'Это не файл Excel (.xlsx)';

  @override
  String get excelNoProductColumn => 'В первой строке нет колонки «Товар»';

  @override
  String get excelNothing => 'В файле нет новых товаров и количества';

  @override
  String get excelPreview => 'Проверьте перед загрузкой';

  @override
  String excelNewProducts(int count) {
    return 'Новых товаров: $count';
  }

  @override
  String excelMatched(int count) {
    return 'Уже в каталоге: $count';
  }

  @override
  String excelIncoming(int count) {
    return 'Придёт на склад: $count шт.';
  }

  @override
  String excelSkipped(int count) {
    return 'IMEI уже на складе, пропущено: $count';
  }

  @override
  String excelErrorCount(int count) {
    return 'Строк с ошибками: $count';
  }

  @override
  String excelErrorLine(String reason, int line) {
    return 'Строка $line: $reason';
  }

  @override
  String get excelIssueNoProduct => 'нет названия товара';

  @override
  String get excelIssueBadPrice => 'нет цены или цена не число';

  @override
  String get excelIssueBadQty => 'количество не целое число';

  @override
  String get excelIssueBadImei => 'неверный IMEI';

  @override
  String get excelIssueDuplicateImei => 'IMEI повторяется в файле';

  @override
  String get excelIssueNewVariant =>
      'новый вариант у товара из каталога: добавьте в карточке товара';

  @override
  String get excelApply => 'Загрузить';

  @override
  String excelDone(int products, int received) {
    return 'Готово: товаров $products, на склад $received шт.';
  }

  @override
  String get excelReceiptFailed =>
      'Товары созданы, но приход не проведён: проверьте IMEI';

  @override
  String get excelNoCatalogRights =>
      'Загружать товары может владелец или администратор';

  @override
  String get photoCamera => 'Снять на камеру';

  @override
  String get photoGallery => 'Выбрать из галереи';

  @override
  String get photoAdd => 'Добавить фото';

  @override
  String get photoChange => 'Сменить фото';

  @override
  String get ocrFailed => 'Не удалось распознать снимок';

  @override
  String receiptCostIn(String symbol) {
    return 'Закупка, $symbol';
  }

  @override
  String get receiptInSom => 'В сомах';

  @override
  String get receiptInUsd => 'В долларах';

  @override
  String get receiptRate => 'Курс доллара';

  @override
  String get receiptRateInvalid => 'Курс числом: 87,45';

  @override
  String get cashierByPrice => 'Цена';

  @override
  String get cashierByPercent => 'Скидка %';

  @override
  String get cashierPercentLabel => 'Скидка, %';

  @override
  String cashierPriceAfterPercent(String price) {
    return 'Цена за штуку: $price';
  }

  @override
  String get cashierCartDiscount => 'Скидка на весь чек';

  @override
  String get cashierClearDiscount => 'Убрать скидки';

  @override
  String get cashierDiscountClamped =>
      'Часть товаров — по минимальной цене: ниже нельзя';

  @override
  String get exchangeAction => 'Обменять на другой товар';

  @override
  String exchangeBanner(String amount, int count) {
    return 'Обмен: возврат $count шт. в зачёт $amount';
  }

  @override
  String exchangeChange(String amount) {
    return 'Сдача покупателю наличными: $amount';
  }

  @override
  String get exchangeHint =>
      'Добавьте новый товар: зачёт уменьшит сумму к оплате';

  @override
  String get alertsTitle => 'Тревоги';

  @override
  String get alertResolve => 'Решено';

  @override
  String get alertInventoryShortage => 'Недостача при ревизии';

  @override
  String alertCashDetails(String expected, String counted) {
    return 'Ожидалось $expected, в кассе $counted';
  }

  @override
  String alertBelowMinDetails(String total, String min) {
    return 'Продано за $total, минимум $min';
  }

  @override
  String alertSumDetails(String amount) {
    return 'Сумма $amount';
  }

  @override
  String alertShortageDetails(String amount, int qty) {
    return 'На $amount, не хватает $qty шт.';
  }

  @override
  String get auditTitle => 'Журнал действий';

  @override
  String get auditSale => 'Продажа';

  @override
  String get auditSaleLine => 'Строка чека';

  @override
  String get auditPayment => 'Оплата';

  @override
  String get auditRefund => 'Возврат';

  @override
  String get auditTradeIn => 'Trade-in';

  @override
  String get auditUnit => 'Телефон';

  @override
  String get auditCost => 'Себестоимость';

  @override
  String get auditProduct => 'Товар';

  @override
  String get auditMember => 'Сотрудник';

  @override
  String get auditShift => 'Смена';

  @override
  String get auditDebt => 'Долг';

  @override
  String get auditExpense => 'Расход';

  @override
  String get auditReceipt => 'Приход';

  @override
  String get auditTransfer => 'Перемещение';

  @override
  String get auditWriteOff => 'Списание';

  @override
  String get auditInventory => 'Ревизия';

  @override
  String get auditRate => 'Курс';

  @override
  String get auditInsert => 'создано';

  @override
  String get auditUpdate => 'изменено';

  @override
  String get auditDelete => 'удалено';

  @override
  String get auditSystem => 'Система';

  @override
  String get auditOffline => 'Журнал открывается только с интернетом';

  @override
  String get auditNotAllowed => 'Журнал видит только владелец и администратор';

  @override
  String get auditEmpty => 'Записей пока нет';

  @override
  String get commonRetry => 'Повторить';

  @override
  String get catalogFoundInBase =>
      'Название из общей базы штрихкодов — проверьте и добавьте цену';

  @override
  String get exchangeReplaceTitle => 'В кассе уже идёт обмен';

  @override
  String get exchangeReplaceBody =>
      'Начатый обмен и его новый чек будут сброшены. Начать новый обмен?';

  @override
  String get exchangeReplace => 'Начать новый';

  @override
  String refundDebtBody(String debt, String cash, String method) {
    return 'Чек был в долг: $debt гасит долг покупателя. Выдать $cash ($method). Товар вернётся на склад.';
  }

  @override
  String syncRejected(int count) {
    return 'Сервер не принял операций: $count';
  }

  @override
  String get rejectedTitle => 'Не принято сервером';

  @override
  String get rejectedBody =>
      'Эти операции не попали в учёт: сервер их отклонил. Проверьте и проведите заново, если нужно.';

  @override
  String get rejectedClear => 'Понятно, скрыть';

  @override
  String get rejectedSale => 'Продажа';

  @override
  String get rejectedRefund => 'Возврат';

  @override
  String get rejectedExchange => 'Обмен';

  @override
  String get rejectedDebt => 'Оплата долга';

  @override
  String get rejectedShift => 'Смена';

  @override
  String get rejectedStock => 'Складской документ';

  @override
  String get rejectedOther => 'Изменение данных';

  @override
  String get navToday => 'Сегодня';

  @override
  String get navMoney => 'Деньги';

  @override
  String get navNewSale => 'Новая продажа';

  @override
  String get homeAllGood => 'Всё сходится';

  @override
  String get homeAllGoodButOne => 'Всё сходится, кроме одного';

  @override
  String homeQuestions(int count) {
    return 'Требует решения: $count';
  }

  @override
  String get homeRevenueToday => 'Выручка сегодня';

  @override
  String get homeProfitShort => 'прибыль';

  @override
  String get homeChecksShort => 'продаж';

  @override
  String get homeCashOk => 'Касса сходится до сома';

  @override
  String homeCashExpected(String amount) {
    return 'в кассе должно быть $amount';
  }

  @override
  String get homeNoShiftHint =>
      'Откройте смену в кассе: Ordo будет сверять наличные вживую';

  @override
  String get homeDecide => 'Требует решения';

  @override
  String get homeOk => 'Всё в порядке';

  @override
  String get homeCall => 'Позвонить';

  @override
  String get homeActions => 'Быстрые действия';

  @override
  String get spaceTitle => 'Куда перейти';

  @override
  String get spaceMyShops => 'Мои магазины · Ordo CRM';

  @override
  String get spaceForMe => 'Для себя';

  @override
  String get spaceMarket => 'Ordo Market';

  @override
  String get spaceMarketHint => 'купить, забронировать, гарантия';

  @override
  String get spaceTorg => 'Ordo Торг';

  @override
  String get spaceTorgHint => 'скажите, что нужно — магазины поборются';

  @override
  String get spaceOwner => 'владелец';

  @override
  String get spaceStaff => 'сотрудник';

  @override
  String get peopleTitle => 'Люди';

  @override
  String get peopleTeam => 'Команда';

  @override
  String get peopleAlerts => 'Тревоги';

  @override
  String get peopleTools => 'Склад и инструменты';

  @override
  String get peopleSettings => 'Настройки';

  @override
  String get moneyTitle => 'Деньги';

  @override
  String get moneyReports => 'Отчёты';

  @override
  String get moneyOwedToYou => 'Вам должны';

  @override
  String get currencySom => 'сом';

  @override
  String cashierChange(String amount) {
    return 'сдача $amount';
  }

  @override
  String get cashierCustomerChip => 'Клиент';

  @override
  String get cashierDiscountChip => 'Скидка';

  @override
  String get cashierSubmit => 'Провести';

  @override
  String get saleDoneSold => 'Продано';

  @override
  String get saleReceiptTo => 'Чек покупателю';

  @override
  String get saleUndoHint => 'Ошиблись? Продажу можно вернуть';

  @override
  String get saleUndo => 'Вернуть';

  @override
  String get saleUndone => 'Продажа возвращена, чек снова в кассе';

  @override
  String saleWarrantyUntil(String title, String date) {
    return 'Гарантия $title до $date';
  }

  @override
  String get goodsTitle => 'Склад';

  @override
  String get goodsFilterInStock => 'В наличии';

  @override
  String get goodsFilterLow => 'Мало';

  @override
  String get goodsFilterStale => 'Залежался';

  @override
  String get goodsFilterTradeIn => 'Trade-in';

  @override
  String get goodsBadgeLow => 'Мало';

  @override
  String goodsDaysOnShelf(int count) {
    return 'лежит $count дн.';
  }

  @override
  String goodsFromTradeIn(int count) {
    return 'из trade-in: $count';
  }

  @override
  String get goodsOutOfStock => 'нет в наличии';

  @override
  String get goodsEmptyTitle => 'Склад пока пуст';

  @override
  String get goodsEmptyText =>
      'Примите партию: отсканируйте коробки или сфотографируйте накладную';

  @override
  String get reportsTitle => 'Отчёты';

  @override
  String get reportsDay => 'День';

  @override
  String get reportsWeek => 'Неделя';

  @override
  String get reportsMonth => 'Месяц';

  @override
  String get reportsRevenue => 'Выручка';

  @override
  String reportsVsPrevious(String change) {
    return '$change к прошлому периоду';
  }

  @override
  String get reportsNoPrevious => 'Прошлого периода для сравнения нет';

  @override
  String moneyNextDue(String date) {
    return 'следующий $date';
  }

  @override
  String get closeCountLabel => 'Насчитали наличными';

  @override
  String get closeReasonTitle => 'Почему не сошлось?';

  @override
  String get closeReasonChange => 'Сдача';

  @override
  String get closeFromOpening => 'Размен утром';

  @override
  String get closeFromSales => 'Продажи наличными';

  @override
  String get closeFromDebts => 'Долги наличными';

  @override
  String get closeFromRefunds => 'Возвраты';

  @override
  String get closeFromExpenses => 'Расходы';

  @override
  String get telegramTitle => 'Отчёт в Telegram';

  @override
  String get telegramOn => 'подключён';

  @override
  String get telegramConnect => 'Подключить';

  @override
  String get telegramHint =>
      'Тревоги сразу, итог дня в 21:00: выручка, прибыль, касса, долги.';

  @override
  String get telegramOpenBot =>
      'Откроется бот Ordo. Нажмите в нём «Start» — через минуту здесь будет «подключён».';

  @override
  String get telegramDisconnect => 'Отключить';

  @override
  String get telegramNotConfigured =>
      'Бот Ordo ещё не запущен. Скоро заработает.';

  @override
  String get telegramNotAllowed =>
      'Отчёт с прибылью подключает только владелец';

  @override
  String get telegramOffline =>
      'Нет связи. Подключить Telegram можно только онлайн';

  @override
  String get closeReasonExpense => 'Расход без чека';

  @override
  String get closeReasonReceipt => 'Ошибка в чеке';

  @override
  String get closeReasonUnknown => 'Не знаю';

  @override
  String get closeNoteHint => 'Пара слов для владельца';

  @override
  String closeShort(String amount) {
    return 'Не хватает $amount';
  }

  @override
  String closeOver(String amount) {
    return 'Лишние $amount';
  }

  @override
  String get closeDone => 'Смена закрыта';

  @override
  String get closeDoneMismatch =>
      'Смена закрыта. Владелец увидит расхождение и причину';

  @override
  String get closeByMethod => 'Оплаты за смену';

  @override
  String get unitHistory => 'История';

  @override
  String get unitEventReceived => 'Пришёл на склад';

  @override
  String get unitEventTradeIn => 'Принят в trade-in';

  @override
  String get unitEventTransferSent => 'Отправлен в другую точку';

  @override
  String get unitEventTransferReceived => 'Принят в точке';

  @override
  String get unitEventSold => 'Продан';

  @override
  String get unitEventReturned => 'Возврат';

  @override
  String get signInSubtitle => 'Пришлём код в WhatsApp. Пароль не нужен.';

  @override
  String get signInCodeAutofill => 'Код вставится сам из SMS';

  @override
  String signInResendIn(String time) {
    return 'Ещё раз через $time';
  }

  @override
  String get signInResend => 'Отправить ещё раз';

  @override
  String get signInTerms =>
      'Продолжая, вы принимаете условия и политику данных';

  @override
  String get signInErrorCodeIncomplete => 'Введите все 6 цифр';

  @override
  String get onboardingBack => 'Назад';

  @override
  String onboardingStepOf(int step, int total) {
    return 'Шаг $step из $total';
  }

  @override
  String get onboardingNicheTitle => 'Что вы продаёте?';

  @override
  String get onboardingNicheSubtitle =>
      'От этого зависят поля товара и касса. Поменять можно потом.';

  @override
  String get onboardingNicheSoon => 'Скоро';

  @override
  String get nicheElectronicsHint =>
      'Учёт по IMEI, trade-in, гарантия, рассрочка';

  @override
  String get nicheClothingHint => 'Размеры, цвета, сезонность';

  @override
  String get nicheMarketHint => 'Опт и розница, долги поставщиков';

  @override
  String get nicheGroceryHint => 'Сроки годности, весовой товар';

  @override
  String get onboardingNext => 'Дальше';

  @override
  String get onboardingPlace => 'Где находится';

  @override
  String get onboardingPlaceTsum => 'ЦУМ';

  @override
  String get onboardingPlaceOldBishkek => 'Old Bishkek';

  @override
  String get onboardingPlaceOther => 'Другое';

  @override
  String get onboardingSpot => 'Этаж и бутик';

  @override
  String get onboardingSpotHint => '3 этаж, бутик 314';

  @override
  String get onboardingSpotHelper =>
      'По этому адресу покупатели найдут вас на схеме этажа в Market';

  @override
  String get onboardingInviteLater =>
      'Продавца пригласите в разделе «Люди»: он войдёт по номеру и сразу увидит кассу. Закупочные цены и прибыль ему не видны.';

  @override
  String get onboardingOpenCashier => 'Открыть кассу';

  @override
  String get onboardingReceiveFirst => 'Сначала принять товар';

  @override
  String reportsQty(int count) {
    return '$count шт';
  }

  @override
  String reportsChecks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count чеков',
      few: '$count чека',
      one: '$count чек',
    );
    return '$_temp0';
  }

  @override
  String reportsRefundsDay(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count отмен за день',
      few: '$count отмены за день',
      one: '$count отмена за день',
    );
    return '$_temp0';
  }

  @override
  String reportsRefundsWeek(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count отмен за неделю',
      few: '$count отмены за неделю',
      one: '$count отмена за неделю',
    );
    return '$_temp0';
  }

  @override
  String reportsRefundsMonth(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count отмен за месяц',
      few: '$count отмены за месяц',
      one: '$count отмена за месяц',
    );
    return '$_temp0';
  }

  @override
  String get reportsNoName => 'Без имени';

  @override
  String get reportsUnknownItem => 'Товар без названия';

  @override
  String get receiptEmptyHint =>
      'Наведите на коробку: модель и IMEI встанут в список сами';

  @override
  String get receiptManualEntry => 'Вручную';

  @override
  String receiptDone(int count) {
    return 'Дальше · $count';
  }

  @override
  String get receiptRepeatTitle => 'Уже на складе';

  @override
  String get receiptErrorTitle => 'Не добавлено';

  @override
  String get receiptBackToScanner => 'Сканер';

  @override
  String get receiptReviewTitle => 'Проверьте приход';

  @override
  String receiptReviewLines(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count строк',
      few: '$count строки',
      one: '$count строка',
    );
    return '$_temp0';
  }

  @override
  String receiptReviewNeedsLook(int count) {
    return 'Нужен взгляд · $count';
  }

  @override
  String receiptReviewAllGood(int count) {
    return 'Всё верно · $count';
  }

  @override
  String receiptReviewQtyAt(int count, String price) {
    return '$count шт · по $price';
  }

  @override
  String receiptReviewNoCost(int count) {
    return 'Нет закупочной цены · $count шт';
  }

  @override
  String get receiptReviewTotal => 'Итого по закупке';

  @override
  String receiptAccept(int count) {
    return 'Принять $count шт';
  }

  @override
  String get receiptRepeatBatchTitle => 'Уже в приходе';

  @override
  String get opsBack => 'Назад';

  @override
  String opsImeiTail(String tail) {
    return 'IMEI …$tail';
  }

  @override
  String get opsLess => 'Меньше';

  @override
  String get opsMore => 'Больше';

  @override
  String opsScannedCount(int count) {
    return 'Добавлено · $count';
  }

  @override
  String get opsScanHint => 'Наводите на штрихкоды и IMEI подряд';

  @override
  String opsIncomingCount(int count) {
    return 'Ждут приёмки · $count';
  }

  @override
  String get opsActions => 'Что сделать';

  @override
  String opsFrom(String name) {
    return 'Из точки: $name';
  }

  @override
  String opsSendCount(int count) {
    return 'Отправить $count шт';
  }

  @override
  String opsWriteOffCount(int count) {
    return 'Списать $count шт';
  }

  @override
  String get opsNoTargets => 'Других точек нет. Добавьте точку в «Люди»';

  @override
  String opsItemsSection(int count) {
    return 'Товары · $count';
  }

  @override
  String get opsScanImei => 'Это коробка телефона. Сканируйте IMEI';

  @override
  String get opsCountFilterAll => 'Все';

  @override
  String get opsCountFilterMissing => 'Не найдено';

  @override
  String get opsCountFilterDiff => 'Расхождения';

  @override
  String get opsCountFilterEmpty => 'Здесь пусто: всё найдено';

  @override
  String get opsCountMarked => 'Отмечено';

  @override
  String get opsCountShort => 'Не хватает';

  @override
  String get opsCountExtra => 'Лишнее';

  @override
  String opsCountQtySum(int count, String amount) {
    return '$count шт · $amount';
  }

  @override
  String opsCountOf(int counted, int expected) {
    return '$counted из $expected';
  }

  @override
  String get opsCountConfirmHint =>
      'Остатки выровняются по пересчёту. Суммы — по цене продажи.';

  @override
  String get opsCountKeepGoing => 'Считать дальше';

  @override
  String get marketCity => 'Market · Бишкек';

  @override
  String get marketFind => 'Найти';

  @override
  String get marketMine => 'Мои';

  @override
  String get marketBack => 'Назад';

  @override
  String get marketPopular => 'Чаще всего ищут';

  @override
  String get marketResults => 'Нашли';

  @override
  String get marketSellOwn => 'Продать свой';

  @override
  String marketShopsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count магазинов',
      few: '$count магазина',
      one: '$count магазин',
    );
    return '$_temp0';
  }

  @override
  String marketOrderLine(String title, String price) {
    return '$title · $price';
  }

  @override
  String get marketCode => 'код';

  @override
  String get marketSortCheaper => 'Дешевле';

  @override
  String get marketSortInStock => 'Больше в наличии';

  @override
  String get marketBest => 'Лучшая';

  @override
  String marketAboutShop(String name) {
    return 'О магазине $name';
  }

  @override
  String get marketLiveHint => 'Наличие обновляется с кассы магазина.';

  @override
  String marketShopNow(int count) {
    return 'Что есть сейчас · $count шт';
  }

  @override
  String get orderPayTitle => 'Оплата при получении';

  @override
  String get marketMineEmptyHint => 'Здесь появятся брони, гарантии и покупки';

  @override
  String get marketWarranties => 'Гарантии';

  @override
  String marketWarrantyItem(String name, String tail) {
    return '$name · IMEI …$tail';
  }

  @override
  String marketWarrantyTill(String date, String shop) {
    return 'до $date · $shop';
  }

  @override
  String get marketHistory => 'Покупки';

  @override
  String get chatTitle => 'Сообщения';

  @override
  String get chatBack => 'Назад';

  @override
  String get chatNew => 'Новый чат';

  @override
  String get chatEmpty => 'Пока нет переписки';

  @override
  String get chatEmptyHint =>
      'Напишите коллеге или дождитесь покупателя из Market';

  @override
  String get chatEmptyBuyerHint =>
      'Напишите магазину с его страницы или найдите человека по номеру телефона';

  @override
  String get chatClientsNote =>
      'Клиенты пишут вам из Ordo Market. Их номер виден только после покупки.';

  @override
  String get chatBuyer => 'Покупатель';

  @override
  String get chatGroup => 'Группа';

  @override
  String get chatNoName => 'Без имени';

  @override
  String get chatShopReplies => 'Магазин ответит здесь';

  @override
  String get chatFromMarket => 'Пишет из Market';

  @override
  String chatMembers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count участников',
      few: '$count участника',
      one: '$count участник',
    );
    return '$_temp0';
  }

  @override
  String get chatColleague => 'Коллега';

  @override
  String get chatYesterday => 'вчера';

  @override
  String chatYou(String text) {
    return 'Вы: $text';
  }

  @override
  String get chatMarketBadge => 'Market';

  @override
  String get chatErrorOffline =>
      'Нет связи. Попробуйте, когда появится интернет';

  @override
  String get chatErrorNotAllowed => 'Нет доступа к этому чату';

  @override
  String get chatErrorOther => 'Не получилось. Попробуйте ещё раз';

  @override
  String get chatNoMessages => 'Напишите первое сообщение';

  @override
  String get chatMessageHint => 'Сообщение';

  @override
  String get chatSend => 'Отправить';

  @override
  String get chatGroupName => 'Название группы';

  @override
  String get chatGroupNameHint => 'Например, Смена ЦУМ';

  @override
  String get chatMyTeam => 'Моя команда';

  @override
  String get chatNoContacts => 'В команде пока никого';

  @override
  String get chatNoContactsHint =>
      'Наберите номер телефона вверху, чтобы написать человеку';

  @override
  String get chatNoClientsInGroups =>
      'Клиентов в группы добавить нельзя — они пишут вам лично из Ordo Market.';

  @override
  String chatCreateGroup(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count человек',
      few: '$count человека',
      one: '$count человек',
    );
    return 'Создать группу · $_temp0';
  }

  @override
  String get chatRoleOwner => 'владелец';

  @override
  String get chatRoleAdmin => 'администратор';

  @override
  String get chatRoleSeller => 'продавец';

  @override
  String get marketWrite => 'Написать';

  @override
  String get marketChatsHint => 'Переписка с магазинами';

  @override
  String get marketMore => 'Ещё';

  @override
  String get chatFloor => 'Этаж';

  @override
  String get chatFloorName => 'Название группы этажа';

  @override
  String get chatFloorNameHint => 'Например, 3 этаж ЦУМ';

  @override
  String get chatFloorHelp =>
      'Продавцы разных магазинов на этаже. Соседи входят по коду — вы делитесь им сами.';

  @override
  String get chatFloorCreate => 'Создать группу этажа';

  @override
  String get chatFloorJoin => 'Войти по коду';

  @override
  String get chatFloorCodeHint => 'Код группы';

  @override
  String chatFloorCode(String code) {
    return 'Код для входа: $code';
  }

  @override
  String get chatFloorCodeCopied => 'Код скопирован';

  @override
  String get chatFloorUnknownCode => 'Такого кода нет. Проверьте у соседа';

  @override
  String get chatFloorPinned => 'Закреплено';

  @override
  String get chatFloorRule =>
      'Обмен между своими — только карточкой товара, долг считается сам';

  @override
  String get chatOfferAdd => 'Товар для своих';

  @override
  String get chatOfferPick => 'Выбрать товар';

  @override
  String get chatOfferQty => 'Сколько штук';

  @override
  String get chatOfferPrice => 'Цена для своих, сом';

  @override
  String get chatOfferPost => 'Выложить в группу';

  @override
  String chatOfferPlace(int qty, String place) {
    return '$qty шт · $place';
  }

  @override
  String get chatOfferForOwn => 'для своих';

  @override
  String chatOfferFrom(String shop) {
    return '$shop · со склада';
  }

  @override
  String get chatOfferTake => 'Забрать';

  @override
  String get chatOfferSoldOut => 'Разобрали';

  @override
  String get chatOfferYours => 'Ваш товар';

  @override
  String chatTakeTitle(String shop) {
    return 'Забрать у $shop';
  }

  @override
  String chatTakeConfirm(int count, String amount) {
    return 'Забрать $count шт · $amount';
  }

  @override
  String chatTakeNote(String shop) {
    return 'Товар придёт к вам приходом по этой цене, а долг $shop запишется сам.';
  }

  @override
  String chatDealTaken(String name, int qty) {
    return '$name забрал $qty шт';
  }

  @override
  String get chatDealSomeone => 'Сосед';

  @override
  String chatDealDone(int qty, String shop) {
    return 'Перемещение оформлено: $qty шт → $shop.';
  }

  @override
  String chatDealOwes(String buyer, String seller, String amount) {
    return '$buyer должен $seller $amount';
  }

  @override
  String chatDealPaid(String buyer, String seller) {
    return '$buyer рассчитался с $seller';
  }

  @override
  String get chatErrorNotInStock =>
      'Столько уже нет: карточку разобрали или товар продан';

  @override
  String get chatErrorOwnShop => 'Это товар вашего магазина';

  @override
  String get chatErrorInvalid => 'Проверьте количество и цену';

  @override
  String get moneyOweShops => 'Мы должны магазинам';

  @override
  String moneyOweShopLine(String title, int qty) {
    return '$title · $qty шт';
  }

  @override
  String get shopMarketHowSeen => 'Как видят';

  @override
  String shopMarketItems(int items, int orders) {
    String _temp0 = intl.Intl.pluralLogic(
      items,
      locale: localeName,
      other: '$items товаров',
      few: '$items товара',
      one: '$items товар',
    );
    return '$_temp0 · броней за сутки: $orders';
  }

  @override
  String get shopMarketOrdersRow => 'Брони покупателей';

  @override
  String shopMarketRequests(int count) {
    return 'Запросы Торга · $count';
  }

  @override
  String shopMarketCeiling(String model, String amount) {
    return '$model · потолок $amount';
  }

  @override
  String shopMarketAgentOffers(String amount) {
    return 'агент предлагает $amount';
  }

  @override
  String shopMarketTimeLeft(String time) {
    return 'осталось $time';
  }

  @override
  String shopMarketGive(String amount) {
    return 'Отдать за $amount';
  }

  @override
  String get shopMarketOwnPrice => 'Своя цена';

  @override
  String shopMarketSoldFor(String amount) {
    return 'продано за $amount';
  }

  @override
  String get shopMarketWonBadge => 'Выиграли';

  @override
  String get shopMarketRules => 'Правила агента';

  @override
  String get shopMarketMinMargin => 'Минимальная маржа';

  @override
  String get shopMarketMaxDiscount => 'Скидка не больше';

  @override
  String get shopMarketGifts => 'Подарки';

  @override
  String get shopMarketAskFrom => 'Спрашивать меня от';

  @override
  String get shopMarketNone => 'нет';

  @override
  String get shopMarketNever => 'никогда';

  @override
  String shopMarketPct(int pct) {
    return '$pct%';
  }

  @override
  String get shopMarketMarginHint =>
      'Агент не опустится ниже закупки плюс этот процент. Закупку видит только сервер.';

  @override
  String get shopMarketDiscountHint =>
      'Сколько сом можно уступить от ценника. Ниже минимальной цены — никогда.';

  @override
  String get shopMarketGiftsHint => 'чехол, стекло';

  @override
  String get shopMarketAskHint =>
      'С этой цены агент не отвечает сам, а ждёт вашего «Отдать за». Пусто — отвечает всегда.';

  @override
  String get shopMarketSave => 'Сохранить';

  @override
  String get shopMarketTry => 'Проверить агента на пробном торге';

  @override
  String get shopMarketTryHint => 'Модель, например iPhone 15 Pro 256';

  @override
  String get shopMarketTryRun => 'Проверить';

  @override
  String get shopMarketTryNone =>
      'Такого товара нет в наличии — агент промолчит';

  @override
  String shopMarketTryResult(String amount) {
    return 'Агент ответит $amount';
  }

  @override
  String shopMarketTryFrom(String product, String sale) {
    return '$product · ценник $sale';
  }

  @override
  String get shopMarketTryAsk => 'Это выше порога: агент спросит вас';

  @override
  String get aiTitle => 'Помощник';

  @override
  String get aiShort => 'ИИ';

  @override
  String get aiIntroTitle => 'Скажите, что сделать.\nЯ сделаю';

  @override
  String get aiIntroText =>
      'Найду товар, положу в чек, посчитаю выручку и подготовлю сообщение должнику';

  @override
  String get aiIntroNote =>
      'Работаю без интернета. Деньги и сообщения подтверждаете только вы';

  @override
  String get aiStart => 'Начать';

  @override
  String get aiHomeText => 'Что сделать?';

  @override
  String get aiHint => 'Поручите что угодно';

  @override
  String get aiSend => 'Отправить поручение';

  @override
  String get aiAskSell => 'Оформить продажу';

  @override
  String get aiAskReceipt => 'Принять партию по фото';

  @override
  String get aiAskDebts => 'Кто просрочил долг?';

  @override
  String get aiAskWeek => 'Как прошла неделя?';

  @override
  String get aiSellPrefix => 'Оформи продажу ';

  @override
  String get aiWorking => 'Ищу на складе и в кассе';

  @override
  String get aiFoundSell => 'Что положить в чек?';

  @override
  String get aiFound => 'Вот что есть';

  @override
  String get aiOpenReceipt => 'Приход по фото';

  @override
  String get aiOpenReceiptText =>
      'Наведите камеру на коробку: модель и IMEI впишу сам';

  @override
  String get aiOpenCamera => 'Открыть камеру';

  @override
  String get aiNoDebts => 'Долгов нет';

  @override
  String get aiRemind => 'Написать';

  @override
  String get aiUnknown => 'Пока так не умею';

  @override
  String get aiUnknownText =>
      'Умею найти товар, положить его в чек, посчитать выручку, показать долги и принять партию';

  @override
  String get aiNotReady => 'Данные магазина ещё загружаются';

  @override
  String get aiAgain => 'Другое поручение';

  @override
  String get aiDetails => 'Посмотреть подробно';

  @override
  String get aiNoLeft => 'нет в наличии';

  @override
  String get analyticsTitle => 'Аналитика';

  @override
  String get analyticsEmpty => 'Продаж за этот период ещё нет';

  @override
  String get analyticsOther => 'Остальное';

  @override
  String get analyticsReport => 'Подробный отчёт';

  @override
  String get homeProfile => 'Люди и настройки';

  @override
  String get marketPhotoOpen => 'Открыть фото';

  @override
  String get marketPhotoClose => 'Закрыть фото';

  @override
  String aiPeriod(String days) {
    String _temp0 = intl.Intl.selectLogic(days, {
      '1': 'сегодня',
      '7': 'неделю',
      'other': 'месяц',
    });
    return '$_temp0';
  }

  @override
  String aiRevenue(String period, String amount) {
    return 'За $period продали на $amount';
  }

  @override
  String aiNotFound(String query) {
    return 'Не нашёл «$query» в этой точке';
  }

  @override
  String aiImei(String tail) {
    return 'IMEI …$tail';
  }

  @override
  String aiDebtsTitle(String amount) {
    return 'Должны $amount';
  }

  @override
  String analyticsTip(String qty, String price) {
    return 'Продано $qty шт, в среднем по $price';
  }

  @override
  String marketPhotoOf(String index, String count) {
    return '$index из $count';
  }

  @override
  String get auditFine => 'Штраф';

  @override
  String get finesTitle => 'Штрафы';

  @override
  String get finesMine => 'Мои штрафы';

  @override
  String get finesMonth => 'За этот месяц';

  @override
  String get finesNone => 'Штрафов нет';

  @override
  String get finesAdd => 'Назначить штраф';

  @override
  String get finesWho => 'Кого';

  @override
  String get finesReason => 'За что';

  @override
  String get finesAmount => 'Сумма, сом';

  @override
  String get finesNote => 'Комментарий для продавца';

  @override
  String get finesNoSellers => 'В команде пока нет продавцов';

  @override
  String get finesKeep =>
      'Запись для учёта. Из кассы и зарплаты ничего не списывается';

  @override
  String get finesSaved => 'Штраф назначен, тревога закрыта';

  @override
  String get finesSavedPlain => 'Штраф назначен';

  @override
  String get finesFailed => 'Не получилось сохранить штраф';

  @override
  String get finesCancel => 'Отменить';

  @override
  String get finesCancelAsk => 'Отменить штраф?';

  @override
  String get finesCancelText =>
      'Запись останется в истории с пометкой «Отменён»';

  @override
  String get finesCancelled => 'Отменён';

  @override
  String get finesShort => 'Оштрафовать';

  @override
  String get finesKeepFine => 'Оставить';

  @override
  String get fineCash => 'Недостача в кассе';

  @override
  String get fineBelowMin => 'Продал ниже минимума';

  @override
  String get fineCancelledSale => 'Отмена чека';

  @override
  String get fineShortage => 'Недостача товара';

  @override
  String get fineLate => 'Опоздание';

  @override
  String get fineOther => 'Другое';

  @override
  String get aiNoFines => 'Штрафов за месяц нет';

  @override
  String aiFinesTitle(String amount) {
    return 'Штрафы за месяц: $amount';
  }

  @override
  String get goodsOperations => 'Операции';

  @override
  String get goodsInvoice => 'Накладная';

  @override
  String get navChats => 'Чаты';

  @override
  String get goodsAnalytics => 'Аналитика';

  @override
  String get goodsSearchHint => 'Модель, IMEI или штрихкод';

  @override
  String goodsRunsOut(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Закончится через $days дня',
      many: 'Закончится через $days дней',
      few: 'Закончится через $days дня',
      one: 'Закончится через $days день',
    );
    return '$_temp0';
  }

  @override
  String get goodsRunsOutToday => 'Закончится сегодня';

  @override
  String goodsPace(int sold, int left) {
    return 'За 30 дней продано $sold · осталось $left';
  }

  @override
  String goodsOrder(int count) {
    return 'Заказать $count';
  }

  @override
  String goodsOrderText(String name, int count) {
    return 'Здравствуйте! Нужен товар: $name, $count шт. Есть в наличии и по какой цене?';
  }

  @override
  String goodsStaleTitle(int days) {
    return 'Залежалось $days+ дней';
  }

  @override
  String goodsStaleCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count товара',
      many: '$count товаров',
      few: '$count товара',
      one: '$count товар',
    );
    return '$_temp0';
  }

  @override
  String get goodsStaleHint => 'Уценить или выставить в Маркете';

  @override
  String get goodsStaleOpen => 'Разобрать';

  @override
  String get goodsListTitle => 'Товары';

  @override
  String goodsListValue(String amount) {
    return 'Товары · $amount';
  }

  @override
  String get goodsPieces => 'шт';

  @override
  String cashierInCart(int count) {
    return 'В чеке · $count';
  }

  @override
  String get cashierTotal => 'Итого';

  @override
  String cashierTotalDiscount(String amount) {
    return 'Итого · скидка $amount';
  }

  @override
  String cashierAccept(String amount) {
    return 'Принять $amount';
  }

  @override
  String get cashierTakeTradeIn => 'Принять старый в trade-in';

  @override
  String get cashierSplit => 'Две оплаты';

  @override
  String get cashierHoldShort => 'Отложить';

  @override
  String get scanSale => 'Продажа';

  @override
  String get scanReceipt => 'Приход';

  @override
  String get unitCopy => 'Копировать';

  @override
  String get unitCopied => 'IMEI скопирован';

  @override
  String get unitImeiValid => 'IMEI верный';

  @override
  String get unitNeverSold => 'Не продавался';

  @override
  String get unitPriceTag => 'Ценник';

  @override
  String unitSellFor(String price) {
    return 'Продать · $price';
  }

  @override
  String get priceTagTitle => 'Ценник';

  @override
  String get priceTagShare => 'Напечатать или отправить';

  @override
  String get priceTagHint =>
      'Картинка уйдёт в приложение принтера, WhatsApp или галерею';

  @override
  String get reportsCustom => 'Свой';

  @override
  String reportsBetter(String period, int percent) {
    return '$period: на $percent% лучше прошлого периода';
  }

  @override
  String reportsWorse(String period, int percent) {
    return '$period: на $percent% слабее прошлого периода';
  }

  @override
  String reportsSame(String period) {
    return '$period: на уровне прошлого периода';
  }

  @override
  String get reportsPeriodDay => 'День';

  @override
  String get reportsPeriodWeek => 'Семь дней';

  @override
  String get reportsPeriodMonth => 'Месяц';

  @override
  String get reportsPeriodCustom => 'Период';

  @override
  String get reportsNoBefore => 'Сравнить пока не с чем: прошлый период пуст';

  @override
  String reportsBestDay(String day) {
    return 'Лучший день: $day';
  }

  @override
  String get reportsThis => 'этот период';

  @override
  String get reportsPast => 'прошлый';

  @override
  String get reportsTabProducts => 'Товары';

  @override
  String get reportsTabSellers => 'Продавцы';

  @override
  String get reportsTabPayments => 'Оплата';

  @override
  String get reportsEmpty => 'Продаж за период нет';

  @override
  String get reportsExportTitle => 'Выгрузить период';

  @override
  String get reportsExportHint =>
      'Чеки, товары, IMEI и продавцы. Закупки в файле нет';

  @override
  String get reportsExcel => 'Excel';

  @override
  String get reportsShare => 'Отправить итоги';

  @override
  String reportsShareText(String period, String revenue, int checks) {
    return 'Итоги: $period\nВыручка: $revenue\nЧеков: $checks';
  }

  @override
  String reportsShareProfit(String profit) {
    return 'Прибыль: $profit';
  }

  @override
  String reportsShareTop(String name, int qty) {
    return 'Лучший товар: $name, $qty шт';
  }

  @override
  String get aiAskHold => 'Отложить товар клиенту';

  @override
  String get aiHoldPrefix => 'Отложи ';

  @override
  String aiStepFound(int count, String place) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Нашёл $count вариантов',
      few: 'Нашёл $count варианта',
      one: 'Нашёл $count вариант',
    );
    return '$_temp0 · $place';
  }

  @override
  String get aiStepHeld => 'Отложил чек на этом телефоне';

  @override
  String get aiStepMessage => 'Подготовил сообщение';

  @override
  String get aiStepCounted => 'Посчитал продажи';

  @override
  String get aiStepStock => 'Проверил запасы';

  @override
  String get aiHoldPick => 'Что отложить?';

  @override
  String aiHeld(String item) {
    return 'Отложил: $item';
  }

  @override
  String aiHeldFor(String item, String name) {
    return 'Отложил $item. Клиент: $name';
  }

  @override
  String aiHoldText(String item, String place, String price) {
    return 'Здравствуйте! Отложили для вас $item. Цена $price. Ждём вас: $place';
  }

  @override
  String aiHoldTextNamed(String item, String name, String place, String price) {
    return 'Здравствуйте, $name! Отложили для вас $item. Цена $price. Ждём вас: $place';
  }

  @override
  String get aiHoldHint =>
      'Чек лежит в кассе, в отложенных. Сообщение отправляете вы';

  @override
  String get aiSendWhatsApp => 'Отправить в WhatsApp';

  @override
  String get aiSendTelegram => 'Отправить в Telegram';

  @override
  String get aiOpenHeld => 'Открыть кассу';

  @override
  String aiReviewLead(String name, int percent) {
    return '$name — $percent% выручки';
  }

  @override
  String aiReviewOrder(int days, String name, int qty) {
    return 'Закажите $qty шт «$name»: остатка хватит дней на $days';
  }

  @override
  String get aiReviewOrderSend => 'Отправить заказ';

  @override
  String get aiReviewNumbers => 'Откуда цифры';

  @override
  String get aiReviewText => 'Готовый текст клиентам';

  @override
  String aiReviewClient(String name, String price) {
    return 'Здравствуйте! $name в наличии, цена от $price. Отложить для вас?';
  }

  @override
  String get aiPilotOpen => 'Открываю продажу';

  @override
  String aiPilotSearch(String name) {
    return 'Ищу $name';
  }

  @override
  String aiPilotAdd(String name) {
    return 'Кладу в чек: $name';
  }

  @override
  String get aiPilotPay => 'Ставлю наличные';

  @override
  String get aiPilotCheck => 'Проверьте и примите';

  @override
  String get aiPilotTouch => 'Коснитесь экрана, чтобы прервать';

  @override
  String get aiPilotMoney => 'Деньги принимаете только вы';

  @override
  String get aiPilotStop => 'Стоп';

  @override
  String get aiPhoto => 'Фото коробки';

  @override
  String get photoReceiptTitle => 'Приход по фото';

  @override
  String photoReceiptFilled(int count, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Заполнил $count полей из $total',
      few: 'Заполнил $count поля из $total',
      one: 'Заполнил $count поле из $total',
    );
    return '$_temp0';
  }

  @override
  String get photoReceiptCheck => 'Проверьте и впишите закупку: её на фото нет';

  @override
  String get photoReceiptCheckSeller => 'Проверьте перед приёмкой';

  @override
  String get photoReceiptEmpty =>
      'Снимите наклейку на коробке: модель, память и IMEI прочитаю сам';

  @override
  String get photoReceiptTake => 'Снять';

  @override
  String get photoReceiptGallery => 'Из галереи';

  @override
  String get photoReceiptRetake => 'Переснять';

  @override
  String get photoReceiptMore => 'Ещё фото';

  @override
  String get photoReceiptPost => 'Принять на склад';

  @override
  String photoReceiptPostCount(int count) {
    return 'Принять на склад · $count';
  }

  @override
  String get photoReceiptModel => 'Модель';

  @override
  String get photoReceiptVariant => 'Память и цвет';

  @override
  String get photoReceiptPrice => 'Цена продажи';

  @override
  String get photoReceiptPick => 'Выбрать';

  @override
  String get photoReceiptImeiOk =>
      'IMEI верный, на складе такого ещё нет. Цену взял из каталога.';

  @override
  String get photoReceiptImeiBusy => 'Этот IMEI уже на складе';

  @override
  String get photoReceiptImeiTwice => 'Этот IMEI уже есть в этом приходе';

  @override
  String get photoReceiptNoImei =>
      'IMEI не прочитался. Переснимите ближе и без бликов';

  @override
  String get chatSearch => 'Имя, ник или сообщение';

  @override
  String get chatTabAll => 'Все';

  @override
  String get chatTabDirect => 'Личные';

  @override
  String get chatTabGroups => 'Группы';

  @override
  String get chatTabClients => 'Покупатели';

  @override
  String get chatTorg => 'Торг';

  @override
  String get chatTorgHint => 'Запросы покупателей: ответьте ценой';

  @override
  String get chatNothingFound => 'Ничего не нашлось';

  @override
  String get chatToday => 'Сегодня';

  @override
  String get chatAttach => 'Прикрепить';

  @override
  String get chatAttachProduct => 'Товар';

  @override
  String get chatAttachPlace => 'Где мы';

  @override
  String get chatAttachContact => 'Контакт';

  @override
  String get chatAttachOffer => 'Для своих';

  @override
  String chatAttachProductText(String title, String price) {
    return '$title\nЦена: $price';
  }

  @override
  String chatAttachPlaceText(String place) {
    return 'Мы здесь: $place';
  }

  @override
  String chatAttachContactText(String name, String phone) {
    return '$name, $phone';
  }

  @override
  String get chatNoPhone => 'У клиента нет номера';

  @override
  String chatOrderBanner(String code) {
    return 'Бронь $code';
  }

  @override
  String get chatOrderCollected => 'Собрали';

  @override
  String get chatOrderReady => 'Собрана';

  @override
  String get newChatGroupHint => 'Смена, точка или свои люди';

  @override
  String get newChatFloorHint => 'Соседи-магазины, сделки «для своих»';

  @override
  String get newChatSearch => 'Имя, @ник или номер';

  @override
  String get newChatGroup => 'Новая группа';

  @override
  String get marketHomeTitle => 'Маркет';

  @override
  String marketOpenShops(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Бишкек · $count магазинов с живым наличием',
      few: 'Бишкек · $count магазина с живым наличием',
      one: 'Бишкек · $count магазин с живым наличием',
    );
    return '$_temp0';
  }

  @override
  String get marketBestPrice => 'Лучшая цена';

  @override
  String marketHeroShops(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'в $count магазинах',
      few: 'в $count магазинах',
      one: 'в $count магазине',
    );
    return '$_temp0';
  }

  @override
  String get marketTorgTile => 'Назовите свою цену';

  @override
  String get marketSellTile => 'Оценка за минуту';

  @override
  String get marketPickToday => 'Забрать сегодня';

  @override
  String marketFromPrice(String price) {
    return 'от $price';
  }

  @override
  String get marketWhere => 'Где забрать';

  @override
  String get marketContact => 'Связаться';

  @override
  String get marketContactAsk => 'Спросить в чате Ordo';

  @override
  String get marketContactNote => 'В чате Ordo ваш номер скрыт';

  @override
  String marketContactText(String item, String price) {
    return 'Здравствуйте! $item за $price ещё есть?';
  }

  @override
  String get marketTorgShort => 'Торг';

  @override
  String marketBookShort(String price) {
    return 'Забронировать · $price';
  }

  @override
  String marketCheaperThan(String amount) {
    return 'На $amount дешевле самой дорогой';
  }

  @override
  String get torgBestNow => 'Лучшая цена прямо сейчас';

  @override
  String torgUnderBudget(String amount) {
    return '−$amount от вашего потолка';
  }

  @override
  String torgOverBudget(String amount) {
    return '+$amount к вашему потолку';
  }

  @override
  String get accountTitle => 'Аккаунт';

  @override
  String get accountDone => 'Готово';

  @override
  String get accountWhere => 'Где работаем';

  @override
  String get accountShopNow => 'Магазин · сейчас';

  @override
  String get accountMarket => 'Маркет';

  @override
  String get accountMarketTitle => 'Купить как покупатель';

  @override
  String get accountMarketHint => 'Цены всех магазинов';

  @override
  String get accountSwitch => 'Переключить точку';

  @override
  String get accountManage => 'Управление';

  @override
  String get accountPeople => 'Люди и смены';

  @override
  String get accountShowcase => 'Витрина и агент Торга';

  @override
  String get accountSettings => 'Настройки';

  @override
  String get chatYouShort => 'Вы';

  @override
  String get chatPending => 'Ждёт связи';

  @override
  String get chatSent => 'Отправлено';

  @override
  String get chatRead => 'Прочитано';

  @override
  String get chatReply => 'Ответить';

  @override
  String get chatReplyCancel => 'Не отвечать';

  @override
  String get chatCopy => 'Скопировать';

  @override
  String chatAttachPicked(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Выбрано $count фото',
      one: 'Выбрано $count фото',
    );
    return '$_temp0';
  }

  @override
  String get chatAttachCamera => 'Камера';

  @override
  String get chatAttachGallery => 'Галерея';

  @override
  String chatAttachRemove(int number) {
    return 'Убрать фото $number';
  }

  @override
  String get chatAttachCaption => 'Подпись к фото';

  @override
  String chatAttachSend(int count) {
    return 'Отправить $count';
  }

  @override
  String get chatAttachOrder => 'Бронь';

  @override
  String get chatNoOrders => 'Открытых броней нет';

  @override
  String chatWhatsApp(String name) {
    return 'Написать в WhatsApp: $name';
  }

  @override
  String chatCall(String name) {
    return 'Позвонить: $name';
  }

  @override
  String get chatTabIncognito => 'Инкогнито';

  @override
  String get chatIncognito => 'Инкогнито-чат';

  @override
  String get chatIncognitoHint => 'Сообщения исчезают по таймеру';

  @override
  String chatIncognitoLine(String time) {
    return 'инкогнито · исчезают через $time';
  }

  @override
  String get chatIncognitoRules =>
      'Сообщения исчезают по таймеру\nНельзя переслать и скопировать\nНе попадает в журнал и отчёты';

  @override
  String get chatIncognitoTimer => 'Через сколько исчезают сообщения';

  @override
  String chatIncognitoPreview(String time) {
    return 'Инкогнито · исчезают через $time';
  }

  @override
  String chatTtlHours(int count) {
    return '$count ч';
  }

  @override
  String chatTtlDays(int count) {
    return '$count дн';
  }

  @override
  String get chatPhoto => 'Фото';

  @override
  String get chatBroadcast => 'Рассылка покупателям';

  @override
  String get chatBroadcastHint =>
      'Новинки и скидки тем, кто писал или брал у вас';

  @override
  String get chatBroadcastText => 'Что написать';

  @override
  String get chatBroadcastExample =>
      'Например: привезли iPhone 16, в эту неделю чехол в подарок';

  @override
  String get chatBroadcastNote =>
      'Сообщение придёт каждому в личный чат с магазином. Не чаще одного раза в сутки';

  @override
  String chatBroadcastSend(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Отправить $count покупателям',
      one: 'Отправить $count покупателю',
    );
    return '$_temp0';
  }

  @override
  String get chatBroadcastNobody =>
      'Пока некому: покупатели появятся, когда напишут или заберут бронь';

  @override
  String chatBroadcastDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Отправлено $count покупателям',
      one: 'Отправлено $count покупателю',
    );
    return '$_temp0';
  }

  @override
  String get chatBroadcastTooOften =>
      'Рассылка уже была сегодня. Следующая — через сутки';

  @override
  String get chatInvite => 'Пригласить продавца';

  @override
  String get chatInviteHint => 'Код или QR, сразу в команду';

  @override
  String get chatCancel => 'Отмена';

  @override
  String marketPriceDrop(String amount) {
    return '−$amount за месяц';
  }

  @override
  String get marketPhotoMore => 'Увеличить';

  @override
  String get marketPhotoLess => 'Уменьшить';

  @override
  String marketReplies(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: 'Отвечает за $minutes минут',
      few: 'Отвечает за $minutes минуты',
      one: 'Отвечает за $minutes минуту',
    );
    return '$_temp0';
  }

  @override
  String get marketAsked => 'Вопрос отправлен';

  @override
  String marketAskedHint(String shop) {
    return '$shop видит товар и цену. Ответ придёт в чаты';
  }

  @override
  String get marketOpenChat => 'Открыть чат';

  @override
  String get marketWhatsApp => 'WhatsApp';

  @override
  String get marketTelegram => 'Telegram';

  @override
  String get marketCall => 'Позвонить';

  @override
  String get marketPhoneNote =>
      'В чате Ordo номер скрыт. В WhatsApp, Telegram и по звонку магазин его увидит';

  @override
  String get mallTitle => 'Карта магазинов';

  @override
  String get mallMap => 'Карта';

  @override
  String get mallOpen => 'Открыть карту магазинов';

  @override
  String get mallSearch => 'Магазин или номер бутика';

  @override
  String get mallSchemeNote => 'Схема по номерам бутиков, не точный план';

  @override
  String mallFloor(int floor) {
    return '$floor этаж';
  }

  @override
  String mallUnit(int unit) {
    return 'бутик $unit';
  }

  @override
  String mallFrom(String product, String price) {
    return '$product от $price';
  }

  @override
  String get mallEmpty => 'Магазинов с адресом пока нет';

  @override
  String mallFloorEmpty(String floor) {
    return '$floor: магазинов Ordo пока нет';
  }

  @override
  String get mallRoute => 'Путь до здания';

  @override
  String mallWrite(String shop) {
    return 'Написать: $shop';
  }

  @override
  String get shopMarketPhone => 'Телефон для покупателей';

  @override
  String get shopMarketPhoneHint => 'Не указан: пишут только в чат Ordo';

  @override
  String get shopMarketPhoneOff => 'Включите витрину, чтобы указать номер';

  @override
  String get shopMarketPhoneNote =>
      'Номер увидят все покупатели на ваших товарах: WhatsApp, Telegram и звонок. Чтобы убрать, сотрите его';

  @override
  String get shopMarketPhoneSave => 'Сохранить номер';

  @override
  String get marketTabHome => 'Главная';

  @override
  String get marketTabCatalog => 'Каталог';

  @override
  String get marketTabOrders => 'Брони';

  @override
  String marketEventQty(int count) {
    return '+$count шт';
  }

  @override
  String get torgLive => 'ТОРГ LIVE';

  @override
  String get torgPick => 'Запрос открыт 48 часов';

  @override
  String get torgWaitMore => 'Ждём ещё предложения · запрос открыт 48 часов';

  @override
  String accountSwitchTo(String name) {
    return 'Переключить точку: $name';
  }

  @override
  String get accountOn => 'вкл';

  @override
  String get accountOff => 'выкл';

  @override
  String get cashierTotalMore => 'Итого · скидка, клиент';

  @override
  String get marketPriceDropped => 'Цена упала';

  @override
  String get chatEdit => 'Изм.';

  @override
  String get chatEditDone => 'Готово';

  @override
  String get chatEditRead => 'Прочитано';

  @override
  String get chatEditHide => 'Убрать из списка';

  @override
  String get chatEditHint => 'Чат вернётся, когда в нём напишут';

  @override
  String get chatOnline => 'в сети';

  @override
  String chatSeenMinutes(int minutes) {
    return 'в сети $minutes мин назад';
  }

  @override
  String chatSeenHours(int hours) {
    return 'в сети $hours ч назад';
  }

  @override
  String get chatSeenYesterday => 'в сети вчера';

  @override
  String chatSeenDate(String date) {
    return 'в сети $date';
  }

  @override
  String chatOnlineMarket(String status) {
    return '$status, из Маркета';
  }

  @override
  String get chatVoiceRecord => 'Записать голосовое';

  @override
  String get chatVoiceSend => 'Отправить голосовое';

  @override
  String get chatVoiceCancel => 'Удалить запись';

  @override
  String get chatVoicePlay => 'Слушать голосовое';

  @override
  String get chatVoicePause => 'Пауза';

  @override
  String get chatVoiceFailed =>
      'Не удалось записать. Разрешите доступ к микрофону в настройках телефона';

  @override
  String get chatCircleRecord => 'Видео-кружок';

  @override
  String get chatCircleStart => 'Снимать';

  @override
  String get chatCircleStop => 'Готово, отправить';

  @override
  String get chatCircleFlip => 'Другая камера';

  @override
  String get chatCirclePlay => 'Смотреть видео';

  @override
  String get chatCircleFailed =>
      'Камера недоступна. Разрешите доступ в настройках телефона';

  @override
  String get chatMediaOffline =>
      'Файл ещё не пришёл. Откроется, когда будет связь';

  @override
  String get chatAttachFile => 'Файл';

  @override
  String get chatAttachInvoice => 'Счёт';

  @override
  String get chatAttachPassport => 'Паспорт';

  @override
  String get chatFileTooBig => 'Файл больше 20 МБ, такой не отправить';

  @override
  String chatFileSize(String size) {
    return '$size МБ';
  }

  @override
  String chatFileSizeKb(int size) {
    return '$size КБ';
  }

  @override
  String get chatInvoiceTitle => 'За что';

  @override
  String get chatInvoiceTitleHint => 'Например: iPhone 13, чехол';

  @override
  String get chatInvoiceAmount => 'Сумма, сом';

  @override
  String get chatInvoiceSend => 'Отправить счёт';

  @override
  String get chatInvoiceLabel => 'Счёт';

  @override
  String get chatPassportLabel => 'Паспорт телефона';

  @override
  String get chatPassportAttach => 'Приложить к сообщению';

  @override
  String chatTorgWaiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count покупателя ждут цену',
      many: '$count покупателей ждут цену',
      few: '$count покупателя ждут цену',
      one: '$count покупатель ждёт цену',
    );
    return '$_temp0';
  }

  @override
  String chatTorgUpTo(String text, String price) {
    return '$text до $price';
  }

  @override
  String get unitAddPhoto => 'Фото';

  @override
  String unitPhotoCount(int count) {
    return 'Фото · $count';
  }

  @override
  String get unitPhotoBox => 'IMEI считан с коробки';

  @override
  String get unitPhotoSaved => 'Фото добавлено';

  @override
  String get unitPhotoBoxSaved => 'Фото добавлено: IMEI на коробке совпал';

  @override
  String unitPhotoLabel(int index, int count) {
    return 'Фото $index из $count';
  }

  @override
  String unitEventReceivedFrom(String supplier) {
    return 'Приход от «$supplier»';
  }

  @override
  String unitEventInvoice(String number) {
    return 'накладная $number';
  }

  @override
  String get unitEventBoxPhoto => 'фото коробки';

  @override
  String unitEventMoved(String route) {
    return 'Перемещён: $route';
  }

  @override
  String get unitEventBooked => 'Забронирован в Маркете';

  @override
  String get unitEventBookedModel => 'Ждут такую модель из Маркета';

  @override
  String unitEventBookingCode(String code) {
    return 'бронь $code';
  }

  @override
  String get unitLife => 'Жизнь телефона';

  @override
  String get receiptSupplier => 'Поставщик';

  @override
  String get receiptSupplierHint => 'Например: Мобайл Опт';

  @override
  String get receiptInvoice => 'Накладная №';

  @override
  String receiptPickModelMore(int count) {
    return 'Ещё $count IMEI с фото: добавятся к этой модели';
  }

  @override
  String receiptImported(int added, int skipped) {
    return 'Добавлено с фото: $added. Уже были: $skipped';
  }

  @override
  String goodsPacePerDay(int perDay, int left) {
    return 'Продаёте $perDay в день · осталось $left';
  }

  @override
  String goodsSoldPerDay(int perDay) {
    return 'в продаже $perDay в день';
  }

  @override
  String goodsSoldMonth(int count) {
    return '$count за месяц';
  }

  @override
  String get homeToday => 'Сегодня';

  @override
  String get homeOverdue => 'Просроченные долги';

  @override
  String homeOverdueHint(String clients, String amount) {
    return '$clients · $amount';
  }

  @override
  String get homeAlertOpen => 'Решить';

  @override
  String get reportsHeadDay => 'День лучше вчерашнего';

  @override
  String get reportsHeadWeek => 'Неделя лучше прошлой';

  @override
  String get reportsHeadMonth => 'Месяц лучше прошлого';

  @override
  String get reportsHeadCustom => 'Период лучше прошлого';

  @override
  String get reportsHeadDayWorse => 'День слабее вчерашнего';

  @override
  String get reportsHeadWeekWorse => 'Неделя слабее прошлой';

  @override
  String get reportsHeadMonthWorse => 'Месяц слабее прошлого';

  @override
  String get reportsHeadCustomWorse => 'Период слабее прошлого';

  @override
  String reportsHeadPercent(int percent) {
    return 'на $percent%';
  }

  @override
  String reportsRecord(String day) {
    return '$day — рекорд.';
  }

  @override
  String reportsBest(String day) {
    return 'Лучший день: $day.';
  }

  @override
  String get reportsExportDay => 'Выгрузить день';

  @override
  String get reportsExportWeek => 'Выгрузить неделю';

  @override
  String get reportsExportMonth => 'Выгрузить месяц';

  @override
  String get reportsExportSheets => '4 листа · закупки в файле нет';

  @override
  String get reportsPdf => 'PDF';

  @override
  String get reportsTelegram => 'Telegram';

  @override
  String get reportsExportFailed =>
      'Не получилось собрать файл. Попробуйте ещё раз';

  @override
  String reportsBase(String count) {
    return 'База: $count записей · на телефоне и в облаке';
  }

  @override
  String reportsBaseWaiting(String count, int waiting) {
    return 'База: $count записей · ждут отправки: $waiting';
  }

  @override
  String get reportsColName => 'Название';

  @override
  String get reportsColQty => 'Штук';

  @override
  String get reportsColSum => 'Сумма';

  @override
  String get reportsColChecks => 'Чеков';

  @override
  String get reportsColRefunds => 'Отмен';

  @override
  String get aiNext => 'Дальше';

  @override
  String get aiModeTitle => 'Как мне думать?';

  @override
  String get aiModeText => 'Сменить можно в любой момент';

  @override
  String get aiModeNormal => 'Обычный';

  @override
  String get aiModeNormalText => 'Отвечаю сразу. На каждый день';

  @override
  String get aiModeTurbo => 'Турбо';

  @override
  String get aiModeTurboText =>
      'Управляю магазином сам: обход, цены, расходы, несколько дел подряд. Деньги и запись — после вашего «да»';

  @override
  String aiModeChange(String mode) {
    return 'Режим: $mode. Сменить';
  }

  @override
  String get aiCashOk => 'касса сошлась';

  @override
  String get aiCashBad => 'касса не сошлась';

  @override
  String aiGreet(String name, String what) {
    return '$name, $what';
  }

  @override
  String get aiGreetCash => 'Касса сошлась';

  @override
  String get aiGreetCashBad => 'Касса не сошлась';

  @override
  String aiGreetName(String name) {
    return '$name, что сделать?';
  }

  @override
  String aiBriefOrder(String name, int days, int qty) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days дней',
      few: '$days дня',
      one: '$days день',
    );
    return '$name: запаса на $_temp0. Я собрал заказ на $qty шт —';
  }

  @override
  String aiBriefOrderToday(String name, int qty) {
    return '$name: кончается сегодня. Я собрал заказ на $qty шт —';
  }

  @override
  String get aiBriefOpen => 'посмотрите';

  @override
  String aiBriefReleased(String name, String item) {
    return '$name: срок брони вышел, убрал отложенный чек «$item»';
  }

  @override
  String get aiListening => 'Слушаю';

  @override
  String get aiListeningHint => 'Нажмите на микрофон, когда закончите';

  @override
  String get aiMic => 'Сказать голосом';

  @override
  String get aiMicStop => 'Закончить';

  @override
  String get aiMicDenied =>
      'Нет доступа к микрофону или распознаванию речи. Напишите поручение текстом';

  @override
  String get aiMicSilent => 'Ничего не расслышал. Скажите ещё раз или напишите';

  @override
  String aiStepHeldUntil(String time) {
    return 'Отложил до $time';
  }

  @override
  String aiHoldTextUntil(String item, String price, String time, String place) {
    return 'Здравствуйте! Отложил для вас $item. $price. Ждём до $time: $place.';
  }

  @override
  String aiHoldTextNamedUntil(
    String name,
    String item,
    String price,
    String time,
    String place,
  ) {
    return 'Здравствуйте, $name! Отложил для вас $item. $price. Ждём до $time: $place.';
  }

  @override
  String get aiHoldCancel => 'Отменить бронь';

  @override
  String get aiHoldCancelled => 'Бронь отменена';

  @override
  String get aiViaTelegram => 'В Telegram';

  @override
  String get aiSentWhatsApp => 'Сообщение открыто в WhatsApp';

  @override
  String get aiSentTelegram => 'Сообщение открыто в Telegram';

  @override
  String aiSentHint(String name, String time) {
    return 'Если $name не придёт до $time, я уберу отложенный чек и скажу вам';
  }

  @override
  String aiSentHintNoName(String time) {
    return 'Если клиент не придёт до $time, я уберу отложенный чек и скажу вам';
  }

  @override
  String get aiSentOk => 'Хорошо';

  @override
  String get aiReportDay => 'Разбор за день';

  @override
  String get aiReportWeek => 'Разбор недели';

  @override
  String get aiReportMonth => 'Разбор месяца';

  @override
  String aiReportPlaces(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days дней',
      few: '$days дня',
      one: '$days день',
    );
    return 'Все точки, $_temp0';
  }

  @override
  String aiReportProfit(String amount) {
    return 'Прибыль $amount.';
  }

  @override
  String aiReportRevenue(String amount) {
    return 'Выручка $amount.';
  }

  @override
  String aiReportLeadHalf(String name) {
    return 'Больше половины выручки дал $name.';
  }

  @override
  String aiReportLeadNearHalf(String name) {
    return 'Почти половину выручки дал $name.';
  }

  @override
  String aiReportLead(int percent, String name) {
    return '$percent% выручки дал $name.';
  }

  @override
  String aiReportOrder(int qty, String name, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days дней',
      few: '$days дня',
      one: '$days день',
    );
    return 'Закажите $qty шт $name: остатка хватит на $_temp0.';
  }

  @override
  String aiReportMore(int count) {
    return 'И ещё $count поз. заканчиваются.';
  }

  @override
  String aiReportStale(String names) {
    return 'Залежались: $names. Уцените или выставьте в Маркет.';
  }

  @override
  String get aiReportOpenOrder => 'Открыть заказ';

  @override
  String get aiReportEdit => 'Изменить';

  @override
  String get aiReportEditDone => 'Готово';

  @override
  String get aiReportAsk => 'Уточнить или спросить ещё';

  @override
  String get aiOrderTitle => 'Заказ поставщику';

  @override
  String get aiOrderEmpty => 'Заказывать пока нечего: запасов хватает';

  @override
  String get aiOrderHello => 'Здравствуйте! Нужен товар:';

  @override
  String get aiOrderAsk => 'Есть в наличии и по какой цене?';

  @override
  String aiOrderLeft(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days дней',
      few: '$days дня',
      one: '$days день',
    );
    return 'хватит на $_temp0';
  }

  @override
  String get aiOrderSend => 'Отправить поставщику';

  @override
  String get aiOrderFound => 'Что заказать';

  @override
  String get aiOrderLess => 'Меньше';

  @override
  String get aiOrderMore => 'Больше';

  @override
  String cashierHeldUntil(String time) {
    return 'ждём до $time';
  }

  @override
  String get marketHint1 => 'iPhone 15 Pro';

  @override
  String get marketHint2 => 'AirPods до 20 000';

  @override
  String get marketHint3 => 'Б/у Samsung с гарантией';

  @override
  String get marketHint4 => 'Чехол на 15 Pro';

  @override
  String mallSummary(int floors, int shops) {
    String _temp0 = intl.Intl.pluralLogic(
      floors,
      locale: localeName,
      other: '$floors этажей',
      few: '$floors этажа',
      one: '$floors этаж',
    );
    String _temp1 = intl.Intl.pluralLogic(
      shops,
      locale: localeName,
      other: '$shops магазинов',
      few: '$shops магазина',
      one: '$shops магазин',
    );
    return '$_temp0 · $_temp1 в Ordo. Схема, не точный план';
  }

  @override
  String mallFloorShops(String goods, int shops) {
    String _temp0 = intl.Intl.pluralLogic(
      shops,
      locale: localeName,
      other: '$shops магазинов',
      few: '$shops магазина',
      one: '$shops магазин',
    );
    return '$_temp0 · $goods';
  }

  @override
  String mallOpenTill(String time) {
    return 'Открыто до $time';
  }

  @override
  String mallClosedTill(String time) {
    return 'Закрыто до $time';
  }

  @override
  String get shopHours => 'Часы работы';

  @override
  String get shopHoursHint => 'Укажите, чтобы покупатели видели, открыты ли вы';

  @override
  String get shopHoursOpens => 'Открываемся';

  @override
  String get shopHoursCloses => 'Закрываемся';

  @override
  String get shopHoursClear => 'Убрать часы';

  @override
  String shopHoursValue(String opens, String closes) {
    return '$opens – $closes';
  }

  @override
  String get accountShop => 'Магазин';

  @override
  String get accountMarketNow => 'Маркет · сейчас';

  @override
  String get accountShopBack => 'Вернуться к своим товарам';

  @override
  String get mallMap3d => '3D-карта';

  @override
  String mallShopsOf(int here, int total) {
    return '$here из $total';
  }

  @override
  String productOnHand(int count) {
    return 'На складе $count шт';
  }

  @override
  String get productVariants => 'Варианты';

  @override
  String productPhones(int count) {
    return 'Телефоны на складе · $count';
  }

  @override
  String productPhoneTail(String tail) {
    return 'IMEI ···$tail';
  }

  @override
  String get productPhoneNoImei => 'Без IMEI';

  @override
  String productSell(String price) {
    return 'Продать · $price';
  }

  @override
  String get moneyToday => 'Сегодня';

  @override
  String get moneyWeek => '7 дней';

  @override
  String get moneyMonth => '30 дней';

  @override
  String get moneyNet => 'Осталось после расходов';

  @override
  String get moneyIn => 'Пришло';

  @override
  String get moneyOut => 'Ушло';

  @override
  String get moneyAccounts => 'Счета';

  @override
  String get moneyNoMoves => 'Движений нет';

  @override
  String moneyMovesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count операции',
      many: '$count операций',
      few: '$count операции',
      one: '$count операция',
    );
    return '$_temp0';
  }

  @override
  String get moneyUpcoming => 'Ближайшие платежи';

  @override
  String get moneyCalendar => 'Календарь';

  @override
  String get moneyDebtors => 'Должники';

  @override
  String get moneyAllDebtors => 'Все должники';

  @override
  String get moneyOverdueShort => 'Просрочено';

  @override
  String get moneyWeekDue => 'На этой неделе';

  @override
  String get moneyNoDebts => 'Вам никто не должен';

  @override
  String get moneyNoDebtsHint =>
      'Продажа «в долг» или в рассрочку появится здесь сама.';

  @override
  String get moneyExpensesPeriod => 'Расходы';

  @override
  String get moneyExpensesNone => 'За период расходов нет';

  @override
  String get moneyReportsHint => 'Выручка, прибыль, выгрузка в Excel';

  @override
  String get moneyAccountNote =>
      'Это движение денег по кассе Ordo. Остаток на счёте в банке знает только банк.';

  @override
  String get moneyFlowSale => 'Продажа';

  @override
  String get moneyFlowDebt => 'Платёж по долгу';

  @override
  String get moneyFlowRefund => 'Возврат';

  @override
  String get moneyFlowExpense => 'Расход';

  @override
  String get moneyFlowAll => 'Все';

  @override
  String get moneyFlowIn => 'Приход';

  @override
  String get moneyFlowOut => 'Расход';

  @override
  String debtLate(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Опоздание $days дня',
      many: 'Опоздание $days дней',
      few: 'Опоздание $days дня',
      one: 'Опоздание $days день',
    );
    return '$_temp0';
  }

  @override
  String get debtDueToday => 'Платёж сегодня';

  @override
  String get debtDueTomorrow => 'Платёж завтра';

  @override
  String debtDueOn(String date) {
    return 'Платёж $date';
  }

  @override
  String get debtNoDue => 'Без срока';

  @override
  String get debtSearch => 'Имя, телефон или товар';

  @override
  String get debtTabWeek => 'Неделя';

  @override
  String get debtFilterInstallment => 'Рассрочка';

  @override
  String get debtInstallment => 'Рассрочка';

  @override
  String get debtSimple => 'Долг';

  @override
  String get debtLeft => 'Осталось';

  @override
  String debtPaidOf(String paid, String total) {
    return 'Оплачено $paid из $total';
  }

  @override
  String get debtWrite => 'WhatsApp';

  @override
  String get debtCall => 'Позвонить';

  @override
  String get debtSchedule => 'График платежей';

  @override
  String get debtStepPaid => 'Оплачен';

  @override
  String debtStepPart(String amount) {
    return 'Внесено $amount';
  }

  @override
  String get debtStepLate => 'Просрочен';

  @override
  String get debtStepNext => 'Следующий';

  @override
  String get debtHistory => 'История платежей';

  @override
  String get debtHistoryEmpty => 'Платежей ещё не было';

  @override
  String debtSince(String date) {
    return 'Продажа $date';
  }

  @override
  String get debtClosed => 'Долг закрыт';

  @override
  String get debtClosedHint =>
      'Всё оплачено. Платежи остались в истории денег.';

  @override
  String get debtSearchEmpty => 'Никого не нашли';

  @override
  String get debtPayStep => 'Платёж по графику';

  @override
  String get debtPayAll => 'Весь остаток';

  @override
  String get debtPayMethod => 'Куда поступили деньги';

  @override
  String get calendarTitle => 'Календарь платежей';

  @override
  String get calendarMonthDue => 'Ждём за месяц';

  @override
  String get calendarDayEmpty => 'В этот день платежей нет';

  @override
  String get calendarOverdue => 'Просрочено раньше';

  @override
  String get calendarPrev => 'Предыдущий месяц';

  @override
  String get calendarNext => 'Следующий месяц';

  @override
  String get expensesEmpty => 'Расходов пока нет';

  @override
  String get expensesEmptyHint =>
      'Аренда, такси, зарплата: запишите — и «Деньги» покажут чистый остаток.';

  @override
  String get expensesByKind => 'По видам';

  @override
  String get stockMenuTitle => 'Что сделать';

  @override
  String get stockMenuOpen => 'Действия на складе';

  @override
  String get stockPhotoHint => 'Снимите коробки, модель и IMEI впишутся сами';

  @override
  String get stockExcel => 'Накладная Excel';

  @override
  String get stockExcelHint => 'Загрузить файл или выгрузить остатки';

  @override
  String get stockIncomingHint => 'Откройте, чтобы принять на точку';

  @override
  String get opsIncomingTitle => 'Приёмка';

  @override
  String get opsIncomingEmpty => 'Всё принято';

  @override
  String get opsIncomingEmptyHint =>
      'Когда другая точка отправит товар, он появится здесь.';

  @override
  String get pickPeopleTitle => 'Кого добавить';

  @override
  String get pickPeopleOne => 'С кем чат';

  @override
  String pickPeopleCount(int count) {
    return 'Выбрано: $count';
  }

  @override
  String get pickPeopleNext => 'Далее';

  @override
  String get pickPeopleAdd => 'Добавить в группу';

  @override
  String get pickPeopleAllIn => 'Все коллеги уже в группе';

  @override
  String get pickPeopleNotFound => 'Никого не нашли';

  @override
  String pickPeopleRemove(String name) {
    return 'Убрать из выбранных: $name';
  }

  @override
  String get incognitoPickHint =>
      'Сообщения исчезнут сами. Срок меняется прямо в чате.';

  @override
  String get groupNewTitle => 'Новая группа';

  @override
  String get groupEditTitle => 'Название и фото';

  @override
  String get groupPhotoAdd => 'Поставить фото';

  @override
  String get groupPhotoChange => 'Сменить фото';

  @override
  String get groupCreate => 'Создать группу';

  @override
  String groupPeople(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count участника',
      many: '$count участников',
      few: '$count участника',
      one: '$count участник',
    );
    return '$_temp0';
  }

  @override
  String get infoGroup => 'О группе';

  @override
  String get infoChat => 'О чате';

  @override
  String get infoEdit => 'Изменить';

  @override
  String get infoAddPerson => 'Добавить участника';

  @override
  String get infoYou => 'Вы';

  @override
  String get infoCreator => 'автор группы';

  @override
  String get infoRemove => 'Убрать из группы';

  @override
  String infoRemoveAsk(String name) {
    return 'Убрать $name из группы?';
  }

  @override
  String get infoRemoveText => 'Новых сообщений этот человек больше не увидит.';

  @override
  String get infoLeave => 'Выйти из группы';

  @override
  String get infoLeaveAsk => 'Выйти из группы?';

  @override
  String get infoLeaveText =>
      'Переписка пропадёт с вашего телефона. Вернуть вас сможет любой участник.';

  @override
  String get infoWrite => 'Написать';

  @override
  String get infoHide => 'Убрать из списка';

  @override
  String get infoCode => 'Код для соседей';

  @override
  String infoCodeHint(String code) {
    return '$code · нажмите, чтобы скопировать';
  }

  @override
  String get infoMembers => 'Участники';

  @override
  String get floorCreateTab => 'Создать';

  @override
  String get floorJoinTab => 'Войти по коду';

  @override
  String get chatToBottom => 'К последним сообщениям';

  @override
  String get chatCirclePause => 'Остановить кружок';

  @override
  String get chatSwipeRead => 'Прочитано';

  @override
  String get chatSwipeHide => 'Убрать';

  @override
  String get profileTitle => 'Мой профиль';

  @override
  String get profileName => 'Имя и фамилия';

  @override
  String get profileNameHint => 'Как вас видят коллеги и клиенты';

  @override
  String get profilePhone => 'Номер для входа';

  @override
  String get profilePhotoAdd => 'Поставить фото';

  @override
  String get profilePhotoChange => 'Сменить фото';

  @override
  String get profilePhotoNew => 'Снять или выбрать';

  @override
  String get profilePhotoOpen => 'Посмотреть';

  @override
  String get profilePhotoDelete => 'Убрать фото';

  @override
  String get profileAsBuyer => 'Когда я покупатель';

  @override
  String get profileShow => 'Показывать магазинам имя и фото';

  @override
  String get profileShowOn => 'Продавцы видят, кто им пишет';

  @override
  String get profileShowOff => 'Для продавцов вы «Покупатель»';

  @override
  String get profileSaved => 'Сохранено';

  @override
  String get profileOpen => 'Имя, фото и видимость';

  @override
  String get chatAttachCancel => 'Отмена';

  @override
  String get chatAttachAlbum => 'Альбом';

  @override
  String chatAttachSelected(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Выбрано $count',
    );
    return '$_temp0';
  }

  @override
  String chatAttachPhoto(int number) {
    return 'Фото $number';
  }

  @override
  String get chatAttachAccess => 'Открыть доступ';

  @override
  String get chatAttachAccessHint => 'Последние фото появятся здесь';

  @override
  String chatAttachSendPhotos(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Отправить $count фото',
      one: 'Отправить $count фото',
    );
    return '$_temp0';
  }

  @override
  String chatAttachMax(int count) {
    return 'За раз можно отправить $count фото';
  }

  @override
  String get chatAttachFailed =>
      'Не получилось прочитать фото. Выберите другое.';

  @override
  String get marketOnline => 'На связи';

  @override
  String marketOnlineReplies(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: 'На связи, отвечает за $minutes минут',
      few: 'На связи, отвечает за $minutes минуты',
      one: 'На связи, отвечает за $minutes минуту',
    );
    return '$_temp0';
  }

  @override
  String get shopMarketPhoneName => 'Кто отвечает, например Нурлан';

  @override
  String analyticsOut(int order) {
    return 'Закончился. Закажите $order шт: хватит на две недели.';
  }

  @override
  String analyticsEnough(int left, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days дней',
      few: '$days дня',
      one: '$days день',
    );
    return 'Осталось $left шт, хватит на $_temp0.';
  }

  @override
  String analyticsOrder(int left, int order, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days дней',
      few: '$days дня',
      one: '$days день',
      zero: 'несколько часов',
    );
    return 'Осталось $left шт, хватит на $_temp0. Закажите $order шт.';
  }

  @override
  String get photoReceiptMemory => 'Память';

  @override
  String get photoReceiptColor => 'Цвет';

  @override
  String get photoReceiptCostShort => 'Закупка';

  @override
  String get photoReceiptCostHint => 'Впишите сумму';

  @override
  String get photoReceiptSom => 'сом';

  @override
  String get chatAttachAll => 'Все фото';

  @override
  String get homeMarketHint => 'Цены всех магазинов';

  @override
  String get homeTorgHint => 'Магазины предлагают цену';

  @override
  String get homePhotoShort => 'По фото';

  @override
  String get onboardingPersonTitle => 'Как вас зовут?';

  @override
  String get onboardingPersonSubtitle =>
      'Имя и фото увидят те, с кем вы переписываетесь. Магазинам покупатель их не показывает, пока сам не разрешит.';

  @override
  String get onboardingRoleTitle => 'Зачем вам Ordo?';

  @override
  String get onboardingRoleBuyer => 'Я покупаю';

  @override
  String get onboardingRoleBuyerHint =>
      'Телефоны из магазинов рядом, торг за цену и чаты';

  @override
  String get onboardingRoleShop => 'У меня магазин';

  @override
  String get onboardingRoleShopHint => 'Касса, склад по IMEI, долги и команда';

  @override
  String get onboardingRoleNote =>
      'Склад и кассу видят только владелец и те, кого он пригласил. Магазин можно открыть и позже.';

  @override
  String get profileFindable => 'Находить меня по номеру';

  @override
  String get profileFindableOn => 'Кто знает ваш номер, может написать';

  @override
  String get profileFindableOff => 'По номеру вас никто не найдёт';

  @override
  String chatPhoneNotFound(Object phone) {
    return '$phone в Ordo не нашли';
  }

  @override
  String chatPhoneSearching(Object phone) {
    return 'Ищем $phone';
  }

  @override
  String get chatLookupTooOften =>
      'Слишком много поисков. Попробуйте через час';

  @override
  String get chatRolePerson => 'Знакомый';

  @override
  String get chatPeople => 'Люди';

  @override
  String get accountOpenShop => 'Открыть свой магазин';

  @override
  String get accountOpenShopHint => 'Касса и склад';

  @override
  String get mallTurnHint => 'Крутите пальцем, двумя — ближе';

  @override
  String get aiYesExpense => 'Да, записать расход';

  @override
  String aiYesPrices(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Да, сменить $count цен',
      few: 'Да, сменить $count цены',
      one: 'Да, сменить $count цену',
    );
    return '$_temp0';
  }

  @override
  String get aiNo => 'Нет, не менять';

  @override
  String aiPriceWas(Object price) {
    return 'Было $price';
  }

  @override
  String get aiConfirmTitle => 'Записать?';

  @override
  String get aiConfirmPrices => 'Новые цены. Менять?';

  @override
  String get aiConfirmHint => 'Пока вы не нажали «Да», ничего не изменилось';

  @override
  String get aiDone => 'Готово, записал';

  @override
  String get aiStaleNone =>
      'Залежавшихся телефонов, которые можно уценить, нет';

  @override
  String get aiNotAllowed => 'Это может только владелец или администратор';

  @override
  String get aiTurboOnly => 'Это я делаю в Турбо';

  @override
  String get aiTurboOnlyText =>
      'В Турбо я сам меняю цены, записываю расходы и обхожу магазин. Перед записью всегда спрошу';

  @override
  String get aiTurboOn => 'Включить Турбо';

  @override
  String get aiCheckupTitle => 'Обошёл магазин. Вот что требует внимания';

  @override
  String get aiCheckupGood => 'Обошёл магазин. Всё в порядке';

  @override
  String get aiCheckNoShift => 'Смену с вчерашнего дня не закрывали';

  @override
  String get aiCheckCashHint => 'Откройте смену и сверьте';

  @override
  String aiCheckAlerts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count тревог',
      few: '$count тревоги',
      one: '$count тревога',
      zero: 'Тревог нет',
    );
    return '$_temp0';
  }

  @override
  String get aiCheckAlertsHint => 'Посмотрите, что случилось';

  @override
  String aiCheckDebts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count просроченных долгов',
      few: '$count просроченных долга',
      one: '$count просроченный долг',
      zero: 'Просроченных долгов нет',
    );
    return '$_temp0';
  }

  @override
  String aiCheckDebtsHint(Object amount) {
    return '$amount. Подготовлю напоминания';
  }

  @override
  String aiCheckOrders(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count товаров кончаются',
      few: '$count товара кончаются',
      one: '$count товар кончается',
      zero: 'Запасов хватает',
    );
    return '$_temp0';
  }

  @override
  String get aiCheckOrdersHint => 'Соберу заказ поставщику';

  @override
  String aiCheckStale(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count товаров залежались',
      few: '$count товара залежались',
      one: '$count товар залежался',
      zero: 'Ничего не залежалось',
    );
    return '$_temp0';
  }

  @override
  String get aiCheckStaleHint => 'Подготовлю уценку на 5%';

  @override
  String get aiAskOrder => 'Что заказать?';

  @override
  String get aiAskStale => 'Уцени залежавшееся на 5%';

  @override
  String get aiAskCheckup => 'Проверь магазин';

  @override
  String get aiTileCheckup => 'Обойти магазин';

  @override
  String get aiTileStale => 'Уценить залежавшееся';

  @override
  String get aiTileExpense => 'Записать расход';

  @override
  String get aiTilePrice => 'Сменить цену';

  @override
  String get aiExpensePrefix => 'Запиши расход ';

  @override
  String get aiPricePrefix => 'Поставь цену ';

  @override
  String aiNextTask(Object phrase) {
    return 'Дальше: $phrase';
  }

  @override
  String get aiStepCash => 'Сверил кассу';

  @override
  String get aiStepDebts => 'Проверил долги';

  @override
  String get aiTurboHint =>
      'Можно сразу несколько дел: «проверь магазин и открой склад»';

  @override
  String get torgTooManyAsks =>
      'В этом магазине вы просили скидку уже пять раз. Берите по последней цене или выберите другой';

  @override
  String get torgAskCheaper => 'Попросить дешевле';

  @override
  String get torgAskMore => 'Попросить дороже';

  @override
  String get torgAskTitle => 'Сколько предложите?';

  @override
  String torgAskHint(String shop, String price) {
    return '$shop держит $price за вами: эта цена не пропадёт, пока ждёте ответ';
  }

  @override
  String torgAskSend(String price) {
    return 'Попросить $price';
  }

  @override
  String torgAskWaiting(String price) {
    return 'просите $price · ждём ответа';
  }

  @override
  String torgGaveIn(String shop, String price) {
    return '$shop ответил: $price';
  }

  @override
  String torgSaved(String amount) {
    return '−$amount с ценника';
  }

  @override
  String get torgOwnPrice => 'Другая';

  @override
  String get torgPriceField => 'Цена, сом';

  @override
  String get torgPriceDone => 'Готово';

  @override
  String get dealTitle => 'Договорились!';

  @override
  String get dealNext => 'Отлично';

  @override
  String dealSaved(String amount) {
    return 'Вы сторговали $amount';
  }

  @override
  String get dealTradeIn => 'Телефон приняли в зачёт';

  @override
  String get orderDoneTitle => 'Поздравляем с покупкой!';

  @override
  String get orderDoneNote => 'Забронировано. Покажите код продавцу';

  @override
  String get dealShopTitle => 'Сделка! Покупатель согласился';

  @override
  String get dealShopNote => 'Бронь уже в «Бронях покупателей»';

  @override
  String get haggleTurnOurs => 'ПОКУПАТЕЛЬ ЖДЁТ';

  @override
  String get haggleTurnTheirs => 'ЖДЁМ ПОКУПАТЕЛЯ';

  @override
  String get haggleClosed => 'ТОРГ ЗАКРЫТ';

  @override
  String get haggleAsks => 'Покупатель просит';

  @override
  String get haggleBudget => 'Бюджет покупателя';

  @override
  String get haggleNoBudget => 'Бюджет не назвал';

  @override
  String get haggleOurs => 'Наша цена';

  @override
  String get haggleBest => 'Лучшая в Торге';

  @override
  String get haggleYours => 'Сколько ответим';

  @override
  String haggleGive(String price) {
    return 'Отдать за $price';
  }

  @override
  String haggleOffer(String price) {
    return 'Предложить $price';
  }

  @override
  String haggleHold(String price) {
    return 'Оставить $price';
  }

  @override
  String haggleDiscount(String amount) {
    return '−$amount с ценника';
  }

  @override
  String haggleFloor(String price) {
    return 'Ниже $price отпускает только владелец';
  }

  @override
  String get haggleFull => 'цена с ценника';

  @override
  String get haggleEditPrice => 'Ввести цену';

  @override
  String haggleGift(String gift) {
    return '+ $gift';
  }

  @override
  String haggleSent(String price) {
    return 'Ответили: $price. Покупатель уже видит цену';
  }

  @override
  String get hagglePickItem => 'Выбрать товар';

  @override
  String get hagglePickHint =>
      'Покупатель написал своими словами. Выберите, что ему предложить';

  @override
  String get haggleGone => 'Этот торг уже закрыт';

  @override
  String get haggleOpen => 'Торговаться';

  @override
  String haggleCardAsks(String price) {
    return 'просит $price';
  }

  @override
  String get torgNoticeNew => 'Новый покупатель в Торге';

  @override
  String get torgNoticeAgent => 'Агент ждёт вашего решения';

  @override
  String get torgNoticeTradeIn => 'Покупатель сдаёт телефон';

  @override
  String homeHaggles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count покупателей торгуются',
      few: '$count покупателя торгуются',
      one: '$count покупатель торгуется',
    );
    return '$_temp0';
  }

  @override
  String get torgNoticeLater => 'Позже';

  @override
  String haggleTag(String price) {
    return 'ценник $price';
  }

  @override
  String get haggleLess => 'Меньше на 500 сом';

  @override
  String get haggleMore => 'Больше на 500 сом';

  @override
  String get goodsCategoryTitle => 'Категория';

  @override
  String goodsCategoryCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count товаров',
      few: '$count товара',
      one: '$count товар',
    );
    return '$_temp0';
  }

  @override
  String get haggleGiveShort => 'Отдать';

  @override
  String get scanSourceCodes => 'Штрихкод';

  @override
  String get scanSourceDigits => 'Цифры';

  @override
  String get scanCodesHint => 'Штрихкод, IMEI или экран *#06#';

  @override
  String get scanDigitsHint => 'Наведите на цифры IMEI';

  @override
  String get scanTryDigits => 'Не читается? Нажмите «Цифры»';

  @override
  String get scanCollapse => 'Свернуть камеру';

  @override
  String get scanOpenCamera => 'Открыть камеру';

  @override
  String get receiptNewPhone => 'IMEI прочитан. Что это за телефон?';

  @override
  String get receiptFromCatalog => 'Из каталога';

  @override
  String get receiptErrorManyPhones =>
      'В кадре несколько телефонов. Наведите на один';

  @override
  String get goodsFormTitle => 'Товар вручную';

  @override
  String get goodsPhone => 'Телефон';

  @override
  String get goodsOther => 'Другой товар';

  @override
  String get goodsPhoneHint => 'iPhone 15 128 ГБ';

  @override
  String get goodsOtherHint => 'Чехол iPhone 15';

  @override
  String get goodsImei => 'IMEI';

  @override
  String get goodsImei2 => 'IMEI 2';

  @override
  String get goodsImeiHint => '15 цифр';

  @override
  String get goodsPrice => 'Цена продажи';

  @override
  String get goodsCost => 'Закупка';

  @override
  String get goodsLater => 'можно позже';

  @override
  String get goodsSom => 'сом';

  @override
  String get goodsMemory => 'Память и цвет';

  @override
  String get goodsVariantHint => 'чёрный, XL';

  @override
  String get goodsMore => 'Подробнее';

  @override
  String get goodsLess => 'Свернуть';

  @override
  String get goodsAdd => 'Добавить';

  @override
  String get goodsToStock => 'Добавить на склад';

  @override
  String get goodsErrorImei => 'Проверьте IMEI: в цифрах ошибка';

  @override
  String get goodsErrorPrice => 'Введите цену числом';

  @override
  String get goodsErrorNotAllowed =>
      'Новый товар заводит владелец. Выберите из подсказок';

  @override
  String get receiptReviewDetails => 'Поставщик и накладная';

  @override
  String receiptHintModel(String model) {
    return '$model · следующий';
  }

  @override
  String receiptImei(String imei) {
    return 'IMEI $imei';
  }

  @override
  String receiptImeiTwoSim(String imei) {
    return 'IMEI $imei · 2 SIM';
  }

  @override
  String goodsAdded(String title) {
    return 'Добавлено: $title';
  }

  @override
  String get goodsPriceHint => '0 сом';

  @override
  String get scanAnswerBelow => 'Готово. Ответьте ниже';

  @override
  String get reactionHeart => 'Сердце';

  @override
  String get reactionLike => 'Нравится';

  @override
  String get reactionDone => 'Сделано';

  @override
  String get reactionFire => 'Огонь';

  @override
  String get reactionSmile => 'Улыбка';

  @override
  String get reactionQuestion => 'Вопрос';

  @override
  String get chatEdited => 'изм.';

  @override
  String get chatNewMessages => 'Новые сообщения';

  @override
  String get chatEditMessage => 'Исправить';

  @override
  String get chatEditing => 'Исправить сообщение';

  @override
  String get chatPinMessage => 'Закрепить';

  @override
  String get chatUnpinMessage => 'Открепить';

  @override
  String get chatDeleteMessage => 'Удалить у всех';

  @override
  String get chatPinned => 'Закреплено';

  @override
  String get chatPinnedOld => 'Перейти к сообщению';

  @override
  String get chatFind => 'Поиск по переписке';

  @override
  String get chatFindHint => 'Найти в переписке';

  @override
  String get chatFindNone => 'Нет';

  @override
  String get chatFindOlder => 'Раньше';

  @override
  String get chatFindNewer => 'Позже';

  @override
  String get chatMessageGone => 'Сообщения уже нет';

  @override
  String get chatAdminsOnlyNote => 'Здесь пишут только администраторы';

  @override
  String get chatMentioned => 'Вас позвали';

  @override
  String get chatMuted => 'Без звука';

  @override
  String get chatDraft => 'Черновик';

  @override
  String get chatPin => 'Закрепить вверху';

  @override
  String get chatUnpin => 'Открепить';

  @override
  String get chatMute => 'Без звука';

  @override
  String get chatUnmute => 'Включить звук';

  @override
  String get chatMuteHint => 'Считаем, только если позвали вас';

  @override
  String get chatSelectMany => 'Выбрать несколько';

  @override
  String get quickReplyInStock => 'Здравствуйте! Да, есть в наличии';

  @override
  String get quickReplyHold => 'Отложу для вас до вечера';

  @override
  String get quickReplyPrice => 'Цена окончательная, с гарантией магазина';

  @override
  String get quickReplyTradeIn =>
      'Можно сдать старый телефон в зачёт. Какая у вас модель?';

  @override
  String get quickReplyHours => 'Работаем каждый день с 10 до 20';

  @override
  String get quickRepliesTitle => 'Быстрые ответы';

  @override
  String get quickRepliesEdit => 'Настроить быстрые ответы';

  @override
  String get quickRepliesHint =>
      'Стоят над полем ввода в чатах с покупателями. Касание вставляет текст, отправляете вы сами.';

  @override
  String get quickRepliesNew => 'Новый ответ';

  @override
  String get quickRepliesAdd => 'Добавить';

  @override
  String get quickRepliesRemove => 'Убрать ответ';

  @override
  String get lookTitle => 'Оформление чатов';

  @override
  String get lookReset => 'Сбросить';

  @override
  String get lookAllChats => 'Все чаты';

  @override
  String get lookThisChat => 'Только этот';

  @override
  String get lookTint => 'Цвет';

  @override
  String get lookPattern => 'Фон';

  @override
  String get lookText => 'Размер текста';

  @override
  String get lookCorners => 'Форма сообщений';

  @override
  String get lookTintMint => 'Мята';

  @override
  String get lookTintSky => 'Небо';

  @override
  String get lookTintLavender => 'Лаванда';

  @override
  String get lookTintRose => 'Роза';

  @override
  String get lookTintApricot => 'Абрикос';

  @override
  String get lookTintSand => 'Песок';

  @override
  String get lookTintNight => 'Ночь';

  @override
  String get lookPatternThings => 'Вещи';

  @override
  String get lookPatternOrnament => 'Орнамент';

  @override
  String get lookPatternWaves => 'Волны';

  @override
  String get lookPatternStars => 'Звёзды';

  @override
  String get lookPatternDots => 'Точки';

  @override
  String get lookPatternPlain => 'Чистый';

  @override
  String get lookCornersSoft => 'Мягкая';

  @override
  String get lookCornersMedium => 'Средняя';

  @override
  String get lookCornersStrict => 'Строгая';

  @override
  String get lookNote =>
      'Видите только вы. У собеседника своё оформление. Инкогнито всегда выглядит ночью, чтобы его не спутать.';

  @override
  String get lookSampleAsk => 'Здравствуйте! iPhone 15 ещё есть?';

  @override
  String get lookSampleAnswer => 'Да, чёрный и синий, на 256 ГБ';

  @override
  String get lookSampleHold => 'Отложить для вас до вечера?';

  @override
  String get incognitoRuleTimer =>
      'Сообщения исчезают у обоих по таймеру, в списке чатов текста не видно';

  @override
  String get incognitoRuleScreen =>
      'Снимок экрана на Android закрыт, текст не копируется';

  @override
  String get infoFindPerson => 'Имя или ник';

  @override
  String get infoWhatsApp => 'WhatsApp';

  @override
  String get infoSoundOn => 'Звук';

  @override
  String get infoSoundOff => 'Без звука';

  @override
  String get infoSearch => 'Поиск';

  @override
  String get infoLook => 'Вид';

  @override
  String get infoInvite => 'Код приглашения';

  @override
  String get infoInviteHint => 'Создать код, по которому входят в группу';

  @override
  String get infoCodeReset => 'Сменить';

  @override
  String get infoAdminsOnly => 'Пишут только администраторы';

  @override
  String get infoAdminsOnlyHint => 'Остальные читают: для объявлений';

  @override
  String get infoAdmin => 'Админ';

  @override
  String get infoAdminMake => 'Назначить администратором';

  @override
  String get infoAdminRemove => 'Снять администратора';

  @override
  String get infoAdminHint =>
      'Сможет добавлять людей, закреплять и убирать сообщения';

  @override
  String get nicknameTitle => 'Ваш ник';

  @override
  String get nicknameAbout => 'По нику вас найдут, не зная номера телефона.';

  @override
  String get nicknameLabel => 'Ник';

  @override
  String get nicknameRules =>
      'Латинские буквы, цифры и _, от 4 знаков, начинается с буквы';

  @override
  String get nicknameTaken => 'Этот ник уже занят';

  @override
  String get nicknameOffline =>
      'Нет связи. Ник сохраняется только с интернетом';

  @override
  String get nicknameRemove => 'Убрать ник';

  @override
  String get nicknameAdd => 'Добавить ник';

  @override
  String get nicknameAddHint => 'Чтобы вас находили без номера';

  @override
  String get nicknameCopy => 'Скопировать ник';

  @override
  String get nicknameCopied => 'Ник скопирован';

  @override
  String get joinCodeHint => 'Вас пригласили в группу';

  @override
  String get joinCodeHelp =>
      'Код даёт администратор группы. Регистр букв не важен.';

  @override
  String chatPicked(int count) {
    return 'Выбрано: $count';
  }

  @override
  String chatTtlMinutes(int minutes) {
    return '$minutes мин';
  }

  @override
  String get chatCopied => 'Скопировано';

  @override
  String get incognitoRuleJournal => 'Не попадает в журнал и отчёты';

  @override
  String get signInCodeWhatsapp => 'Код из WhatsApp';

  @override
  String get signInCodeFromWhatsapp => 'Код пришёл в чат WhatsApp';

  @override
  String get signInOr => 'или';

  @override
  String get signInClose => 'Закрыть вход';

  @override
  String get signInErrorPhoneTaken =>
      'Этот номер уже есть в Ordo. Войдите по нему';

  @override
  String get signInShopTitle => 'Откройте магазин';

  @override
  String get signInShopSubtitle =>
      'Войдите удобным способом. Дальше — ваши данные и название магазина.';

  @override
  String get phoneLinkTitle => 'Ваш телефон';

  @override
  String get phoneLinkAbout =>
      'По нему вам пишут покупатели и входит команда. Подтвердите номер кодом.';

  @override
  String get phoneLinkSend => 'Получить код';

  @override
  String get phoneLinkConfirm => 'Подтвердить';

  @override
  String get gateBook => 'Чтобы забронировать';

  @override
  String get gateTorg => 'Чтобы начать торг';

  @override
  String get gateSell => 'Чтобы продать телефон';

  @override
  String get gateChat => 'Чтобы написать магазину';

  @override
  String get gateOrders => 'Ваши брони и покупки';

  @override
  String get gatePassport => 'Чтобы проверить телефон';

  @override
  String get gateSubtitle => 'Войдите за минуту — и вернётесь ровно сюда.';

  @override
  String get gateSignIn => 'Войти';

  @override
  String get guestAccount => 'Войти или открыть магазин';

  @override
  String get guestShopTitle => 'Откройте свой магазин';

  @override
  String get guestShopStock => 'Склад и касса по IMEI, работают без интернета';

  @override
  String get guestShopMarket => 'Ваши товары сразу видны в Маркете';

  @override
  String get guestShopTeam => 'Продавцы, долги и отчёт за день';

  @override
  String get guestShopOpen => 'Открыть магазин';

  @override
  String get guestSignIn => 'Войти';

  @override
  String get guestSignInHint =>
      'Уже есть магазин или хотите покупать — вход один.';

  @override
  String get guestChatsTitle => 'Чаты с магазинами';

  @override
  String get guestChatsHint => 'Спросите о товаре — ответ придёт сюда';

  @override
  String get guestOrdersTitle => 'Брони и покупки';

  @override
  String get nicknameFree => 'Свободен';

  @override
  String get nicknameIdeas => 'Свободны:';

  @override
  String get sellerPersonTitle => 'О вас';

  @override
  String get sellerPersonSubtitle => 'Так вас увидят покупатели и команда.';

  @override
  String get sellerFullName => 'Фамилия, имя, отчество';

  @override
  String get sellerFullNameHint => 'Осмонов Азамат Бакытович';

  @override
  String get sellerPhoneAdd => 'Добавить номер';

  @override
  String get sellerPhoneConfirmed => 'Номер подтверждён';

  @override
  String get sellerNicknameLater =>
      'Ник не обязателен: добавите и поменяете в настройках.';

  @override
  String get welcomeSkip => 'Пропустить';

  @override
  String get welcomeStart => 'Смотреть Маркет';

  @override
  String get welcomeShop => 'У меня магазин';

  @override
  String get welcomeBrandText => 'Магазины техники Бишкека — в одном телефоне';

  @override
  String get welcomeMarketTitle => 'Цены рядом';

  @override
  String get welcomeMarketText =>
      'Один и тот же телефон в разных магазинах. Видно, где дешевле и где он есть сейчас.';

  @override
  String get welcomeTorgTitle => 'Назовите свою цену';

  @override
  String get welcomeTorgText =>
      'В Ordo Торге магазины отвечают вам сами. Остаётся выбрать.';

  @override
  String get welcomeShopA => 'ЦУМ';

  @override
  String get welcomePriceA => '52 900 сом';

  @override
  String get welcomeShopB => 'Old Bishkek';

  @override
  String get welcomePriceB => '51 500 сом';

  @override
  String get welcomeYou => 'Вы';

  @override
  String get welcomeAsk => 'Возьму за 50 000';

  @override
  String get welcomeAnswer => 'Отдам за 50 500';

  @override
  String signInWith(String name) {
    return 'Войти через $name';
  }

  @override
  String signInErrorProviderOff(String name) {
    return 'Вход через $name ещё не подключён';
  }

  @override
  String get signInDemoCode => 'Демо-код';

  @override
  String get signInDemoHint => 'Нажмите на код, чтобы войти';

  @override
  String get signInDemoSubtitle =>
      'Введите свой номер. Код появится прямо под ним.';
}

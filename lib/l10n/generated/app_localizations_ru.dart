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
  String get signInTitle => 'Вход по номеру';

  @override
  String get signInPhoneLabel => 'Номер телефона';

  @override
  String get signInPhoneHint => '555 12 34 56';

  @override
  String get signInRequestCode => 'Получить код';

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
  String get catalogTitle => 'Каталог';

  @override
  String get catalogEmpty => 'Товаров пока нет';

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
  String catalogVariants(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count варианта',
      many: '$count вариантов',
      few: '$count варианта',
      one: '$count вариант',
    );
    return '$_temp0';
  }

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
  String get catalogAllCategories => 'Все';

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
  String get receiptModeBarcode => 'Штрихкод';

  @override
  String get receiptModeImei => 'IMEI';

  @override
  String get receiptManualCode => 'Штрихкод вручную';

  @override
  String get receiptManualImei => 'IMEI вручную';

  @override
  String get receiptModelHint => 'Отсканируйте коробку или выберите модель';

  @override
  String get receiptPickModel => 'Выбрать модель';

  @override
  String get receiptFound => 'Найдено в каталоге';

  @override
  String get receiptNewImei => 'Новый IMEI · выберите модель';

  @override
  String get receiptUnknown => 'Код не найден в каталоге';

  @override
  String receiptErrorImeiInStock(String imei) {
    return 'IMEI $imei уже на складе';
  }

  @override
  String get receiptErrorImeiInBatch => 'Этот IMEI уже в приходе';

  @override
  String get receiptErrorBadImei =>
      'Это не IMEI: 15 цифр с верной контрольной цифрой';

  @override
  String get receiptErrorNeedsImei => 'У телефона должен быть IMEI';

  @override
  String get receiptErrorNoLocation =>
      'Нет точки для прихода. Дождитесь синхронизации';

  @override
  String get receiptErrorEmpty => 'Приход пустой';

  @override
  String receiptRetail(String price) {
    return 'Розница $price';
  }

  @override
  String get receiptCost => 'Закупка, сом';

  @override
  String get receiptAddToStock => 'Добавить на склад';

  @override
  String get receiptCreateProduct => 'Создать товар';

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
  String get unitSell => 'Продать';

  @override
  String get commonSave => 'Сохранить';

  @override
  String get cashierTitle => 'Новая продажа';

  @override
  String get cashierHold => 'Отложить чек';

  @override
  String get cashierHeld => 'Отложенные чеки';

  @override
  String get cashierSearch => 'Название, штрихкод или IMEI';

  @override
  String get cashierScan => 'Сканировать';

  @override
  String get cashierEmpty => 'Отсканируйте товар или найдите его поиском';

  @override
  String get cashierAddTradeIn => 'Добавить trade-in';

  @override
  String get cashierEditTradeIn => 'Изменить trade-in';

  @override
  String get cashierPayment => 'Способ оплаты';

  @override
  String get cashierPickCustomer => 'Выберите покупателя';

  @override
  String get cashierDebt => 'Долг';

  @override
  String get cashierInstallment => 'Рассрочка';

  @override
  String get cashierToPay => 'К оплате';

  @override
  String get cashierComplete => 'Провести продажу';

  @override
  String get cashierNotFound => 'Товар не найден';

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
  String cashierTradeInSum(String amount) {
    return 'Trade-in $amount';
  }

  @override
  String cashierGoods(String amount) {
    return 'Товары $amount';
  }

  @override
  String cashierDiscount(String amount) {
    return 'Скидка $amount';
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
  String get saleDoneTitle => 'Продажа проведена';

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
  String get debtsTitle => 'Долги и рассрочки';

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
  String get debtsToReceive => 'К получению';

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
  String get debtStatusOk => 'В графике';

  @override
  String debtSteps(int paid, int total) {
    return '$paid из $total платежей';
  }

  @override
  String debtNextDue(String date) {
    return 'Следующий платёж $date';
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
  String get homeMorning => 'Доброе утро';

  @override
  String get homeDay => 'Добрый день';

  @override
  String get homeEvening => 'Добрый вечер';

  @override
  String get homeToday => 'Сегодня';

  @override
  String get homeWeek => 'Неделя';

  @override
  String get homeRevenue => 'Выручка';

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
  String homeVsLastWeek(String pct) {
    return '$pct к прошлой неделе';
  }

  @override
  String get homeSale => 'Продажа';

  @override
  String get homeReceipt => 'Приход';

  @override
  String get homeTradeIn => 'Trade-in';

  @override
  String get homeDebts => 'Долги';

  @override
  String get homeControl => 'Контроль смены';

  @override
  String get homeControlEmpty => 'Всё спокойно: нарушений нет';

  @override
  String get homeAllLocations => 'Все точки';

  @override
  String get alertSerialSoldTwice => 'Телефон продан дважды';

  @override
  String get alertSaleCancelled => 'Отмена чека после оплаты';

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
  String get navHome => 'Главная';

  @override
  String get navCashier => 'Касса';

  @override
  String get navStock => 'Склад';

  @override
  String get navDebts => 'Долги';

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
  String get torgOffersShort => 'предл.';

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
    return 'Забронировать · $price';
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
  String get shiftCounted => 'Насчитали наличных';

  @override
  String get shiftCountHint =>
      'Пересчитайте наличные в кассе. Сумму, которая должна быть, приложение посчитает само.';

  @override
  String get shiftExpected => 'Должно быть';

  @override
  String get shiftBalanced => 'Касса сошлась';

  @override
  String get shiftMismatch => 'Расхождение в кассе';

  @override
  String get shiftShort => 'Недостача';

  @override
  String get shiftOver => 'Излишек';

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
  String get ocrButton => 'IMEI камерой: наклейка или экран *#06#';

  @override
  String get ocrNotFound => 'IMEI не найден. Снимите наклейку ближе и ровнее';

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
  String get ocrFromPhoto => 'Сфотографировать';

  @override
  String get ocrLiveHint =>
      'Наведите на наклейку, коробку или экран телефона с *#06#';

  @override
  String get ocrLiveFound => 'Найдено. Второй IMEI ищу — или нажмите «Готово»';

  @override
  String ocrLiveDone(int count) {
    return 'Готово: $count IMEI';
  }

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
  String get navGoods => 'Товары';

  @override
  String get navMoney => 'Деньги';

  @override
  String get navPeople => 'Люди';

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
  String get homeRevenueWeek => 'Выручка за 7 дней';

  @override
  String get homeProfitShort => 'прибыль';

  @override
  String get homeChecksShort => 'продаж';

  @override
  String get homeAverageShort => 'чек';

  @override
  String get homeCashOk => 'Касса сходится до сома';

  @override
  String homeCashExpected(String amount) {
    return 'в кассе должно быть $amount';
  }

  @override
  String homeShiftSince(String name, String time) {
    return '$name на смене с $time';
  }

  @override
  String get homeShiftNobody => 'Смена открыта';

  @override
  String get homeNoShift => 'Смена не открыта';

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
  String get homeDetails => 'Подробнее';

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
  String get peopleCloseShift => 'Закрыть смену';

  @override
  String get peopleOpenShift => 'Открыть смену';

  @override
  String get peopleTeam => 'Команда';

  @override
  String get peopleAlerts => 'Тревоги';

  @override
  String get peopleJournal => 'Журнал';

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
  String homeShiftOpenSince(String time) {
    return 'смена с $time';
  }

  @override
  String get homeSwitchWeek => 'Показать за 7 дней';

  @override
  String get homeSwitchToday => 'Показать за сегодня';

  @override
  String get currencySom => 'сом';

  @override
  String cashierLinesCount(int count) {
    return 'Чек · $count поз.';
  }

  @override
  String get cashierAim => 'Наведите на штрихкод или IMEI';

  @override
  String get cashierPayDrag => 'Оплата · тяните разделитель';

  @override
  String cashierChange(String amount) {
    return 'сдача $amount';
  }

  @override
  String get cashierActionHint => 'Товар или действие';

  @override
  String get cashierCustomerChip => 'Клиент';

  @override
  String get cashierDiscountChip => 'Скидка';

  @override
  String get cashierDebtChip => 'В долг';

  @override
  String get cashierTradeInChip => 'Trade-in';

  @override
  String get cashierSubmit => 'Провести';

  @override
  String get cashierClose => 'Закрыть кассу';

  @override
  String get cashierCameraOff => 'Камера выключена. Нажмите, чтобы включить';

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
  String get salePrint => 'Распечатать';

  @override
  String get goodsTitle => 'Товары';

  @override
  String goodsSummary(String count, String amount) {
    return '$count шт. · на $amount';
  }

  @override
  String goodsCount(int count) {
    return '$count шт.';
  }

  @override
  String get goodsFilterAll => 'Все';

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
  String get goodsBadgeOut => 'Ноль';

  @override
  String get goodsBadgeStale => 'Залежался';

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
  String get reportsByDay => 'По дням';

  @override
  String get moneyPaymentsDue => 'Платежи';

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
  String get signInSubtitle =>
      'Пришлём код в SMS. Пароль не нужен — ни вам, ни продавцам.';

  @override
  String get signInWordmark => 'ordo';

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
      'Нажимая «Войти», вы принимаете условия и политику данных';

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
  String get reportsTopProducts => 'Что продаётся';

  @override
  String get reportsTopSellers => 'Продавцы';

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
  String receiptBatchCount(int count) {
    return 'Пачка · $count шт';
  }

  @override
  String get receiptScannedNext => 'Считано. Наводите на следующую коробку';

  @override
  String get receiptAimImei => 'Наведите на IMEI на коробке';

  @override
  String get receiptAimBarcode => 'Наведите на штрихкод товара';

  @override
  String get receiptTitle => 'Приход';

  @override
  String get receiptTitleImei => 'Приход по IMEI';

  @override
  String get receiptEmptyHint =>
      'Сканируйте коробки подряд: каждая встанет в список';

  @override
  String receiptMore(int count) {
    return 'и ещё $count · все на проверке';
  }

  @override
  String get receiptManualEntry => 'Ввести вручную';

  @override
  String get receiptManualAdd => 'Добавить';

  @override
  String receiptDone(int count) {
    return 'Готово · $count';
  }

  @override
  String get receiptRepeatTitle => 'Уже на складе';

  @override
  String get receiptErrorTitle => 'Не добавлено';

  @override
  String get receiptRepeat => 'Повтор';

  @override
  String receiptImeiTail(String tail) {
    return '…$tail';
  }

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
  String get receiptReviewReady => 'Всё верно';

  @override
  String get receiptReviewCheck => 'Проверить';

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
  String marketLiveStock(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count магазинах',
      one: '$count магазине',
    );
    return 'Живое наличие в $_temp0';
  }

  @override
  String get marketPopular => 'Чаще всего ищут';

  @override
  String get marketResults => 'Нашли';

  @override
  String get marketSellOwn => 'Продать свой';

  @override
  String get marketTradeInTitle => 'Оценить телефон для trade-in';

  @override
  String get marketTradeInHint => 'Магазины назовут цену, без поездки';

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
  String marketPriceRange(String from, String to) {
    return '$from – $to';
  }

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
  String marketBookFor(String price) {
    return 'Забронировать за $price';
  }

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
  String get chatFilterAll => 'Все';

  @override
  String get chatFilterClients => 'Клиенты';

  @override
  String get chatFilterTeam => 'Команда';

  @override
  String get chatEmpty => 'Пока нет переписки';

  @override
  String get chatEmptyHint =>
      'Напишите коллеге или дождитесь покупателя из Market';

  @override
  String get chatEmptyBuyerHint =>
      'Напишите магазину со страницы магазина или брони';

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
  String get chatDirect => 'Личный';

  @override
  String get chatGroupName => 'Название группы';

  @override
  String get chatGroupNameHint => 'Например, Смена ЦУМ';

  @override
  String get chatMyTeam => 'Моя команда';

  @override
  String get chatNoContacts => 'В команде пока никого';

  @override
  String get chatNoContactsHint => 'Пригласите продавца в «Люди»';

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
}

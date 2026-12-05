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
  String get syncStatusOffline => 'Нет связи, работаем локально';

  @override
  String syncStatusOfflinePending(int count) {
    return 'Нет связи. Ждут отправки: $count';
  }

  @override
  String syncStatusSending(int count) {
    return 'Отправляем изменения: $count';
  }

  @override
  String get signInTitle => 'Вход';

  @override
  String get signInPhoneLabel => 'Номер телефона';

  @override
  String get signInPhoneHint => '0555 123 456';

  @override
  String get signInRequestCode => 'Получить код';

  @override
  String signInCodeSent(String phone) {
    return 'Код отправлен на $phone';
  }

  @override
  String get signInCodeLabel => 'Код из SMS';

  @override
  String get signInSubmit => 'Войти';

  @override
  String get signInChangePhone => 'Изменить номер';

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
  String get onboardingSubtitle => 'Пара полей, и можно работать';

  @override
  String get onboardingOwnerName => 'Ваше имя';

  @override
  String get onboardingShopName => 'Название магазина';

  @override
  String get onboardingShopNameHint => 'Мобильный мир';

  @override
  String get onboardingNiche => 'Чем торгуете';

  @override
  String onboardingNicheSoon(String niche) {
    return '$niche — скоро';
  }

  @override
  String get nicheElectronics => 'Техника и аксессуары';

  @override
  String get nicheClothing => 'Одежда';

  @override
  String get nicheMarket => 'Рынок';

  @override
  String get nicheGrocery => 'Продукты';

  @override
  String get onboardingLocationName => 'Первая точка';

  @override
  String get onboardingLocationNameHint => 'ЦУМ, 2 этаж, место 45';

  @override
  String get onboardingLocationAddress => 'Адрес (необязательно)';

  @override
  String get onboardingCreate => 'Создать магазин';

  @override
  String get onboardingCreating => 'Создаём магазин';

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
  String receiptAddedCount(int count) {
    return 'Приход · добавлено $count';
  }

  @override
  String receiptLocation(String name) {
    return 'Точка: $name';
  }

  @override
  String get receiptModeBarcode => 'Штрихкод';

  @override
  String get receiptModeImei => 'IMEI';

  @override
  String get receiptManualCode => 'Штрихкод вручную';

  @override
  String get receiptManualImei => 'IMEI вручную';

  @override
  String get receiptModel => 'Модель для IMEI';

  @override
  String get receiptModelHint => 'Отсканируйте коробку или выберите модель';

  @override
  String get receiptPickModel => 'Выбрать модель';

  @override
  String get receiptChangeModel => 'Сменить';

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
  String receiptPost(int count) {
    return 'Провести приход · $count';
  }

  @override
  String get receiptPosting => 'Проводим';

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
}

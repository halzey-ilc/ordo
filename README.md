<p align="center">
  <img src="docs/assets/banner.png" alt="Ordo — магазин и Маркет в одном телефоне" width="100%">
</p>

<p align="center">
  <img alt="Flutter 3.50" src="https://img.shields.io/badge/Flutter-3.50-02569B?logo=flutter&logoColor=white">
  <img alt="Dart 3.14" src="https://img.shields.io/badge/Dart-3.14-0175C2?logo=dart&logoColor=white">
  <img alt="Android" src="https://img.shields.io/badge/Android-first-3DDC84?logo=android&logoColor=white">
  <img alt="iOS" src="https://img.shields.io/badge/iOS-ready-000000?logo=apple&logoColor=white">
  <img alt="Supabase" src="https://img.shields.io/badge/Supabase-Postgres-3FCF8E?logo=supabase&logoColor=white">
  <img alt="PowerSync" src="https://img.shields.io/badge/PowerSync-offline--first-0B4A45">
  <img alt="Riverpod 3" src="https://img.shields.io/badge/Riverpod-3-0B4A45">
</p>

<p align="center">
  <b>Учёт по IMEI, касса без интернета, trade-in, долги и рассрочки, контроль продавцов<br>
  и отчёт владельцу. Для магазинов техники Бишкека: ЦУМ и Old Bishkek.</b>
</p>

<p align="center">
  <a href="#возможности">Возможности</a> ·
  <a href="#экраны">Экраны</a> ·
  <a href="#архитектура">Архитектура</a> ·
  <a href="#запуск">Запуск</a> ·
  <a href="docs/PRODUCT.md">Продуктовое ТЗ</a> ·
  <a href="docs/adr">Решения</a>
</p>

---

## Зачем

В магазине техники деньги теряются в мелочах: телефон продали, а по учёту он
лежит; продавец отменил чек после оплаты; trade-in принят «на глаз»; долг
клиента записан в тетради. Ordo закрывает это одним приложением, которое
продавец осваивает за 15 минут, а владелец открывает утром и за 10 секунд
понимает, всё ли в порядке.

Три правила, на которых построено всё остальное:

1. **Деньги и остатки всегда сходятся.** Остаток не редактируется, он
   считается из движений. Ни одной потерянной продажи, ни одного дубля.
2. **Касса не ждёт интернет.** Продажа пишется в базу на телефоне и уходит на
   сервер, когда появится связь.
3. **Одно главное действие на экран.** Продажа целиком — 2–3 нажатия.

## Возможности

| | |
| --- | --- |
| **Касса** | Скан штрихкода и IMEI камерой, разделение оплаты ползунком (наличные, МБанк, О!Деньги, карта), скидка в пределах лимита, продажа в долг, чек в WhatsApp, возврат за 5 секунд |
| **Склад** | Приход пачкой со скана, проверка закупочных цен, перемещения между точками, списание с причиной, ревизия с живым итогом недостачи и излишка |
| **Телефоны по IMEI** | IMEI проверяется по алгоритму Луна, у каждого телефона история: приход, продажа, trade-in, гарантия |
| **Trade-in и обмен** | Приём телефона в зачёт с батареей и состоянием, обмен в одном чеке |
| **Деньги** | Долги и рассрочки с графиком, «Напомнить» в WhatsApp, расходы, курс доллара |
| **Контроль** | Открытие и закрытие смены со сверкой кассы, тревоги владельцу: отмена после оплаты, скидка выше лимита, расхождение в кассе |
| **Отчёты** | Выручка, прибыль, средний чек за день, неделю, месяц; что продаётся и кто продаёт |
| **Команда** | Роли владелец, администратор, продавец; продавец не видит закупку и прибыль, это закрыто на сервере |
| **Ordo Market** | Открывается без регистрации: живая витрина всех магазинов, поиск, сравнение цен, бронь с кодом, гарантии покупателя, паспорт телефона по IMEI |
| **Ordo Торг** | Покупатель говорит, что ищет, — магазины за минуту предлагают цену; агент магазина отвечает сам в пределах правил владельца |
| **Чаты** | Личные и групповые чаты команды, чат покупателя с магазином; сообщения уходят и без сети |

## Экраны

<table>
  <tr>
    <td align="center"><img src="docs/assets/screens/welcome.png" width="190"><br><sub>Первый запуск</sub></td>
    <td align="center"><img src="docs/assets/screens/market.png" width="190"><br><sub>Маркет</sub></td>
    <td align="center"><img src="docs/assets/screens/torg_live.png" width="190"><br><sub>Торг</sub></td>
    <td align="center"><img src="docs/assets/screens/signin.png" width="190"><br><sub>Вход</sub></td>
  </tr>
  <tr>
    <td align="center"><img src="docs/assets/screens/home.png" width="190"><br><sub>Сегодня</sub></td>
    <td align="center"><img src="docs/assets/screens/cashier.png" width="190"><br><sub>Касса</sub></td>
    <td align="center"><img src="docs/assets/screens/done.png" width="190"><br><sub>Продано</sub></td>
    <td align="center"><img src="docs/assets/screens/goods.png" width="190"><br><sub>Склад</sub></td>
  </tr>
  <tr>
    <td align="center"><img src="docs/assets/screens/market_product.png" width="190"><br><sub>Товар и магазины</sub></td>
    <td align="center"><img src="docs/assets/screens/guest.png" width="190"><br><sub>Профиль гостя</sub></td>
    <td align="center"><img src="docs/assets/screens/sign_up.png" width="190"><br><sub>Регистрация магазина</sub></td>
    <td align="center"><img src="docs/assets/screens/ai_home.png" width="190"><br><sub>Помощник ИИ</sub></td>
  </tr>
  <tr>
    <td align="center"><img src="docs/assets/screens/analytics.png" width="190"><br><sub>Аналитика</sub></td>
    <td align="center"><img src="docs/assets/screens/money.png" width="190"><br><sub>Деньги</sub></td>
    <td align="center"><img src="docs/assets/screens/reports.png" width="190"><br><sub>Отчёты</sub></td>
    <td align="center"><img src="docs/assets/screens/people.png" width="190"><br><sub>Люди</sub></td>
  </tr>
  <tr>
    <td align="center"><img src="docs/assets/screens/unit.png" width="190"><br><sub>История по IMEI</sub></td>
    <td align="center"><img src="docs/assets/screens/receipt.png" width="190"><br><sub>Приход</sub></td>
    <td align="center"><img src="docs/assets/screens/count.png" width="190"><br><sub>Ревизия</sub></td>
    <td align="center"><img src="docs/assets/screens/chat_client.png" width="190"><br><sub>Чат с покупателем</sub></td>
  </tr>
</table>

Дизайн (ADR 0007): бирюза «Көк» `#0B4A45`, шафран `#F6B40E` для одного
главного действия на экран, шрифт Onest. Ordo Торг — тёмное табло с янтарём.

## Платформы

| Платформа | Статус |
| --- | --- |
| **Android** | Основная. Проверяем на недорогих телефонах: холодный старт до 2 с, скан до 300 мс, 60 fps |
| **iOS** | Код кроссплатформенный с первого дня: системные жесты, Apple Vision для скана. Сборка для App Store — облачная |
| **Web** | [halzey-ilc.github.io/ordo](https://halzey-ilc.github.io/ordo/) — то же приложение для показа, в том числе на iPhone. Без записи голоса и распознавания текста с фото |

## Архитектура

Clean Architecture + MVVM, разбивка по фичам. `domain` — чистый Dart без
Flutter и сервера, экраны говорят только с ViewModel.

```mermaid
flowchart LR
  subgraph Device["Телефон"]
    UI["Экраны<br/>Flutter"] --> VM["ViewModel<br/>Riverpod"]
    VM --> D["domain<br/>сущности и use case'ы"]
    R["data<br/>репозитории"] --> D
    R --> DB[("SQLite<br/>PowerSync")]
    DB --> Q["Очередь<br/>документов"]
  end
  subgraph Cloud["Сервер"]
    PS["PowerSync<br/>Sync Streams"]
    SB["Supabase<br/>Postgres + RLS"]
  end
  Q -- "post_sale, post_receipt, ..." --> SB
  SB -- "логическая репликация" --> PS
  PS -- "только свои данные" --> DB
```

- **Офлайн по умолчанию.** Касса читает и пишет только локальную базу.
  Продажа, приход, сообщение в чате — это документ в очереди; сервер проводит
  его одной транзакцией. Каждая запись получает UUID на устройстве, поэтому
  повтор после обрыва связи не создаёт дубль.
- **Права на сервере, а не в приложении.** Политики RLS в Postgres и правила
  синхронизации PowerSync решают, что попадает на телефон. Закупочные цены и
  прибыль продавцу не синхронизируются вовсе.
- **Деньги — целые тыйыны.** Тип `Money` с валютой, никаких `double`.
  Сложить сомы с долларами без курса нельзя.
- **Остатки из движений.** Любое изменение остатка — запись в
  `stock_movements`; себестоимость фиксируется в строке чека в момент продажи.

```
lib/
  core/            Money, Imei, Result, утилиты
  design_system/   токены F и базовые виджеты
  features/
    <фича>/
      domain/        сущности, интерфейсы, use case'ы
      data/          PowerSync и Supabase, мапперы
      presentation/  экраны и ViewModel
  app/             роутинг, тема, точка входа
supabase/
  migrations/      SQL-миграции, только вперёд
  tests/           pgTAP: права, документы, синхронизация
powersync/         правила синхронизации
docs/              ТЗ и решения (ADR)
```

## Стек

| Слой | Технологии |
| --- | --- |
| Приложение | Flutter, Dart 3.14, Riverpod 3 с кодогенерацией, go_router, very_good_analysis |
| Локальная база | PowerSync (SQLite на устройстве) |
| Сервер | Supabase: Postgres, Auth по телефону, Storage; логика в SQL-функциях |
| Скан | mobile_scanner (ML Kit / Apple Vision), распознавание IMEI с экрана |
| Тесты | flutter_test, mocktail, pgTAP |

## Качество

- Перед каждым коммитом: `dart format`, `flutter analyze` (строгий набор,
  предупреждения равны ошибкам), `flutter test`.
- Тесты приложения: domain и core целиком (Money, Imei, продажа, возврат,
  trade-in, долги, остатки), репозитории на настоящей SQLite.
- Тесты базы на pgTAP: права продавца и владельца, проведение документов,
  повтор операции, окно синхронизации.

## Запуск

Нужен Flutter 3.50 и Docker для локального сервера.

```sh
flutter pub get
flutter run                                     # без сервера: витрина компонентов
flutter run --dart-define-from-file=env/dev.json
```

Сервер локально.

На Маке всё работает в Linux-виртуалке Colima (ADR 0004): Flutter, Supabase
CLI и Docker. Порты 54321 и 8080 видны на `127.0.0.1` Мака.

```sh
tool/powersync.sh setup   # один раз: ключ подписи JWT
tool/supabase.sh start
tool/supabase.sh db reset # схема и демо-данные
tool/powersync.sh up
tool/vm.sh flutter test   # любая команда в папке проекта внутри виртуалки
```

На Windows (Docker в WSL, ADR 0001 и 0003):

```powershell
.\tool\powersync.ps1 setup
.\tool\supabase.ps1 start
.\tool\supabase.ps1 db reset
.\tool\powersync.ps1 up
```

WSL останавливает Docker, когда в нём нет ни одного процесса: держите открытым
окно `wsl -d Ubuntu-24.04`, пока работаете.

Телефон по USB достаёт сервер через `adb reverse`:

```sh
adb reverse tcp:54321 tcp:54321
adb reverse tcp:8080 tcp:8080
flutter run --dart-define-from-file=env/dev.json
```

Вход: номер `0555 000 001` (владелец) или `0555 000 002` (продавец, точка ЦУМ),
код `123456`. Это тестовые номера из `supabase/seed.sql`, SMS не отправляются.
Номера `0555 000 004`–`006` свободны: с ними можно зарегистрировать новый
магазин или войти по коду приглашения (владелец: «Команда» в каталоге).

Демо-вход по любому номеру, пока SMS не подключены: код виден под номером.
Локально, один раз после `db reset`:

```sh
docker exec -i supabase_db_ordo psql -U postgres < supabase/demo/demo_sign_in.sql
```

Включает его `AUTH_DEMO` в `env/dev.json`; в prod-сборке он не работает.
С ним любой войдёт под чужим номером, поэтому в облаке он включён только пока
там демо-данные (ADR 0018). Перед настоящими данными его нужно убрать.

Сборка prod: `--dart-define-from-file=env/prod.json`. В `env/*.json` лежат
только несекретные значения; ключи хранятся в `.env` и в репозиторий не попадают.

### Облако и сайт

Демо-сервер в облаке: телефону не нужны ни ноутбук, ни кабель. Адреса лежат в
`env/cloud.json` (как `env/dev.json`, но с адресами проекта), пароли — в
`.env.cloud`; оба файла вне git.

```sh
flutter run --dart-define-from-file=env/cloud.json
tool/supabase.sh db push --remote --yes    # новые миграции в облако
tool/publish_web.sh                        # собрать и выложить сайт
tool/publish_apk.sh --publish              # APK в GitHub Releases
tool/powersync_deploy.sh --apply           # правила синхронизации в облако
tool/telegram_setup.sh                     # бот Telegram (токен в .env.cloud)
tool/make_release_key.sh                   # постоянный ключ подписи (один раз)
tool/backup_db.sh                          # резервная копия облачной базы
```

На iPhone: открыть сайт в Safari, «Поделиться» -> «На экран „Домой“».

Решение: [ADR 0018](docs/adr/0018-cloud-demo-and-web-version.md).

### Вход: WhatsApp, Telegram, Google

Локально работают тестовые номера `996555000001`–`996555000006`, код `123456`.
В облаке Supabase подключает владелец; секреты вводятся только там:

1. **WhatsApp.** Authentication -> Providers -> Phone: Twilio Verify с каналом
   WhatsApp. Без него код уйдёт обычным SMS.
2. **Google.** Google Cloud -> OAuth client (Web), адрес возврата
   `https://<проект>.supabase.co/auth/v1/callback`; Client ID и Secret — в
   Providers -> Google.
3. **Telegram.** BotFather -> Login Widget -> OpenID Connect, тот же адрес
   возврата. Свой OIDC-провайдер с именем `custom:telegram`, issuer
   `https://oauth.telegram.org`, scopes `openid profile`, почта не обязательна.
4. URL Configuration -> Redirect URLs: `kg.ordo.ordo://login-callback`.
5. В `env/prod.json` поставить `AUTH_GOOGLE` и `AUTH_TELEGRAM` в `true`:
   до этого кнопок в рабочей сборке нет.

Решение: [ADR 0017](docs/adr/0017-guest-market-and-sign-in.md).

### Кодогенерация

После изменения провайдеров (`@riverpod`), моделей или строк:

```sh
dart run build_runner build -d
flutter gen-l10n
```

Сгенерированные файлы (`*.g.dart`, `lib/l10n/generated/`) коммитим, чтобы
проект собирался сразу после клонирования.

### Проверки перед коммитом

```sh
dart format lib test
flutter analyze
flutter test
tool/supabase.sh test db
```

## Дорожная карта

- [x] Касса, склад, IMEI, trade-in, обмен, возвраты
- [x] Долги и рассрочки, смены и сверка кассы, тревоги владельцу
- [x] Отчёты, команда и роли
- [x] Ordo Market, Ordo Торг, паспорт телефона
- [x] Чаты команды и покупателей
- [ ] Накладная по фото и агент заявок
- [ ] Отчёт владельцу в Telegram
- [ ] QR-оплата брони в Market
- [ ] Группы продавцов этажа с обменом товаром
- [ ] Сборка iOS в облаке и публикация в сторах
- [ ] Новые ниши: одежда, рынки, продукты

## Документы

- [Продуктовое ТЗ](docs/PRODUCT.md)
- [Решения (ADR)](docs/adr)
- [Правила проекта](CLAUDE.md)

## Лицензия

Проприетарный код. Все права защищены.

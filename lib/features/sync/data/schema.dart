import 'package:powersync/powersync.dart';

/// Локальная схема SQLite. Повторяет колонки таблиц сервера, которые нужны
/// приложению; `id` PowerSync добавляет сам.
///
/// Типы: uuid, даты и jsonb — text; bigint и boolean — integer (1/0).
const ordoSchema = Schema([
  Table(
    'unit_photos',
    [
      Column.text('org_id'),
      Column.text('serial_unit_id'),
      Column.text('path'),
      Column.integer('is_box'),
      Column.text('created_at'),
    ],
    indexes: [
      Index('unit', [IndexedColumn('serial_unit_id')]),
    ],
  ),
  Table('organizations', [
    Column.text('name'),
    Column.text('niche'),
    Column.text('base_currency'),
    Column.text('timezone'),
    Column.text('created_at'),
    Column.text('updated_at'),
  ]),
  Table('locations', [
    Column.text('org_id'),
    Column.text('name'),
    Column.text('address'),
    Column.integer('is_active'),
    Column.text('created_at'),
    Column.text('updated_at'),
  ]),
  Table('profiles', [
    Column.text('full_name'),
    Column.text('phone'),
    Column.text('avatar_path'),
    Column.integer('show_to_shops'),
    Column.text('account_kind'),
    Column.integer('findable_by_phone'),
    Column.text('nickname'),
    Column.text('created_at'),
    Column.text('updated_at'),
  ]),
  Table(
    'memberships',
    [
      Column.text('org_id'),
      Column.text('user_id'),
      Column.text('role'),
      Column.text('permissions'),
      Column.integer('is_active'),
      Column.text('created_at'),
      Column.text('updated_at'),
    ],
    indexes: [
      Index('user', [IndexedColumn('user_id')]),
    ],
  ),
  Table('membership_locations', [
    Column.text('org_id'),
    Column.text('membership_id'),
    Column.text('location_id'),
    Column.text('created_at'),
  ]),
  Table('categories', [
    Column.text('org_id'),
    Column.text('parent_id'),
    Column.text('name'),
    Column.integer('sort_order'),
    Column.text('archived_at'),
    Column.text('created_at'),
    Column.text('updated_at'),
  ]),
  Table(
    'products',
    [
      Column.text('org_id'),
      Column.text('category_id'),
      Column.text('name'),
      Column.text('brand'),
      Column.text('tracking'),
      Column.text('attributes'),
      Column.text('photo_path'),
      Column.text('archived_at'),
      Column.text('created_by'),
      Column.text('created_at'),
      Column.text('updated_at'),
    ],
    indexes: [
      Index('org_name', [IndexedColumn('org_id'), IndexedColumn('name')]),
    ],
  ),
  Table(
    'product_variants',
    [
      Column.text('org_id'),
      Column.text('product_id'),
      Column.text('name'),
      Column.text('sku'),
      Column.text('barcode'),
      Column.text('attributes'),
      Column.text('price_currency'),
      Column.integer('sale_price_minor'),
      Column.integer('min_price_minor'),
      Column.integer('warranty_months'),
      Column.text('archived_at'),
      Column.text('created_by'),
      Column.text('created_at'),
      Column.text('updated_at'),
    ],
    indexes: [
      Index('product', [IndexedColumn('product_id')]),
      Index('barcode', [IndexedColumn('barcode')]),
    ],
  ),
  Table('custom_fields', [
    Column.text('org_id'),
    Column.text('entity'),
    Column.text('key'),
    Column.text('label'),
    Column.text('field_type'),
    Column.text('options'),
    Column.integer('is_required'),
    Column.integer('sort_order'),
    Column.text('archived_at'),
    Column.text('created_at'),
    Column.text('updated_at'),
  ]),
  Table(
    'contacts',
    [
      Column.text('org_id'),
      Column.text('kind'),
      Column.text('name'),
      Column.text('phone'),
      Column.text('note'),
      Column.text('archived_at'),
      Column.text('created_at'),
      Column.text('updated_at'),
    ],
    indexes: [
      Index('phone', [IndexedColumn('phone')]),
    ],
  ),
  Table(
    'serial_units',
    [
      Column.text('org_id'),
      Column.text('variant_id'),
      Column.text('location_id'),
      Column.text('imei1'),
      Column.text('imei2'),
      Column.text('serial_number'),
      Column.text('condition'),
      Column.integer('battery_pct'),
      Column.text('attributes'),
      Column.text('status'),
      Column.text('received_at'),
      Column.text('sold_at'),
      Column.text('created_at'),
      Column.text('updated_at'),
    ],
    indexes: [
      Index('imei1', [IndexedColumn('imei1')]),
      Index('imei2', [IndexedColumn('imei2')]),
      Index('variant', [IndexedColumn('variant_id')]),
      Index('location_status', [
        IndexedColumn('location_id'),
        IndexedColumn('status'),
      ]),
    ],
  ),
  Table(
    'stock_balances',
    [
      Column.text('org_id'),
      Column.text('location_id'),
      Column.text('variant_id'),
      Column.integer('qty'),
      Column.text('updated_at'),
    ],
    indexes: [
      Index('variant', [IndexedColumn('variant_id')]),
      Index('location_variant', [
        IndexedColumn('location_id'),
        IndexedColumn('variant_id'),
      ]),
    ],
  ),
  Table(
    'shifts',
    [
      Column.text('org_id'),
      Column.text('location_id'),
      Column.text('status'),
      Column.text('currency'),
      Column.integer('opening_cash_minor'),
      Column.integer('counted_cash_minor'),
      Column.integer('expected_cash_minor'),
      Column.text('close_reason'),
      Column.text('close_note'),
      Column.text('opened_by'),
      Column.text('opened_at'),
      Column.text('closed_by'),
      Column.text('closed_at'),
      Column.text('created_at'),
      Column.text('updated_at'),
    ],
    indexes: [
      Index('location_status', [
        IndexedColumn('location_id'),
        IndexedColumn('status'),
      ]),
    ],
  ),
  Table(
    'sales',
    [
      Column.text('org_id'),
      Column.text('location_id'),
      Column.text('shift_id'),
      Column.text('customer_id'),
      Column.text('seller_id'),
      Column.text('status'),
      Column.text('currency'),
      Column.integer('subtotal_minor'),
      Column.integer('discount_minor'),
      Column.integer('total_minor'),
      Column.text('completed_at'),
      Column.text('cancelled_at'),
      Column.text('note'),
      Column.text('created_at'),
      Column.text('updated_at'),
    ],
    indexes: [
      Index('completed', [IndexedColumn('completed_at')]),
      Index('location_completed', [
        IndexedColumn('location_id'),
        IndexedColumn('completed_at'),
      ]),
      Index('shift', [IndexedColumn('shift_id')]),
    ],
  ),
  Table(
    'sale_lines',
    [
      Column.text('org_id'),
      Column.text('sale_id'),
      Column.text('variant_id'),
      Column.text('serial_unit_id'),
      Column.integer('qty'),
      Column.text('currency'),
      Column.integer('unit_price_minor'),
      Column.integer('discount_minor'),
      Column.integer('total_minor'),
      Column.text('created_at'),
    ],
    indexes: [
      Index('sale', [IndexedColumn('sale_id')]),
    ],
  ),
  // Себестоимость строк чека: приходит только владельцу и администратору
  // с правом на финансы (поток finance).
  Table('sale_line_costs', [
    Column.text('org_id'),
    Column.integer('unit_cost_minor'),
    Column.text('currency'),
    Column.text('source'),
  ]),
  Table('serial_unit_costs', [
    Column.text('org_id'),
    Column.integer('cost_minor'),
    Column.text('currency'),
    Column.integer('fx_rate_micros'),
  ]),
  Table('variant_costs', [
    Column.text('org_id'),
    Column.integer('avg_cost_minor'),
    Column.text('currency'),
  ]),
  // Курсы организации: последний — курс по умолчанию для закупки.
  Table('fx_rates', [
    Column.text('org_id'),
    Column.text('from_currency'),
    Column.text('to_currency'),
    Column.integer('rate_micros'),
    Column.text('effective_at'),
    Column.text('source'),
    Column.text('created_by'),
  ]),
  Table(
    'payments',
    [
      Column.text('org_id'),
      Column.text('sale_id'),
      Column.text('method'),
      Column.integer('amount_minor'),
      Column.text('currency'),
      Column.text('debt_id'),
      Column.text('trade_in_id'),
      Column.text('created_at'),
    ],
    indexes: [
      Index('sale', [IndexedColumn('sale_id')]),
    ],
  ),
  Table('trade_ins', [
    Column.text('org_id'),
    Column.text('location_id'),
    Column.text('sale_id'),
    Column.text('customer_id'),
    Column.text('variant_id'),
    Column.text('serial_unit_id'),
    Column.text('imei'),
    Column.text('condition'),
    Column.integer('battery_pct'),
    Column.integer('valuation_minor'),
    Column.text('currency'),
    Column.text('created_at'),
  ]),
  Table('debts', [
    Column.text('org_id'),
    Column.text('contact_id'),
    Column.text('sale_id'),
    Column.text('location_id'),
    Column.text('kind'),
    Column.text('status'),
    Column.integer('principal_minor'),
    Column.text('currency'),
    Column.text('due_date'),
    Column.text('note'),
    Column.text('created_at'),
  ]),
  Table(
    'installment_schedule',
    [
      Column.text('org_id'),
      Column.text('debt_id'),
      Column.integer('seq'),
      Column.text('due_date'),
      Column.integer('amount_minor'),
      Column.integer('paid_minor'),
    ],
    indexes: [
      Index('debt', [IndexedColumn('debt_id')]),
    ],
  ),
  Table(
    'debt_payments',
    [
      Column.text('org_id'),
      Column.text('debt_id'),
      Column.text('shift_id'),
      Column.text('method'),
      Column.integer('amount_minor'),
      Column.text('currency'),
      Column.text('paid_at'),
    ],
    indexes: [
      Index('debt', [IndexedColumn('debt_id')]),
      Index('shift', [IndexedColumn('shift_id')]),
    ],
  ),
  Table(
    'refunds',
    [
      Column.text('org_id'),
      Column.text('sale_id'),
      Column.text('location_id'),
      Column.text('shift_id'),
      Column.text('kind'),
      Column.text('reason'),
      Column.text('method'),
      Column.integer('amount_minor'),
      Column.text('currency'),
      Column.text('created_by'),
      Column.text('created_at'),
      Column.text('exchange_sale_id'),
      Column.integer('change_minor'),
      Column.text('change_method'),
      Column.integer('debt_reduction_minor'),
    ],
    indexes: [
      Index('sale', [IndexedColumn('sale_id')]),
      Index('shift', [IndexedColumn('shift_id')]),
    ],
  ),
  Table(
    'refund_lines',
    [
      Column.text('org_id'),
      Column.text('refund_id'),
      Column.text('sale_line_id'),
      Column.integer('qty'),
      Column.integer('amount_minor'),
      Column.text('created_at'),
    ],
    indexes: [
      Index('line', [IndexedColumn('sale_line_id')]),
    ],
  ),
  Table(
    'expenses',
    [
      Column.text('org_id'),
      Column.text('location_id'),
      Column.text('shift_id'),
      Column.text('category'),
      Column.integer('amount_minor'),
      Column.text('currency'),
      Column.text('spent_at'),
      Column.text('note'),
      Column.text('created_by'),
      Column.text('created_at'),
    ],
    indexes: [
      Index('spent', [IndexedColumn('spent_at')]),
      Index('shift', [IndexedColumn('shift_id')]),
    ],
  ),
  // Перемещения в пути: приходят с сервера, отправленные пишутся сразу.
  Table(
    'transfers',
    [
      Column.text('org_id'),
      Column.text('from_location_id'),
      Column.text('to_location_id'),
      Column.text('status'),
      Column.text('note'),
      Column.text('sent_at'),
      Column.text('received_at'),
      Column.text('created_by'),
      Column.text('created_at'),
      Column.text('updated_at'),
    ],
    indexes: [
      Index('status', [IndexedColumn('status')]),
    ],
  ),
  Table(
    'transfer_lines',
    [
      Column.text('org_id'),
      Column.text('transfer_id'),
      Column.text('variant_id'),
      Column.text('serial_unit_id'),
      Column.integer('qty'),
      Column.text('created_at'),
    ],
    indexes: [
      Index('transfer', [IndexedColumn('transfer_id')]),
    ],
  ),
  // Чаты (0019_chats.sql). Сообщения пишутся локально и уходят документом.
  Table('chats', [
    Column.text('kind'),
    Column.text('title'),
    Column.text('org_id'),
    Column.text('buyer_id'),
    Column.text('order_id'),
    Column.text('created_by'),
    Column.text('created_at'),
    Column.text('last_message_at'),
    Column.text('last_message'),
    Column.text('last_sender_id'),
    Column.text('invite_code'),
    Column.integer('ttl_seconds'),
    Column.text('photo_path'),
    Column.integer('admins_only'),
    Column.text('pinned_message_id'),
  ]),
  Table(
    'chat_members',
    [
      Column.text('chat_id'),
      Column.text('user_id'),
      Column.text('display_name'),
      Column.text('avatar_path'),
      Column.text('nickname'),
      Column.integer('is_admin'),
      Column.integer('is_buyer'),
      Column.text('last_read_at'),
      Column.text('hidden_at'),
      Column.text('created_at'),
    ],
    indexes: [
      Index('chat', [IndexedColumn('chat_id')]),
      Index('user', [IndexedColumn('user_id')]),
    ],
  ),
  Table(
    'chat_messages',
    [
      Column.text('chat_id'),
      Column.text('sender_id'),
      Column.text('body'),
      Column.text('created_at'),
      Column.text('kind'),
      Column.text('ref_id'),
      Column.text('reply_to'),
      Column.text('meta'),
      Column.text('expires_at'),
      Column.text('edited_at'),
      Column.text('deleted_at'),
    ],
    indexes: [
      Index('chat_time', [
        IndexedColumn('chat_id'),
        IndexedColumn('created_at'),
      ]),
    ],
  ),
  Table(
    'chat_reactions',
    [
      Column.text('chat_id'),
      Column.text('message_id'),
      Column.text('user_id'),
      Column.text('code'),
      Column.text('created_at'),
    ],
    indexes: [
      Index('message', [IndexedColumn('message_id')]),
    ],
  ),
  // Мои настройки чата (0032): закреп, «без звука», место чтения.
  Table(
    'chat_prefs',
    [
      Column.text('chat_id'),
      Column.text('user_id'),
      Column.text('pinned_at'),
      Column.integer('muted'),
      Column.text('read_at'),
    ],
    indexes: [
      Index('chat', [IndexedColumn('chat_id')]),
    ],
  ),
  // Группа этажа (0020_floor_deals.sql): карточки товара и сделки между
  // магазинами. Пишет только сервер, устройство читает.
  Table(
    'chat_offers',
    [
      Column.text('chat_id'),
      Column.text('org_id'),
      Column.text('location_id'),
      Column.text('variant_id'),
      Column.text('title'),
      Column.text('org_name'),
      Column.text('location_name'),
      Column.integer('qty'),
      Column.integer('qty_left'),
      Column.integer('price_minor'),
      Column.text('currency'),
      Column.text('created_by'),
      Column.text('created_at'),
    ],
    indexes: [
      Index('chat', [IndexedColumn('chat_id')]),
    ],
  ),
  Table(
    'interstore_deals',
    [
      Column.text('chat_id'),
      Column.text('offer_id'),
      Column.text('seller_org_id'),
      Column.text('seller_org_name'),
      Column.text('buyer_org_id'),
      Column.text('buyer_org_name'),
      Column.text('title'),
      Column.integer('qty'),
      Column.integer('amount_minor'),
      Column.integer('paid_minor'),
      Column.text('currency'),
      Column.text('status'),
      Column.text('taken_by'),
      Column.text('created_at'),
    ],
    indexes: [
      Index('chat', [IndexedColumn('chat_id')]),
    ],
  ),
  Table('alerts', [
    Column.text('org_id'),
    Column.text('kind'),
    Column.text('severity'),
    Column.text('entity'),
    Column.text('entity_id'),
    Column.text('payload'),
    Column.text('resolved_at'),
    Column.text('resolved_by'),
    Column.text('created_at'),
  ]),
  // Штрафы продавцов: руководителю — все, продавцу — только свои.
  Table('notification_settings', [
    Column.text('org_id'),
    Column.text('user_id'),
    Column.text('telegram_chat_id'),
    Column.integer('daily_report_enabled'),
    Column.text('daily_report_time'),
    Column.integer('instant_alerts_enabled'),
  ]),
  Table(
    'fines',
    [
      Column.text('org_id'),
      Column.text('membership_id'),
      Column.text('alert_id'),
      Column.text('reason'),
      Column.text('note'),
      Column.integer('amount_minor'),
      Column.text('currency'),
      Column.text('status'),
      Column.text('cancelled_at'),
      Column.text('created_at'),
    ],
    indexes: [
      Index('created', [IndexedColumn('created_at')]),
    ],
  ),
  // Очередь документов на сервер: строка не хранится на устройстве, а сразу
  // уходит в очередь отправки. Сервер принимает документ одним вызовом
  // (post_receipt, post_sale, pay_debt), см. CrudUploader.
  Table.insertOnly(documentOutboxTable, [
    Column.text('kind'),
    Column.text('payload'),
  ]),
  // Операции, которые сервер отверг окончательно (RLS, ограничения). Не
  // выбрасываем их молча: данные остаются на устройстве для разбора.
  Table.localOnly(uploadRejectionsTable, [
    Column.text('table_name'),
    Column.text('op'),
    Column.text('row_id'),
    Column.text('data'),
    Column.text('error_code'),
    Column.text('error_message'),
    Column.text('created_at'),
  ]),
  // Фото, которые ещё не ушли в хранилище: снято офлайн, отправится при
  // появлении сети. Файл лежит в папке приложения.
  Table.localOnly(photoUploadsTable, [
    Column.text('path'),
    // Бакет хранилища; null — фото товара.
    Column.text('bucket'),
    Column.text('created_at'),
  ]),
  // Непроведённые чеки кассы: id — продавец, чеки лежат одним JSON.
  Table.localOnly(cartDraftsTable, [Column.text('payload')]),
  // Точка, где человек работал последней: id — пользователь.
  Table.localOnly(lastLocationTable, [Column.text('location_id')]),
  // Ошибки приложения, которые ещё не ушли команде Ordo (ErrorReporter).
  Table.localOnly(errorReportsTable, [
    Column.text('payload'),
    // Время записи в микросекундах: у локальных таблиц нет rowid.
    Column.integer('seq'),
  ]),
]);

/// Имя локальной таблицы отвергнутых операций.
const uploadRejectionsTable = 'upload_rejections';

/// Имя таблицы очереди документов.
const documentOutboxTable = 'document_outbox';

/// Имя локальной очереди фото на отправку.
const photoUploadsTable = 'photo_uploads';

/// Имя локальной таблицы непроведённых чеков.
const cartDraftsTable = 'cart_drafts';

/// Имя локальной очереди ошибок для команды Ordo.
const errorReportsTable = 'error_reports';

/// Имя таблицы последней рабочей точки.
const lastLocationTable = 'last_location';

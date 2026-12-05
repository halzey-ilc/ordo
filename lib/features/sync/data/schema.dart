import 'package:powersync/powersync.dart';

/// Локальная схема SQLite. Повторяет колонки таблиц сервера, которые нужны
/// приложению; `id` PowerSync добавляет сам. Таблицы остальных модулей
/// (продажи, склад, долги) добавляются вместе с этими модулями в Фазе 1.
///
/// Типы: uuid, даты и jsonb — text; bigint и boolean — integer (1/0).
const ordoSchema = Schema([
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
]);

/// Имя локальной таблицы отвергнутых операций.
const uploadRejectionsTable = 'upload_rejections';

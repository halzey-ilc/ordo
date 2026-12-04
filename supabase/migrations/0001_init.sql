-- 0001_init: таблицы Релиза 1, ключи, ограничения, индексы.
--
-- Соглашения (см. docs/adr/0002-database.md):
--   * id — uuid, создаётся на устройстве (UUID v4) и служит ключом от дублей:
--     повторная отправка той же операции — upsert по id, дубль невозможен.
--   * У каждой таблицы магазина есть org_id. Ссылки внутри организации —
--     составные внешние ключи (org_id, x_id): так строка не может сослаться
--     на чужую организацию, даже если RLS где-то ошибётся.
--   * Деньги — bigint в минимальных единицах (*_minor) + currency.
--   * Время — timestamptz (UTC).
--   * Себестоимость и закупка — только в таблицах *_costs: их целиком
--     закрывают RLS и правила синхронизации для продавца.
--   * Статусы — text + check, а не enum: их проще расширять миграциями.

create schema if not exists private;

-- IMEI: 15 цифр и верная контрольная цифра по алгоритму Луна. Та же проверка,
-- что в приложении (lib/core/imei/imei.dart), но здесь она защищает базу от
-- любого клиента: неверный IMEI не попадёт на склад даже в обход приложения.
create function private.is_valid_imei(value text)
returns boolean
language sql
immutable
strict
parallel safe
set search_path = ''
as $$
  select case
    when value !~ '^[0-9]{15}$' then false
    else (
      select sum(
        case
          when (15 - i) % 2 = 1 then
            substr(value, i, 1)::int * 2
            - case when substr(value, i, 1)::int * 2 > 9 then 9 else 0 end
          else substr(value, i, 1)::int
        end
      ) % 10 = 0
      from generate_series(1, 15) as i
    )
  end
$$;

-- =========================================================================
-- 1. Организация и доступ
-- =========================================================================

create table public.organizations (
  id uuid primary key default gen_random_uuid(),
  name text not null check (length(btrim(name)) between 1 and 200),
  niche text not null default 'electronics'
    check (niche in ('electronics', 'clothing', 'market', 'grocery')),
  base_currency text not null default 'KGS'
    check (base_currency in ('KGS', 'USD', 'CNY')),
  timezone text not null default 'Asia/Bishkek',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.locations (
  id uuid primary key default gen_random_uuid(),
  org_id uuid not null references public.organizations (id),
  name text not null check (length(btrim(name)) between 1 and 200),
  address text,
  is_active boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (org_id, id)
);

-- Профиль пользователя; создаётся триггером при регистрации в auth.users.
create table public.profiles (
  id uuid primary key references auth.users (id) on delete cascade,
  full_name text,
  phone text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.memberships (
  id uuid primary key default gen_random_uuid(),
  org_id uuid not null references public.organizations (id),
  user_id uuid not null references public.profiles (id) on delete cascade,
  role text not null check (role in ('owner', 'admin', 'seller')),
  -- Тонкие права поверх роли, например {"finance": true} для администратора.
  permissions jsonb not null default '{}'
    check (jsonb_typeof(permissions) = 'object'),
  is_active boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (org_id, user_id),
  unique (org_id, id)
);
create index memberships_user_idx on public.memberships (user_id) where is_active;

-- Точки, в которых работает участник. Отдельная таблица, а не массив:
-- правилам синхронизации PowerSync нужна строка на каждую пару.
create table public.membership_locations (
  id uuid primary key default gen_random_uuid(),
  org_id uuid not null,
  membership_id uuid not null,
  location_id uuid not null,
  created_at timestamptz not null default now(),
  unique (membership_id, location_id),
  foreign key (org_id, membership_id)
    references public.memberships (org_id, id) on delete cascade,
  foreign key (org_id, location_id) references public.locations (org_id, id)
);

create table public.devices (
  id uuid primary key default gen_random_uuid(),
  org_id uuid not null references public.organizations (id),
  user_id uuid not null references public.profiles (id) on delete cascade,
  name text,
  platform text check (platform in ('android', 'ios', 'web')),
  app_version text,
  last_seen_at timestamptz,
  revoked_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- Одноразовое приглашение продавца по QR или ссылке. В ТЗ таблицы нет,
-- но без неё не сделать приглашение из модуля «Регистрация и онбординг».
create table public.invitations (
  id uuid primary key default gen_random_uuid(),
  org_id uuid not null references public.organizations (id),
  role text not null check (role in ('admin', 'seller')),
  location_ids uuid[] not null default '{}',
  -- Храним только хеш токена: утечка базы не даёт готовых приглашений.
  token_hash text not null unique,
  expires_at timestamptz not null,
  used_at timestamptz,
  used_by uuid references public.profiles (id),
  created_by uuid references public.profiles (id),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- =========================================================================
-- 2. Каталог
-- =========================================================================

create table public.categories (
  id uuid primary key default gen_random_uuid(),
  org_id uuid not null references public.organizations (id),
  parent_id uuid,
  name text not null check (length(btrim(name)) between 1 and 200),
  sort_order integer not null default 0,
  archived_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (org_id, id),
  foreign key (org_id, parent_id) references public.categories (org_id, id),
  check (parent_id is distinct from id)
);

create table public.products (
  id uuid primary key default gen_random_uuid(),
  org_id uuid not null references public.organizations (id),
  category_id uuid,
  name text not null check (length(btrim(name)) between 1 and 300),
  brand text,
  -- serial: у каждой единицы свой IMEI; quantity: общий остаток.
  tracking text not null check (tracking in ('serial', 'quantity')),
  attributes jsonb not null default '{}'
    check (jsonb_typeof(attributes) = 'object'),
  photo_path text,
  archived_at timestamptz,
  created_by uuid references public.profiles (id),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (org_id, id),
  foreign key (org_id, category_id) references public.categories (org_id, id)
);
create index products_org_name_idx on public.products (org_id, name);

create table public.product_variants (
  id uuid primary key default gen_random_uuid(),
  org_id uuid not null,
  product_id uuid not null,
  name text not null default '',
  sku text,
  barcode text,
  attributes jsonb not null default '{}'
    check (jsonb_typeof(attributes) = 'object'),
  price_currency text not null default 'KGS'
    check (price_currency in ('KGS', 'USD', 'CNY')),
  sale_price_minor bigint not null default 0 check (sale_price_minor >= 0),
  min_price_minor bigint not null default 0 check (min_price_minor >= 0),
  warranty_months smallint check (warranty_months between 0 and 120),
  archived_at timestamptz,
  created_by uuid references public.profiles (id),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (org_id, id),
  foreign key (org_id, product_id) references public.products (org_id, id),
  check (min_price_minor <= sale_price_minor)
);
create unique index product_variants_sku_uidx
  on public.product_variants (org_id, sku) where sku is not null;
create index product_variants_barcode_idx
  on public.product_variants (org_id, barcode) where barcode is not null;
create index product_variants_product_idx
  on public.product_variants (org_id, product_id);

-- Кастомные поля ниши: «АКБ %», «Состояние», «Гарантия».
create table public.custom_fields (
  id uuid primary key default gen_random_uuid(),
  org_id uuid not null references public.organizations (id),
  entity text not null check (entity in ('product', 'variant', 'serial_unit')),
  key text not null check (key ~ '^[a-z][a-z0-9_]{0,62}$'),
  label text not null,
  field_type text not null
    check (field_type in ('text', 'number', 'percent', 'bool', 'select', 'date')),
  options jsonb not null default '[]' check (jsonb_typeof(options) = 'array'),
  is_required boolean not null default false,
  sort_order integer not null default 0,
  archived_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (org_id, entity, key)
);

create table public.serial_units (
  id uuid primary key default gen_random_uuid(),
  org_id uuid not null,
  variant_id uuid not null,
  location_id uuid not null,
  imei1 text check (imei1 is null or private.is_valid_imei(imei1)),
  imei2 text check (imei2 is null or private.is_valid_imei(imei2)),
  serial_number text,
  condition text not null default 'new'
    check (condition in ('new', 'used', 'refurbished')),
  battery_pct smallint check (battery_pct between 0 and 100),
  attributes jsonb not null default '{}'
    check (jsonb_typeof(attributes) = 'object'),
  -- in_stock, reserved, in_transfer — единица физически у магазина.
  status text not null default 'in_stock' check (status in (
    'in_stock', 'reserved', 'in_transfer', 'sold', 'written_off', 'returned_to_supplier'
  )),
  received_at timestamptz not null default now(),
  sold_at timestamptz,
  created_by uuid references public.profiles (id),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (org_id, id),
  foreign key (org_id, variant_id) references public.product_variants (org_id, id),
  foreign key (org_id, location_id) references public.locations (org_id, id),
  check (imei1 is not null or serial_number is not null),
  check (imei2 is null or imei2 is distinct from imei1)
);

-- IMEI уникален в организации среди единиц, которые сейчас у магазина.
-- Проданный телефон может вернуться через trade-in новой строкой с тем же
-- IMEI, поэтому индекс частичный. Пересечение imei1 одной единицы с imei2
-- другой проверяет триггер в 0002.
create unique index serial_units_imei1_active_uidx
  on public.serial_units (org_id, imei1)
  where imei1 is not null and status in ('in_stock', 'reserved', 'in_transfer');
create unique index serial_units_imei2_active_uidx
  on public.serial_units (org_id, imei2)
  where imei2 is not null and status in ('in_stock', 'reserved', 'in_transfer');
create index serial_units_imei1_idx on public.serial_units (org_id, imei1);
create index serial_units_imei2_idx
  on public.serial_units (org_id, imei2) where imei2 is not null;
create index serial_units_location_idx
  on public.serial_units (org_id, location_id, status);
create index serial_units_variant_idx on public.serial_units (org_id, variant_id);

-- Себестоимость единицы. id совпадает с id единицы (связь 1:1).
create table public.serial_unit_costs (
  id uuid primary key,
  org_id uuid not null,
  cost_minor bigint not null check (cost_minor >= 0),
  currency text not null check (currency in ('KGS', 'USD', 'CNY')),
  -- Курс на момент закупки, если закупка не в сомах (миллионные доли).
  fx_rate_micros bigint check (fx_rate_micros > 0),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  foreign key (org_id, id) references public.serial_units (org_id, id)
);

-- Средняя себестоимость штучного товара по организации. Обновляется
-- при проведении прихода (логика прихода — Фаза 1).
create table public.variant_costs (
  id uuid primary key,
  org_id uuid not null,
  avg_cost_minor bigint not null check (avg_cost_minor >= 0),
  currency text not null check (currency in ('KGS', 'USD', 'CNY')),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  foreign key (org_id, id) references public.product_variants (org_id, id)
);

-- =========================================================================
-- 3. Контрагенты
-- =========================================================================

create table public.contacts (
  id uuid primary key default gen_random_uuid(),
  org_id uuid not null references public.organizations (id),
  kind text not null check (kind in ('customer', 'supplier')),
  name text not null check (length(btrim(name)) between 1 and 200),
  phone text,
  note text,
  archived_at timestamptz,
  created_by uuid references public.profiles (id),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (org_id, id)
);
create index contacts_phone_idx on public.contacts (org_id, phone)
  where phone is not null;

-- =========================================================================
-- 4. Движение товара
-- =========================================================================

create table public.receipts (
  id uuid primary key default gen_random_uuid(),
  org_id uuid not null,
  location_id uuid not null,
  supplier_id uuid,
  status text not null default 'draft'
    check (status in ('draft', 'posted', 'cancelled')),
  currency text not null default 'KGS' check (currency in ('KGS', 'USD', 'CNY')),
  fx_rate_micros bigint check (fx_rate_micros > 0),
  note text,
  posted_at timestamptz,
  created_by uuid references public.profiles (id),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (org_id, id),
  foreign key (org_id, location_id) references public.locations (org_id, id),
  foreign key (org_id, supplier_id) references public.contacts (org_id, id)
);
create index receipts_location_idx
  on public.receipts (org_id, location_id, created_at desc);

create table public.receipt_lines (
  id uuid primary key default gen_random_uuid(),
  org_id uuid not null,
  receipt_id uuid not null,
  variant_id uuid not null,
  serial_unit_id uuid,
  qty integer not null check (qty > 0),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (org_id, id),
  foreign key (org_id, receipt_id) references public.receipts (org_id, id),
  foreign key (org_id, variant_id) references public.product_variants (org_id, id),
  foreign key (org_id, serial_unit_id) references public.serial_units (org_id, id),
  check (serial_unit_id is null or qty = 1)
);
create index receipt_lines_receipt_idx on public.receipt_lines (org_id, receipt_id);

create table public.receipt_line_costs (
  id uuid primary key,
  org_id uuid not null,
  unit_cost_minor bigint not null check (unit_cost_minor >= 0),
  currency text not null check (currency in ('KGS', 'USD', 'CNY')),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  foreign key (org_id, id) references public.receipt_lines (org_id, id)
);

create table public.transfers (
  id uuid primary key default gen_random_uuid(),
  org_id uuid not null,
  from_location_id uuid not null,
  to_location_id uuid not null,
  status text not null default 'draft'
    check (status in ('draft', 'in_transit', 'received', 'cancelled')),
  note text,
  sent_at timestamptz,
  received_at timestamptz,
  created_by uuid references public.profiles (id),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (org_id, id),
  foreign key (org_id, from_location_id) references public.locations (org_id, id),
  foreign key (org_id, to_location_id) references public.locations (org_id, id),
  check (from_location_id <> to_location_id)
);

create table public.transfer_lines (
  id uuid primary key default gen_random_uuid(),
  org_id uuid not null,
  transfer_id uuid not null,
  variant_id uuid not null,
  serial_unit_id uuid,
  qty integer not null check (qty > 0),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  foreign key (org_id, transfer_id) references public.transfers (org_id, id),
  foreign key (org_id, variant_id) references public.product_variants (org_id, id),
  foreign key (org_id, serial_unit_id) references public.serial_units (org_id, id),
  check (serial_unit_id is null or qty = 1)
);
create index transfer_lines_transfer_idx on public.transfer_lines (org_id, transfer_id);

create table public.write_offs (
  id uuid primary key default gen_random_uuid(),
  org_id uuid not null,
  location_id uuid not null,
  reason text not null
    check (reason in ('damaged', 'lost', 'defective', 'personal_use', 'other')),
  status text not null default 'draft'
    check (status in ('draft', 'posted', 'cancelled')),
  note text,
  posted_at timestamptz,
  created_by uuid references public.profiles (id),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (org_id, id),
  foreign key (org_id, location_id) references public.locations (org_id, id)
);

create table public.write_off_lines (
  id uuid primary key default gen_random_uuid(),
  org_id uuid not null,
  write_off_id uuid not null,
  variant_id uuid not null,
  serial_unit_id uuid,
  qty integer not null check (qty > 0),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  foreign key (org_id, write_off_id) references public.write_offs (org_id, id),
  foreign key (org_id, variant_id) references public.product_variants (org_id, id),
  foreign key (org_id, serial_unit_id) references public.serial_units (org_id, id),
  check (serial_unit_id is null or qty = 1)
);
create index write_off_lines_doc_idx on public.write_off_lines (org_id, write_off_id);

create table public.inventories (
  id uuid primary key default gen_random_uuid(),
  org_id uuid not null,
  location_id uuid not null,
  status text not null default 'in_progress'
    check (status in ('in_progress', 'completed', 'cancelled')),
  note text,
  started_at timestamptz not null default now(),
  completed_at timestamptz,
  created_by uuid references public.profiles (id),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (org_id, id),
  foreign key (org_id, location_id) references public.locations (org_id, id)
);

create table public.inventory_lines (
  id uuid primary key default gen_random_uuid(),
  org_id uuid not null,
  inventory_id uuid not null,
  variant_id uuid not null,
  serial_unit_id uuid,
  expected_qty integer not null default 0,
  counted_qty integer not null default 0 check (counted_qty >= 0),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  foreign key (org_id, inventory_id) references public.inventories (org_id, id),
  foreign key (org_id, variant_id) references public.product_variants (org_id, id),
  foreign key (org_id, serial_unit_id) references public.serial_units (org_id, id)
);
create index inventory_lines_doc_idx on public.inventory_lines (org_id, inventory_id);

-- Журнал движений — единственный способ изменить остаток. Строки
-- неизменяемы (триггер в 0002). doc_type/doc_id ссылаются на документ-
-- основание: приход, продажу, возврат, перемещение, списание, ревизию.
create table public.stock_movements (
  id uuid primary key default gen_random_uuid(),
  org_id uuid not null,
  location_id uuid not null,
  variant_id uuid not null,
  serial_unit_id uuid,
  qty integer not null check (qty <> 0),
  movement_type text not null check (movement_type in (
    'receipt', 'sale', 'refund', 'transfer_out', 'transfer_in',
    'write_off', 'inventory_adjust', 'trade_in', 'cancel'
  )),
  doc_type text not null check (doc_type in (
    'receipt', 'sale', 'refund', 'transfer', 'write_off', 'inventory', 'trade_in'
  )),
  doc_id uuid not null,
  note text,
  created_by uuid references public.profiles (id),
  created_at timestamptz not null default now(),
  unique (org_id, id),
  foreign key (org_id, location_id) references public.locations (org_id, id),
  foreign key (org_id, variant_id) references public.product_variants (org_id, id),
  foreign key (org_id, serial_unit_id) references public.serial_units (org_id, id),
  check (serial_unit_id is null or qty in (-1, 1))
);
create index stock_movements_variant_idx
  on public.stock_movements (org_id, location_id, variant_id);
create index stock_movements_doc_idx on public.stock_movements (org_id, doc_type, doc_id);
create index stock_movements_serial_idx
  on public.stock_movements (org_id, serial_unit_id) where serial_unit_id is not null;

create table public.stock_movement_costs (
  id uuid primary key,
  org_id uuid not null,
  unit_cost_minor bigint not null check (unit_cost_minor >= 0),
  currency text not null check (currency in ('KGS', 'USD', 'CNY')),
  created_at timestamptz not null default now(),
  foreign key (org_id, id) references public.stock_movements (org_id, id)
);

-- Кэш остатков: сумма движений по точке и варианту. Пишется только
-- триггером на stock_movements; полностью пересчитывается функцией
-- private.rebuild_stock_balances(org).
create table public.stock_balances (
  id uuid primary key default gen_random_uuid(),
  org_id uuid not null,
  location_id uuid not null,
  variant_id uuid not null,
  qty integer not null default 0,
  updated_at timestamptz not null default now(),
  unique (location_id, variant_id),
  foreign key (org_id, location_id) references public.locations (org_id, id),
  foreign key (org_id, variant_id) references public.product_variants (org_id, id)
);
create index stock_balances_org_idx on public.stock_balances (org_id, location_id);

-- =========================================================================
-- 5. Продажи и деньги
-- =========================================================================

create table public.shifts (
  id uuid primary key default gen_random_uuid(),
  org_id uuid not null,
  location_id uuid not null,
  status text not null default 'open' check (status in ('open', 'closed')),
  currency text not null default 'KGS' check (currency in ('KGS', 'USD', 'CNY')),
  opening_cash_minor bigint not null default 0 check (opening_cash_minor >= 0),
  -- Сколько наличных насчитали при закрытии и сколько должно было быть.
  counted_cash_minor bigint check (counted_cash_minor >= 0),
  expected_cash_minor bigint,
  opened_by uuid references public.profiles (id),
  opened_at timestamptz not null default now(),
  closed_by uuid references public.profiles (id),
  closed_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (org_id, id),
  foreign key (org_id, location_id) references public.locations (org_id, id),
  check ((status = 'closed') = (closed_at is not null))
);
create index shifts_location_idx on public.shifts (org_id, location_id, opened_at desc);

create table public.sales (
  id uuid primary key default gen_random_uuid(),
  org_id uuid not null,
  location_id uuid not null,
  shift_id uuid,
  customer_id uuid,
  seller_id uuid references public.profiles (id),
  status text not null default 'draft' check (status in (
    'draft', 'held', 'completed', 'cancelled', 'refunded'
  )),
  currency text not null default 'KGS' check (currency in ('KGS', 'USD', 'CNY')),
  subtotal_minor bigint not null default 0 check (subtotal_minor >= 0),
  discount_minor bigint not null default 0 check (discount_minor >= 0),
  total_minor bigint not null default 0 check (total_minor >= 0),
  completed_at timestamptz,
  cancelled_at timestamptz,
  cancel_reason text,
  note text,
  created_by uuid references public.profiles (id),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (org_id, id),
  foreign key (org_id, location_id) references public.locations (org_id, id),
  foreign key (org_id, shift_id) references public.shifts (org_id, id),
  foreign key (org_id, customer_id) references public.contacts (org_id, id),
  check (total_minor = subtotal_minor - discount_minor),
  check (status <> 'cancelled' or cancelled_at is not null)
);
create index sales_location_idx on public.sales (org_id, location_id, created_at desc);
create index sales_shift_idx on public.sales (org_id, shift_id) where shift_id is not null;
create index sales_customer_idx on public.sales (org_id, customer_id)
  where customer_id is not null;

create table public.sale_lines (
  id uuid primary key default gen_random_uuid(),
  org_id uuid not null,
  sale_id uuid not null,
  variant_id uuid not null,
  serial_unit_id uuid,
  qty integer not null check (qty > 0),
  currency text not null default 'KGS' check (currency in ('KGS', 'USD', 'CNY')),
  unit_price_minor bigint not null check (unit_price_minor >= 0),
  discount_minor bigint not null default 0 check (discount_minor >= 0),
  total_minor bigint not null check (total_minor >= 0),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (org_id, id),
  foreign key (org_id, sale_id) references public.sales (org_id, id),
  foreign key (org_id, variant_id) references public.product_variants (org_id, id),
  foreign key (org_id, serial_unit_id) references public.serial_units (org_id, id),
  check (serial_unit_id is null or qty = 1),
  check (total_minor = unit_price_minor * qty - discount_minor)
);
create index sale_lines_sale_idx on public.sale_lines (org_id, sale_id);
create index sale_lines_serial_idx on public.sale_lines (org_id, serial_unit_id)
  where serial_unit_id is not null;

-- Себестоимость строки чека, зафиксированная в момент продажи. Пишет только
-- сервер (триггер в 0002): у продавца на телефоне себестоимости нет вовсе.
create table public.sale_line_costs (
  id uuid primary key,
  org_id uuid not null,
  unit_cost_minor bigint check (unit_cost_minor >= 0),
  currency text check (currency in ('KGS', 'USD', 'CNY')),
  -- serial: из себестоимости единицы; average: средняя по варианту;
  -- unknown: себестоимость ещё не внесена (приход без цены).
  source text not null check (source in ('serial', 'average', 'unknown')),
  created_at timestamptz not null default now(),
  foreign key (org_id, id) references public.sale_lines (org_id, id),
  check ((source = 'unknown') = (unit_cost_minor is null))
);

create table public.trade_ins (
  id uuid primary key default gen_random_uuid(),
  org_id uuid not null,
  location_id uuid not null,
  sale_id uuid,
  customer_id uuid,
  variant_id uuid not null,
  -- Единица, которая появилась на складе после приёма.
  serial_unit_id uuid,
  imei text check (imei is null or private.is_valid_imei(imei)),
  condition text not null default 'used'
    check (condition in ('new', 'used', 'refurbished')),
  battery_pct smallint check (battery_pct between 0 and 100),
  -- Оценка = себестоимость принятого телефона. Её видит и продавец:
  -- он сам её называет покупателю.
  valuation_minor bigint not null check (valuation_minor >= 0),
  currency text not null default 'KGS' check (currency in ('KGS', 'USD', 'CNY')),
  note text,
  created_by uuid references public.profiles (id),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (org_id, id),
  foreign key (org_id, location_id) references public.locations (org_id, id),
  foreign key (org_id, sale_id) references public.sales (org_id, id),
  foreign key (org_id, customer_id) references public.contacts (org_id, id),
  foreign key (org_id, variant_id) references public.product_variants (org_id, id),
  foreign key (org_id, serial_unit_id) references public.serial_units (org_id, id)
);
create index trade_ins_sale_idx on public.trade_ins (org_id, sale_id)
  where sale_id is not null;

create table public.refunds (
  id uuid primary key default gen_random_uuid(),
  org_id uuid not null,
  sale_id uuid not null,
  location_id uuid not null,
  shift_id uuid,
  kind text not null default 'refund' check (kind in ('refund', 'exchange')),
  reason text,
  method text not null
    check (method in ('cash', 'mbank', 'odengi', 'card', 'debt_reduction')),
  amount_minor bigint not null check (amount_minor >= 0),
  currency text not null default 'KGS' check (currency in ('KGS', 'USD', 'CNY')),
  created_by uuid references public.profiles (id),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (org_id, id),
  foreign key (org_id, sale_id) references public.sales (org_id, id),
  foreign key (org_id, location_id) references public.locations (org_id, id),
  foreign key (org_id, shift_id) references public.shifts (org_id, id)
);
create index refunds_sale_idx on public.refunds (org_id, sale_id);

create table public.refund_lines (
  id uuid primary key default gen_random_uuid(),
  org_id uuid not null,
  refund_id uuid not null,
  sale_line_id uuid not null,
  qty integer not null check (qty > 0),
  amount_minor bigint not null check (amount_minor >= 0),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  foreign key (org_id, refund_id) references public.refunds (org_id, id),
  foreign key (org_id, sale_line_id) references public.sale_lines (org_id, id)
);
create index refund_lines_refund_idx on public.refund_lines (org_id, refund_id);

create table public.expenses (
  id uuid primary key default gen_random_uuid(),
  org_id uuid not null,
  location_id uuid,
  shift_id uuid,
  category text not null
    check (category in ('rent', 'salary', 'taxi', 'utilities', 'supplies', 'other')),
  amount_minor bigint not null check (amount_minor > 0),
  currency text not null default 'KGS' check (currency in ('KGS', 'USD', 'CNY')),
  spent_at timestamptz not null default now(),
  note text,
  created_by uuid references public.profiles (id),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  foreign key (org_id, location_id) references public.locations (org_id, id),
  foreign key (org_id, shift_id) references public.shifts (org_id, id)
);
create index expenses_org_idx on public.expenses (org_id, spent_at desc);

create table public.fx_rates (
  id uuid primary key default gen_random_uuid(),
  org_id uuid not null references public.organizations (id),
  from_currency text not null check (from_currency in ('KGS', 'USD', 'CNY')),
  to_currency text not null check (to_currency in ('KGS', 'USD', 'CNY')),
  -- Курс в миллионных долях, как FxRate.micros в приложении.
  rate_micros bigint not null check (rate_micros > 0),
  effective_at timestamptz not null default now(),
  source text not null default 'manual' check (source in ('manual', 'nbkr')),
  created_by uuid references public.profiles (id),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  check (from_currency <> to_currency)
);
create index fx_rates_lookup_idx
  on public.fx_rates (org_id, from_currency, to_currency, effective_at desc);

-- =========================================================================
-- 6. Долги и рассрочки
-- =========================================================================

create table public.debts (
  id uuid primary key default gen_random_uuid(),
  org_id uuid not null,
  contact_id uuid not null,
  sale_id uuid,
  location_id uuid not null,
  kind text not null default 'debt' check (kind in ('debt', 'installment')),
  status text not null default 'open' check (status in ('open', 'paid', 'cancelled')),
  principal_minor bigint not null check (principal_minor > 0),
  currency text not null default 'KGS' check (currency in ('KGS', 'USD', 'CNY')),
  due_date date,
  note text,
  created_by uuid references public.profiles (id),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (org_id, id),
  foreign key (org_id, contact_id) references public.contacts (org_id, id),
  foreign key (org_id, sale_id) references public.sales (org_id, id),
  foreign key (org_id, location_id) references public.locations (org_id, id)
);
create index debts_open_idx on public.debts (org_id, due_date) where status = 'open';
create index debts_contact_idx on public.debts (org_id, contact_id);

create table public.installment_schedule (
  id uuid primary key default gen_random_uuid(),
  org_id uuid not null,
  debt_id uuid not null,
  seq smallint not null check (seq > 0),
  due_date date not null,
  amount_minor bigint not null check (amount_minor > 0),
  paid_minor bigint not null default 0 check (paid_minor >= 0),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (debt_id, seq),
  foreign key (org_id, debt_id) references public.debts (org_id, id),
  check (paid_minor <= amount_minor)
);

create table public.debt_payments (
  id uuid primary key default gen_random_uuid(),
  org_id uuid not null,
  debt_id uuid not null,
  shift_id uuid,
  method text not null check (method in ('cash', 'mbank', 'odengi', 'card')),
  amount_minor bigint not null check (amount_minor > 0),
  currency text not null default 'KGS' check (currency in ('KGS', 'USD', 'CNY')),
  paid_at timestamptz not null default now(),
  created_by uuid references public.profiles (id),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  foreign key (org_id, debt_id) references public.debts (org_id, id),
  foreign key (org_id, shift_id) references public.shifts (org_id, id)
);
create index debt_payments_debt_idx on public.debt_payments (org_id, debt_id);

create table public.reminders (
  id uuid primary key default gen_random_uuid(),
  org_id uuid not null,
  debt_id uuid not null,
  channel text not null default 'whatsapp' check (channel in ('whatsapp', 'sms', 'call')),
  message text,
  sent_at timestamptz not null default now(),
  created_by uuid references public.profiles (id),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  foreign key (org_id, debt_id) references public.debts (org_id, id)
);

-- Оплаты чека. Ссылаются на долг (оплата «в долг») и на trade-in.
create table public.payments (
  id uuid primary key default gen_random_uuid(),
  org_id uuid not null,
  sale_id uuid not null,
  method text not null check (method in (
    'cash', 'mbank', 'odengi', 'card', 'debt', 'trade_in'
  )),
  amount_minor bigint not null check (amount_minor > 0),
  currency text not null default 'KGS' check (currency in ('KGS', 'USD', 'CNY')),
  debt_id uuid,
  trade_in_id uuid,
  created_by uuid references public.profiles (id),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  foreign key (org_id, sale_id) references public.sales (org_id, id),
  foreign key (org_id, debt_id) references public.debts (org_id, id),
  foreign key (org_id, trade_in_id) references public.trade_ins (org_id, id),
  check ((method = 'debt') = (debt_id is not null)),
  check ((method = 'trade_in') = (trade_in_id is not null))
);
create index payments_sale_idx on public.payments (org_id, sale_id);

-- =========================================================================
-- 7. Контроль и сервис
-- =========================================================================

-- Журнал действий: только добавление (триггер в 0002 запрещает UPDATE/DELETE).
create table public.audit_log (
  id uuid primary key default gen_random_uuid(),
  org_id uuid not null references public.organizations (id),
  actor_id uuid references public.profiles (id),
  device_id uuid references public.devices (id),
  action text not null,
  entity text not null,
  entity_id uuid,
  before jsonb,
  after jsonb,
  created_at timestamptz not null default now()
);
create index audit_log_org_idx on public.audit_log (org_id, created_at desc);
create index audit_log_entity_idx on public.audit_log (org_id, entity, entity_id);

create table public.alerts (
  id uuid primary key default gen_random_uuid(),
  org_id uuid not null references public.organizations (id),
  kind text not null check (kind in (
    'serial_sold_twice', 'sale_cancelled_after_payment', 'discount_over_limit',
    'price_below_min', 'cash_mismatch', 'other'
  )),
  severity text not null default 'warning' check (severity in ('info', 'warning', 'critical')),
  entity text,
  entity_id uuid,
  payload jsonb not null default '{}',
  resolved_at timestamptz,
  resolved_by uuid references public.profiles (id),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create index alerts_open_idx on public.alerts (org_id, created_at desc)
  where resolved_at is null;

create table public.notification_settings (
  id uuid primary key default gen_random_uuid(),
  org_id uuid not null references public.organizations (id),
  user_id uuid not null references public.profiles (id) on delete cascade,
  telegram_chat_id text,
  daily_report_enabled boolean not null default true,
  -- Время отчёта в часовом поясе организации (по умолчанию Asia/Bishkek).
  daily_report_time time not null default '21:00',
  instant_alerts_enabled boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (org_id, user_id)
);

create table public.subscriptions (
  id uuid primary key default gen_random_uuid(),
  org_id uuid not null unique references public.organizations (id),
  plan text not null default 'trial' check (plan in ('trial', 'basic', 'pro')),
  status text not null default 'active'
    check (status in ('active', 'past_due', 'cancelled')),
  current_period_end timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- =========================================================================
-- 8. Заложено на будущее (в Релизе 1 пустые, доступ закрыт RLS без политик)
-- =========================================================================

-- Общая база штрихкодов — справочник для всех магазинов, поэтому без org_id.
create table public.global_barcodes (
  id uuid primary key default gen_random_uuid(),
  barcode text not null unique,
  name text not null,
  brand text,
  attributes jsonb not null default '{}',
  source text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.marketplace_listings (
  id uuid primary key default gen_random_uuid(),
  org_id uuid not null,
  variant_id uuid not null,
  serial_unit_id uuid,
  price_minor bigint not null check (price_minor >= 0),
  currency text not null default 'KGS' check (currency in ('KGS', 'USD', 'CNY')),
  status text not null default 'draft' check (status in ('draft', 'active', 'paused', 'sold')),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  foreign key (org_id, variant_id) references public.product_variants (org_id, id),
  foreign key (org_id, serial_unit_id) references public.serial_units (org_id, id)
);

create table public.online_orders (
  id uuid primary key default gen_random_uuid(),
  org_id uuid not null,
  customer_id uuid,
  sale_id uuid,
  status text not null default 'new'
    check (status in ('new', 'confirmed', 'completed', 'cancelled')),
  total_minor bigint not null default 0 check (total_minor >= 0),
  currency text not null default 'KGS' check (currency in ('KGS', 'USD', 'CNY')),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  foreign key (org_id, customer_id) references public.contacts (org_id, id),
  foreign key (org_id, sale_id) references public.sales (org_id, id)
);

create table public.b2b_orders (
  id uuid primary key default gen_random_uuid(),
  org_id uuid not null references public.organizations (id),
  supplier_org_id uuid not null references public.organizations (id),
  status text not null default 'new'
    check (status in ('new', 'confirmed', 'shipped', 'completed', 'cancelled')),
  total_minor bigint not null default 0 check (total_minor >= 0),
  currency text not null default 'KGS' check (currency in ('KGS', 'USD', 'CNY')),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  check (org_id <> supplier_org_id)
);

create table public.bargain_requests (
  id uuid primary key default gen_random_uuid(),
  org_id uuid not null references public.organizations (id),
  query jsonb not null default '{}',
  target_price_minor bigint check (target_price_minor >= 0),
  currency text not null default 'KGS' check (currency in ('KGS', 'USD', 'CNY')),
  status text not null default 'open' check (status in ('open', 'accepted', 'closed')),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (org_id, id)
);

create table public.bargain_offers (
  id uuid primary key default gen_random_uuid(),
  request_id uuid not null references public.bargain_requests (id),
  org_id uuid not null references public.organizations (id),
  price_minor bigint not null check (price_minor >= 0),
  currency text not null default 'KGS' check (currency in ('KGS', 'USD', 'CNY')),
  status text not null default 'offered'
    check (status in ('offered', 'countered', 'accepted', 'rejected')),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.agent_rules (
  id uuid primary key default gen_random_uuid(),
  org_id uuid not null references public.organizations (id),
  rules jsonb not null default '{}',
  is_active boolean not null default false,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- Паспорт вещи: публичная история телефона по IMEI.
create table public.device_passports (
  id uuid primary key default gen_random_uuid(),
  org_id uuid not null,
  serial_unit_id uuid,
  imei text not null check (private.is_valid_imei(imei)),
  public_token text not null unique,
  data jsonb not null default '{}',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  foreign key (org_id, serial_unit_id) references public.serial_units (org_id, id)
);

create table public.loyalty_accounts (
  id uuid primary key default gen_random_uuid(),
  org_id uuid not null,
  contact_id uuid not null,
  points bigint not null default 0 check (points >= 0),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (org_id, contact_id),
  foreign key (org_id, contact_id) references public.contacts (org_id, id)
);

create table public.fiscal_receipts (
  id uuid primary key default gen_random_uuid(),
  org_id uuid not null,
  sale_id uuid not null,
  fiscal_number text,
  status text not null default 'pending'
    check (status in ('pending', 'registered', 'failed')),
  payload jsonb not null default '{}',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  foreign key (org_id, sale_id) references public.sales (org_id, id)
);

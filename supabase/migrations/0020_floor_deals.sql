-- Группы продавцов этажа (F-22): чат продавцов разных магазинов, карточка
-- товара «для своих» и сделка между магазинами в одно касание (ADR 0005).
--
-- «Забрать» проводит одной транзакцией две операции в двух организациях:
-- продажу в долг у магазина-продавца (покупатель — карточка магазина-
-- покупателя) и приход у магазина-покупателя (поставщик — карточка магазина-
-- продавца). Долг продавцу — обычный долг: его гасят в «Деньгах», и сделка
-- закрывается сама.

-- -------------------------------------------------------------------------
-- Чаты: группа этажа и сообщения-карточки
-- -------------------------------------------------------------------------

alter table public.chats drop constraint chats_kind_check;
alter table public.chats add constraint chats_kind_check
  check (kind in ('direct', 'group', 'customer', 'floor'));
-- Код входа в группу этажа: им делятся в WhatsApp или на словах.
alter table public.chats add column invite_code text unique;

alter table public.chat_messages add column kind text not null default 'text'
  check (kind in ('text', 'offer', 'deal'));
-- Карточка товара или сделка, на которую ссылается сообщение.
alter table public.chat_messages add column ref_id uuid;

-- Магазин, который стоит за карточкой контакта: покупатель или поставщик —
-- другой магазин Ordo. Ищем по нему, чтобы не плодить карточки.
alter table public.contacts add column linked_org_id uuid
  references public.organizations (id);
create unique index contacts_linked_org on public.contacts (org_id, kind, linked_org_id)
  where linked_org_id is not null;

-- -------------------------------------------------------------------------
-- Карточка товара и сделка
-- -------------------------------------------------------------------------

create table public.chat_offers (
  id uuid primary key,
  chat_id uuid not null references public.chats (id) on delete cascade,
  org_id uuid not null references public.organizations (id),
  location_id uuid not null,
  variant_id uuid not null,
  -- Снимок для участников из других магазинов: каталог продавца к ним
  -- на устройство не идёт.
  title text not null,
  org_name text not null,
  location_name text not null,
  qty integer not null check (qty > 0),
  qty_left integer not null check (qty_left >= 0 and qty_left <= qty),
  price_minor bigint not null check (price_minor > 0),
  currency text not null default 'KGS' check (currency in ('KGS', 'USD', 'CNY')),
  created_by uuid not null references public.profiles (id),
  created_at timestamptz not null default now(),
  foreign key (org_id, location_id) references public.locations (org_id, id),
  foreign key (org_id, variant_id) references public.product_variants (org_id, id)
);
alter table public.chat_offers enable row level security;
create index chat_offers_chat on public.chat_offers (chat_id);

create table public.interstore_deals (
  id uuid primary key,
  chat_id uuid not null references public.chats (id),
  offer_id uuid not null references public.chat_offers (id),
  seller_org_id uuid not null references public.organizations (id),
  seller_org_name text not null,
  buyer_org_id uuid not null references public.organizations (id),
  buyer_org_name text not null,
  title text not null,
  qty integer not null check (qty > 0),
  amount_minor bigint not null check (amount_minor > 0),
  paid_minor bigint not null default 0 check (paid_minor >= 0),
  currency text not null default 'KGS' check (currency in ('KGS', 'USD', 'CNY')),
  status text not null default 'open' check (status in ('open', 'paid')),
  sale_id uuid not null,
  receipt_id uuid not null,
  debt_id uuid not null,
  taken_by uuid not null references public.profiles (id),
  created_at timestamptz not null default now(),
  check (seller_org_id <> buyer_org_id)
);
alter table public.interstore_deals enable row level security;
create index interstore_deals_chat on public.interstore_deals (chat_id);
create index interstore_deals_buyer on public.interstore_deals (buyer_org_id)
  where status = 'open';
create unique index interstore_deals_debt on public.interstore_deals (debt_id);

create policy chat_offers_select on public.chat_offers for select to authenticated
  using (chat_id in (select private.user_chat_ids()));
-- Сделку видят участники чата (она в переписке) и руководители обоих
-- магазинов (долг в «Деньгах»).
create policy interstore_deals_select on public.interstore_deals for select to authenticated
  using (
    chat_id in (select private.user_chat_ids())
    or seller_org_id in (select private.manager_org_ids())
    or buyer_org_id in (select private.manager_org_ids())
  );

-- -------------------------------------------------------------------------
-- Вспомогательное
-- -------------------------------------------------------------------------

-- «Тимур · iStore»: в группе этажа важно, из какого человек магазина.
create function private.floor_display_name(p_user uuid)
returns text
language sql
stable
security definer
set search_path = ''
as $$
  select concat_ws(' · ', nullif(btrim(p.full_name), ''), (
    select o.name from public.memberships m
    join public.organizations o on o.id = m.org_id
    where m.user_id = p_user and m.is_active
    order by m.created_at
    limit 1
  ))
  from public.profiles p
  where p.id = p_user
$$;

create function private.require_chat_member(p_chat uuid)
returns public.chats
language plpgsql
stable
security definer
set search_path = ''
as $$
declare
  c public.chats;
begin
  select * into c from public.chats
  where id = p_chat
    and id in (select chat_id from public.chat_members where user_id = auth.uid());
  if c.id is null then
    raise exception 'Нет доступа к чату' using errcode = '42501';
  end if;
  return c;
end;
$$;

-- Карточка контакта для другого магазина: одна на пару магазинов и роль.
create function private.linked_contact(p_org uuid, p_kind text, p_other uuid)
returns uuid
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_id uuid;
begin
  select id into v_id from public.contacts
  where org_id = p_org and kind = p_kind and linked_org_id = p_other;
  if v_id is null then
    insert into public.contacts (org_id, kind, name, linked_org_id)
    select p_org, p_kind, o.name, p_other
    from public.organizations o where o.id = p_other
    returning id into v_id;
  end if;
  return v_id;
end;
$$;

-- Тот же товар в каталоге другого магазина: по названию товара и варианта,
-- иначе заводим. Цена продажи — как у продавца, её поправят в карточке.
create function private.copy_variant(p_variant uuid, p_org uuid)
returns uuid
language plpgsql
security definer
set search_path = ''
as $$
declare
  src record;
  v_product uuid;
  v_variant uuid;
begin
  select p.name, p.brand, p.tracking, v.name as variant_name,
         v.barcode, v.price_currency, v.sale_price_minor, v.warranty_months
  into src
  from public.product_variants v
  join public.products p on p.id = v.product_id
  where v.id = p_variant;

  select p.id into v_product from public.products p
  where p.org_id = p_org and p.archived_at is null
    and lower(btrim(p.name)) = lower(btrim(src.name))
    and p.tracking = src.tracking
  order by p.created_at
  limit 1;
  if v_product is null then
    insert into public.products (org_id, name, brand, tracking)
    values (p_org, src.name, src.brand, src.tracking)
    returning id into v_product;
  end if;

  select v.id into v_variant from public.product_variants v
  where v.org_id = p_org and v.product_id = v_product and v.archived_at is null
    and lower(btrim(v.name)) = lower(btrim(src.variant_name))
  order by v.created_at
  limit 1;
  if v_variant is null then
    insert into public.product_variants
      (org_id, product_id, name, barcode, price_currency, sale_price_minor,
       warranty_months)
    values
      (p_org, v_product, src.variant_name, src.barcode, src.price_currency,
       src.sale_price_minor, src.warranty_months)
    returning id into v_variant;
  end if;
  return v_variant;
end;
$$;

-- Сообщение в чат от имени сервера (карточка, сделка) с превью в списке.
create function private.post_system_message(
  p_chat uuid,
  p_sender uuid,
  p_kind text,
  p_ref uuid,
  p_body text
)
returns void
language plpgsql
security definer
set search_path = ''
as $$
begin
  insert into public.chat_messages (id, chat_id, sender_id, body, kind, ref_id)
  values (gen_random_uuid(), p_chat, p_sender, p_body, p_kind, p_ref);
  update public.chats
  set last_message_at = now(), last_message = left(p_body, 200),
      last_sender_id = p_sender
  where id = p_chat;
end;
$$;

-- -------------------------------------------------------------------------
-- Группа этажа: создание и вход по коду
-- -------------------------------------------------------------------------

-- p: {id, title}. Повтор с тем же id возвращает тот же код.
create function public.chat_floor_create(p jsonb)
returns text
language plpgsql
security definer
set search_path = ''
as $$
declare
  me uuid := private.require_user();
  v_id uuid := (p ->> 'id')::uuid;
  v_title text := btrim(p ->> 'title');
  v_code text;
begin
  if not exists (
    select 1 from public.memberships where user_id = me and is_active
  ) then
    raise exception 'Группу этажа создаёт сотрудник магазина'
      using errcode = '42501';
  end if;
  select invite_code into v_code from public.chats
  where id = v_id and created_by = me;
  if v_code is not null then
    return v_code;
  end if;
  v_code := left(private.new_invite_code(), 6);
  insert into public.chats (id, kind, title, created_by, invite_code)
  values (v_id, 'floor', v_title, me, v_code);
  insert into public.chat_members (chat_id, user_id, display_name)
  values (v_id, me, private.floor_display_name(me));
  return v_code;
end;
$$;

-- p: {code}. Входят только сотрудники магазинов: покупателям тут не место.
create function public.chat_floor_join(p jsonb)
returns uuid
language plpgsql
security definer
set search_path = ''
as $$
declare
  me uuid := private.require_user();
  v_chat uuid;
begin
  if not exists (
    select 1 from public.memberships where user_id = me and is_active
  ) then
    raise exception 'Группа этажа — для сотрудников магазинов'
      using errcode = '42501';
  end if;
  select id into v_chat from public.chats
  where kind = 'floor' and invite_code = upper(btrim(p ->> 'code'));
  if v_chat is null then
    raise exception 'floor_code_unknown' using errcode = 'P0001';
  end if;
  insert into public.chat_members (chat_id, user_id, display_name)
  values (v_chat, me, private.floor_display_name(me))
  on conflict (chat_id, user_id) do nothing;
  return v_chat;
end;
$$;

-- -------------------------------------------------------------------------
-- Карточка товара
-- -------------------------------------------------------------------------

-- p: {id, chat_id, location_id, variant_id, qty, price_minor}
create function public.chat_offer_post(p jsonb)
returns uuid
language plpgsql
security definer
set search_path = ''
as $$
declare
  me uuid := private.require_user();
  v_id uuid := (p ->> 'id')::uuid;
  v_loc uuid := (p ->> 'location_id')::uuid;
  v_variant uuid := (p ->> 'variant_id')::uuid;
  v_qty integer := (p ->> 'qty')::integer;
  v_price bigint := (p ->> 'price_minor')::bigint;
  c public.chats := private.require_chat_member((p ->> 'chat_id')::uuid);
  v_org uuid;
  v_have integer;
  v_title text;
  v_currency text;
begin
  if c.kind <> 'floor' then
    raise exception 'offer_only_in_floor' using errcode = 'P0001';
  end if;
  if exists (select 1 from public.chat_offers where id = v_id) then
    return v_id;
  end if;
  v_org := private.require_location(v_loc);
  if v_qty is null or v_qty < 1 or v_price is null or v_price < 1 then
    raise exception 'offer_invalid' using errcode = 'P0001';
  end if;

  select concat_ws(' ', p.name, nullif(v.name, '')), v.price_currency
  into v_title, v_currency
  from public.product_variants v
  join public.products p on p.id = v.product_id
  where v.id = v_variant and v.org_id = v_org;
  if v_title is null then
    raise exception 'offer_invalid' using errcode = 'P0001';
  end if;
  select coalesce(sum(qty), 0) into v_have from public.stock_balances
  where location_id = v_loc and variant_id = v_variant;
  if v_have < v_qty then
    raise exception 'offer_not_in_stock' using errcode = 'P0001';
  end if;

  insert into public.chat_offers
    (id, chat_id, org_id, location_id, variant_id, title, org_name,
     location_name, qty, qty_left, price_minor, currency, created_by)
  select v_id, c.id, v_org, v_loc, v_variant, v_title, o.name, l.name,
         v_qty, v_qty, v_price, v_currency, me
  from public.organizations o, public.locations l
  where o.id = v_org and l.id = v_loc;

  perform private.post_system_message(c.id, me, 'offer', v_id, v_title);
  return v_id;
end;
$$;

-- -------------------------------------------------------------------------
-- Сделка: «Забрать»
-- -------------------------------------------------------------------------

-- p: {id, offer_id, location_id, qty}. id — id сделки с устройства: повтор
-- после обрыва возвращает ту же сделку.
create function public.chat_offer_take(p jsonb)
returns uuid
language plpgsql
security definer
set search_path = ''
as $$
declare
  me uuid := private.require_user();
  v_id uuid := (p ->> 'id')::uuid;
  v_buyer_loc uuid := (p ->> 'location_id')::uuid;
  v_qty integer := (p ->> 'qty')::integer;
  o public.chat_offers;
  v_buyer_org uuid;
  v_buyer_name text;
  v_tracking text;
  v_customer uuid;
  v_supplier uuid;
  v_sale uuid := gen_random_uuid();
  v_receipt uuid := gen_random_uuid();
  v_debt uuid := gen_random_uuid();
  v_buyer_variant uuid;
  v_amount bigint;
  v_shift uuid;
  v_unit record;
  v_new_unit uuid;
  v_line uuid;
  v_move uuid;
  v_taken integer := 0;
  v_have integer;
  old_avg bigint;
  old_qty integer;
begin
  if exists (select 1 from public.interstore_deals where id = v_id) then
    return v_id;
  end if;
  select * into o from public.chat_offers
  where id = (p ->> 'offer_id')::uuid for update;
  if o.id is null then
    raise exception 'offer_not_found' using errcode = 'P0001';
  end if;
  perform private.require_chat_member(o.chat_id);
  v_buyer_org := private.require_location(v_buyer_loc);
  if v_buyer_org = o.org_id then
    raise exception 'offer_own_shop' using errcode = 'P0001';
  end if;
  if v_qty is null or v_qty < 1 or v_qty > o.qty_left then
    raise exception 'offer_not_enough' using errcode = 'P0001';
  end if;

  select name into v_buyer_name from public.organizations where id = v_buyer_org;
  select p2.tracking into v_tracking
  from public.product_variants v
  join public.products p2 on p2.id = v.product_id
  where v.id = o.variant_id;
  v_amount := o.price_minor * v_qty;

  -- Остаток у продавца мог уйти после карточки: проверяем ещё раз.
  select coalesce(sum(qty), 0) into v_have from public.stock_balances
  where location_id = o.location_id and variant_id = o.variant_id;
  if v_have < v_qty then
    raise exception 'offer_not_in_stock' using errcode = 'P0001';
  end if;

  -- Продавец: продажа «для своих» в долг на карточку магазина-покупателя.
  v_customer := private.linked_contact(o.org_id, 'customer', v_buyer_org);
  select id into v_shift from public.shifts
  where org_id = o.org_id and location_id = o.location_id and status = 'open'
  order by opened_at desc limit 1;
  insert into public.sales
    (id, org_id, location_id, shift_id, customer_id, seller_id, status,
     currency, subtotal_minor, discount_minor, total_minor, completed_at,
     note, created_by)
  values
    (v_sale, o.org_id, o.location_id, v_shift, v_customer, o.created_by,
     'completed', o.currency, v_amount, 0, v_amount, now(),
     'Ordo: группа этажа', me);

  -- Покупатель: приход от карточки магазина-продавца по цене сделки.
  v_supplier := private.linked_contact(v_buyer_org, 'supplier', o.org_id);
  v_buyer_variant := private.copy_variant(o.variant_id, v_buyer_org);
  insert into public.receipts
    (id, org_id, location_id, supplier_id, status, currency, note,
     posted_at, created_by)
  values
    (v_receipt, v_buyer_org, v_buyer_loc, v_supplier, 'posted', o.currency,
     'Ordo: группа этажа', now(), me);

  if v_tracking = 'serial' then
    for v_unit in
      select * from public.serial_units
      where org_id = o.org_id and location_id = o.location_id
        and variant_id = o.variant_id and status = 'in_stock'
      order by received_at
      limit v_qty
      for update skip locked
    loop
      v_taken := v_taken + 1;
      insert into public.sale_lines
        (org_id, sale_id, variant_id, serial_unit_id, qty, currency,
         unit_price_minor, discount_minor, total_minor)
      values
        (o.org_id, v_sale, o.variant_id, v_unit.id, 1, o.currency,
         o.price_minor, 0, o.price_minor);
      insert into public.stock_movements
        (org_id, location_id, variant_id, serial_unit_id, qty, movement_type,
         doc_type, doc_id, created_by)
      values
        (o.org_id, o.location_id, o.variant_id, v_unit.id, -1, 'sale', 'sale',
         v_sale, me);
      update public.serial_units set status = 'sold', sold_at = now()
      where id = v_unit.id;

      v_new_unit := gen_random_uuid();
      v_line := gen_random_uuid();
      insert into public.serial_units
        (id, org_id, variant_id, location_id, imei1, imei2, serial_number,
         condition, battery_pct, status, created_by)
      values
        (v_new_unit, v_buyer_org, v_buyer_variant, v_buyer_loc, v_unit.imei1,
         v_unit.imei2, v_unit.serial_number, v_unit.condition,
         v_unit.battery_pct, 'in_stock', me);
      insert into public.receipt_lines
        (id, org_id, receipt_id, variant_id, serial_unit_id, qty)
      values (v_line, v_buyer_org, v_receipt, v_buyer_variant, v_new_unit, 1);
      insert into public.stock_movements
        (org_id, location_id, variant_id, serial_unit_id, qty, movement_type,
         doc_type, doc_id, created_by)
      values
        (v_buyer_org, v_buyer_loc, v_buyer_variant, v_new_unit, 1, 'receipt',
         'receipt', v_receipt, me)
      returning id into v_move;
      insert into public.receipt_line_costs (id, org_id, unit_cost_minor, currency)
      values (v_line, v_buyer_org, o.price_minor, o.currency);
      insert into public.stock_movement_costs (id, org_id, unit_cost_minor, currency)
      values (v_move, v_buyer_org, o.price_minor, o.currency);
      insert into public.serial_unit_costs (id, org_id, cost_minor, currency)
      values (v_new_unit, v_buyer_org, o.price_minor, o.currency);
    end loop;
    if v_taken < v_qty then
      raise exception 'offer_not_in_stock' using errcode = 'P0001';
    end if;
  else
    insert into public.sale_lines
      (org_id, sale_id, variant_id, qty, currency, unit_price_minor,
       discount_minor, total_minor)
    values
      (o.org_id, v_sale, o.variant_id, v_qty, o.currency, o.price_minor, 0,
       v_amount);
    insert into public.stock_movements
      (org_id, location_id, variant_id, qty, movement_type, doc_type, doc_id,
       created_by)
    values
      (o.org_id, o.location_id, o.variant_id, -v_qty, 'sale', 'sale', v_sale, me);

    v_line := gen_random_uuid();
    insert into public.receipt_lines (id, org_id, receipt_id, variant_id, qty)
    values (v_line, v_buyer_org, v_receipt, v_buyer_variant, v_qty);
    insert into public.stock_movements
      (org_id, location_id, variant_id, qty, movement_type, doc_type, doc_id,
       created_by)
    values
      (v_buyer_org, v_buyer_loc, v_buyer_variant, v_qty, 'receipt', 'receipt',
       v_receipt, me)
    returning id into v_move;
    insert into public.receipt_line_costs (id, org_id, unit_cost_minor, currency)
    values (v_line, v_buyer_org, o.price_minor, o.currency);
    insert into public.stock_movement_costs (id, org_id, unit_cost_minor, currency)
    values (v_move, v_buyer_org, o.price_minor, o.currency);
    -- Средняя себестоимость, как в обычном приходе (0008_documents.sql).
    select avg_cost_minor into old_avg from public.variant_costs
    where id = v_buyer_variant and currency = o.currency;
    select greatest(coalesce(sum(qty), 0) - v_qty, 0) into old_qty
    from public.stock_balances
    where org_id = v_buyer_org and variant_id = v_buyer_variant;
    insert into public.variant_costs (id, org_id, avg_cost_minor, currency)
    values (
      v_buyer_variant, v_buyer_org,
      case when old_avg is null or old_qty = 0 then o.price_minor
           else round((old_avg * old_qty + o.price_minor * v_qty)::numeric
                      / (old_qty + v_qty))
      end,
      o.currency
    )
    on conflict (id) do update
      set avg_cost_minor = excluded.avg_cost_minor,
          currency = excluded.currency,
          updated_at = now();
  end if;

  insert into public.debts
    (id, org_id, contact_id, sale_id, location_id, kind, principal_minor,
     currency, created_by)
  values
    (v_debt, o.org_id, v_customer, v_sale, o.location_id, 'debt', v_amount,
     o.currency, me);
  insert into public.payments
    (org_id, sale_id, method, amount_minor, currency, debt_id, created_by)
  values (o.org_id, v_sale, 'debt', v_amount, o.currency, v_debt, me);

  insert into public.interstore_deals
    (id, chat_id, offer_id, seller_org_id, seller_org_name, buyer_org_id,
     buyer_org_name, title, qty, amount_minor, currency, sale_id, receipt_id,
     debt_id, taken_by)
  values
    (v_id, o.chat_id, o.id, o.org_id, o.org_name, v_buyer_org, v_buyer_name,
     o.title, v_qty, v_amount, o.currency, v_sale, v_receipt, v_debt, me);
  update public.chat_offers set qty_left = qty_left - v_qty where id = o.id;

  perform private.post_system_message(
    o.chat_id, me, 'deal', v_id,
    format('%s должен %s %s', v_buyer_name, o.org_name, v_amount / 100)
  );
  return v_id;
end;
$$;

-- Оплата долга по сделке закрывает её у обоих магазинов.
create function private.on_interstore_debt_paid()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  update public.interstore_deals d
  set paid_minor = d.amount_minor - greatest(private.debt_left(d.debt_id), 0),
      status = case when private.debt_left(d.debt_id) <= 0 then 'paid'
                    else 'open' end
  where d.debt_id = new.debt_id;
  return new;
end;
$$;

create trigger on_interstore_debt_paid
  after insert on public.debt_payments
  for each row execute function private.on_interstore_debt_paid();

-- -------------------------------------------------------------------------
-- Права на функции и публикация
-- -------------------------------------------------------------------------

do $$
declare
  f text;
begin
  foreach f in array array[
    'chat_floor_create(jsonb)',
    'chat_floor_join(jsonb)',
    'chat_offer_post(jsonb)',
    'chat_offer_take(jsonb)'
  ] loop
    execute format('revoke execute on function public.%s from public, anon', f);
    execute format('grant execute on function public.%s to authenticated', f);
  end loop;
end;
$$;

revoke execute on function private.floor_display_name(uuid) from public;
revoke execute on function private.require_chat_member(uuid) from public;
revoke execute on function private.linked_contact(uuid, text, uuid) from public;
revoke execute on function private.copy_variant(uuid, uuid) from public;
revoke execute on function private.post_system_message(uuid, uuid, text, uuid, text)
  from public;

alter publication powersync add table
  public.chat_offers,
  public.interstore_deals;

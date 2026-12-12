-- Наполнение демо-магазина для показа: товары, месяц продаж, долги, расходы.
-- Только для локальной базы. Запуск (повторный ничего не меняет):
--   docker exec -i supabase_db_ordo psql -U postgres -v ON_ERROR_STOP=1 \
--     < supabase/demo/demo_shop.sql
--
-- Тесты базы (`tool/supabase.sh test db`) считают строки чистого сида, с этими
-- данными часть из них падает. Перед тестами: `tool/supabase.sh db reset`.
--
-- Остатки и деньги проходят тем же путём, что в приложении: приход и
-- продажа оставляют движения, себестоимость в чек пишет триггер.

begin;
select setseed(0.42);

-- Постоянный id по имени: повторный запуск не создаст дублей.
create function pg_temp.did(key text) returns uuid language sql immutable as
$$ select md5('ordo-demo:' || key)::uuid $$;

create function pg_temp.imei(base text) returns text language sql immutable as $$
  select base || ((10 - (
    select sum(case when i % 2 = 0
      then substr(base, i, 1)::int * 2
           - case when substr(base, i, 1)::int > 4 then 9 else 0 end
      else substr(base, i, 1)::int end) % 10
    from generate_series(1, 14) i)) % 10)::text
$$;

do $$
declare
  org constant uuid := '20000000-0000-0000-0000-000000000001';
  loc constant uuid := '30000000-0000-0000-0000-000000000001';
  loc2 constant uuid := '30000000-0000-0000-0000-000000000002';
  seller constant uuid := '10000000-0000-0000-0000-000000000002';
  supplier constant uuid := '90000000-0000-0000-0000-000000000001';
  phones constant uuid := '50000000-0000-0000-0000-000000000001';
  extras constant uuid := '50000000-0000-0000-0000-000000000002';
  today constant date := (now() at time zone 'Asia/Bishkek')::date;
  g record;
  u record;
  a record;
  i int;
  n int;
  d int;
  seq int := 0;
  opened timestamptz;
  closing timestamptz;
  at timestamptz;
  shift uuid;
  sale uuid;
  line uuid;
  debt uuid;
  receipt uuid;
  unit uuid;
  method text;
  off bigint;
  total bigint;
  expected bigint;
  bargain boolean;
  with_phone boolean;
begin
  if exists (select 1 from public.products where id = pg_temp.did('p:iPhone 15 Pro')) then
    raise notice 'Демо-магазин уже наполнен';
    return;
  end if;

  -- Клиенты и поставщик --------------------------------------------------
  insert into public.contacts (id, org_id, kind, name, phone) values
    (pg_temp.did('c:1'), org, 'customer', 'Азамат Токтосунов (демо)', '996555000101'),
    (pg_temp.did('c:2'), org, 'customer', 'Жанара Исаева (демо)', '996555000102'),
    (pg_temp.did('c:3'), org, 'customer', 'Тимур Каримов (демо)', '996555000103'),
    (pg_temp.did('c:4'), org, 'customer', 'Гульнара Абдиева (демо)', '996555000104'),
    (pg_temp.did('c:5'), org, 'supplier', 'Мобайл Опт (демо)', '996555000105');

  -- Телефоны: модель, вариант, цена, закупка, сколько в ЦУМе и на Old ----
  for g in
    select * from (values
      ('iPhone 15 Pro', 'Apple', '256 ГБ, титан', 10190000, 9280000, 11, 2, 40),
      ('iPhone 15 Pro', 'Apple', '256 ГБ, чёрный', 10190000, 9310000, 8, 0, 38),
      ('iPhone 15', 'Apple', '128 ГБ, розовый', 6790000, 6120000, 9, 2, 36),
      ('iPhone 14', 'Apple', '128 ГБ, синий', 5690000, 5090000, 11, 1, 39),
      ('iPhone 14', 'Apple', '128 ГБ, белый', 5690000, 5090000, 7, 0, 35),
      ('iPhone 13', 'Apple', '128 ГБ, чёрный', 4790000, 4260000, 13, 2, 41),
      ('Galaxy S24', 'Samsung', '256 ГБ, серый', 6990000, 6270000, 8, 1, 37),
      ('Galaxy A15', 'Samsung', '128 ГБ, синий', 1490000, 1230000, 17, 3, 42),
      ('Redmi Note 13 Pro', 'Xiaomi', '256 ГБ, зелёный', 2390000, 2010000, 15, 2, 40),
      ('Redmi 12', 'Xiaomi', '128 ГБ, чёрный', 1290000, 1080000, 6, 0, 84)
    ) v(model, brand, variant, price, cost, qty, qty2, age)
  loop
    insert into public.products (id, org_id, category_id, name, brand, tracking)
    values (pg_temp.did('p:' || g.model), org, phones, g.model, g.brand, 'serial')
    on conflict (id) do nothing;
    insert into public.product_variants (id, org_id, product_id, name,
      attributes, sale_price_minor, min_price_minor, warranty_months)
    values (
      pg_temp.did('v:' || g.model || g.variant), org,
      case g.model when 'iPhone 15' then '60000000-0000-0000-0000-000000000001'::uuid
                   else pg_temp.did('p:' || g.model) end,
      g.variant,
      jsonb_build_object('memory_gb', split_part(g.variant, ' ', 1)::int,
                         'color', split_part(g.variant, ', ', 2)),
      g.price, g.price * 95 / 100, 12);

    receipt := pg_temp.did('r:' || g.model || g.variant);
    at := now() - make_interval(days => g.age);
    insert into public.receipts (id, org_id, location_id, supplier_id, status,
      currency, posted_at, created_at)
    values (receipt, org, loc, pg_temp.did('c:5'), 'posted', 'KGS', at, at);

    for i in 1..g.qty + g.qty2 loop
      seq := seq + 1;
      unit := pg_temp.did('u:' || seq);
      insert into public.serial_units (id, org_id, variant_id, location_id,
        imei1, condition, battery_pct, received_at, created_at)
      values (unit, org, pg_temp.did('v:' || g.model || g.variant),
        case when i <= g.qty then loc else loc2 end,
        pg_temp.imei('3567741' || lpad((2840000 + seq * 137)::text, 7, '0')),
        'new', 100, at, at);
      insert into public.serial_unit_costs (id, org_id, cost_minor, currency)
      values (unit, org, g.cost, 'KGS');
      line := pg_temp.did('rl:' || seq);
      insert into public.receipt_lines (id, org_id, receipt_id, variant_id,
        serial_unit_id, qty, created_at)
      values (line, org, receipt, pg_temp.did('v:' || g.model || g.variant),
        unit, 1, at);
      insert into public.receipt_line_costs (id, org_id, unit_cost_minor, currency)
      values (line, org, g.cost, 'KGS');
      insert into public.stock_movements (org_id, location_id, variant_id,
        serial_unit_id, qty, movement_type, doc_type, doc_id, created_at)
      values (org, case when i <= g.qty then loc else loc2 end,
        pg_temp.did('v:' || g.model || g.variant), unit, 1,
        'receipt', 'receipt', receipt, at);
    end loop;
  end loop;

  -- Аксессуары -----------------------------------------------------------
  receipt := pg_temp.did('r:extras');
  at := now() - interval '41 days';
  insert into public.receipts (id, org_id, location_id, supplier_id, status,
    currency, posted_at, created_at)
  values (receipt, org, loc, supplier, 'posted', 'KGS', at, at);
  for g in
    select * from (values
      ('AirPods Pro 2', 'Apple', 'USB-C', 2190000, 1850000, 26),
      ('Чехол MagSafe', null, 'Прозрачный', 150000, 60000, 70),
      ('Стекло защитное', null, '3D', 60000, 15000, 90),
      ('Кабель USB-C 1 м', null, 'Белый', 70000, 22000, 60),
      ('PowerBank 20000', 'Xiaomi', 'Чёрный', 290000, 205000, 22)
    ) v(model, brand, variant, price, cost, qty)
  loop
    insert into public.products (id, org_id, category_id, name, brand, tracking)
    values (pg_temp.did('p:' || g.model), org, extras, g.model, g.brand, 'quantity');
    insert into public.product_variants (id, org_id, product_id, name,
      sale_price_minor, min_price_minor, warranty_months)
    values (pg_temp.did('v:' || g.model), org, pg_temp.did('p:' || g.model),
      g.variant, g.price, g.price * 85 / 100,
      case when g.price > 200000 then 6 end);
    insert into public.variant_costs (id, org_id, avg_cost_minor, currency)
    values (pg_temp.did('v:' || g.model), org, g.cost, 'KGS');
    line := pg_temp.did('rl:' || g.model);
    insert into public.receipt_lines (id, org_id, receipt_id, variant_id, qty, created_at)
    values (line, org, receipt, pg_temp.did('v:' || g.model), g.qty, at);
    insert into public.receipt_line_costs (id, org_id, unit_cost_minor, currency)
    values (line, org, g.cost, 'KGS');
    insert into public.stock_movements (org_id, location_id, variant_id, qty,
      movement_type, doc_type, doc_id, created_at)
    values (org, loc, pg_temp.did('v:' || g.model), g.qty,
      'receipt', 'receipt', receipt, at);
  end loop;

  -- Месяц продаж: смена на каждый день, сегодняшняя открыта ---------------
  for d in reverse 29..0 loop
    opened := ((today - d) + time '09:52') at time zone 'Asia/Bishkek';
    closing := ((today - d) + time '20:06') at time zone 'Asia/Bishkek';
    if d = 0 then
      -- Запустили до открытия магазина: сегодня продаж ещё нет.
      exit when now() < opened + interval '10 minutes';
      closing := now();
    end if;
    shift := pg_temp.did('s:' || d);
    insert into public.shifts (id, org_id, location_id, status,
      opening_cash_minor, opened_by, opened_at, created_at)
    values (shift, org, loc, 'open', 500000, seller, opened, opened);

    n := 4 + floor(random() * 4)::int
         + case when extract(isodow from today - d) >= 6 then 2 else 0 end;
    for i in 1..n loop
      sale := pg_temp.did('sale:' || d || ':' || i);
      at := opened + (closing - opened) * ((i - 0.5 + random() * 0.4) / n);
      -- Сегодня один чек со скидкой ниже минимума: его видно в тревогах.
      bargain := d = 0 and i = 2;
      with_phone := bargain or random() < 0.52 or (d in (24, 17, 9, 3) and i = 1);
      insert into public.sales (id, org_id, location_id, shift_id, seller_id,
        status, created_by, created_at)
      values (sale, org, loc, shift, seller, 'draft', seller, at);
      total := 0;

      if with_phone then
        select su.id, su.variant_id, v.sale_price_minor as price into u
        from public.serial_units su
        join public.product_variants v on v.org_id = su.org_id and v.id = su.variant_id
        where su.org_id = org and su.location_id = loc and su.status = 'in_stock'
          and su.received_at < at
          -- Redmi 12 не продаётся: на нём видно «залежался».
          and v.product_id <> pg_temp.did('p:Redmi 12')
          and su.id::text not like '80000000%'
        order by random() limit 1;
        if found then
          off := case when bargain then u.price * 9 / 100
                      when random() < 0.25 then 50000 else 0 end;
          insert into public.sale_lines (id, org_id, sale_id, variant_id,
            serial_unit_id, qty, unit_price_minor, discount_minor, total_minor, created_at)
          values (pg_temp.did('l:' || sale), org, sale, u.variant_id, u.id, 1,
            u.price, off, u.price - off, at);
          update public.serial_units set status = 'sold', sold_at = at where id = u.id;
          insert into public.stock_movements (org_id, location_id, variant_id,
            serial_unit_id, qty, movement_type, doc_type, doc_id, created_by, created_at)
          values (org, loc, u.variant_id, u.id, -1, 'sale', 'sale', sale, seller, at);
          total := total + u.price - off;
        end if;
      end if;

      if total = 0 or random() < 0.6 then
        select b.variant_id, v.sale_price_minor as price into a
        from public.stock_balances b
        join public.product_variants v on v.org_id = b.org_id and v.id = b.variant_id
        join public.products p on p.org_id = v.org_id and p.id = v.product_id
        where b.org_id = org and b.location_id = loc and b.qty > 2
          and p.tracking = 'quantity'
        order by random() limit 1;
        insert into public.sale_lines (id, org_id, sale_id, variant_id, qty,
          unit_price_minor, total_minor, created_at)
        values (pg_temp.did('a:' || sale), org, sale, a.variant_id, 1,
          a.price, a.price, at);
        insert into public.stock_movements (org_id, location_id, variant_id, qty,
          movement_type, doc_type, doc_id, created_by, created_at)
        values (org, loc, a.variant_id, -1, 'sale', 'sale', sale, seller, at);
        total := total + a.price;
      end if;

      update public.sales
      set status = 'completed', completed_at = at,
          subtotal_minor = total, total_minor = total,
          customer_id = case when i = 1 and total > 1000000 then case d
            when 24 then pg_temp.did('c:1') when 17 then pg_temp.did('c:2')
            when 9 then pg_temp.did('c:3') when 3 then pg_temp.did('c:4') end end
      where id = sale;

      -- Четыре чека в долг: 30% сразу, остаток позже.
      if i = 1 and total > 1000000 and d in (24, 17, 9, 3) then
        debt := pg_temp.did('debt:' || d);
        off := total * 70 / 100 / 10000 * 10000;
        insert into public.debts (id, org_id, contact_id, sale_id, location_id,
          principal_minor, due_date, created_by, created_at)
        values (debt, org, case d when 24 then pg_temp.did('c:1')
            when 17 then pg_temp.did('c:2') when 9 then pg_temp.did('c:3')
            else pg_temp.did('c:4') end,
          sale, loc, off,
          today + case d when 24 then -10 when 17 then -3 when 9 then 0 else 11 end,
          seller, at);
        insert into public.payments (org_id, sale_id, method, amount_minor,
          debt_id, created_by, created_at)
        values (org, sale, 'debt', off, debt, seller, at);
        insert into public.payments (org_id, sale_id, method, amount_minor, created_by, created_at)
        values (org, sale, 'cash', total - off, seller, at);
      else
        method := (array['cash','cash','cash','mbank','mbank','mbank','card','odengi'])
                  [1 + floor(random() * 8)::int];
        insert into public.payments (org_id, sale_id, method, amount_minor, created_by, created_at)
        values (org, sale, method, total, seller, at);
      end if;

      -- Вчерашний чек отменён после оплаты: товар вернулся на склад.
      if d = 1 and i = 3 then
        at := at + interval '6 minutes';
        insert into public.stock_movements (org_id, location_id, variant_id,
          serial_unit_id, qty, movement_type, doc_type, doc_id, created_by, created_at)
        select org_id, location_id, variant_id, serial_unit_id, -qty,
               'cancel', 'sale', doc_id, seller, at
        from public.stock_movements where org_id = org and doc_id = sale;
        update public.serial_units set status = 'in_stock', sold_at = null
        where id in (select serial_unit_id from public.sale_lines where sale_id = sale);
        update public.sales set status = 'cancelled', cancelled_at = at,
          cancel_reason = 'Покупатель передумал' where id = sale;
      end if;
    end loop;

    if d % 4 = 2 then
      insert into public.expenses (org_id, location_id, shift_id, category,
        amount_minor, spent_at, note, created_by)
      values (org, loc, shift, case when d % 8 = 2 then 'taxi' else 'supplies' end,
        case when d % 8 = 2 then 35000 else 120000 end,
        opened + interval '4 hours',
        case when d % 8 = 2 then 'Доставка со склада' else 'Пакеты и чеки' end, seller);
    end if;

    if d > 0 then
      expected := private.shift_expected_cash(shift);
      update public.shifts set status = 'closed', closed_at = closing,
        closed_by = seller, expected_cash_minor = expected,
        counted_cash_minor = greatest(expected - case when d = 6 then 50000 else 0 end, 0)
      where id = shift;
    end if;
  end loop;

  insert into public.expenses (org_id, location_id, category, amount_minor, spent_at, note)
  values (org, loc, 'rent', 4500000, now() - interval '11 days', 'Аренда, декабрь');

  -- Азамат вернул часть долга.
  insert into public.debt_payments (org_id, debt_id, method, amount_minor, paid_at, created_by)
  select org, id, 'mbank', 1000000, now() - interval '15 days', seller
  from public.debts where id = pg_temp.did('debt:24') and principal_minor > 1500000;
end;
$$;

-- Вчерашняя поставка: склад полон ходовых моделей.
do $$
declare
  org constant uuid := '20000000-0000-0000-0000-000000000001';
  loc constant uuid := '30000000-0000-0000-0000-000000000001';
  receipt constant uuid := pg_temp.did('r:fresh');
  at constant timestamptz := now() - interval '26 hours';
  v record;
  unit uuid;
  line uuid;
  seq int := 500;
begin
  if exists (select 1 from public.receipts where id = receipt) then return; end if;
  insert into public.receipts (id, org_id, location_id, supplier_id, status,
    currency, posted_at, created_at)
  values (receipt, org, loc, pg_temp.did('c:5'), 'posted', 'KGS', at, at);
  for v in
    select pv.id, (pv.sale_price_minor * 90 / 100)::bigint as cost,
           case p.name when 'iPhone 15 Pro' then 4 when 'iPhone 15' then 5
                       when 'Galaxy S24' then 2 else 3 end as qty
    from public.product_variants pv
    join public.products p on p.org_id = pv.org_id and p.id = pv.product_id
    where pv.org_id = org and p.tracking = 'serial' and p.name <> 'Redmi 12'
      and pv.id::text not like '70000000%'
  loop
    for i in 1..v.qty loop
      seq := seq + 1;
      unit := pg_temp.did('u:' || seq);
      line := pg_temp.did('rl:' || seq);
      insert into public.serial_units (id, org_id, variant_id, location_id,
        imei1, condition, battery_pct, received_at, created_at)
      values (unit, org, v.id, loc,
        pg_temp.imei('3567741' || lpad((2840000 + seq * 137)::text, 7, '0')),
        'new', 100, at, at);
      insert into public.serial_unit_costs (id, org_id, cost_minor, currency)
      values (unit, org, v.cost, 'KGS');
      insert into public.receipt_lines (id, org_id, receipt_id, variant_id,
        serial_unit_id, qty, created_at)
      values (line, org, receipt, v.id, unit, 1, at);
      insert into public.receipt_line_costs (id, org_id, unit_cost_minor, currency)
      values (line, org, v.cost, 'KGS');
      insert into public.stock_movements (org_id, location_id, variant_id,
        serial_unit_id, qty, movement_type, doc_type, doc_id, created_at)
      values (org, loc, v.id, unit, 1, 'receipt', 'receipt', receipt, at);
    end loop;
  end loop;
end;
$$;

-- Соседние магазины Маркета: у покупателя есть из чего выбрать, агент
-- Торга отвечает от каждого. Владельцев у них нет, это только витрины.
do $$
declare
  s record;
  g record;
  org uuid;
  loc uuid;
  variant uuid;
  unit uuid;
  receipt uuid;
  i int;
  seq int := 900;
begin
  if exists (select 1 from public.organizations where id = pg_temp.did('o:Smart Point')) then
    return;
  end if;
  for s in
    select * from (values
      ('Smart Point', 'ЦУМ, 2 этаж', 'ЦУМ, 2 этаж, место 14', -100000, 'Чехол и стекло в подарок'),
      ('iStore', 'ЦУМ, 3 этаж', 'ЦУМ, 3 этаж, место 10', 90000, null),
      ('Tech Ala', 'ЦУМ, 1 этаж', 'ЦУМ, 1 этаж, место 8', 150000, null),
      ('Gadget City', 'Old Bishkek', 'Old Bishkek, павильон 31', -50000, 'Кабель в подарок')
    ) v(shop, place, address, shift, gift)
  loop
    org := pg_temp.did('o:' || s.shop);
    loc := pg_temp.did('loc:' || s.shop);
    receipt := pg_temp.did('r:' || s.shop);
    insert into public.organizations (id, name) values (org, s.shop || ' (демо)');
    insert into public.locations (id, org_id, name, address)
    values (loc, org, s.place, s.address);
    insert into public.market_settings (org_id, showcase_enabled, agent_enabled,
      max_discount_pct, gift, opens_at, closes_at)
    values (org, true, true, 2, s.gift, '10:00', '20:00');
    insert into public.receipts (id, org_id, location_id, status, currency, posted_at)
    values (receipt, org, loc, 'posted', 'KGS', now());
    for g in
      select p.name as model, p.brand, v.name as variant, v.attributes,
             v.sale_price_minor as price
      from public.product_variants v
      join public.products p on p.org_id = v.org_id and p.id = v.product_id
      where v.org_id = '20000000-0000-0000-0000-000000000001'
        and p.tracking = 'serial' and p.name <> 'Redmi 12'
        -- Ассортимент у всех разный.
        and abs(hashtext(s.shop || p.name || v.name)) % 10 < 7
    loop
      insert into public.products (id, org_id, name, brand, tracking)
      values (pg_temp.did('p:' || s.shop || g.model), org, g.model, g.brand, 'serial')
      on conflict (id) do nothing;
      variant := pg_temp.did('v:' || s.shop || g.model || g.variant);
      insert into public.product_variants (id, org_id, product_id, name, attributes,
        sale_price_minor, min_price_minor, warranty_months)
      values (variant, org, pg_temp.did('p:' || s.shop || g.model), g.variant,
        g.attributes, g.price + s.shift, (g.price + s.shift) * 95 / 100, 12);
      for i in 1..2 loop
        seq := seq + 1;
        unit := pg_temp.did('u:' || seq);
        insert into public.serial_units (id, org_id, variant_id, location_id, imei1,
          condition, battery_pct)
        values (unit, org, variant, loc,
          pg_temp.imei('3567741' || lpad((2840000 + seq * 137)::text, 7, '0')), 'new', 100);
        insert into public.serial_unit_costs (id, org_id, cost_minor, currency)
        values (unit, org, g.price * 88 / 100, 'KGS');
        insert into public.stock_movements (org_id, location_id, variant_id,
          serial_unit_id, qty, movement_type, doc_type, doc_id)
        values (org, loc, variant, unit, 1, 'receipt', 'receipt', receipt);
      end loop;
    end loop;
  end loop;
end;
$$;

-- Проверка: кэш остатков равен сумме движений, оплаты равны чекам.
do $$
begin
  if exists (
    select 1 from public.stock_balances b
    where b.qty <> (select coalesce(sum(m.qty), 0) from public.stock_movements m
                    where m.location_id = b.location_id and m.variant_id = b.variant_id)
       or b.qty < 0
  ) then raise exception 'остатки не сходятся с движениями'; end if;
  if exists (
    select 1 from public.sales s where s.total_minor <>
      (select coalesce(sum(p.amount_minor), 0) from public.payments p where p.sale_id = s.id)
  ) then raise exception 'оплаты не сходятся с чеками'; end if;
end;
$$;
commit;

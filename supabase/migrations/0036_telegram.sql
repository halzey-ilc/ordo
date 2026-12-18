-- Telegram владельцу (ADR 0019): мгновенные тревоги и вечерний отчёт.
--
-- Всё живёт в базе, без Edge Functions: pg_net отправляет запросы в Telegram,
-- pg_cron раз в 20 секунд забирает новые сообщения боту (getUpdates) и раз в
-- 15 минут проверяет, кому пора отчёт. Так бот выкладывается той же командой,
-- что и миграции.
--
-- Токен и имя бота — в Vault (`tool/telegram_setup.sh`). Пока их нет, все
-- функции молча ничего не делают: продажи и тревоги от этого не зависят.

create extension if not exists pg_net;

alter table public.notification_settings
  add column telegram_link_code text,
  add column telegram_link_expires_at timestamptz,
  add column last_report_on date;

create unique index notification_settings_link_code_idx
  on public.notification_settings (telegram_link_code)
  where telegram_link_code is not null;

-- Состояние опроса бота: одна строка.
create table private.telegram_state (
  id boolean primary key default true check (id),
  update_offset bigint not null default 0,
  request_id bigint,
  requested_at timestamptz
);
insert into private.telegram_state default values;

-- ---------------------------------------------------------------------------
-- Помощники
-- ---------------------------------------------------------------------------

create function private.telegram_secret(p_name text)
returns text
language sql
stable
security definer
set search_path = ''
as $$
  select decrypted_secret from vault.decrypted_secrets where name = p_name
$$;

create function private.tg_escape(p text)
returns text
language sql
immutable
set search_path = ''
as $$
  select replace(replace(replace(coalesce(p, ''), '&', '&amp;'), '<', '&lt;'), '>', '&gt;')
$$;

-- «52 900 сом»: тыйыны отбрасываем, в отчёте они не нужны.
create function private.tg_money(p_minor bigint)
returns text
language sql
immutable
set search_path = ''
as $$
  select case when p_minor < 0 then '−' else '' end
    || regexp_replace((abs(p_minor) / 100)::text, '(\d)(?=(\d{3})+$)', '\1 ', 'g')
    || ' сом'
$$;

create function private.telegram_send(p_chat text, p_text text)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_token text := private.telegram_secret('telegram_bot_token');
begin
  if v_token is null or p_chat is null then
    return;
  end if;
  perform net.http_post(
    url := 'https://api.telegram.org/bot' || v_token || '/sendMessage',
    body := jsonb_build_object(
      'chat_id', p_chat,
      'text', p_text,
      'parse_mode', 'HTML',
      'disable_web_page_preview', true
    ),
    headers := '{"Content-Type": "application/json"}'::jsonb
  );
end;
$$;

-- ---------------------------------------------------------------------------
-- Привязка: приложение просит ссылку, человек жмёт «Start» в боте
-- ---------------------------------------------------------------------------

-- Ссылка t.me/<бот>?start=<код>. Код живёт 15 минут. Только владелец: в
-- отчёте прибыль, а её продавцу не показываем.
create function public.telegram_link(p_org uuid)
returns text
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_bot text := private.telegram_secret('telegram_bot_username');
  v_code text := encode(extensions.gen_random_bytes(6), 'hex');
begin
  if auth.uid() is null or p_org not in (select private.owner_org_ids()) then
    raise exception 'owner only' using errcode = '42501';
  end if;
  if v_bot is null then
    raise exception 'telegram_not_configured' using errcode = 'P0001';
  end if;
  insert into public.notification_settings
    (org_id, user_id, telegram_link_code, telegram_link_expires_at)
  values (p_org, auth.uid(), v_code, now() + interval '15 minutes')
  on conflict (org_id, user_id) do update set
    telegram_link_code = excluded.telegram_link_code,
    telegram_link_expires_at = excluded.telegram_link_expires_at,
    updated_at = now();
  return 'https://t.me/' || v_bot || '?start=' || v_code;
end;
$$;

create function public.telegram_unlink(p_org uuid)
returns void
language sql
security definer
set search_path = ''
as $$
  update public.notification_settings
  set telegram_chat_id = null, telegram_link_code = null, updated_at = now()
  where org_id = p_org and user_id = auth.uid()
$$;

revoke execute on function public.telegram_link(uuid) from public, anon;
revoke execute on function public.telegram_unlink(uuid) from public, anon;
grant execute on function public.telegram_link(uuid) to authenticated;
grant execute on function public.telegram_unlink(uuid) to authenticated;

-- Одно сообщение боту.
create function private.telegram_handle(p_message jsonb)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_chat text := p_message -> 'chat' ->> 'id';
  v_text text := trim(coalesce(p_message ->> 'text', ''));
  v_code text := substring(v_text from '^/start\s+(\S+)');
  v_org text;
begin
  if v_chat is null then
    return;
  end if;
  if v_code is null then
    perform private.telegram_send(v_chat,
      'Это бот Ordo. Чтобы получать отчёт и тревоги, откройте Ordo: '
      || 'Профиль → Telegram → «Подключить».');
    return;
  end if;
  update public.notification_settings ns
  set telegram_chat_id = v_chat,
      telegram_link_code = null,
      telegram_link_expires_at = null,
      updated_at = now()
  from public.organizations o
  where ns.telegram_link_code = v_code
    and ns.telegram_link_expires_at > now()
    and o.id = ns.org_id
  returning o.name into v_org;
  if found then
    perform private.telegram_send(v_chat,
      '<b>Ordo подключён</b> — ' || private.tg_escape(v_org) || E'.\n'
      || 'Тревоги придут сразу, отчёт за день — в 21:00.');
  else
    perform private.telegram_send(v_chat,
      'Ссылка устарела. Откройте Ordo и нажмите «Подключить» ещё раз.');
  end if;
end;
$$;

-- Разбирает ответ прошлого getUpdates и отправляет следующий. Ответ pg_net
-- приходит не сразу, поэтому чтение и запрос разнесены по запускам.
create function private.telegram_poll()
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_token text := private.telegram_secret('telegram_bot_token');
  v_state private.telegram_state;
  v_response record;
  v_update jsonb;
begin
  if v_token is null then
    return;
  end if;
  select * into v_state from private.telegram_state for update;

  if v_state.request_id is not null then
    select status_code, content into v_response
    from net._http_response where id = v_state.request_id;
    if not found and v_state.requested_at > now() - interval '1 minute' then
      return; -- ответ ещё в пути
    end if;
    if found and v_response.status_code = 200 then
      for v_update in
        select * from jsonb_array_elements(
          coalesce(v_response.content::jsonb -> 'result', '[]'::jsonb))
      loop
        v_state.update_offset := greatest(
          v_state.update_offset, (v_update ->> 'update_id')::bigint + 1);
        begin
          perform private.telegram_handle(v_update -> 'message');
        exception when others then
          raise warning 'telegram: не разобрали сообщение: %', sqlerrm;
        end;
      end loop;
    end if;
  end if;

  update private.telegram_state set
    update_offset = v_state.update_offset,
    requested_at = now(),
    request_id = net.http_get(
      url := 'https://api.telegram.org/bot' || v_token || '/getUpdates',
      params := jsonb_build_object(
        'offset', v_state.update_offset::text,
        'timeout', '0',
        'allowed_updates', '["message"]'
      )
    );
end;
$$;

-- ---------------------------------------------------------------------------
-- Мгновенные тревоги
-- ---------------------------------------------------------------------------

create function private.telegram_alert_text(p_alert public.alerts)
returns text
language sql
stable
set search_path = ''
as $$
  select '<b>' || case p_alert.kind
      when 'serial_sold_twice' then 'Телефон продан дважды'
      when 'sale_cancelled_after_payment' then 'Чек отменён после оплаты'
      when 'discount_over_limit' then 'Скидка выше лимита'
      when 'price_below_min' then 'Продажа ниже минимальной цены'
      when 'cash_mismatch' then 'Расхождение в кассе'
      when 'inventory_shortage' then 'Недостача при ревизии'
      else 'Требует внимания'
    end || '</b>'
    || coalesce(E'\n' || private.tg_escape(o.name), '')
    || coalesce(E'\n' || case
      when p_alert.kind = 'cash_mismatch'
        and p_alert.payload ? 'expected' and p_alert.payload ? 'counted' then
        'Должно быть ' || private.tg_money((p_alert.payload ->> 'expected')::bigint)
        || ', насчитали ' || private.tg_money((p_alert.payload ->> 'counted')::bigint)
      when p_alert.payload ? 'total_minor' then
        'Сумма ' || private.tg_money((p_alert.payload ->> 'total_minor')::bigint)
      when p_alert.payload ? 'amount' then
        'Сумма ' || private.tg_money((p_alert.payload ->> 'amount')::bigint)
    end, '')
  from public.organizations o
  where o.id = p_alert.org_id
$$;

create function private.on_alert_telegram()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_chat text;
begin
  if private.telegram_secret('telegram_bot_token') is null then
    return null;
  end if;
  for v_chat in
    select ns.telegram_chat_id
    from public.notification_settings ns
    join public.memberships m
      on m.org_id = ns.org_id and m.user_id = ns.user_id
    where ns.org_id = new.org_id
      and ns.telegram_chat_id is not null
      and ns.instant_alerts_enabled
      and m.role = 'owner' and m.is_active
  loop
    perform private.telegram_send(v_chat, private.telegram_alert_text(new));
  end loop;
  return null;
exception when others then
  -- Тревога важнее сообщения о ней: продажа не должна упасть из-за Telegram.
  raise warning 'telegram: тревогу не отправили: %', sqlerrm;
  return null;
end;
$$;

create trigger alerts_telegram
  after insert on public.alerts
  for each row execute function private.on_alert_telegram();

-- ---------------------------------------------------------------------------
-- Вечерний отчёт
-- ---------------------------------------------------------------------------

create function private.telegram_report_text(p_org uuid, p_day date)
returns text
language plpgsql
stable
security definer
set search_path = ''
as $$
declare
  v_tz text;
  v_name text;
  v_from timestamptz;
  v_to timestamptz;
  v_revenue bigint;
  v_checks int;
  v_cost bigint;
  v_cancelled int;
  v_methods text;
  v_alerts int;
  v_mismatch int;
  v_overdue int;
  v_overdue_sum bigint;
  v_week bigint;
  v_text text;
begin
  select name, timezone into v_name, v_tz
  from public.organizations where id = p_org;
  v_from := p_day::timestamp at time zone v_tz;
  v_to := (p_day + 1)::timestamp at time zone v_tz;

  select coalesce(sum(total_minor), 0)::bigint, count(*)
  into v_revenue, v_checks
  from public.sales
  where org_id = p_org and status = 'completed'
    and completed_at >= v_from and completed_at < v_to;

  select coalesce(sum(l.qty * c.unit_cost_minor), 0)::bigint into v_cost
  from public.sales s
  join public.sale_lines l on l.sale_id = s.id
  join public.sale_line_costs c on c.id = l.id
  where s.org_id = p_org and s.status = 'completed'
    and s.completed_at >= v_from and s.completed_at < v_to;

  select count(*) into v_cancelled
  from public.sales
  where org_id = p_org and status = 'cancelled'
    and cancelled_at >= v_from and cancelled_at < v_to;

  select coalesce(sum(total_minor), 0)::bigint into v_week
  from public.sales
  where org_id = p_org and status = 'completed'
    and completed_at >= v_from - interval '7 days'
    and completed_at < v_to - interval '7 days';

  select string_agg(label || ' ' || private.tg_money(minor), ', ' order by minor desc)
  into v_methods
  from (
    select case p.method
        when 'cash' then 'наличные' when 'mbank' then 'МБанк'
        when 'odengi' then 'О!Деньги' when 'card' then 'карта'
        when 'debt' then 'в долг' when 'trade_in' then 'trade-in'
        else p.method end as label,
      sum(p.amount_minor)::bigint as minor
    from public.payments p
    join public.sales s on s.id = p.sale_id
    where s.org_id = p_org and s.status = 'completed'
      and s.completed_at >= v_from and s.completed_at < v_to
    group by 1
  ) m;

  select count(*) into v_alerts
  from public.alerts where org_id = p_org and resolved_at is null;

  select count(*) into v_mismatch
  from public.shifts
  where org_id = p_org and closed_at >= v_from and closed_at < v_to
    and counted_cash_minor is distinct from expected_cash_minor;

  select count(*), coalesce(sum(private.debt_left(d.id)), 0)::bigint
  into v_overdue, v_overdue_sum
  from public.debts d
  where d.org_id = p_org and d.status = 'open' and d.due_date < p_day
    and private.debt_left(d.id) > 0;

  v_text := '<b>' || private.tg_escape(v_name) || ' · '
    || to_char(p_day, 'DD.MM') || E'</b>\n\n';
  if v_checks = 0 then
    v_text := v_text || E'Продаж сегодня не было.\n';
  else
    v_text := v_text
      || 'Выручка: <b>' || private.tg_money(v_revenue) || E'</b>\n'
      || 'Прибыль: ' || private.tg_money(v_revenue - v_cost) || E'\n'
      || 'Чеков: ' || v_checks
      || ', средний ' || private.tg_money(v_revenue / v_checks) || E'\n'
      || coalesce('Оплата: ' || v_methods || E'\n', '');
    if v_week > 0 then
      v_text := v_text || 'Неделю назад: ' || private.tg_money(v_week)
        || ' (' || case when v_revenue >= v_week then '+' else '−' end
        || abs(round((v_revenue - v_week) * 100.0 / v_week))::int || E'%)\n';
    end if;
  end if;
  if v_cancelled > 0 then
    v_text := v_text || 'Отменено чеков: ' || v_cancelled || E'\n';
  end if;
  if v_mismatch > 0 then
    v_text := v_text || 'Касса не сошлась в сменах: ' || v_mismatch || E'\n';
  end if;
  if v_overdue > 0 then
    v_text := v_text || 'Просрочено долгов: ' || v_overdue
      || ' на ' || private.tg_money(v_overdue_sum) || E'\n';
  end if;
  v_text := v_text || case when v_alerts > 0
    then E'\nТревог без решения: ' || v_alerts || '. Разберите в Ordo.'
    else E'\nТревог нет.' end;
  return v_text;
end;
$$;

create function private.telegram_daily()
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  r record;
begin
  if private.telegram_secret('telegram_bot_token') is null then
    return;
  end if;
  for r in
    select ns.id, ns.org_id, ns.telegram_chat_id,
      (now() at time zone o.timezone)::date as today
    from public.notification_settings ns
    join public.organizations o on o.id = ns.org_id
    join public.memberships m
      on m.org_id = ns.org_id and m.user_id = ns.user_id
    where ns.telegram_chat_id is not null
      and ns.daily_report_enabled
      and m.role = 'owner' and m.is_active
      and (now() at time zone o.timezone)::time >= ns.daily_report_time
      and ns.last_report_on is distinct from (now() at time zone o.timezone)::date
  loop
    begin
      perform private.telegram_send(r.telegram_chat_id,
        private.telegram_report_text(r.org_id, r.today));
      update public.notification_settings
      set last_report_on = r.today where id = r.id;
    exception when others then
      raise warning 'telegram: отчёт % не собран: %', r.org_id, sqlerrm;
    end;
  end loop;
end;
$$;

revoke execute on function
  private.telegram_secret(text),
  private.telegram_send(text, text),
  private.telegram_handle(jsonb),
  private.telegram_poll(),
  private.telegram_daily(),
  private.telegram_report_text(uuid, date)
from public;

select cron.schedule('telegram-poll', '20 seconds', 'select private.telegram_poll()');
select cron.schedule('telegram-daily', '*/15 * * * *', 'select private.telegram_daily()');

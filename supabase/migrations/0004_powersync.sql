-- PowerSync: публикация для логической репликации и окно продаж 90 дней.
-- Правила синхронизации: powersync/config/sync-config.yaml, решения: ADR 0003.

-- -------------------------------------------------------------------------
-- Окно продаж на устройстве
-- -------------------------------------------------------------------------

-- В правилах синхронизации нельзя использовать текущее время, поэтому
-- «последние 90 дней» — это флаг, который раз в сутки снимает сервер.
-- Продажа без флага остаётся на сервере и уходит с устройств.
alter table public.sales
  add column sync_recent boolean not null default true;

create index sales_sync_recent_idx on public.sales (created_at) where sync_recent;

-- Смена sync_recent — служебная пометка, а не изменение чека: она не должна
-- менять updated_at и попадать в журнал. Триггеры sales пересоздаются с WHEN
-- (OLD в WHEN нельзя для INSERT, поэтому аудит делится на два триггера).
drop trigger set_updated_at on public.sales;
create trigger set_updated_at before update on public.sales
  for each row
  when ((to_jsonb(old) - 'sync_recent') is distinct from (to_jsonb(new) - 'sync_recent'))
  execute function private.set_updated_at();

drop trigger audit_row on public.sales;
create trigger audit_row after insert or delete on public.sales
  for each row execute function private.audit_row();
create trigger audit_row_update after update on public.sales
  for each row
  when ((to_jsonb(old) - 'sync_recent') is distinct from (to_jsonb(new) - 'sync_recent'))
  execute function private.audit_row();

create function private.expire_synced_sales(p_days integer default 90)
returns integer
language plpgsql
security definer
set search_path = ''
as $$
declare
  affected integer;
begin
  update public.sales
  set sync_recent = false
  where sync_recent
    and created_at < now() - make_interval(days => p_days);
  get diagnostics affected = row_count;
  return affected;
end;
$$;

revoke execute on function private.expire_synced_sales(integer) from public;

create extension if not exists pg_cron;

-- 00:05 по Бишкеку (UTC+6).
select cron.schedule(
  'expire-synced-sales',
  '5 18 * * *',
  'select private.expire_synced_sales()'
);

-- -------------------------------------------------------------------------
-- Публикация для PowerSync
-- -------------------------------------------------------------------------

-- Только таблицы, которые есть в правилах синхронизации. Таблицы «на будущее»,
-- журнал аудита и движения склада на устройство не идут.
create publication powersync for table
  public.organizations,
  public.locations,
  public.profiles,
  public.memberships,
  public.membership_locations,
  public.notification_settings,
  public.categories,
  public.products,
  public.product_variants,
  public.custom_fields,
  public.contacts,
  public.fx_rates,
  public.alerts,
  public.serial_units,
  public.stock_balances,
  public.shifts,
  public.sales,
  public.sale_lines,
  public.payments,
  public.refunds,
  public.refund_lines,
  public.trade_ins,
  public.debts,
  public.debt_payments,
  public.installment_schedule,
  public.receipts,
  public.receipt_lines,
  public.transfers,
  public.transfer_lines,
  public.write_offs,
  public.write_off_lines,
  public.inventories,
  public.inventory_lines,
  public.serial_unit_costs,
  public.variant_costs,
  public.sale_line_costs,
  public.receipt_line_costs,
  public.expenses;

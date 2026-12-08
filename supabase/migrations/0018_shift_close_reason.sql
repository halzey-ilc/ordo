-- Закрытие смены с причиной расхождения (дизайн F-08b).
--
-- Продавец, у которого касса не сошлась, сразу выбирает причину: сдача,
-- расход без чека, ошибка в чеке или «не знаю», и может дописать пару слов.
-- Причина хранится в смене и уходит в тревогу владельцу, чтобы тот решал,
-- не переспрашивая.

alter table public.shifts
  add column close_reason text
    check (close_reason in ('change', 'expense', 'receipt_error', 'unknown')),
  add column close_note text check (char_length(close_note) <= 500);

-- p: {id, counted_cash_minor, closed_at?, reason?, note?}
create or replace function public.post_shift_close(p jsonb)
returns bigint
language plpgsql
security definer
set search_path = ''
as $$
declare
  s public.shifts;
  expected bigint;
  counted bigint := (p ->> 'counted_cash_minor')::bigint;
  reason text := nullif(p ->> 'reason', '');
  note text := nullif(btrim(p ->> 'note'), '');
begin
  select * into s from public.shifts where id = (p ->> 'id')::uuid for update;
  if s.id is null then
    raise exception 'shift_not_found' using errcode = 'P0001';
  end if;
  perform private.require_location(s.location_id);
  if s.status = 'closed' then
    return s.expected_cash_minor;
  end if;
  expected := private.shift_expected_cash(s.id);
  -- Касса сошлась: причина ни к чему.
  if counted is not distinct from expected then
    reason := null;
    note := null;
  end if;
  update public.shifts
  set status = 'closed',
      counted_cash_minor = counted,
      expected_cash_minor = expected,
      closed_by = auth.uid(),
      closed_at = coalesce((p ->> 'closed_at')::timestamptz, now()),
      close_reason = reason,
      close_note = note
  where id = s.id;
  if counted is distinct from expected then
    insert into public.alerts (org_id, kind, severity, entity, entity_id, payload)
    values (
      s.org_id, 'cash_mismatch',
      case when abs(coalesce(counted, 0) - expected) >= 100000
           then 'critical' else 'warning' end,
      'shifts', s.id,
      jsonb_strip_nulls(jsonb_build_object(
        'expected', expected, 'counted', counted,
        'closed_by', auth.uid(), 'reason', reason, 'note', note))
    );
  end if;
  return expected;
end;
$$;

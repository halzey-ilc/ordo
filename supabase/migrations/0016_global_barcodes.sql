-- Общая база штрихкодов: новый товар заполняется по скану.
--
-- База учится на магазинах: первый, кто завёл товар со штрихкодом,
-- даёт ему название, бренд и способ учёта. Цены, остатки и себестоимость
-- в общую базу не попадают — только то, что напечатано на коробке.

create function private.learn_barcode()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  if new.barcode is null or new.barcode !~ '^[0-9]{8,14}$' then
    return new;
  end if;
  insert into public.global_barcodes (barcode, name, brand, attributes, source)
  select new.barcode, p.name, nullif(btrim(p.brand), ''),
         jsonb_build_object('tracking', p.tracking), 'shops'
  from public.products p
  where p.id = new.product_id
  on conflict (barcode) do nothing;
  return new;
end;
$$;

create trigger learn_barcode
  after insert or update of barcode on public.product_variants
  for each row execute function private.learn_barcode();

-- Уже заведённые товары.
insert into public.global_barcodes (barcode, name, brand, attributes, source)
select distinct on (v.barcode) v.barcode, p.name, nullif(btrim(p.brand), ''),
       jsonb_build_object('tracking', p.tracking), 'shops'
from public.product_variants v
join public.products p on p.id = v.product_id
where v.barcode ~ '^[0-9]{8,14}$'
order by v.barcode, v.created_at
on conflict (barcode) do nothing;

-- {name, brand, tracking} или null. Только вошедшим: перебор базы
-- анонимно не нужен никому, кроме конкурентов-парсеров.
create function public.barcode_lookup(p_barcode text)
returns jsonb
language sql
stable
security definer
set search_path = ''
as $$
  select jsonb_build_object(
    'name', g.name, 'brand', g.brand, 'tracking', g.attributes ->> 'tracking'
  )
  from public.global_barcodes g
  where g.barcode = btrim(p_barcode) and auth.uid() is not null
$$;

revoke all on function public.barcode_lookup(text) from public, anon;
grant execute on function public.barcode_lookup(text) to authenticated;

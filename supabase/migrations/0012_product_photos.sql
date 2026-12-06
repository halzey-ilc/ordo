-- Фото товаров: Supabase Storage, бакет product-photos.
--
-- Путь файла: <org_id>/<product_id>/<uuid>.jpg. Читать может кто угодно
-- (фото показываются покупателям в Ordo Market, в них нет тайны), писать —
-- только владелец и администратор своей организации: первая папка пути
-- должна быть id их организации. Файл не перезаписывается: новое фото —
-- новый путь, поэтому кэш на телефонах никогда не устаревает.

insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('product-photos', 'product-photos', true, 2097152, array['image/jpeg'])
on conflict (id) do nothing;

-- Первая папка пути как uuid; мусор вместо uuid — null, а не ошибка.
create function private.photo_org(p_name text)
returns uuid
language plpgsql
immutable
set search_path = ''
as $$
begin
  return (storage.foldername(p_name))[1]::uuid;
exception when others then
  return null;
end;
$$;

grant execute on function private.photo_org(text) to authenticated;

create policy product_photos_insert on storage.objects for insert
  to authenticated with check (
    bucket_id = 'product-photos'
    and private.photo_org(name) in (select private.manager_org_ids())
  );

create policy product_photos_delete on storage.objects for delete
  to authenticated using (
    bucket_id = 'product-photos'
    and private.photo_org(name) in (select private.manager_org_ids())
  );

-- Чужой путь в карточке товара не принимаем: фото другой организации
-- в каталоге — это ошибка или попытка подмены.
alter table public.products add constraint products_photo_path_check check (
  photo_path is null
  or (photo_path like org_id::text || '/%' and photo_path like '%.jpg')
);

-- Market: фото в выдаче витрин. Тип результата меняется — пересоздаём.
drop function public.market_search(text, uuid, integer);

create function public.market_search(
  p_query text default '',
  p_org uuid default null,
  p_limit integer default 100
)
returns table (
  variant_id uuid,
  org_id uuid,
  shop_name text,
  location_id uuid,
  location_name text,
  location_address text,
  product_name text,
  variant_name text,
  brand text,
  is_serial boolean,
  price_minor bigint,
  currency text,
  qty integer,
  warranty_months smallint,
  photo_path text
)
language sql
stable
security definer
set search_path = ''
as $$
  select v.id, o.id, o.name, l.id, l.name, l.address, p.name, v.name, p.brand,
         p.tracking = 'serial', v.sale_price_minor, v.price_currency, b.qty,
         v.warranty_months, p.photo_path
  from public.stock_balances b
  join public.product_variants v on v.id = b.variant_id
  join public.products p on p.id = v.product_id
  join public.locations l on l.id = b.location_id
  join public.organizations o on o.id = b.org_id
  join public.market_settings s on s.org_id = o.id and s.showcase_enabled
  where auth.uid() is not null
    and b.qty > 0
    and l.is_active
    and v.archived_at is null
    and p.archived_at is null
    and (p_org is null or o.id = p_org)
    and private.matches_words(
      p.name || ' ' || coalesce(v.name, '') || ' ' || coalesce(p.brand, ''),
      p_query
    )
  order by v.sale_price_minor, o.name
  limit least(greatest(coalesce(p_limit, 100), 1), 500)
$$;

revoke execute on function public.market_search(text, uuid, integer) from public, anon;
grant execute on function public.market_search(text, uuid, integer) to authenticated;

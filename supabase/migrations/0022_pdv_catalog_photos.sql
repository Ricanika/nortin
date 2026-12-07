-- Fotos dos produtos a partir do catálogo da Nitron (planilha ProdutosNitron2026: REF → link da imagem).
-- Todo produto da curva cuja referência está no catálogo ganha a foto sozinho.
-- Foto tirada no app (origem 'app') nunca é substituída.

create table public.pdv_catalog_photos (
  referencia text primary key,
  url text not null,
  updated_at timestamptz not null default now()
);
alter table public.pdv_catalog_photos enable row level security;
create policy pdv_catalog_read on public.pdv_catalog_photos for select to authenticated using (true);

create function public.pdv_curve_photo() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  insert into pdv_product_photos (codprod, url, origem)
  select new.codprod, k.url, 'erp'
    from pdv_catalog_photos k
   where upper(trim(k.referencia)) = upper(trim(new.referencia))
  on conflict (codprod) do nothing;
  return new;
end;
$$;

create trigger pdv_curve_photo after insert on public.pdv_curve
  for each row execute function public.pdv_curve_photo();

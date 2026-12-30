-- Supabase > SQL Editor'e yapıştırıp bir kez çalıştır.
create table public.katkilar (
  id uuid primary key default gen_random_uuid(),
  kod_ozeti text not null unique,          -- silme kodunun özeti, kodun kendisi saklanmaz
  bolum text not null,
  dersler jsonb not null,                  -- [{c:kod, n:ad, k:kredi, g:harf, t:kaçıncı dönem}]
  metin_surumu text not null,
  ay date not null default date_trunc('month', now())::date
);
create table public.yoneticiler (kullanici uuid primary key);

alter table public.katkilar enable row level security;
alter table public.yoneticiler enable row level security;
revoke all on public.katkilar, public.yoneticiler from anon, authenticated;
grant select, delete on public.katkilar to authenticated;
grant select on public.yoneticiler to authenticated;
create policy kendi on public.yoneticiler for select to authenticated using (kullanici = auth.uid());
create policy oku on public.katkilar for select to authenticated
  using (exists (select 1 from public.yoneticiler y where y.kullanici = auth.uid()));
create policy sil on public.katkilar for delete to authenticated
  using (exists (select 1 from public.yoneticiler y where y.kullanici = auth.uid()));

-- Ziyaretçi tabloya dokunamaz, yalnızca bu iki işlevi çağırabilir.
create function public.katki_ver(p_kod text, p_bolum text, p_dersler jsonb, p_surum text)
returns void language plpgsql security definer set search_path = '' as $$
declare d jsonb; temiz jsonb := '[]'::jsonb;
begin
  if p_kod is null or p_kod !~ '^[0-9a-f]{32}$' then raise exception 'kod'; end if;
  if p_bolum is null or length(trim(p_bolum)) not between 3 and 60 or p_bolum ~ '\d' then raise exception 'bolum'; end if;
  if p_surum is null or length(p_surum) > 20 then raise exception 'surum'; end if;
  if p_dersler is null or jsonb_typeof(p_dersler) <> 'array' then raise exception 'dersler'; end if;
  if jsonb_array_length(p_dersler) not between 1 and 120 then raise exception 'dersler'; end if;
  for d in select * from jsonb_array_elements(p_dersler) loop
    if coalesce(d->>'c','') !~ '^[A-Z]{3}[0-9]{4}$'
       or coalesce(d->>'g','') not in ('AA','BA','BB','CB','CC','DC','DD','FD','FF','F0')
       or coalesce(d->>'k','') !~ '^[0-9]{1,2}(\.[0-9])?$'
       or coalesce(d->>'t','') !~ '^[0-9]{1,2}$' then raise exception 'ders'; end if;
    temiz := temiz || jsonb_build_object('c',d->>'c','n',left(coalesce(d->>'n',''),80),'k',(d->>'k')::numeric,'g',d->>'g','t',(d->>'t')::int);
  end loop;
  insert into public.katkilar (kod_ozeti, bolum, dersler, metin_surumu)
  values (encode(sha256(convert_to(p_kod,'utf8')),'hex'), trim(p_bolum), temiz, p_surum)
  on conflict (kod_ozeti) do update set bolum = excluded.bolum, dersler = excluded.dersler, metin_surumu = excluded.metin_surumu, ay = excluded.ay;
end $$;

create function public.katki_sil(p_kod text) returns boolean
language plpgsql security definer set search_path = '' as $$
begin
  delete from public.katkilar where kod_ozeti = encode(sha256(convert_to(coalesce(p_kod,''),'utf8')),'hex');
  return found;
end $$;
revoke all on function public.katki_ver(text,text,jsonb,text), public.katki_sil(text) from public;
grant execute on function public.katki_ver(text,text,jsonb,text), public.katki_sil(text) to anon, authenticated;

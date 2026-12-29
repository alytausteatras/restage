-- RE:STAGE nuomos platforma: duomenų bazės schema (1 etapas)
-- Skaityti katalogą gali visi, keisti gali tik lentelėje „darbuotojai“ įrašyti teatro darbuotojai.

create table if not exists public.daiktai (
  id text primary key check (id ~ '^[a-z0-9-]+$'),
  pavadinimas text not null,
  kategorija text not null check (kategorija in ('Rekvizitas','Kostiumas','Dekoracija')),
  budai text[] not null default '{nuoma}' check (budai <@ array['nuoma','pardavimas','atidavimas'] and cardinality(budai) > 0),
  verte numeric(10,2) not null check (verte >= 0),
  pardavimo_kaina numeric(10,2) check (pardavimo_kaina >= 0),
  ku numeric(3,1) not null default 1 check (ku in (1, 1.5, 2)),
  ks numeric(3,1) not null default 1 check (ks in (1, 1.3, 1.6)),
  dydzio_klase text not null default 'S' check (dydzio_klase in ('S','M','L')),
  piesinys text not null default 'chair',
  nuotrauka text not null default '',
  aprasymas text not null default '',
  matmenys text not null default '',
  dydis text not null default '',
  savininkas text not null default 'Alytaus miesto teatras',
  pridetas date not null default current_date,
  uzimta jsonb not null default '[]' check (jsonb_typeof(uzimta) = 'array'),
  busena text not null default 'aktyvus' check (busena in ('aktyvus','rezervuota','baigta')),
  rezervuota_iki date,
  eile integer not null default 1000,
  atnaujinta timestamptz not null default now()
);

create table if not exists public.nustatymai (
  id integer primary key default 1 check (id = 1),
  duomenys jsonb not null
);

create table if not exists public.darbuotojai (
  user_id uuid primary key references auth.users (id) on delete cascade,
  pastaba text not null default ''
);

create schema if not exists private;
grant usage on schema private to authenticated;

create or replace function private.yra_darbuotojas() returns boolean
language sql stable security definer set search_path = ''
as $$ select exists (select 1 from public.darbuotojai d where d.user_id = (select auth.uid())) $$;
revoke all on function private.yra_darbuotojas() from public;
grant execute on function private.yra_darbuotojas() to authenticated;

create or replace function private.zymeti_atnaujinta() returns trigger
language plpgsql set search_path = ''
as $$ begin new.atnaujinta := now(); return new; end $$;
create or replace trigger daiktai_atnaujinta before update on public.daiktai
  for each row execute function private.zymeti_atnaujinta();

alter table public.daiktai enable row level security;
alter table public.nustatymai enable row level security;
alter table public.darbuotojai enable row level security;

revoke all on public.daiktai, public.nustatymai, public.darbuotojai from anon, authenticated;
grant select on public.daiktai, public.nustatymai to anon, authenticated;
grant insert, update on public.daiktai to authenticated;
grant update on public.nustatymai to authenticated;
grant select on public.darbuotojai to authenticated;

create policy "katalogas viesas" on public.daiktai for select to anon, authenticated using (busena <> 'baigta');
create policy "darbuotojai mato viska" on public.daiktai for select to authenticated using ((select private.yra_darbuotojas()));
create policy "darbuotojai prideda" on public.daiktai for insert to authenticated with check ((select private.yra_darbuotojas()));
create policy "darbuotojai keicia" on public.daiktai for update to authenticated using ((select private.yra_darbuotojas())) with check ((select private.yra_darbuotojas()));
create policy "nustatymai viesi" on public.nustatymai for select to anon, authenticated using (true);
create policy "darbuotojai keicia nustatymus" on public.nustatymai for update to authenticated using ((select private.yra_darbuotojas())) with check ((select private.yra_darbuotojas()));
create policy "mato savo irasa" on public.darbuotojai for select to authenticated using (user_id = (select auth.uid()));

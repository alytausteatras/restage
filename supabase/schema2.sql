-- RE:STAGE 2 etapas: registruoti naudotojai, jų daiktai, užklausos ir sandoriai.
-- Pritaikyta Supabase projekte „restage“ 2026-12-29.

-- migracija: platforma_naudotojai_uzklausos
-- 2 etapas: registruoti naudotojai, jų daiktai, užklausos ir sandoriai

create table public.profiliai (
  user_id uuid primary key references auth.users (id) on delete cascade,
  vardas text not null default '' check (char_length(vardas) <= 120),
  tipas text not null default 'fiz' check (tipas in ('fiz','jur')),
  imone text not null default '' check (char_length(imone) <= 200),
  imones_kodas text not null default '' check (char_length(imones_kodas) <= 30),
  pvm_kodas text not null default '' check (char_length(pvm_kodas) <= 30),
  adresas text not null default '' check (char_length(adresas) <= 300),
  tel text not null default '' check (char_length(tel) <= 40),
  sukurta timestamptz not null default now()
);
alter table public.profiliai enable row level security;
revoke all on public.profiliai from anon, authenticated;
grant select, insert, update on public.profiliai to authenticated;
create policy "mato savo profili" on public.profiliai for select to authenticated using (user_id = (select auth.uid()) or (select private.yra_darbuotojas()));
create policy "kuria savo profili" on public.profiliai for insert to authenticated with check (user_id = (select auth.uid()));
create policy "keicia savo profili" on public.profiliai for update to authenticated using (user_id = (select auth.uid())) with check (user_id = (select auth.uid()));

create or replace function private.naujas_profilis() returns trigger
language plpgsql security definer set search_path = ''
as $$
declare m jsonb := coalesce(new.raw_user_meta_data, '{}'::jsonb);
begin
  insert into public.profiliai (user_id, vardas, tipas, imone, imones_kodas, pvm_kodas, adresas, tel)
  values (new.id,
    left(coalesce(m->>'vardas',''),120),
    case when m->>'tipas' = 'jur' then 'jur' else 'fiz' end,
    left(coalesce(m->>'imone',''),200), left(coalesce(m->>'imones_kodas',''),30),
    left(coalesce(m->>'pvm_kodas',''),30), left(coalesce(m->>'adresas',''),300), left(coalesce(m->>'tel',''),40))
  on conflict (user_id) do nothing;
  return new;
end $$;
create trigger naujas_profilis after insert on auth.users for each row execute function private.naujas_profilis();
insert into public.profiliai (user_id) select id from auth.users on conflict do nothing;

alter table public.daiktai add column savininko_id uuid references auth.users (id) on delete set null;
alter table public.daiktai add column kaina_parai numeric(10,2) check (kaina_parai >= 0);
alter table public.daiktai drop constraint if exists daiktai_busena_check;
alter table public.daiktai add constraint daiktai_busena_check check (busena in ('aktyvus','rezervuota','baigta','paslepta'));
create index on public.daiktai (savininko_id);

drop policy "katalogas viesas" on public.daiktai;
create policy "katalogas viesas" on public.daiktai for select to anon, authenticated using (busena not in ('baigta','paslepta'));
create policy "savininkas mato savo" on public.daiktai for select to authenticated using (savininko_id = (select auth.uid()));
create policy "naudotojas ikelia savo" on public.daiktai for insert to authenticated with check (savininko_id = (select auth.uid()) and busena = 'aktyvus');
create policy "savininkas keicia savo" on public.daiktai for update to authenticated using (savininko_id = (select auth.uid())) with check (savininko_id = (select auth.uid()) and busena <> 'paslepta');
create policy "savininkas trina savo" on public.daiktai for delete to authenticated using (savininko_id = (select auth.uid()));
grant delete on public.daiktai to authenticated;

create or replace function private.daikto_savininkas() returns trigger
language plpgsql security definer set search_path = ''
as $$
begin
  if new.savininko_id is not null then
    select coalesce(nullif(p.imone,''), nullif(p.vardas,''), 'Privatus savininkas') into new.savininkas
      from public.profiliai p where p.user_id = new.savininko_id;
    new.savininkas := coalesce(new.savininkas, 'Privatus savininkas');
  elsif tg_op = 'INSERT' or old.savininko_id is not null then
    new.savininkas := 'Alytaus miesto teatras';
  end if;
  return new;
end $$;
create trigger daikto_savininkas before insert or update on public.daiktai for each row execute function private.daikto_savininkas();

create table public.uzklausos (
  id uuid primary key default gen_random_uuid(),
  grupe uuid not null,
  daikto_id text not null references public.daiktai (id) on delete cascade,
  daikto_pavadinimas text not null,
  pirkejo_id uuid not null references auth.users (id) on delete cascade,
  pardavejo_id uuid references auth.users (id) on delete set null,
  budas text not null check (budas in ('nuoma','pirkimas','atidavimas')),
  nuo date, iki date,
  suma numeric(10,2) not null default 0 check (suma >= 0),
  zinute text not null default '' check (char_length(zinute) <= 2000),
  kontaktai jsonb not null default '{}',
  busena text not null default 'nauja' check (busena in ('nauja','patvirtinta','atmesta','ivykdyta','atsaukta')),
  atsiimti_iki date,
  sukurta timestamptz not null default now(),
  atnaujinta timestamptz not null default now(),
  check (budas <> 'nuoma' or (nuo is not null and iki is not null and iki > nuo))
);
create index on public.uzklausos (pirkejo_id);
create index on public.uzklausos (pardavejo_id);
create index on public.uzklausos (daikto_id);
alter table public.uzklausos enable row level security;
revoke all on public.uzklausos from anon, authenticated;
grant select on public.uzklausos to authenticated;
create policy "mato savo uzklausas" on public.uzklausos for select to authenticated using (
  pirkejo_id = (select auth.uid()) or pardavejo_id = (select auth.uid())
  or (pardavejo_id is null and (select private.yra_darbuotojas())));

create or replace function private.kertasi(u jsonb, a date, b date) returns boolean
language sql immutable set search_path = ''
as $$ select exists (select 1 from jsonb_array_elements(coalesce(u,'[]'::jsonb)) e where (e->>0)::date <= b and (e->>1)::date >= a) $$;

create or replace function public.pateikti_uzklausas(p jsonb) returns uuid
language plpgsql security definer set search_path = ''
as $$
declare uid uuid := auth.uid(); g uuid := gen_random_uuid(); e jsonb; d public.daiktai; b text; a date; z date;
begin
  if uid is null then raise exception 'Prisijunkite, kad galėtumėte siųsti užklausą.'; end if;
  if jsonb_typeof(p->'eilutes') <> 'array' or jsonb_array_length(p->'eilutes') = 0 then raise exception 'Krepšelis tuščias.'; end if;
  if jsonb_array_length(p->'eilutes') > 30 then raise exception 'Per daug daiktų vienoje užklausoje.'; end if;
  for e in select * from jsonb_array_elements(p->'eilutes') loop
    select * into d from public.daiktai where id = e->>'daikto_id' for update;
    if not found or d.busena in ('baigta','paslepta') then raise exception 'Daiktas nebeprieinamas.'; end if;
    if d.savininko_id = uid then raise exception 'Negalima užsakyti savo daikto „%“.', d.pavadinimas; end if;
    b := e->>'budas';
    if b = 'nuoma' then
      if not 'nuoma' = any(d.budai) then raise exception '„%“ nenuomojamas.', d.pavadinimas; end if;
      a := (e->>'nuo')::date; z := (e->>'iki')::date;
      if a is null or z is null or z <= a or a < current_date then raise exception 'Netinkamos nuomos datos.'; end if;
      if private.kertasi(d.uzimta, a, z) then raise exception '„%“ pasirinktomis datomis užimtas.', d.pavadinimas; end if;
    elsif b in ('pirkimas','atidavimas') then
      if not (case b when 'pirkimas' then 'pardavimas' else 'atidavimas' end) = any(d.budai) then raise exception '„%“ šiuo būdu neprieinamas.', d.pavadinimas; end if;
      a := null; z := null;
    else raise exception 'Netinkamas būdas.'; end if;
    if d.rezervuota_iki is not null and d.rezervuota_iki >= current_date then raise exception '„%“ rezervuotas kitam.', d.pavadinimas; end if;
    insert into public.uzklausos (grupe, daikto_id, daikto_pavadinimas, pirkejo_id, pardavejo_id, budas, nuo, iki, suma, zinute, kontaktai)
    values (g, d.id, d.pavadinimas, uid, d.savininko_id, b, a, z,
      greatest(coalesce((e->>'suma')::numeric, 0), 0), left(coalesce(p->>'zinute',''), 2000), coalesce(p->'kontaktai','{}'::jsonb));
  end loop;
  return g;
end $$;

create or replace function public.keisti_uzklausa(p_id uuid, p_veiksmas text, p_data date default null) returns void
language plpgsql security definer set search_path = ''
as $$
declare uid uuid := auth.uid(); u public.uzklausos; d public.daiktai; pard boolean; pirk boolean;
begin
  select * into u from public.uzklausos where id = p_id for update;
  if not found then raise exception 'Užklausa nerasta.'; end if;
  pard := u.pardavejo_id = uid or (u.pardavejo_id is null and private.yra_darbuotojas());
  pirk := u.pirkejo_id = uid;
  if not (coalesce(pard,false) or coalesce(pirk,false)) then raise exception 'Neturite teisių.'; end if;
  select * into d from public.daiktai where id = u.daikto_id for update;

  if p_veiksmas = 'patvirtinti' then
    if not pard or u.busena <> 'nauja' then raise exception 'Šios užklausos patvirtinti negalima.'; end if;
    if u.budas = 'nuoma' then
      if private.kertasi(d.uzimta, u.nuo, u.iki) then raise exception 'Šios datos jau užimtos kita nuoma.'; end if;
      if d.rezervuota_iki is not null and d.rezervuota_iki >= u.nuo then raise exception 'Daiktas rezervuotas atidavimui ar pardavimui.'; end if;
      update public.daiktai set uzimta = coalesce(uzimta,'[]'::jsonb) || jsonb_build_array(jsonb_build_array(u.nuo::text, u.iki::text)) where id = d.id;
    else
      if p_data is null or p_data < current_date then raise exception 'Nurodykite, iki kada atsiimti daiktą.'; end if;
      if d.busena = 'baigta' then raise exception 'Daiktas jau parduotas ar atiduotas.'; end if;
      if d.rezervuota_iki is not null and d.rezervuota_iki >= current_date then raise exception 'Daiktas jau rezervuotas kitam.'; end if;
      if private.kertasi(d.uzimta, current_date, p_data) then raise exception 'Iki šios datos daiktas išnuomotas. Atsiėmimo data turi būti po nuomos.'; end if;
      update public.uzklausos set busena = 'atsaukta', atnaujinta = now()
        where daikto_id = d.id and id <> u.id and budas <> 'nuoma' and busena = 'patvirtinta';
      update public.daiktai set busena = 'rezervuota', rezervuota_iki = p_data where id = d.id;
      u.atsiimti_iki := p_data;
    end if;
    update public.uzklausos set busena = 'patvirtinta', atsiimti_iki = u.atsiimti_iki, atnaujinta = now() where id = u.id;

  elsif p_veiksmas = 'atmesti' then
    if not pard or u.busena <> 'nauja' then raise exception 'Šios užklausos atmesti negalima.'; end if;
    update public.uzklausos set busena = 'atmesta', atnaujinta = now() where id = u.id;

  elsif p_veiksmas = 'ivykdyta' then
    if not pard or u.busena <> 'patvirtinta' then raise exception 'Pažymėti įvykdyta galima tik patvirtintą užklausą.'; end if;
    if u.budas <> 'nuoma' then
      update public.daiktai set busena = 'baigta', rezervuota_iki = null where id = d.id;
      update public.uzklausos set busena = 'atmesta', atnaujinta = now()
        where daikto_id = d.id and id <> u.id and busena = 'nauja';
    end if;
    update public.uzklausos set busena = 'ivykdyta', atnaujinta = now() where id = u.id;

  elsif p_veiksmas = 'atsaukti' then
    if not (u.busena = 'nauja' and pirk) and not (u.busena = 'patvirtinta' and (pard or pirk)) then raise exception 'Šios užklausos atšaukti negalima.'; end if;
    if u.busena = 'patvirtinta' then
      if u.budas = 'nuoma' then
        update public.daiktai set uzimta = coalesce((select jsonb_agg(e) from jsonb_array_elements(uzimta) e
          where not (e->>0 = u.nuo::text and e->>1 = u.iki::text)), '[]'::jsonb) where id = d.id;
      elsif d.busena = 'rezervuota' and d.rezervuota_iki is not distinct from u.atsiimti_iki then
        update public.daiktai set busena = 'aktyvus', rezervuota_iki = null where id = d.id;
      end if;
    end if;
    update public.uzklausos set busena = 'atsaukta', atnaujinta = now() where id = u.id;
  else
    raise exception 'Nežinomas veiksmas.';
  end if;
end $$;

revoke all on function public.pateikti_uzklausas(jsonb) from public, anon;
revoke all on function public.keisti_uzklausa(uuid, text, date) from public, anon;
grant execute on function public.pateikti_uzklausas(jsonb) to authenticated;
grant execute on function public.keisti_uzklausa(uuid, text, date) to authenticated;
revoke all on function private.kertasi(jsonb, date, date) from public;
revoke all on function private.naujas_profilis() from public;
revoke all on function private.daikto_savininkas() from public;

insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('nuotraukos', 'nuotraukos', true, 5242880, array['image/jpeg','image/png','image/webp'])
on conflict (id) do nothing;
create policy "ikelia i savo aplanka" on storage.objects for insert to authenticated
  with check (bucket_id = 'nuotraukos' and (storage.foldername(name))[1] = (select auth.uid())::text);
create policy "trina savo nuotraukas" on storage.objects for delete to authenticated
  using (bucket_id = 'nuotraukos' and (storage.foldername(name))[1] = (select auth.uid())::text);
;

-- migracija: kertasi_grazinimo_diena
create or replace function private.kertasi(u jsonb, a date, b date) returns boolean
language sql immutable set search_path = ''
as $$ select exists (select 1 from jsonb_array_elements(coalesce(u,'[]'::jsonb)) e where (e->>0)::date < b and (e->>1)::date >= a) $$;;


-- migracija: administratorius_mokejimai (2026-12-29)
-- Platformą administruoja kita įstaiga: mato visus sandorius, seka mokėjimus ir išmokas.
-- Žr. Supabase: profiliai.iban, uzklausos.mokejimas, uzklausos.ismoketa,
-- funkcija public.mokejimo_busena(p_id, p_veiksmas), trigeris laukti_mokejimo,
-- nustatymai.duomenys.administratorius ir komisinis_proc.

-- ضوء وماء · Courant & Eau — Supabase
-- Supabase → SQL Editor → coller tout → Run
-- (Avant : Integrations → Cron → Enable)

create extension if not exists pg_cron;

-- 1) Signalements
create table reports (
  id bigint generated always as identity primary key,
  type text not null check (type in ('electricite','eau')),
  quartier text not null check (quartier in
    ('Tevragh Zeina','Ksar','Teyarett','Dar Naim','Toujounine',
     'Arafat','El Mina','Sebkha','Riyad')),
  lat double precision not null check (lat between 17.90 and 18.25),
  lng double precision not null check (lng between -16.10 and -15.80),
  bot boolean not null default false,
  retabli boolean not null default false,  -- ✅ "عادت · Rétabli" (fin de coupure)
  created_at timestamptz not null default now()
);

-- 2) Sécurité (RLS) : tout le monde lit et ajoute, personne ne modifie ni ne supprime
alter table reports enable row level security;
create policy "lecture" on reports for select using (true);
create policy "ajout" on reports for insert with check (bot = false);

-- 3) Realtime
alter publication supabase_realtime add table reports;

-- 4) Les 9 moughataas (centres approximatifs)
create table quartiers (nom text primary key, lat double precision, lng double precision);
insert into quartiers values
 ('Tevragh Zeina',18.105,-15.975), ('Ksar',18.110,-15.950), ('Teyarett',18.130,-15.950),
 ('Dar Naim',18.120,-15.910), ('Toujounine',18.080,-15.900), ('Arafat',18.050,-15.950),
 ('El Mina',18.040,-15.980), ('Sebkha',18.070,-15.990), ('Riyad',18.000,-15.940);
alter table quartiers enable row level security;
create policy "lecture" on quartiers for select using (true);

-- 5) Signalement démo 🤖 toutes les 5 min (la carte reste vivante pendant le vote)
create or replace function report_demo()
returns void language plpgsql security definer set search_path = public as $$
begin
  insert into reports (type, quartier, lat, lng, bot)
  select (array['electricite','eau'])[1 + floor(random()*2)::int], nom,
         lat + (random() - 0.5) * 0.012, lng + (random() - 0.5) * 0.012, true
  from quartiers order by random() limit 1;
  delete from reports where bot and created_at < now() - interval '24 hours';
end $$;
revoke execute on function report_demo() from public, anon, authenticated;
select cron.schedule('report-demo', '*/5 * * * *', 'select report_demo()');

-- 6) 40 signalements de départ sur les dernières 24 h
insert into reports (type, quartier, lat, lng, bot, created_at)
select (array['electricite','eau'])[1 + floor(random()*2)::int], q.nom,
       q.lat + (random() - 0.5) * 0.015, q.lng + (random() - 0.5) * 0.015, true,
       now() - random() * interval '24 hours'
from generate_series(1, 40), lateral (select * from quartiers order by random() limit 1) q;

-- Avant une démo en salle (top 3) : couper la démo automatique
-- select cron.unschedule('report-demo');

-- ============================================================
-- MIGRATION (base déjà créée) : bouton « عادت ✅ · Rétabli »
-- Un rétabli = un signalement normal (type electricite/eau) avec retabli = true.
-- RLS, Realtime et contraintes restent les mêmes.
-- ============================================================
alter table reports add column if not exists retabli boolean not null default false;

-- Démo 🤖 : 1 fois sur 4, le bot annonce un rétabli (pour montrer les durées de coupure)
create or replace function report_demo()
returns void language plpgsql security definer set search_path = public as $$
begin
  insert into reports (type, quartier, lat, lng, bot, retabli)
  select (array['electricite','eau'])[1 + floor(random()*2)::int], nom,
         lat + (random() - 0.5) * 0.012, lng + (random() - 0.5) * 0.012, true, random() < 0.25
  from quartiers order by random() limit 1;
  delete from reports where bot and created_at < now() - interval '24 hours';
end $$;
revoke execute on function report_demo() from public, anon, authenticated;

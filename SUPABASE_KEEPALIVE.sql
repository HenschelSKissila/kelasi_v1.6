-- KELASI — maintien actif du projet Supabase (à exécuter une fois dans le SQL Editor).
-- Un projet gratuit est mis en pause après 7 jours sans activité. La tâche GitHub
-- .github/workflows/supabase-keepalive.yml appelle chaque jour la fonction keep_alive(),
-- qui écrit un horodatage : une vraie activité en base, sans toucher aux données de l'app.
-- Script idempotent : il peut être relancé sans risque.

create table if not exists public.keepalive (
  id smallint primary key default 1 check (id = 1),  -- une seule ligne
  pinged_at timestamptz not null default now(),
  pings bigint not null default 0
);

-- RLS activé sans aucune politique : la table n'est lisible ni modifiable directement
-- par les clés publiques ; seule la fonction ci-dessous peut y écrire.
alter table public.keepalive enable row level security;

create or replace function public.keep_alive()
returns timestamptz
language sql
security definer
set search_path = public
as $$
  insert into public.keepalive (id, pinged_at, pings) values (1, now(), 1)
  on conflict (id) do update set pinged_at = now(), pings = public.keepalive.pings + 1
  returning pinged_at;
$$;

-- La fonction ne fait qu'écrire l'heure du dernier passage : sans risque à exposer à la clé publique.
revoke all on function public.keep_alive() from public;
grant execute on function public.keep_alive() to anon, authenticated;

-- Recharger le cache de schéma de l'API REST pour que /rest/v1/rpc/keep_alive soit visible tout de suite.
notify pgrst, 'reload schema';

-- Vérification : select * from public.keepalive;

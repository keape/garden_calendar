-- Replica della regola di Budget 365 (server/routes/auth.js: email_verified obbligatoria).
-- Supabase Auth, nel login con id_token Google, non rifiuta un token con email non verificata:
-- il flag viene solo copiato nei metadati. Questo trigger rifiuta a livello database ogni nuova
-- identità Google con email non verificata. Copre sia la creazione di un utente sia il collegamento
-- a un account esistente con la stessa email, qualunque client invii la richiesta.

create or replace function public.require_verified_google_email()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  if new.provider = 'google'
     and coalesce(new.identity_data ->> 'email_verified', 'false') <> 'true' then
    raise exception 'Google login rejected: email not verified'
      using errcode = 'P0001';
  end if;
  return new;
end;
$$;

drop trigger if exists require_verified_google_email on auth.identities;

create trigger require_verified_google_email
  before insert on auth.identities
  for each row
  execute function public.require_verified_google_email();

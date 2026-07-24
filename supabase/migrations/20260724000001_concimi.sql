-- TABELLA: Concimi (organici/minerali usati dall'utente nei propri orti)
-- Usata anche da diagnose-plant per arricchire l'analisi con i prodotti disponibili.
create table concimi (
    id uuid primary key default gen_random_uuid(),
    user_id uuid not null references auth.users(id) on delete cascade,
    orto_id uuid not null references orti(id) on delete cascade,
    nome text not null,
    tipo text not null check (tipo in ('organico','minerale')),
    npk text,
    marca text,
    note text,
    created_at timestamptz not null default now()
);

alter table concimi enable row level security;

create policy "Users can view their concimi"
    on concimi for select
    using (user_id = auth.uid());

create policy "Users can insert their concimi"
    on concimi for insert
    with check (user_id = auth.uid());

create policy "Users can update their concimi"
    on concimi for update
    using (user_id = auth.uid());

create policy "Users can delete their concimi"
    on concimi for delete
    using (user_id = auth.uid());

create index idx_concimi_orto_id on concimi(orto_id);

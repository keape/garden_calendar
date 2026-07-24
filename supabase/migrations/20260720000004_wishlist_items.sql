-- TABELLA: Wishlist (piante che l'utente vuole coltivare in futuro)
create table wishlist_items (
    id uuid primary key default gen_random_uuid(),
    user_id uuid not null references auth.users(id) on delete cascade,
    plant_knowledge_id uuid not null references plant_knowledge(id) on delete cascade,
    created_at timestamptz not null default now(),
    unique (user_id, plant_knowledge_id)
);

alter table wishlist_items enable row level security;

create policy "Users can view their wishlist"
    on wishlist_items for select
    using (user_id = auth.uid());

create policy "Users can add to their wishlist"
    on wishlist_items for insert
    with check (user_id = auth.uid());

create policy "Users can remove from their wishlist"
    on wishlist_items for delete
    using (user_id = auth.uid());

create index idx_wishlist_items_user_id on wishlist_items(user_id);

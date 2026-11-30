-- Admin flag must come from app_metadata (server-only), never user_metadata (user-editable).
drop policy if exists "Admin can insert plant knowledge" on public.plant_knowledge;
drop policy if exists "Admin can update plant knowledge" on public.plant_knowledge;
drop policy if exists "Admin can delete plant knowledge" on public.plant_knowledge;
drop policy if exists "Admin can manage wiki notes" on public.wiki_notes;

create policy "Admin can insert plant knowledge"
    on public.plant_knowledge for insert
    with check ((auth.jwt() -> 'app_metadata' ->> 'is_admin') = 'true');

create policy "Admin can update plant knowledge"
    on public.plant_knowledge for update
    using ((auth.jwt() -> 'app_metadata' ->> 'is_admin') = 'true')
    with check ((auth.jwt() -> 'app_metadata' ->> 'is_admin') = 'true');

create policy "Admin can delete plant knowledge"
    on public.plant_knowledge for delete
    using ((auth.jwt() -> 'app_metadata' ->> 'is_admin') = 'true');

create policy "Admin can manage wiki notes"
    on public.wiki_notes for all
    using ((auth.jwt() -> 'app_metadata' ->> 'is_admin') = 'true')
    with check ((auth.jwt() -> 'app_metadata' ->> 'is_admin') = 'true');

-- Body only touches NEW and now() (pg_catalog), safe with an empty search_path.
alter function public.update_updated_at_column() set search_path = '';

-- Security hardening (audit 2026-11-30)

-- 1. plant-photos: stop anonymous listing of every user's folder.
--    Public object URLs keep working (bucket is public); SELECT is still needed
--    by the owner because the app uploads with upsert: true.
drop policy if exists "plant-photos public read" on storage.objects;
create policy "plant-photos owner read" on storage.objects
  for select using (
    bucket_id = 'plant-photos'
    and (storage.foldername(name))[1] = (auth.uid())::text
  );

-- 5. plant-photos: only JPEG, max 15 MB (app always uploads image/jpeg).
update storage.buckets
  set allowed_mime_types = array['image/jpeg'],
      file_size_limit = 15728640
  where id = 'plant-photos';

-- 2. concimi: the orto must belong to the caller, not just the row's user_id.
drop policy if exists "Users can insert their concimi" on public.concimi;
create policy "Users can insert their concimi" on public.concimi
  for insert with check (
    user_id = auth.uid()
    and exists (select 1 from public.orti o where o.id = concimi.orto_id and o.user_id = auth.uid())
  );

drop policy if exists "Users can update their concimi" on public.concimi;
create policy "Users can update their concimi" on public.concimi
  for update using (user_id = auth.uid())
  with check (
    user_id = auth.uid()
    and exists (select 1 from public.orti o where o.id = concimi.orto_id and o.user_id = auth.uid())
  );

-- 4. Per-user usage log for diagnose-plant (daily limit enforced in the function).
--    RLS on with no policies: only the service role can read/write.
create table if not exists public.diagnosis_usage (
  id bigint generated always as identity primary key,
  user_id uuid not null references auth.users(id) on delete cascade,
  created_at timestamptz not null default now()
);
create index if not exists diagnosis_usage_user_created_idx
  on public.diagnosis_usage (user_id, created_at desc);
alter table public.diagnosis_usage enable row level security;

-- 10. Drop the stale, unused user_metadata admin flag (admin lives in app_metadata).
update auth.users
  set raw_user_meta_data = raw_user_meta_data - 'is_admin'
  where raw_user_meta_data ? 'is_admin';

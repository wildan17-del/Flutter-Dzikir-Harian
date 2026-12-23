-- ============================================================
-- Tabel data aplikasi Dzikir Harian (1 baris per user)
-- Jalankan di Supabase Dashboard > SQL Editor > New query > Run
-- ============================================================

create table if not exists public.user_data (
  user_id uuid primary key references auth.users(id) on delete cascade,
  progres_harian jsonb not null default '{}'::jsonb,
  streak integer not null default 0,
  tanggal_terakhir text,
  favorit jsonb not null default '[]'::jsonb,
  target_harian integer not null default 100,
  target_per_dzikir jsonb not null default '{}'::jsonb,
  dzikir_kustom jsonb not null default '[]'::jsonb,
  achievements jsonb not null default '[]'::jsonb,
  total_dzikir integer not null default 0,
  target_tercapai_count integer not null default 0,
  settings jsonb not null default '{"dark":false,"font_arab":28,"getar":true}'::jsonb,
  updated_at timestamptz not null default now()
);

-- Aktifkan Row Level Security: user hanya bisa akses barisnya sendiri
alter table public.user_data enable row level security;

drop policy if exists "user_data_select_sendiri" on public.user_data;
drop policy if exists "user_data_insert_sendiri" on public.user_data;
drop policy if exists "user_data_update_sendiri" on public.user_data;
drop policy if exists "user_data_delete_sendiri" on public.user_data;

create policy "user_data_select_sendiri"
  on public.user_data for select
  to authenticated
  using (auth.uid() = user_id);

create policy "user_data_insert_sendiri"
  on public.user_data for insert
  to authenticated
  with check (auth.uid() = user_id);

create policy "user_data_update_sendiri"
  on public.user_data for update
  to authenticated
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);

create policy "user_data_delete_sendiri"
  on public.user_data for delete
  to authenticated
  using (auth.uid() = user_id);

grant select, insert, update, delete on public.user_data to authenticated;
revoke all on public.user_data from anon;

-- Update otomatis kolom updated_at
create or replace function public.set_updated_at()
returns trigger
language plpgsql
as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

drop trigger if exists user_data_set_updated_at on public.user_data;
create trigger user_data_set_updated_at
  before update on public.user_data
  for each row execute function public.set_updated_at();

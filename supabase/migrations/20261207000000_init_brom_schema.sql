-- Brom: Postgres schema + Auth + strict Row-Level Security (RLS)
-- Compatible with local-first Drift bidirectional sync (`deleted_at` tombstones).

create table if not exists public.profiles (
  id uuid primary key references auth.users (id) on delete cascade,
  display_name text not null default '',
  preferences jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

alter table public.profiles enable row level security;
revoke all on table public.profiles from anon;
grant select, insert, update, delete on table public.profiles to authenticated;

create policy "profiles_select_own"
  on public.profiles for select
  to authenticated
  using ((select auth.uid()) = id);

create policy "profiles_insert_own"
  on public.profiles for insert
  to authenticated
  with check ((select auth.uid()) = id);

create policy "profiles_update_own"
  on public.profiles for update
  to authenticated
  using ((select auth.uid()) = id)
  with check ((select auth.uid()) = id);

create policy "profiles_delete_own"
  on public.profiles for delete
  to authenticated
  using ((select auth.uid()) = id);

create table if not exists public.user_content_packs (
  user_id uuid not null default auth.uid() references auth.users (id) on delete cascade,
  id text not null,
  name text not null,
  version text not null,
  rules_version text not null,
  catalog_id text,
  enabled boolean not null default true,
  is_my_content boolean not null default false,
  manifest_json jsonb not null,
  entries_json jsonb not null default '{}'::jsonb,
  updated_at timestamptz not null default now(),
  deleted_at timestamptz,
  primary key (user_id, id)
);

create index if not exists user_content_packs_user_updated_idx
  on public.user_content_packs (user_id, updated_at desc);

alter table public.user_content_packs enable row level security;
revoke all on table public.user_content_packs from anon;
grant select, insert, update, delete on table public.user_content_packs to authenticated;

create policy "user_content_packs_select_own"
  on public.user_content_packs for select
  to authenticated
  using ((select auth.uid()) = user_id);

create policy "user_content_packs_insert_own"
  on public.user_content_packs for insert
  to authenticated
  with check ((select auth.uid()) = user_id);

create policy "user_content_packs_update_own"
  on public.user_content_packs for update
  to authenticated
  using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);

create policy "user_content_packs_delete_own"
  on public.user_content_packs for delete
  to authenticated
  using ((select auth.uid()) = user_id);

create table if not exists public.user_favorites (
  user_id uuid not null default auth.uid() references auth.users (id) on delete cascade,
  entry_id text not null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  deleted_at timestamptz,
  primary key (user_id, entry_id)
);

create index if not exists user_favorites_user_updated_idx
  on public.user_favorites (user_id, updated_at desc);

alter table public.user_favorites enable row level security;
revoke all on table public.user_favorites from anon;
grant select, insert, update, delete on table public.user_favorites to authenticated;

create policy "user_favorites_select_own"
  on public.user_favorites for select
  to authenticated
  using ((select auth.uid()) = user_id);

create policy "user_favorites_insert_own"
  on public.user_favorites for insert
  to authenticated
  with check ((select auth.uid()) = user_id);

create policy "user_favorites_update_own"
  on public.user_favorites for update
  to authenticated
  using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);

create policy "user_favorites_delete_own"
  on public.user_favorites for delete
  to authenticated
  using ((select auth.uid()) = user_id);

create table if not exists public.characters (
  user_id uuid not null default auth.uid() references auth.users (id) on delete cascade,
  id text not null,
  name text not null,
  summary text not null default '',
  total_level integer not null default 1 check (total_level between 1 and 20),
  schema_version integer not null default 1,
  document_json jsonb not null,
  updated_at timestamptz not null default now(),
  deleted_at timestamptz,
  primary key (user_id, id)
);

create index if not exists characters_user_updated_idx
  on public.characters (user_id, updated_at desc);

alter table public.characters enable row level security;
revoke all on table public.characters from anon;
grant select, insert, update, delete on table public.characters to authenticated;

create policy "characters_select_own"
  on public.characters for select
  to authenticated
  using ((select auth.uid()) = user_id);

create policy "characters_insert_own"
  on public.characters for insert
  to authenticated
  with check ((select auth.uid()) = user_id);

create policy "characters_update_own"
  on public.characters for update
  to authenticated
  using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);

create policy "characters_delete_own"
  on public.characters for delete
  to authenticated
  using ((select auth.uid()) = user_id);

create table if not exists public.campaigns (
  user_id uuid not null default auth.uid() references auth.users (id) on delete cascade,
  id text not null,
  name text not null,
  status text not null default 'active' check (status in ('active', 'paused', 'completed')),
  document_json jsonb not null,
  updated_at timestamptz not null default now(),
  deleted_at timestamptz,
  primary key (user_id, id)
);

create index if not exists campaigns_user_updated_idx
  on public.campaigns (user_id, updated_at desc);

alter table public.campaigns enable row level security;
revoke all on table public.campaigns from anon;
grant select, insert, update, delete on table public.campaigns to authenticated;

create policy "campaigns_select_own"
  on public.campaigns for select
  to authenticated
  using ((select auth.uid()) = user_id);

create policy "campaigns_insert_own"
  on public.campaigns for insert
  to authenticated
  with check ((select auth.uid()) = user_id);

create policy "campaigns_update_own"
  on public.campaigns for update
  to authenticated
  using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);

create policy "campaigns_delete_own"
  on public.campaigns for delete
  to authenticated
  using ((select auth.uid()) = user_id);

create table if not exists public.session_logs (
  user_id uuid not null default auth.uid() references auth.users (id) on delete cascade,
  id text not null,
  campaign_id text not null,
  session_number integer not null default 1,
  session_date timestamptz not null,
  title text not null,
  document_json jsonb not null,
  updated_at timestamptz not null default now(),
  deleted_at timestamptz,
  primary key (user_id, id),
  foreign key (user_id, campaign_id)
    references public.campaigns (user_id, id)
    on delete cascade
);

create index if not exists session_logs_user_updated_idx
  on public.session_logs (user_id, updated_at desc);

create index if not exists session_logs_user_campaign_idx
  on public.session_logs (user_id, campaign_id);

alter table public.session_logs enable row level security;
revoke all on table public.session_logs from anon;
grant select, insert, update, delete on table public.session_logs to authenticated;

create policy "session_logs_select_own"
  on public.session_logs for select
  to authenticated
  using ((select auth.uid()) = user_id);

create policy "session_logs_insert_own"
  on public.session_logs for insert
  to authenticated
  with check ((select auth.uid()) = user_id);

create policy "session_logs_update_own"
  on public.session_logs for update
  to authenticated
  using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);

create policy "session_logs_delete_own"
  on public.session_logs for delete
  to authenticated
  using ((select auth.uid()) = user_id);

create table if not exists public.campaign_notes (
  user_id uuid not null default auth.uid() references auth.users (id) on delete cascade,
  id text not null,
  campaign_id text not null,
  kind text not null check (kind in ('npc', 'location', 'quest', 'faction', 'note')),
  title text not null,
  document_json jsonb not null,
  updated_at timestamptz not null default now(),
  deleted_at timestamptz,
  primary key (user_id, id),
  foreign key (user_id, campaign_id)
    references public.campaigns (user_id, id)
    on delete cascade
);

create index if not exists campaign_notes_user_updated_idx
  on public.campaign_notes (user_id, updated_at desc);

create index if not exists campaign_notes_user_campaign_idx
  on public.campaign_notes (user_id, campaign_id);

alter table public.campaign_notes enable row level security;
revoke all on table public.campaign_notes from anon;
grant select, insert, update, delete on table public.campaign_notes to authenticated;

create policy "campaign_notes_select_own"
  on public.campaign_notes for select
  to authenticated
  using ((select auth.uid()) = user_id);

create policy "campaign_notes_insert_own"
  on public.campaign_notes for insert
  to authenticated
  with check ((select auth.uid()) = user_id);

create policy "campaign_notes_update_own"
  on public.campaign_notes for update
  to authenticated
  using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);

create policy "campaign_notes_delete_own"
  on public.campaign_notes for delete
  to authenticated
  using ((select auth.uid()) = user_id);

create table if not exists public.advisor_threads (
  user_id uuid not null default auth.uid() references auth.users (id) on delete cascade,
  id text not null,
  title text not null,
  character_id text,
  campaign_id text,
  messages_json jsonb not null default '[]'::jsonb,
  total_input_tokens integer not null default 0,
  total_output_tokens integer not null default 0,
  updated_at timestamptz not null default now(),
  deleted_at timestamptz,
  primary key (user_id, id)
);

create index if not exists advisor_threads_user_updated_idx
  on public.advisor_threads (user_id, updated_at desc);

alter table public.advisor_threads enable row level security;
revoke all on table public.advisor_threads from anon;
grant select, insert, update, delete on table public.advisor_threads to authenticated;

create policy "advisor_threads_select_own"
  on public.advisor_threads for select
  to authenticated
  using ((select auth.uid()) = user_id);

create policy "advisor_threads_insert_own"
  on public.advisor_threads for insert
  to authenticated
  with check ((select auth.uid()) = user_id);

create policy "advisor_threads_update_own"
  on public.advisor_threads for update
  to authenticated
  using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);

create policy "advisor_threads_delete_own"
  on public.advisor_threads for delete
  to authenticated
  using ((select auth.uid()) = user_id);

create table if not exists public.adventures (
  user_id uuid not null default auth.uid() references auth.users (id) on delete cascade,
  id text not null,
  mode text not null default 'oneShot' check (mode in ('oneShot', 'campaign')),
  title text not null,
  character_id text not null,
  campaign_id text,
  status text not null default 'active' check (status in ('active', 'completed')),
  document_json jsonb not null,
  updated_at timestamptz not null default now(),
  deleted_at timestamptz,
  primary key (user_id, id)
);

create index if not exists adventures_user_updated_idx
  on public.adventures (user_id, updated_at desc);

create index if not exists adventures_user_campaign_idx
  on public.adventures (user_id, campaign_id)
  where campaign_id is not null;

alter table public.adventures enable row level security;
revoke all on table public.adventures from anon;
grant select, insert, update, delete on table public.adventures to authenticated;

create policy "adventures_select_own"
  on public.adventures for select
  to authenticated
  using ((select auth.uid()) = user_id);

create policy "adventures_insert_own"
  on public.adventures for insert
  to authenticated
  with check ((select auth.uid()) = user_id);

create policy "adventures_update_own"
  on public.adventures for update
  to authenticated
  using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);

create policy "adventures_delete_own"
  on public.adventures for delete
  to authenticated
  using ((select auth.uid()) = user_id);

create table if not exists public.memory_entries (
  user_id uuid not null default auth.uid() references auth.users (id) on delete cascade,
  id text not null,
  scope_id text not null,
  kind text not null check (kind in ('chronicle', 'npc', 'location', 'faction', 'quest', 'fact')),
  title text not null,
  body text not null,
  keywords jsonb not null default '[]'::jsonb,
  session_index integer not null default 1,
  edited_by_user boolean not null default false,
  updated_at timestamptz not null default now(),
  deleted_at timestamptz,
  primary key (user_id, id)
);

create index if not exists memory_entries_user_updated_idx
  on public.memory_entries (user_id, updated_at desc);

create index if not exists memory_entries_user_scope_idx
  on public.memory_entries (user_id, scope_id);

alter table public.memory_entries enable row level security;
revoke all on table public.memory_entries from anon;
grant select, insert, update, delete on table public.memory_entries to authenticated;

create policy "memory_entries_select_own"
  on public.memory_entries for select
  to authenticated
  using ((select auth.uid()) = user_id);

create policy "memory_entries_insert_own"
  on public.memory_entries for insert
  to authenticated
  with check ((select auth.uid()) = user_id);

create policy "memory_entries_update_own"
  on public.memory_entries for update
  to authenticated
  using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);

create policy "memory_entries_delete_own"
  on public.memory_entries for delete
  to authenticated
  using ((select auth.uid()) = user_id);

-- QuizLab V6.0 database foundation. Review and run in a Supabase project.
-- SECURITY: client apps must not write XP, Coins, Rank, validated quiz results, or inventory transactions directly.
create extension if not exists pgcrypto;

create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  display_name text not null default 'Learner' check (char_length(display_name) between 1 and 32),
  avatar_key text not null default 'default',
  active_title text not null default 'Rookie',
  privacy_mode text not null default 'friends' check (privacy_mode in ('private','friends','public')),
  created_at timestamptz not null default now(), updated_at timestamptz not null default now()
);
create table if not exists public.user_settings (
  user_id uuid primary key references auth.users(id) on delete cascade,
  preferences jsonb not null default '{}'::jsonb,
  updated_at timestamptz not null default now()
);
create table if not exists public.user_roles (
  user_id uuid not null references auth.users(id) on delete cascade,
  role text not null check (role in ('admin','moderator','content_editor')),
  primary key(user_id,role)
);
create or replace function public.is_staff()
returns boolean language sql stable security definer set search_path=public
as $$ select exists(select 1 from public.user_roles r where r.user_id=auth.uid() and r.role in ('admin','moderator','content_editor')); $$;

create table if not exists public.materials (
  id text primary key, grade int not null check(grade between 1 and 6), subject text not null check(subject in ('matematika','bahasa','ipas','pancasila')),
  title text not null, content jsonb not null default '{}'::jsonb, published boolean not null default false, updated_at timestamptz not null default now()
);
create table if not exists public.questions (
  id text primary key, grade int not null check(grade between 1 and 6), subject text not null check(subject in ('matematika','bahasa','ipas','pancasila')),
  question_type text not null check(question_type in ('mc','tf','matching')), payload jsonb not null,
  difficulty text not null default 'mixed' check(difficulty in ('easy','medium','hard','mixed')), published boolean not null default false
);
create table if not exists public.quiz_sessions (
  id uuid primary key default gen_random_uuid(), user_id uuid not null references auth.users(id) on delete cascade,
  grade int not null check(grade between 1 and 6), subject text not null, mode text not null check(mode in ('practice','exam')),
  status text not null default 'started' check(status in ('started','submitted','validated','expired')),
  score numeric(5,2), correct_count int, question_count int, started_at timestamptz not null default now(), submitted_at timestamptz,
  server_validated boolean not null default false
);
create table if not exists public.quiz_answers (
  id uuid primary key default gen_random_uuid(), session_id uuid not null references public.quiz_sessions(id) on delete cascade,
  question_id text not null references public.questions(id), answer jsonb, is_correct boolean, answered_at timestamptz not null default now(), unique(session_id,question_id)
);
create table if not exists public.learning_history (
  id uuid primary key default gen_random_uuid(), user_id uuid not null references auth.users(id) on delete cascade,
  session_id uuid references public.quiz_sessions(id) on delete set null, event_type text not null, subject text, grade int, metadata jsonb not null default '{}'::jsonb, created_at timestamptz not null default now()
);

create table if not exists public.user_progress (
  user_id uuid primary key references auth.users(id) on delete cascade,
  total_xp bigint not null default 0 check(total_xp>=0), coins bigint not null default 0 check(coins>=0), season_xp bigint not null default 0 check(season_xp>=0),
  rank text not null default 'Bronze', updated_at timestamptz not null default now()
);
create table if not exists public.user_skills (
  user_id uuid not null references auth.users(id) on delete cascade, skill_key text not null, skill_xp bigint not null default 0 check(skill_xp>=0), updated_at timestamptz not null default now(), primary key(user_id,skill_key)
);
create table if not exists public.achievements (
  id text primary key, name text not null, description text not null, rarity text not null default 'common', criteria jsonb not null default '{}'::jsonb, active boolean not null default true
);
create table if not exists public.user_achievements (
  user_id uuid not null references auth.users(id) on delete cascade, achievement_id text not null references public.achievements(id), earned_at timestamptz not null default now(), progress jsonb not null default '{}'::jsonb, primary key(user_id,achievement_id)
);
create table if not exists public.quests (
  id text primary key, title text not null, description text not null, cadence text not null check(cadence in ('daily','weekly','monthly','seasonal','special')), target int not null check(target>0), reward_xp int not null default 0, reward_coins int not null default 0, active boolean not null default true
);
create table if not exists public.user_quests (
  user_id uuid not null references auth.users(id) on delete cascade, quest_id text not null references public.quests(id), period_key text not null,
  progress int not null default 0, completed_at timestamptz, claimed_at timestamptz, primary key(user_id,quest_id,period_key)
);
create table if not exists public.rewards (
  id text primary key, title text not null, category text not null, price_coins int not null check(price_coins>=0), cosmetic_data jsonb not null default '{}'::jsonb, active boolean not null default true
);
create table if not exists public.user_inventory (
  user_id uuid not null references auth.users(id) on delete cascade, reward_id text not null references public.rewards(id), acquired_at timestamptz not null default now(), transaction_id uuid, primary key(user_id,reward_id)
);
create table if not exists public.transactions (
  id uuid primary key default gen_random_uuid(), user_id uuid not null references auth.users(id) on delete cascade,
  kind text not null check(kind in ('xp_reward','coin_reward','shop_purchase','quest_reward','season_reward','admin_adjustment')),
  amount bigint not null, reference_key text not null, idempotency_key text not null, metadata jsonb not null default '{}'::jsonb, created_at timestamptz not null default now(), unique(user_id,idempotency_key)
);
create table if not exists public.streaks (
  user_id uuid primary key references auth.users(id) on delete cascade, current_streak int not null default 0, longest_streak int not null default 0, last_active_date date
);
create table if not exists public.player_ranks (
  user_id uuid primary key references auth.users(id) on delete cascade, rank_key text not null default 'Bronze', rating int not null default 0, updated_at timestamptz not null default now()
);

create table if not exists public.seasons (
  id text primary key, title text not null, starts_at timestamptz not null, ends_at timestamptz not null, config jsonb not null default '{}'::jsonb, active boolean not null default false, check(ends_at>starts_at)
);
create table if not exists public.season_progress (
  user_id uuid not null references auth.users(id) on delete cascade, season_id text not null references public.seasons(id), season_xp bigint not null default 0, claimed_rewards jsonb not null default '[]'::jsonb, updated_at timestamptz not null default now(), primary key(user_id,season_id)
);
create table if not exists public.battle_pass_progress (
  user_id uuid not null references auth.users(id) on delete cascade, season_id text not null references public.seasons(id), free_track_level int not null default 0, claimed_milestones jsonb not null default '[]'::jsonb, updated_at timestamptz not null default now(), primary key(user_id,season_id)
);
create table if not exists public.user_titles (
  user_id uuid not null references auth.users(id) on delete cascade, title_key text not null, acquired_at timestamptz not null default now(), primary key(user_id,title_key)
);

create table if not exists public.friendships (
  id uuid primary key default gen_random_uuid(), requester uuid not null references auth.users(id) on delete cascade, addressee uuid not null references auth.users(id) on delete cascade,
  status text not null default 'pending' check(status in ('pending','accepted','blocked')), created_at timestamptz not null default now(), check(requester<>addressee), unique(requester,addressee)
);
create table if not exists public.study_groups (
  id uuid primary key default gen_random_uuid(), owner_id uuid not null references auth.users(id), name text not null check(char_length(name) between 2 and 50), visibility text not null default 'invite' check(visibility in ('invite','private')), created_at timestamptz not null default now()
);
create table if not exists public.group_members (
  group_id uuid not null references public.study_groups(id) on delete cascade, user_id uuid not null references auth.users(id) on delete cascade, role text not null default 'member', joined_at timestamptz not null default now(), primary key(group_id,user_id)
);
create table if not exists public.battle_rooms (
  id uuid primary key default gen_random_uuid(), room_code text not null unique, host_id uuid not null references auth.users(id), status text not null default 'waiting' check(status in ('waiting','active','finished','cancelled')), config jsonb not null default '{}'::jsonb, created_at timestamptz not null default now()
);
create table if not exists public.battle_participants (
  room_id uuid not null references public.battle_rooms(id) on delete cascade, user_id uuid not null references auth.users(id) on delete cascade, score int not null default 0, completed_at timestamptz, server_validated boolean not null default false, primary key(room_id,user_id)
);
create table if not exists public.reports (
  id uuid primary key default gen_random_uuid(), reporter_id uuid not null references auth.users(id) on delete cascade, target_user_id uuid references auth.users(id) on delete set null,
  category text not null, details text not null check(char_length(details)<=1000), status text not null default 'open', created_at timestamptz not null default now()
);
create table if not exists public.notifications (
  id uuid primary key default gen_random_uuid(), user_id uuid not null references auth.users(id) on delete cascade, title text not null, body text not null, read_at timestamptz, created_at timestamptz not null default now()
);
create table if not exists public.audit_logs (
  id uuid primary key default gen_random_uuid(), actor_id uuid references auth.users(id) on delete set null, action text not null, target_type text, target_id text, metadata jsonb not null default '{}'::jsonb, created_at timestamptz not null default now()
);
create table if not exists public.app_config (key text primary key, value jsonb not null default '{}'::jsonb, updated_at timestamptz not null default now());

create index if not exists idx_questions_grade_subject on public.questions(grade,subject,published);
create index if not exists idx_quiz_sessions_user_date on public.quiz_sessions(user_id,started_at desc);
create index if not exists idx_history_user_date on public.learning_history(user_id,created_at desc);
create index if not exists idx_transactions_user_date on public.transactions(user_id,created_at desc);
create index if not exists idx_friendships_addressee on public.friendships(addressee,status);
create index if not exists idx_battle_rooms_status on public.battle_rooms(status,created_at desc);

-- RLS enabled across all application tables. Add narrowly scoped policies before enabling production clients.
do $$ declare t text; begin
  foreach t in array array['profiles','user_settings','user_roles','materials','questions','quiz_sessions','quiz_answers','learning_history','user_progress','user_skills','achievements','user_achievements','quests','user_quests','rewards','user_inventory','transactions','streaks','player_ranks','seasons','season_progress','battle_pass_progress','user_titles','friendships','study_groups','group_members','battle_rooms','battle_participants','reports','notifications','audit_logs','app_config'] loop
    execute format('alter table public.%I enable row level security',t);
  end loop;
end $$;

-- User-owned rows: policies deliberately do not grant direct writes to validated progress or currency.
drop policy if exists profiles_read_own on public.profiles;
create policy profiles_read_own on public.profiles for select to authenticated using(id=auth.uid());
drop policy if exists profiles_update_own on public.profiles;
create policy profiles_update_own on public.profiles for update to authenticated using(id=auth.uid()) with check(id=auth.uid());
drop policy if exists settings_own on public.user_settings;
create policy settings_own on public.user_settings for all to authenticated using(user_id=auth.uid()) with check(user_id=auth.uid());
drop policy if exists progress_read_own on public.user_progress;
create policy progress_read_own on public.user_progress for select to authenticated using(user_id=auth.uid());
drop policy if exists skills_read_own on public.user_skills;
create policy skills_read_own on public.user_skills for select to authenticated using(user_id=auth.uid());
drop policy if exists achievements_read_own on public.user_achievements;
create policy achievements_read_own on public.user_achievements for select to authenticated using(user_id=auth.uid());
drop policy if exists sessions_read_own on public.quiz_sessions;
create policy sessions_read_own on public.quiz_sessions for select to authenticated using(user_id=auth.uid());
drop policy if exists answers_read_own on public.quiz_answers;
create policy answers_read_own on public.quiz_answers for select to authenticated using(exists(select 1 from public.quiz_sessions s where s.id=session_id and s.user_id=auth.uid()));
drop policy if exists history_read_own on public.learning_history;
create policy history_read_own on public.learning_history for select to authenticated using(user_id=auth.uid());
drop policy if exists inventory_read_own on public.user_inventory;
create policy inventory_read_own on public.user_inventory for select to authenticated using(user_id=auth.uid());
drop policy if exists transactions_read_own on public.transactions;
create policy transactions_read_own on public.transactions for select to authenticated using(user_id=auth.uid());
drop policy if exists notifications_read_own on public.notifications;
create policy notifications_read_own on public.notifications for select to authenticated using(user_id=auth.uid());
drop policy if exists achievements_public_read on public.achievements;
create policy achievements_public_read on public.achievements for select to authenticated using(active=true);
drop policy if exists quests_public_read on public.quests;
create policy quests_public_read on public.quests for select to authenticated using(active=true);
drop policy if exists rewards_public_read on public.rewards;
create policy rewards_public_read on public.rewards for select to authenticated using(active=true);
drop policy if exists published_materials_read on public.materials;
create policy published_materials_read on public.materials for select to authenticated using(published=true);
drop policy if exists published_questions_read on public.questions;
create policy published_questions_read on public.questions for select to authenticated using(published=true);
drop policy if exists seasons_read on public.seasons;
create policy seasons_read on public.seasons for select to authenticated using(true);
drop policy if exists reports_read_own on public.reports;
create policy reports_read_own on public.reports for select to authenticated using(reporter_id=auth.uid());
-- Friendship and group membership policies should be expanded only with server-validated invitations.
-- No browser policy grants INSERT/UPDATE on XP, coins, rewards, validated scores, battle scores, or audit logs.

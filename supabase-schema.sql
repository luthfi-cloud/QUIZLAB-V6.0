-- QuizLab V6.0 schema scaffold. Apply only after reviewing in your own Supabase project.
create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  display_name text not null default 'Learner',
  avatar_id text not null default 'starter',
  title text not null default 'Rookie',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create table if not exists public.learning_stats (
  user_id uuid primary key references auth.users(id) on delete cascade,
  xp bigint not null default 0 check (xp >= 0),
  coins bigint not null default 0 check (coins >= 0),
  quiz_count integer not null default 0 check (quiz_count >= 0),
  answered integer not null default 0 check (answered >= 0),
  correct integer not null default 0 check (correct >= 0),
  streak integer not null default 0 check (streak >= 0),
  updated_at timestamptz not null default now()
);
create table if not exists public.quiz_sessions (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  grade smallint not null check (grade between 1 and 6),
  subject text not null check (subject in ('matematika','bahasa','ipas','pancasila')),
  mode text not null check (mode in ('practice','exam')),
  score smallint not null check (score between 0 and 100),
  correct_count integer not null check (correct_count >= 0),
  total_count integer not null check (total_count > 0),
  created_at timestamptz not null default now()
);
create table if not exists public.user_achievements (
  user_id uuid not null references auth.users(id) on delete cascade,
  achievement_id text not null,
  unlocked_at timestamptz not null default now(),
  primary key (user_id, achievement_id)
);
create table if not exists public.friendships (
  requester_id uuid not null references auth.users(id) on delete cascade,
  addressee_id uuid not null references auth.users(id) on delete cascade,
  status text not null default 'pending' check (status in ('pending','accepted','blocked')),
  created_at timestamptz not null default now(),
  primary key (requester_id, addressee_id),
  check (requester_id <> addressee_id)
);
create table if not exists public.battle_rooms (
  id uuid primary key default gen_random_uuid(),
  room_code text unique not null,
  host_id uuid not null references auth.users(id) on delete cascade,
  status text not null default 'waiting' check (status in ('waiting','active','finished','cancelled')),
  created_at timestamptz not null default now()
);
create table if not exists public.battle_participants (
  room_id uuid not null references public.battle_rooms(id) on delete cascade,
  user_id uuid not null references auth.users(id) on delete cascade,
  score integer not null default 0 check (score >= 0),
  joined_at timestamptz not null default now(),
  primary key (room_id, user_id)
);

alter table public.profiles enable row level security;
alter table public.learning_stats enable row level security;
alter table public.quiz_sessions enable row level security;
alter table public.user_achievements enable row level security;
alter table public.friendships enable row level security;
alter table public.battle_rooms enable row level security;
alter table public.battle_participants enable row level security;

create policy "Profiles readable by authenticated users" on public.profiles for select to authenticated using (true);
create policy "Users insert own profile" on public.profiles for insert to authenticated with check (auth.uid() = id);
create policy "Users update own profile" on public.profiles for update to authenticated using (auth.uid() = id) with check (auth.uid() = id);
create policy "Users read own stats" on public.learning_stats for select to authenticated using (auth.uid() = user_id);
create policy "Users read own sessions" on public.quiz_sessions for select to authenticated using (auth.uid() = user_id);
create policy "Users insert own sessions" on public.quiz_sessions for insert to authenticated with check (auth.uid() = user_id);
create policy "Users read own achievements" on public.user_achievements for select to authenticated using (auth.uid() = user_id);
create policy "Users manage own friend requests" on public.friendships for select to authenticated using (auth.uid() = requester_id or auth.uid() = addressee_id);
create policy "Users create friend requests" on public.friendships for insert to authenticated with check (auth.uid() = requester_id);
create policy "Participants see rooms they joined" on public.battle_participants for select to authenticated using (auth.uid() = user_id);
-- IMPORTANT: XP/coin writes, battle scoring, room state transitions, and reward claims
-- must be performed by validated server functions, not trusted directly from browser clients.

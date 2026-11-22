-- Gastos Hoopo · horas extra y descanso
-- Pégalo en Supabase > SQL Editor > New query y pulsa Run (una sola vez).
-- Solo añade una tabla nueva: no toca los gastos, cobros ni conceptos.

create table if not exists public.horas (
  id          uuid primary key default gen_random_uuid(),
  user_id     uuid not null default auth.uid() references auth.users(id) on delete cascade,
  fecha       date not null,
  tipo        text not null check (tipo in ('extra','disfrute')),  -- extra = horas trabajadas de más; disfrute = descanso ya tomado
  minutos     integer not null check (minutos > 0 and minutos <= 1440*7),
  factor      numeric(4,2) not null default 1.6 check (factor > 0 and factor <= 5),  -- horas de descanso por cada hora extra
  desde       time,
  hasta       time,
  nota        text not null default '',
  created_at  timestamptz not null default now()
);

create index if not exists horas_user_fecha on public.horas (user_id, fecha desc);

alter table public.horas enable row level security;

drop policy if exists "horas_select_own" on public.horas;
drop policy if exists "horas_insert_own" on public.horas;
drop policy if exists "horas_update_own" on public.horas;
drop policy if exists "horas_delete_own" on public.horas;

create policy "horas_select_own" on public.horas for select to authenticated using (user_id = (select auth.uid()));
create policy "horas_insert_own" on public.horas for insert to authenticated with check (user_id = (select auth.uid()));
create policy "horas_update_own" on public.horas for update to authenticated using (user_id = (select auth.uid())) with check (user_id = (select auth.uid()));
create policy "horas_delete_own" on public.horas for delete to authenticated using (user_id = (select auth.uid()));

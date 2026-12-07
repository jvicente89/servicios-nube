-- Ejecuta este script en Supabase > SQL Editor > New query.
-- Cada usuario solo puede leer y modificar su propio registro de cada sala.
create table if not exists public.parte_turnos (
  user_id uuid not null references auth.users(id) on delete cascade,
  sala text not null,
  registros jsonb not null default '[]'::jsonb,
  updated_at timestamptz not null default now(),
  primary key (user_id, sala)
);

alter table public.parte_turnos enable row level security;

-- Elimina políticas previas con estos nombres para que el script sea repetible.
drop policy if exists "parte_turnos_select_own" on public.parte_turnos;
drop policy if exists "parte_turnos_insert_own" on public.parte_turnos;
drop policy if exists "parte_turnos_update_own" on public.parte_turnos;
drop policy if exists "parte_turnos_delete_own" on public.parte_turnos;

create policy "parte_turnos_select_own"
  on public.parte_turnos for select
  to authenticated
  using (auth.uid() = user_id);

create policy "parte_turnos_insert_own"
  on public.parte_turnos for insert
  to authenticated
  with check (auth.uid() = user_id);

create policy "parte_turnos_update_own"
  on public.parte_turnos for update
  to authenticated
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);

create policy "parte_turnos_delete_own"
  on public.parte_turnos for delete
  to authenticated
  using (auth.uid() = user_id);

grant select, insert, update, delete on public.parte_turnos to authenticated;
revoke all on public.parte_turnos from anon;

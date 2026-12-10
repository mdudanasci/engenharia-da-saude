-- =========================================================
-- Engenharia de Saúde · modo nuvem (Supabase)
-- Execute este arquivo no SQL Editor do seu projeto Supabase.
-- =========================================================

create table if not exists public.app_state (
  id int primary key,
  data jsonb not null default '{}'::jsonb,
  updated_at timestamptz not null default now()
);

alter table public.app_state enable row level security;

-- O aplicativo usa a "anon key" direto no navegador, portanto as políticas
-- precisam liberar leitura e escrita para o papel anon.
--
-- ATENÇÃO: quem tiver a URL do site + a anon key consegue ler e alterar os
-- dados. Use um projeto Supabase só para este sistema, mantenha a chave
-- apenas no próprio app e não publique a chave em outros lugares.
-- Para produção com vários perfis, o próximo passo é Supabase Auth + RLS
-- por usuário (não incluído nesta versão).

drop policy if exists "app_state_select" on public.app_state;
drop policy if exists "app_state_insert" on public.app_state;
drop policy if exists "app_state_update" on public.app_state;

create policy "app_state_select"
  on public.app_state for select
  to anon, authenticated
  using (true);

create policy "app_state_insert"
  on public.app_state for insert
  to anon, authenticated
  with check (true);

create policy "app_state_update"
  on public.app_state for update
  to anon, authenticated
  using (true)
  with check (true);

-- Registro único (id = 1) que guarda o estado do sistema.
insert into public.app_state (id, data)
values (1, '{}'::jsonb)
on conflict (id) do nothing;

-- Datos voluminosos de cada persona (rutina de la IA, plan de comidas, charla con el coach).
-- Van aquí y no en la metadata del usuario porque esa viaja dentro del token de sesión.
create table public.datos_usuario (
  user_id uuid not null default auth.uid() references auth.users (id) on delete cascade,
  clave text not null check (char_length(clave) <= 40),
  valor jsonb not null check (pg_column_size(valor) <= 200000),
  actualizado_en timestamptz not null default now(),
  primary key (user_id, clave)
);

alter table public.datos_usuario enable row level security;

create policy "datos propios: leer" on public.datos_usuario
  for select to authenticated using ((select auth.uid()) = user_id);
create policy "datos propios: crear" on public.datos_usuario
  for insert to authenticated with check ((select auth.uid()) = user_id);
create policy "datos propios: cambiar" on public.datos_usuario
  for update to authenticated using ((select auth.uid()) = user_id) with check ((select auth.uid()) = user_id);
create policy "datos propios: borrar" on public.datos_usuario
  for delete to authenticated using ((select auth.uid()) = user_id);

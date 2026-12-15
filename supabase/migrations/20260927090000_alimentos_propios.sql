-- Alimentos que crea cada usuario (Crear alimento). Valores por 100 g.
create table public.alimentos_propios (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null default auth.uid() references auth.users (id) on delete cascade,
  nombre text not null check (char_length(nombre) between 1 and 120),
  marca text check (char_length(marca) <= 80),
  porcion_g numeric not null check (porcion_g > 0),
  kcal_100g numeric not null check (kcal_100g >= 0),
  proteina_100g numeric not null default 0 check (proteina_100g >= 0),
  carb_100g numeric not null default 0 check (carb_100g >= 0),
  grasa_100g numeric not null default 0 check (grasa_100g >= 0),
  created_at timestamptz not null default now()
);

create index alimentos_propios_user_idx on public.alimentos_propios (user_id);

alter table public.alimentos_propios enable row level security;

create policy "alimentos propios: leer" on public.alimentos_propios
  for select to authenticated using ((select auth.uid()) = user_id);
create policy "alimentos propios: crear" on public.alimentos_propios
  for insert to authenticated with check ((select auth.uid()) = user_id);
create policy "alimentos propios: borrar" on public.alimentos_propios
  for delete to authenticated using ((select auth.uid()) = user_id);

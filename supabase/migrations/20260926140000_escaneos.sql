-- Historial de escaneos (sin fotos por ahora; «datos» guarda los ingredientes).
create table public.escaneos (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null default auth.uid() references auth.users (id) on delete cascade,
  tipo text not null check (tipo in ('plato', 'alimento', 'codigo', 'etiqueta')),
  nombre text not null check (char_length(nombre) <= 120),
  kcal numeric not null check (kcal >= 0),
  gramos numeric not null check (gramos >= 0),
  datos jsonb not null default '{}'::jsonb,
  creado_en timestamptz not null default now()
);

create index escaneos_user_creado_idx on public.escaneos (user_id, creado_en desc);

alter table public.escaneos enable row level security;

create policy "escaneos propios: leer" on public.escaneos
  for select to authenticated using ((select auth.uid()) = user_id);
create policy "escaneos propios: crear" on public.escaneos
  for insert to authenticated with check ((select auth.uid()) = user_id);
create policy "escaneos propios: borrar" on public.escaneos
  for delete to authenticated using ((select auth.uid()) = user_id);

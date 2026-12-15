-- Agua por día, historial de peso y la comida de la noche pasa a llamarse «cena».

create table public.agua_diaria (
  user_id uuid not null default auth.uid() references auth.users (id) on delete cascade,
  fecha date not null,
  vasos smallint not null check (vasos between 0 and 20),
  updated_at timestamptz not null default now(),
  primary key (user_id, fecha)
);

alter table public.agua_diaria enable row level security;

create policy "agua propia: leer" on public.agua_diaria
  for select to authenticated using ((select auth.uid()) = user_id);
create policy "agua propia: crear" on public.agua_diaria
  for insert to authenticated with check ((select auth.uid()) = user_id);
create policy "agua propia: actualizar" on public.agua_diaria
  for update to authenticated using ((select auth.uid()) = user_id) with check ((select auth.uid()) = user_id);

create table public.pesos (
  user_id uuid not null default auth.uid() references auth.users (id) on delete cascade,
  fecha date not null,
  kg numeric(5, 1) not null check (kg between 20 and 400),
  created_at timestamptz not null default now(),
  primary key (user_id, fecha)
);

alter table public.pesos enable row level security;

create policy "pesos propios: leer" on public.pesos
  for select to authenticated using ((select auth.uid()) = user_id);
create policy "pesos propios: crear" on public.pesos
  for insert to authenticated with check ((select auth.uid()) = user_id);
create policy "pesos propios: actualizar" on public.pesos
  for update to authenticated using ((select auth.uid()) = user_id) with check ((select auth.uid()) = user_id);
create policy "pesos propios: borrar" on public.pesos
  for delete to authenticated using ((select auth.uid()) = user_id);

-- La tabla está vacía, así que basta con cambiar la restricción.
alter table public.registros drop constraint registros_comida_check;
update public.registros set comida = 'cena' where comida = 'comida';
alter table public.registros add constraint registros_comida_check
  check (comida = any (array['desayuno', 'almuerzo', 'merienda', 'cena']));

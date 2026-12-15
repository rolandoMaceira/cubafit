-- Hábitos: sesiones de ayuno, registros de ánimo y retos del usuario.
create table public.ayunos (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null default auth.uid() references auth.users (id) on delete cascade,
  inicio timestamptz not null,
  fin timestamptz,
  objetivo_h smallint not null check (objetivo_h between 10 and 24),
  check (fin is null or fin > inicio)
);
create index ayunos_user_inicio_idx on public.ayunos (user_id, inicio desc);
alter table public.ayunos enable row level security;
create policy "ayunos propios: leer" on public.ayunos for select to authenticated using ((select auth.uid()) = user_id);
create policy "ayunos propios: crear" on public.ayunos for insert to authenticated with check ((select auth.uid()) = user_id);
create policy "ayunos propios: actualizar" on public.ayunos for update to authenticated using ((select auth.uid()) = user_id) with check ((select auth.uid()) = user_id);
create policy "ayunos propios: borrar" on public.ayunos for delete to authenticated using ((select auth.uid()) = user_id);

create table public.animo (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null default auth.uid() references auth.users (id) on delete cascade,
  creado_en timestamptz not null default now(),
  comida text check (comida in ('desayuno', 'almuerzo', 'merienda', 'cena')),
  hambre smallint not null check (hambre between 1 and 5),
  saciedad smallint not null check (saciedad between 1 and 5),
  estados text[] not null default '{}',
  motivos text[] not null default '{}',
  nota text check (char_length(nota) <= 200)
);
create index animo_user_creado_idx on public.animo (user_id, creado_en desc);
alter table public.animo enable row level security;
create policy "animo propio: leer" on public.animo for select to authenticated using ((select auth.uid()) = user_id);
create policy "animo propio: crear" on public.animo for insert to authenticated with check ((select auth.uid()) = user_id);
create policy "animo propio: borrar" on public.animo for delete to authenticated using ((select auth.uid()) = user_id);

create table public.retos_usuario (
  user_id uuid not null default auth.uid() references auth.users (id) on delete cascade,
  reto_id text not null check (char_length(reto_id) <= 40),
  inicio date not null,
  marcas date[] not null default '{}',
  primary key (user_id, reto_id)
);
alter table public.retos_usuario enable row level security;
create policy "retos propios: leer" on public.retos_usuario for select to authenticated using ((select auth.uid()) = user_id);
create policy "retos propios: crear" on public.retos_usuario for insert to authenticated with check ((select auth.uid()) = user_id);
create policy "retos propios: actualizar" on public.retos_usuario for update to authenticated using ((select auth.uid()) = user_id) with check ((select auth.uid()) = user_id);
create policy "retos propios: borrar" on public.retos_usuario for delete to authenticated using ((select auth.uid()) = user_id);

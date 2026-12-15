-- Nota opcional al registrar el peso («en ayunas», «después de entrenar»).
alter table public.pesos add column nota text check (char_length(nota) <= 200);

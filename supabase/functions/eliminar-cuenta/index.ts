// Elimina la cuenta de quien llama y todo lo suyo.
// El diario, los pesos, las metas, los alimentos propios, etc. se borran solos
// (todas las tablas de usuario tienen ON DELETE CASCADE hacia auth.users);
// aquí se borra además la foto de perfil, que vive en Storage, y el usuario.

import { createClient } from "jsr:@supabase/supabase-js@2";

const CORS = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
};

const json = (cuerpo: unknown, status = 200) =>
  new Response(JSON.stringify(cuerpo), { status, headers: { ...CORS, "Content-Type": "application/json" } });

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: CORS });
  if (req.method !== "POST") return json({ error: "Método no permitido" }, 405);

  let cuerpo: { confirmar?: boolean };
  try {
    cuerpo = await req.json();
  } catch {
    return json({ error: "Petición inválida" }, 400);
  }
  if (cuerpo.confirmar !== true) return json({ error: "Falta la confirmación" }, 400);

  const url = Deno.env.get("SUPABASE_URL")!;
  const anon = Deno.env.get("SUPABASE_ANON_KEY")!;
  const servicio = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!;

  // Quién llama: sale del token de su sesión, nunca del cuerpo de la petición.
  const usuario = createClient(url, anon, {
    global: { headers: { Authorization: req.headers.get("Authorization") ?? "" } },
  });
  const { data, error } = await usuario.auth.getUser();
  if (error || !data.user) return json({ error: "Inicia sesión para eliminar tu cuenta" }, 401);
  const uid = data.user.id;

  const admin = createClient(url, servicio, { auth: { persistSession: false } });
  try {
    await admin.storage.from("avatares").remove([`${uid}/avatar.jpg`]);
    const { error: fallo } = await admin.auth.admin.deleteUser(uid);
    if (fallo) throw fallo;
    return json({ ok: true });
  } catch (e) {
    console.error(e);
    return json({ error: "No pudimos eliminar la cuenta. Inténtalo de nuevo." }, 500);
  }
});

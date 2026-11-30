// Garden Calendar — Account deletion Edge Function
// Deletes the caller's Storage objects and then the auth user.
// All public tables referencing auth.users use ON DELETE CASCADE
// (orti, impostazioni_utente, wishlist_items, concimi and their children).

import "jsr:@supabase/functions-js/edge-runtime.d.ts"
import { createClient, SupabaseClient } from "jsr:@supabase/supabase-js@2"

const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
}

const BUCKET = "plant-photos"

function json(body: unknown, status = 200) {
  return new Response(JSON.stringify(body), {
    status,
    headers: { ...corsHeaders, "Content-Type": "application/json" },
  })
}

// Recursively collect every object path under a prefix (folders have id === null).
async function collectPaths(sb: SupabaseClient, prefix: string, out: string[]) {
  const pageSize = 100
  let offset = 0
  while (true) {
    const { data, error } = await sb.storage.from(BUCKET).list(prefix, { limit: pageSize, offset })
    if (error) throw error
    if (!data || data.length === 0) break
    for (const item of data) {
      const path = `${prefix}/${item.name}`
      if (item.id === null) await collectPaths(sb, path, out)
      else out.push(path)
    }
    if (data.length < pageSize) break
    offset += pageSize
  }
}

Deno.serve(async (req: Request) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: corsHeaders })
  if (req.method !== "POST") return json({ error: "Method not allowed" }, 405)

  try {
    const authHeader = req.headers.get("Authorization")
    if (!authHeader?.startsWith("Bearer ")) return json({ error: "Non autorizzato" }, 401)

    const supabaseAdmin = createClient(
      Deno.env.get("SUPABASE_URL") ?? "",
      Deno.env.get("SUPABASE_SERVICE_ROLE_KEY") ?? "",
      { auth: { persistSession: false } },
    )

    const token = authHeader.replace("Bearer ", "")
    const { data: { user }, error: userError } = await supabaseAdmin.auth.getUser(token)
    if (userError || !user) return json({ error: "Token non valido" }, 401)

    // 1. Storage objects under <userId lowercase>/
    const prefix = user.id.toLowerCase()
    const paths: string[] = []
    await collectPaths(supabaseAdmin, prefix, paths)
    for (let i = 0; i < paths.length; i += 100) {
      const { error } = await supabaseAdmin.storage.from(BUCKET).remove(paths.slice(i, i + 100))
      if (error) throw error
    }

    // 2. Auth user (public rows cascade via FK)
    const { error: delError } = await supabaseAdmin.auth.admin.deleteUser(user.id)
    if (delError) throw delError

    return json({ ok: true })
  } catch (err) {
    console.error("delete-account error", err)
    return json({ error: "Errore interno durante la cancellazione dell'account" }, 500)
  }
})

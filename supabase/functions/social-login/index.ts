// Garden Calendar — Social login (Google) Edge Function.
// Replica di POST /api/auth/social-login di Budget 365 (server/routes/auth.js):
// 1. verifica il token Google lato server (tokeninfo): firma, scadenza, emittente;
// 2. controlla audience (client iOS e Web), email verificata e nonce;
// 3. crea l'utente se non esiste e restituisce un token monouso con cui il client
//    apre la sessione (verifyOTP type magiclink). Il client non riceve mai la sessione
//    direttamente dalla funzione.

import "jsr:@supabase/functions-js/edge-runtime.d.ts"
import { createClient } from "jsr:@supabase/supabase-js@2"

const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
}

// Client OAuth Google ammessi come audience: iOS (app) e Web (provider Supabase).
// Identificativi pubblici, non segreti. Sostituibili con GOOGLE_CLIENT_IDS (separati da virgola).
const DEFAULT_GOOGLE_CLIENT_IDS = [
  "819496491414-8e56r6idajcf3v4tqqr6nnci44bmmfhl.apps.googleusercontent.com",
  "819496491414-f4au1v9sfn7qti0036090uho6vo98vvc.apps.googleusercontent.com",
  "555147294961-ujge6mst781i0gq199ir5rt98hanprrg.apps.googleusercontent.com",
]

function json(body: unknown, status = 200) {
  return new Response(JSON.stringify(body), {
    status,
    headers: { ...corsHeaders, "Content-Type": "application/json" },
  })
}

async function sha256Hex(input: string): Promise<string> {
  const digest = await crypto.subtle.digest("SHA-256", new TextEncoder().encode(input))
  return Array.from(new Uint8Array(digest)).map((b) => b.toString(16).padStart(2, "0")).join("")
}

Deno.serve(async (req: Request) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: corsHeaders })
  if (req.method !== "POST") return json({ error: "Method not allowed" }, 405)

  try {
    const body = await req.json().catch(() => null)
    const idToken: string | undefined = body?.idToken
    const rawNonce: string | undefined = body?.nonce
    if (!idToken || !rawNonce) return json({ error: "Parametri mancanti" }, 400)

    // 1. Verifica del token presso Google (firma e scadenza controllate da Google).
    const tokeninfoRes = await fetch(
      `https://oauth2.googleapis.com/tokeninfo?id_token=${encodeURIComponent(idToken)}`,
    )
    if (!tokeninfoRes.ok) return json({ error: "Token Google non valido" }, 401)
    const claims = await tokeninfoRes.json()

    // 2. Audience: solo i client della nostra app.
    const allowed = (Deno.env.get("GOOGLE_CLIENT_IDS") ?? "")
      .split(",").map((s) => s.trim()).filter(Boolean)
    const audiences = allowed.length > 0 ? allowed : DEFAULT_GOOGLE_CLIENT_IDS
    if (!audiences.includes(claims.aud)) return json({ error: "Token Google non valido" }, 401)

    // Emittente.
    if (claims.iss !== "accounts.google.com" && claims.iss !== "https://accounts.google.com") {
      return json({ error: "Token Google non valido" }, 401)
    }

    // 3. Email verificata: un'email Google non verificata non deve collegarsi a un account esistente.
    if (claims.email_verified !== "true" && claims.email_verified !== true) {
      return json({ error: "Email Google non verificata" }, 401)
    }
    const email: string | undefined = claims.email
    if (!email) return json({ error: "Token Google non valido" }, 401)

    // 4. Nonce: il provider ha ricevuto sha256(rawNonce), che deve comparire nel token.
    if (!claims.nonce || claims.nonce !== (await sha256Hex(rawNonce))) {
      return json({ error: "Nonce non valido" }, 401)
    }

    const supabaseAdmin = createClient(
      Deno.env.get("SUPABASE_URL") ?? "",
      Deno.env.get("SUPABASE_SERVICE_ROLE_KEY") ?? "",
      { auth: { persistSession: false, autoRefreshToken: false } },
    )

    // 5. Crea l'utente se non esiste (se esiste, l'errore è atteso: si prosegue).
    await supabaseAdmin.auth.admin.createUser({
      email,
      email_confirm: true,
      app_metadata: { provider: "google", providers: ["google"] },
    })

    // 6. Token monouso per aprire la sessione dal client.
    const { data, error } = await supabaseAdmin.auth.admin.generateLink({ type: "magiclink", email })
    if (error || !data?.properties?.hashed_token) {
      return json({ error: "Impossibile aprire la sessione" }, 500)
    }

    return json({ token_hash: data.properties.hashed_token, email })
  } catch (_err) {
    return json({ error: "Errore interno" }, 500)
  }
})

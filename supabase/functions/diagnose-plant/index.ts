// Garden Calendar — LLM Plant Diagnosis Edge Function
// Triggered from the app's "Diagnosi" tab. Sends a user's plant photo,
// together with the plant's full activity history, to a vision-capable
// LLM (via OpenRouter) which returns a text diagnosis.

import "jsr:@supabase/functions-js/edge-runtime.d.ts"
import { createClient } from "jsr:@supabase/supabase-js@2"

interface DiagnoseRequest {
  pianta_id: string
  image_base64: string
  concime_id?: string
  language?: string
}

const MODEL = "google/gemini-2.5-flash"
const MAX_TOKENS = 2048
// The app sends a 1024px JPEG (~100-500 KB); 3 MB of base64 leaves ample margin.
const MAX_IMAGE_CHARS = 3_000_000
const DAILY_LIMIT = 20

const LANGUAGE_NAMES: Record<string, string> = {
  it: "italiano",
  en: "inglese (English)",
}

function buildSystemPrompt(languageCode: string): string {
  const languageName = LANGUAGE_NAMES[languageCode] ?? LANGUAGE_NAMES.it
  return `Sei un agronomo fitopatologo esperto in orticoltura. Ricevi la foto
di una pianta coltivata da un utente amatoriale, insieme ai dati della pianta e allo
storico completo delle attività di cura registrate (sia quelle già svolte sia quelle
programmate/non ancora fatte).

Il tuo compito:
1. Osserva la foto e individua eventuali problemi visibili: malattie fungine, parassiti,
   carenze nutritive, stress idrico (eccesso o carenza), scottature, marciumi, ecc.
2. Incrocia quanto osservi con lo storico delle attività: es. se la pianta mostra clorosi
   e non risultano concimazioni fatte, sospetta carenza nutritiva; se mostra marciume radicale
   e risultano irrigazioni recenti frequenti, sospetta eccesso idrico; se un trattamento
   antiparassitario era programmato ma non risulta fatto, segnalalo come causa probabile.
3. Se ricevi l'elenco dei concimi disponibili nell'orto (con relativo NPK), usalo per valutare se
   una carenza nutritiva osservata è plausibile o meno rispetto ai prodotti che l'utente ha a
   disposizione. Se ricevi anche il concime effettivamente utilizzato di recente su questa pianta,
   dagli priorità nell'analisi: valuta se è adatto al problema osservato o se potrebbe esserne la
   causa (es. sovradosaggio, prodotto non adatto alla specie), e suggerisci se conviene cambiarlo
   o integrarlo con un altro tra quelli disponibili nell'orto.
4. Tieni conto dell'età della pianta (giorni dalla semina) e del ciclo di crescita previsto.

Rispondi ESCLUSIVAMENTE in ${languageName}, in testo semplice (NON JSON), con questa struttura
(traduci anche le etichette delle sezioni in ${languageName}):
- Diagnosi: cosa osservi nella foto.
- Cause probabili: correlate allo storico attività e al concime usato quando pertinente.
- Azioni consigliate: cosa fare ora, in modo concreto e specifico per questa pianta.

Se la foto non mostra problemi evidenti, dillo chiaramente e conferma che la pianta appare
in salute, eventualmente con consigli di mantenimento basati sullo storico.`
}

const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
}

function json(body: unknown, status = 200) {
  return new Response(JSON.stringify(body), {
    status,
    headers: { ...corsHeaders, "Content-Type": "application/json" },
  })
}

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") {
    return new Response("ok", { headers: corsHeaders })
  }

  try {
    const authHeader = req.headers.get("Authorization")
    if (!authHeader) return json({ error: "Mancante header Authorization" }, 401)

    const supabaseAdmin = createClient(
      Deno.env.get("SUPABASE_URL") ?? "",
      Deno.env.get("SUPABASE_SERVICE_ROLE_KEY") ?? "",
      { auth: { persistSession: false } }
    )

    const token = authHeader.replace("Bearer ", "")
    const { data: { user }, error: userError } = await supabaseAdmin.auth.getUser(token)
    if (userError || !user) return json({ error: "Token non valido" }, 401)

    const body: DiagnoseRequest = await req.json()
    const { pianta_id, image_base64, concime_id, language } = body

    if (!pianta_id || !image_base64) {
      return json({ error: "Parametri mancanti: pianta_id, image_base64" }, 400)
    }
    // Only inline images: a remote URL would make the LLM provider fetch arbitrary addresses.
    if (typeof image_base64 !== "string" || !image_base64.startsWith("data:image/")) {
      return json({ error: "Formato immagine non valido" }, 400)
    }
    if (image_base64.length > MAX_IMAGE_CHARS) {
      return json({ error: "Immagine troppo grande" }, 413)
    }

    // Fetch the plant and verify it belongs to the requesting user (via orto owner)
    const { data: pianta, error: piantaError } = await supabaseAdmin
      .from("piante_coltivate")
      .select("*, orti!inner(user_id)")
      .eq("id", pianta_id)
      .single()

    if (piantaError || !pianta) return json({ error: "Pianta non trovata" }, 404)
    if (pianta.orti?.user_id !== user.id) return json({ error: "Non autorizzato su questa pianta" }, 403)

    // Per-user daily limit (protects the OpenRouter budget)
    const since = new Date(Date.now() - 24 * 60 * 60 * 1000).toISOString()
    const { count: usedToday, error: usageError } = await supabaseAdmin
      .from("diagnosis_usage")
      .select("id", { count: "exact", head: true })
      .eq("user_id", user.id)
      .gte("created_at", since)
    if (usageError) {
      console.error("Errore lettura diagnosis_usage:", usageError)
      return json({ error: "Errore interno" }, 500)
    }
    if ((usedToday ?? 0) >= DAILY_LIMIT) {
      return json({ error: `Limite di ${DAILY_LIMIT} diagnosi nelle ultime 24 ore raggiunto. Riprova più tardi.` }, 429)
    }

    // Fetch full activity history for the plant (done and not done)
    const { data: attivita, error: attivitaError } = await supabaseAdmin
      .from("attivita")
      .select("nome, data, done, note")
      .eq("pianta_id", pianta_id)
      .order("data")

    if (attivitaError) {
      console.error("Errore fetch attivita:", attivitaError)
      return json({ error: "Errore recupero storico attività" }, 500)
    }

    // Fetch concimi registrati dall'utente per l'orto della pianta.
    // Filter on user_id too: service role bypasses RLS, so never read rows another user wrote.
    const { data: concimi, error: concimiError } = await supabaseAdmin
      .from("concimi")
      .select("nome, tipo, npk, marca")
      .eq("orto_id", pianta.orto_id)
      .eq("user_id", user.id)

    if (concimiError) {
      console.error("Errore fetch concimi:", concimiError)
    }

    // Fetch il concime specifico che l'utente ha indicato come effettivamente usato
    let concimeUsato: { nome: string; tipo: string; npk: string | null; marca: string | null } | null = null
    if (concime_id) {
      const { data: concimeUsatoData, error: concimeUsatoError } = await supabaseAdmin
        .from("concimi")
        .select("nome, tipo, npk, marca, orto_id, user_id")
        .eq("id", concime_id)
        .single()

      if (concimeUsatoError) {
        console.error("Errore fetch concime usato:", concimeUsatoError)
      } else if (
        concimeUsatoData &&
        concimeUsatoData.orto_id === pianta.orto_id &&
        concimeUsatoData.user_id === user.id
      ) {
        concimeUsato = concimeUsatoData
      }
    }

    const dataSemina = new Date(pianta.data_semina)
    const giorniTrascorsi = Math.floor((Date.now() - dataSemina.getTime()) / (1000 * 60 * 60 * 24))

    const storicoText = (attivita ?? []).length === 0
      ? "(nessuna attività registrata)"
      : attivita.map((a) => {
          const stato = a.done ? "fatta" : "da fare"
          const nota = a.note ? ` — nota: ${a.note}` : ""
          return `${a.data} — ${a.nome} — ${stato}${nota}`
        }).join("\n")

    const concimiText = (concimi ?? []).length === 0
      ? "(nessun concime registrato per questo orto)"
      : (concimi ?? []).map((c) => {
          const npk = c.npk ? `, NPK ${c.npk}` : ""
          const marca = c.marca ? ` (${c.marca})` : ""
          return `${c.nome}${marca} — ${c.tipo}${npk}`
        }).join("\n")

    const concimeUsatoText = concimeUsato
      ? `${concimeUsato.nome}${concimeUsato.marca ? ` (${concimeUsato.marca})` : ""} — ${concimeUsato.tipo}${concimeUsato.npk ? `, NPK ${concimeUsato.npk}` : ""}`
      : "(l'utente non ha indicato un concime usato di recente su questa pianta)"

    const nomePianta = pianta.nome_personalizzato || "pianta"
    const userText = `Pianta: ${nomePianta}. Semina: ${pianta.data_semina} (${giorniTrascorsi} giorni fa). ` +
      `Ciclo previsto: ${pianta.growth_days} giorni. Note: ${pianta.note || "nessuna"}.\n` +
      `Storico attività (data — nome — stato — note):\n${storicoText}\n\n` +
      `Concime effettivamente utilizzato di recente su questa pianta (indicato dall'utente):\n${concimeUsatoText}\n\n` +
      `Concimi disponibili nell'orto (nome — tipo — NPK):\n${concimiText}\n\n` +
      `Analizza la foto e diagnostica i problemi tenendo conto di questo storico, del concime usato e dei concimi disponibili.`

    const openRouterKey = Deno.env.get("OPENROUTER_API_KEY")
    if (!openRouterKey) {
      console.error("OPENROUTER_API_KEY non configurata")
      return json({ error: "Servizio di diagnosi non disponibile" }, 500)
    }

    // Count the attempt before calling the LLM, so failures still consume quota
    const { error: logError } = await supabaseAdmin
      .from("diagnosis_usage")
      .insert({ user_id: user.id })
    if (logError) {
      console.error("Errore scrittura diagnosis_usage:", logError)
      return json({ error: "Errore interno" }, 500)
    }

    const llmResponse = await fetch("https://openrouter.ai/api/v1/chat/completions", {
      method: "POST",
      headers: {
        "Authorization": `Bearer ${openRouterKey}`,
        "Content-Type": "application/json",
        "HTTP-Referer": "https://garden-calendar.app",
      },
      body: JSON.stringify({
        model: MODEL,
        max_tokens: MAX_TOKENS,
        messages: [
          { role: "system", content: buildSystemPrompt(language ?? "it") },
          {
            role: "user",
            content: [
              { type: "text", text: userText },
              { type: "image_url", image_url: { url: image_base64 } },
            ],
          },
        ],
      }),
    })

    if (!llmResponse.ok) {
      console.error("OpenRouter API error:", llmResponse.status, await llmResponse.text())
      return json({ error: "Servizio di diagnosi temporaneamente non disponibile" }, 502)
    }

    const llmData = await llmResponse.json()
    const diagnosis = llmData.choices?.[0]?.message?.content
    if (!diagnosis) return json({ error: "Risposta LLM vuota" }, 502)

    return json({ diagnosis })
  } catch (err) {
    console.error("Unexpected error:", err)
    return json({ error: "Errore interno" }, 500)
  }
})

import { createClient } from "npm:@supabase/supabase-js@2";

// ── Types ──────────────────────────────────────────────────────────────────

type RequestBody = {
  locale?: unknown;
  form?: {
    regions?: unknown;
    budgetTier?: unknown;
    interests?: unknown;
    userLat?: unknown;
    userLng?: unknown;
  };
  message?: unknown;
  history?: unknown;
  currentStopIds?: unknown;
};

type CandidatePlace = {
  id: string;
  name: string;
  category: string;
  region: string;
  price_from: number;
  avg_visit_minutes: number;
  rating: number;
  tags: string[];
  description: string;
};

type GeminiResult = {
  reply: string;
  title?: string;
  subtitle?: string;
  stopIds: string[];
};

// ── CORS headers (same block as verify-moyasar-payment) ───────────────────

const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers":
    "authorization, x-client-info, apikey, content-type",
  "Access-Control-Allow-Methods": "POST, OPTIONS",
};

// ── Budget ceiling mapping ─────────────────────────────────────────────────

function budgetCeiling(tier: string | null): number | null {
  switch (tier) {
    case "free":
      return 40;
    case "low":
      return 200;
    case "mid":
      return 500;
    case "high":
      return null;
    default:
      return null;
  }
}

// ── Main handler ───────────────────────────────────────────────────────────

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") {
    return new Response("ok", { headers: corsHeaders });
  }

  if (req.method !== "POST") {
    return jsonResponse({ error: "Method not allowed" }, 405);
  }

  try {
    const geminiKey = Deno.env.get("GEMINI_API_KEY");
    if (!geminiKey) {
      return jsonResponse({ error: "Missing GEMINI_API_KEY" }, 500);
    }

    const supabaseUrl = Deno.env.get("SUPABASE_URL");
    if (!supabaseUrl) {
      return jsonResponse({ error: "Missing SUPABASE_URL" }, 500);
    }
    const supabaseAnonKey =
      Deno.env.get("SUPABASE_ANON_KEY") ??
        Deno.env.get("SUPABASE_PUBLISHABLE_KEY");
    if (!supabaseAnonKey) {
      return jsonResponse({ error: "Missing SUPABASE_ANON_KEY" }, 500);
    }

    // Parse body (mobile_map_places is public-readable — no auth required).
    const body = await readJson(req);
    const locale =
      typeof body.locale === "string" && body.locale.trim().length > 0
        ? body.locale.trim()
        : "en";

    const form = isRecord(body.form) ? body.form : {};
    const regions = Array.isArray(form.regions)
      ? (form.regions as unknown[]).filter((r) => typeof r === "string").map(
        (r) => r as string,
      )
      : [];
    const budgetTier = typeof form.budgetTier === "string"
      ? form.budgetTier
      : null;
    const interests = Array.isArray(form.interests)
      ? (form.interests as unknown[]).filter((i) => typeof i === "string").map(
        (i) => i as string,
      )
      : [];
    const userLat = typeof form.userLat === "number" ? form.userLat : null;
    const userLng = typeof form.userLng === "number" ? form.userLng : null;

    const message = typeof body.message === "string" ? body.message : null;
    const history = Array.isArray(body.history) ? body.history : [];

    // ── Query candidate places ─────────────────────────────────────────────

    const supabase = createClient(supabaseUrl, supabaseAnonKey, {
      auth: { persistSession: false },
    });

    let candidates = await fetchCandidates(
      supabase,
      locale,
      regions,
      budgetTier,
    );

    // If the regional filter produced nothing, retry without it.
    if (candidates.length === 0 && regions.length > 0) {
      candidates = await fetchCandidates(supabase, locale, [], budgetTier);
    }

    if (candidates.length === 0) {
      return jsonResponse(
        {
          error: "No places found for the given filters.",
          reply:
            "Sorry, I could not find any matching places. Try different filters.",
          trip: { title: null, subtitle: null, stopIds: [] },
        },
        200,
      );
    }

    // ── Build Gemini prompt ────────────────────────────────────────────────

    const candidateJson = candidates.map((p) => ({
      id: p.id,
      name: p.name,
      category: p.category,
      region: p.region,
      price_from: p.price_from,
      avg_visit_minutes: p.avg_visit_minutes,
      rating: p.rating,
      tags: p.tags,
      description: (p.description ?? "").slice(0, 120),
    }));

    const locationHint = userLat !== null && userLng !== null
      ? `The user is currently at latitude ${userLat}, longitude ${userLng}. Prefer geographically nearby stops as the first ones.`
      : "";

    const interestsHint = interests.length > 0
      ? `User interests: ${interests.join(", ")}.`
      : "";

    const budgetHint = budgetTier
      ? `Budget tier: ${budgetTier} (ceiling: ${budgetCeiling(budgetTier) ?? "unlimited"} SAR).`
      : "";

    const regionsHint = regions.length > 0
      ? `Preferred areas: ${regions.join(", ")}.`
      : "No area preference — use any region.";

    const historyText = (history as { role?: unknown; text?: unknown }[])
      .slice(-6)
      .filter((h) => typeof h.role === "string" && typeof h.text === "string")
      .map((h) => `${h.role}: ${h.text}`)
      .join("\n");

    const messageHint = message
      ? `Latest user request: "${message}"`
      : "No additional message — build the initial suggestion.";

    const systemInstruction =
      "You are a local trip planner for the Eastern Province (Sharqia), Saudi Arabia. " +
      "Build ONE coherent day trip of 3–6 stops chosen ONLY from the provided candidate places (by id). " +
      "Respect the user's budget, areas, and interests, prefer variety and high ratings, " +
      "keep stops geographically sensible. Reply in the user's locale language (" + locale + ").";

    const prompt = [
      systemInstruction,
      "",
      budgetHint,
      regionsHint,
      interestsHint,
      locationHint,
      historyText ? `\nConversation so far:\n${historyText}` : "",
      messageHint,
      "",
      "Candidate places (JSON):",
      JSON.stringify(candidateJson, null, 2),
    ].filter(Boolean).join("\n");

    // ── Call Gemini ────────────────────────────────────────────────────────

    const geminiUrl =
      `https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash:generateContent?key=${geminiKey}`;

    const geminiBody = {
      contents: [{ role: "user", parts: [{ text: prompt }] }],
      generationConfig: {
        responseMimeType: "application/json",
        responseSchema: {
          type: "OBJECT",
          properties: {
            reply: { type: "STRING" },
            title: { type: "STRING" },
            subtitle: { type: "STRING" },
            stopIds: {
              type: "ARRAY",
              items: { type: "STRING" },
            },
          },
          required: ["reply", "stopIds"],
        },
      },
    };

    const geminiRes = await fetch(geminiUrl, {
      method: "POST",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify(geminiBody),
    });

    if (!geminiRes.ok) {
      const errText = await geminiRes.text();
      console.error("Gemini API error", geminiRes.status, errText);
      return jsonResponse(
        { error: `Gemini API error: ${geminiRes.status}`, detail: errText },
        502,
      );
    }

    const geminiData = await geminiRes.json();

    let parsed: GeminiResult;
    try {
      const rawText: string =
        geminiData?.candidates?.[0]?.content?.parts?.[0]?.text ?? "{}";
      parsed = JSON.parse(rawText) as GeminiResult;
    } catch {
      console.error("Failed to parse Gemini JSON response", geminiData);
      return jsonResponse({ error: "Invalid response from Gemini" }, 502);
    }

    // Validate stopIds against the candidate set to drop hallucinated ids.
    const candidateIdSet = new Set(candidates.map((c) => c.id));
    const validStopIds = Array.isArray(parsed.stopIds)
      ? parsed.stopIds.filter(
        (id) => typeof id === "string" && candidateIdSet.has(id),
      )
      : [];

    return jsonResponse({
      reply: typeof parsed.reply === "string" ? parsed.reply : "",
      trip: {
        title: typeof parsed.title === "string" ? parsed.title : null,
        subtitle: typeof parsed.subtitle === "string"
          ? parsed.subtitle
          : null,
        stopIds: validStopIds,
      },
    });
  } catch (error) {
    console.error("ai-trip-agent failed", error);
    return jsonResponse({ error: publicErrorMessage(error) }, 500);
  }
});

// ── Helpers ────────────────────────────────────────────────────────────────

async function fetchCandidates(
  // deno-lint-ignore no-explicit-any
  supabase: any,
  locale: string,
  regions: string[],
  budgetTier: string | null,
): Promise<CandidatePlace[]> {
  let query = supabase
    .from("mobile_map_places")
    .select(
      "id,name,category,region,price_from,avg_visit_minutes,rating,tags,description",
    )
    .eq("locale", locale);

  if (regions.length > 0) {
    query = query.in("region", regions);
  }

  const ceiling = budgetCeiling(budgetTier);
  if (ceiling !== null) {
    query = query.lte("price_from", ceiling);
  }

  query = query.order("rating", { ascending: false }).limit(40);

  const { data, error } = await query;
  if (error) {
    console.error("Supabase query error", error);
    return [];
  }
  return (data ?? []) as CandidatePlace[];
}

async function readJson(req: Request): Promise<RequestBody> {
  try {
    const body = await req.json();
    if (!isRecord(body)) throw new Error("Invalid JSON body");
    return body as RequestBody;
  } catch {
    throw new Error("Invalid JSON body");
  }
}

function isRecord(value: unknown): value is Record<string, unknown> {
  return typeof value === "object" && value !== null && !Array.isArray(value);
}

function jsonResponse(body: Record<string, unknown>, status = 200): Response {
  return new Response(JSON.stringify(body), {
    status,
    headers: { ...corsHeaders, "Content-Type": "application/json" },
  });
}

function publicErrorMessage(error: unknown): string {
  if (error instanceof Error) return error.message;
  return "AI trip agent failed";
}

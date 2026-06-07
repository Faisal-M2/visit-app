import { createClient } from "npm:@supabase/supabase-js@2";
import Anthropic from "npm:@anthropic-ai/sdk@0.69.0";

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

type AgentResult = {
  reply?: string;
  title?: string;
  subtitle?: string;
  stopIds?: string[];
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
    const anthropicKey = Deno.env.get("ANTHROPIC_API_KEY");
    if (!anthropicKey) {
      return jsonResponse({ error: "Missing ANTHROPIC_API_KEY" }, 500);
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

    // ── Build the model prompt ─────────────────────────────────────────────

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
      "keep stops geographically sensible. " +
      "IMPORTANT — when there is a conversation history and a latest user request, you MUST change " +
      "the trip to honor that request rather than repeating the previous trip: for 'cheaper' pick " +
      "stops with lower price_from; to add or remove a kind of place, change the stops accordingly; " +
      "to focus on a different area or vibe, swap in different candidates. Never return the same set " +
      "of stops as before when the user asked for a change. " +
      "TONE: write the `reply` like a real person texting a friend — warm, casual, and SHORT " +
      "(1–2 sentences, ~30 words max). Do NOT list or recap the stops (the app shows them as cards), " +
      "no bullet points, no headings, no robotic phrasing like 'Here is your itinerary'. Just a quick, " +
      "natural note — maybe mention one highlight or the vibe. " +
      "Reply in the user's locale language (" + locale + ").";

    const prompt = [
      budgetHint,
      regionsHint,
      interestsHint,
      locationHint,
      historyText ? `\nConversation so far:\n${historyText}` : "",
      messageHint,
      "",
      "Candidate places (JSON):",
      JSON.stringify(candidateJson, null, 2),
      "",
      "Call the propose_trip tool with your chosen stops.",
    ].filter(Boolean).join("\n");

    // ── Call Claude (forced tool use guarantees a structured result) ─────────

    const client = new Anthropic({ apiKey: anthropicKey });

    let parsed: AgentResult;
    try {
      const aiRes = await client.messages.create({
        model: "claude-haiku-4-5",
        max_tokens: 1024,
        system: systemInstruction,
        tools: [
          {
            name: "propose_trip",
            description:
              "Return the proposed day trip. Choose stopIds ONLY from the " +
              "provided candidate place ids.",
            input_schema: {
              type: "object",
              properties: {
                reply: {
                  type: "string",
                  description:
                    "A short, casual, human reply in the user's locale (1–2 " +
                    "sentences, ~30 words max). Conversational like texting a " +
                    "friend — do NOT list the stops or recap details; the app " +
                    "shows them as cards.",
                },
                title: {
                  type: "string",
                  description: "A short trip title, e.g. 'Khobar Foodie Evening'.",
                },
                subtitle: {
                  type: "string",
                  description: "One-line description of the vibe.",
                },
                stopIds: {
                  type: "array",
                  items: { type: "string" },
                  description:
                    "3–6 place ids, in suggested visiting order, chosen ONLY " +
                    "from the candidate ids.",
                },
              },
              required: ["reply", "title", "subtitle", "stopIds"],
            },
          },
        ],
        tool_choice: { type: "tool", name: "propose_trip" },
        messages: [{ role: "user", content: prompt }],
      });

      const toolBlock = aiRes.content.find((b) => b.type === "tool_use");
      parsed = (toolBlock && "input" in toolBlock
        ? toolBlock.input
        : {}) as AgentResult;
    } catch (error) {
      // Full error is logged server-side; the client only needs a generic
      // message (it falls back to the on-device matcher anyway).
      console.error("Anthropic API error", error);
      return jsonResponse({ error: "AI provider error" }, 502);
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

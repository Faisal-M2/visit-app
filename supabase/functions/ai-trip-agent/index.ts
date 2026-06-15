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

// ── CORS ───────────────────────────────────────────────────────────────────
// This function runs with `verify_jwt = false` (it is called with the new
// publishable key, which is not a JWT), so the gateway cannot gate it. CORS is
// hardening, not a security boundary (non-browser clients can forge Origin) —
// the real cost control is the rate limiter below. Set ALLOWED_ORIGINS (a comma-
// separated list, e.g. "https://visitapp.sa,https://www.visitapp.sa") to lock
// browser callers to your site; when unset we fall back to "*" so local dev and
// unconfigured environments keep working.
function corsHeadersFor(req: Request): Record<string, string> {
  const allowList = (Deno.env.get("ALLOWED_ORIGINS") ?? "")
    .split(",")
    .map((o) => o.trim())
    .filter(Boolean);
  const origin = req.headers.get("Origin");

  let allowOrigin = "*";
  if (allowList.length > 0) {
    // Reflect the caller's origin only when it is explicitly allowed; otherwise
    // pin to the first configured origin so a disallowed site gets a mismatch.
    allowOrigin = origin && allowList.includes(origin) ? origin : allowList[0];
  } else if (origin) {
    allowOrigin = origin;
  }

  return {
    "Access-Control-Allow-Origin": allowOrigin,
    "Vary": "Origin",
    "Access-Control-Allow-Headers":
      "authorization, x-client-info, apikey, content-type",
    "Access-Control-Allow-Methods": "POST, OPTIONS",
  };
}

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
  const cors = corsHeadersFor(req);

  if (req.method === "OPTIONS") {
    return new Response("ok", { headers: cors });
  }

  if (req.method !== "POST") {
    return jsonResponse(cors, { error: "Method not allowed" }, 405);
  }

  try {
    const anthropicKey = Deno.env.get("ANTHROPIC_API_KEY");
    if (!anthropicKey) {
      return jsonResponse(cors, { error: "Missing ANTHROPIC_API_KEY" }, 500);
    }

    const supabaseUrl = Deno.env.get("SUPABASE_URL");
    if (!supabaseUrl) {
      return jsonResponse(cors, { error: "Missing SUPABASE_URL" }, 500);
    }
    const supabaseAnonKey = Deno.env.get("SUPABASE_ANON_KEY") ??
      Deno.env.get("SUPABASE_PUBLISHABLE_KEY");
    if (!supabaseAnonKey) {
      return jsonResponse(cors, { error: "Missing SUPABASE_ANON_KEY" }, 500);
    }

    // ── Rate limiting (the actual H1 fix) ──────────────────────────────────
    // Every call spends Anthropic credits, so cap how often a single caller and
    // the function as a whole may run. Backed by the `edge_rate_limits` table via
    // a service_role client (the limiter RPC is service_role-only). If the admin
    // key or RPC is unavailable we fail OPEN (log + continue) so a transient DB
    // issue does not take the feature down — availability over a perfect cap.
    const serviceRoleKey = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY") ??
      Deno.env.get("SUPABASE_SECRET_KEY");
    if (serviceRoleKey) {
      const admin = createClient(supabaseUrl, serviceRoleKey, {
        auth: { persistSession: false },
      });

      const ip = clientIp(req);
      const ipLimit = intEnv("AI_AGENT_IP_LIMIT", 10);
      const ipWindow = intEnv("AI_AGENT_IP_WINDOW_SECONDS", 60);
      const dailyLimit = intEnv("AI_AGENT_DAILY_LIMIT", 2000);

      const withinIpLimit = await checkRateLimit(
        admin,
        `ai_trip_agent:ip:${ip}`,
        ipLimit,
        ipWindow,
      );
      if (!withinIpLimit) {
        return jsonResponse(
          cors,
          { error: "Too many requests. Please slow down and try again shortly." },
          429,
        );
      }

      const withinDailyLimit = await checkRateLimit(
        admin,
        "ai_trip_agent:global:day",
        dailyLimit,
        86400,
      );
      if (!withinDailyLimit) {
        return jsonResponse(
          cors,
          { error: "The trip planner is at capacity right now. Try again later." },
          429,
        );
      }
    } else {
      console.warn(
        "ai-trip-agent: no service-role key available — rate limiting disabled",
      );
    }

    // Parse body (mobile_map_places is public-readable — no auth required).
    const body = await readJson(req);
    const locale = typeof body.locale === "string" && body.locale.trim().length > 0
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
        cors,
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
      return jsonResponse(cors, { error: "AI provider error" }, 502);
    }

    // Validate stopIds against the candidate set to drop hallucinated ids.
    const candidateIdSet = new Set(candidates.map((c) => c.id));
    const validStopIds = Array.isArray(parsed.stopIds)
      ? parsed.stopIds.filter(
        (id) => typeof id === "string" && candidateIdSet.has(id),
      )
      : [];

    return jsonResponse(cors, {
      reply: typeof parsed.reply === "string" ? parsed.reply : "",
      trip: {
        title: typeof parsed.title === "string" ? parsed.title : null,
        subtitle: typeof parsed.subtitle === "string" ? parsed.subtitle : null,
        stopIds: validStopIds,
      },
    });
  } catch (error) {
    console.error("ai-trip-agent failed", error);
    return jsonResponse(cors, { error: publicErrorMessage(error) }, 500);
  }
});

// ── Helpers ────────────────────────────────────────────────────────────────

// Best-effort caller IP for rate-limit bucketing. Behind Supabase's edge proxy
// the real client is the first entry of x-forwarded-for.
function clientIp(req: Request): string {
  const xff = req.headers.get("x-forwarded-for");
  if (xff) {
    const first = xff.split(",")[0].trim();
    if (first) return first;
  }
  return req.headers.get("x-real-ip") ?? "unknown";
}

function intEnv(name: string, fallback: number): number {
  const raw = Deno.env.get(name);
  const parsed = raw ? Number.parseInt(raw, 10) : Number.NaN;
  return Number.isFinite(parsed) && parsed > 0 ? parsed : fallback;
}

// Returns true when the request is within the limit (allowed). Fails open on any
// infra error so a DB hiccup cannot take the planner offline.
async function checkRateLimit(
  // deno-lint-ignore no-explicit-any
  admin: any,
  bucket: string,
  limit: number,
  windowSeconds: number,
): Promise<boolean> {
  try {
    const { data, error } = await admin.rpc("check_and_bump_rate_limit", {
      p_bucket: bucket,
      p_limit: limit,
      p_window_seconds: windowSeconds,
    });
    if (error) {
      console.error("rate-limit RPC failed (failing open)", error);
      return true;
    }
    return data === true;
  } catch (error) {
    console.error("rate-limit RPC threw (failing open)", error);
    return true;
  }
}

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

function jsonResponse(
  cors: Record<string, string>,
  body: Record<string, unknown>,
  status = 200,
): Response {
  return new Response(JSON.stringify(body), {
    status,
    headers: { ...cors, "Content-Type": "application/json" },
  });
}

function publicErrorMessage(error: unknown): string {
  if (error instanceof Error) return error.message;
  return "AI trip agent failed";
}

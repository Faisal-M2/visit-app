import { createClient } from "@supabase/supabase-js";

type VerifyPaymentRequest = {
  destinationId?: unknown;
  eventId?: unknown;
  paymentId?: unknown;
  paymentStatus?: unknown;
  amountHalalas?: unknown;
  currencyCode?: unknown;
  providerPayload?: unknown;
};

type MoyasarPayment = {
  id?: unknown;
  status?: unknown;
  amount?: unknown;
  currency?: unknown;
  metadata?: unknown;
};

const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers":
    "authorization, x-client-info, apikey, content-type",
  "Access-Control-Allow-Methods": "POST, OPTIONS",
};

const allowedPaidStatuses = new Set(["paid", "authorized"]);

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") {
    return new Response("ok", { headers: corsHeaders });
  }

  if (req.method !== "POST") {
    return jsonResponse({ error: "Method not allowed" }, 405);
  }

  try {
    const authorization = req.headers.get("Authorization");
    if (!authorization) {
      return jsonResponse({ error: "Missing authorization header" }, 401);
    }

    const supabaseUrl = requireEnv("SUPABASE_URL");
    const supabaseAnonKey =
      Deno.env.get("SUPABASE_ANON_KEY") ??
        Deno.env.get("SUPABASE_PUBLISHABLE_KEY");
    if (!supabaseAnonKey) {
      throw new Error("Missing SUPABASE_ANON_KEY");
    }

    const supabase = createClient(supabaseUrl, supabaseAnonKey, {
      auth: { persistSession: false },
      global: { headers: { Authorization: authorization } },
    });

    const { data: userData, error: userError } = await supabase.auth.getUser();
    if (userError || !userData.user) {
      return jsonResponse({ error: "Authentication required" }, 401);
    }

    const body = await readJson(req);
    // Exactly one of destinationId / eventId — events book against the event,
    // destinations against the destination. (Destination path unchanged.)
    const destinationId = optionalString(body.destinationId);
    const eventId = optionalString(body.eventId);
    if ((destinationId && eventId) || (!destinationId && !eventId)) {
      throw new Error("Provide exactly one of destinationId or eventId");
    }
    const paymentId = requiredString(body.paymentId, "paymentId");
    const amountHalalas = requiredPositiveInteger(
      body.amountHalalas,
      "amountHalalas",
    );
    const currencyCode = requiredString(body.currencyCode, "currencyCode")
      .toUpperCase();

    const payment = await fetchMoyasarPayment(paymentId);
    validatePayment(payment, {
      amountHalalas,
      currencyCode,
      destinationId,
      eventId,
      paymentId,
    });

    const paymentStatus = String(payment.status);
    const providerPayload = {
      verified_by: "verify-moyasar-payment",
      moyasar_payment: payment,
      client_payment_status:
        typeof body.paymentStatus === "string" ? body.paymentStatus : null,
      client_provider_payload:
        isRecord(body.providerPayload) ? body.providerPayload : null,
    };

    const supabaseAdmin = createClient(
      supabaseUrl,
      requireEnv("SUPABASE_SERVICE_ROLE_KEY"),
      { auth: { persistSession: false } },
    );

    const { data, error } = eventId
      ? await supabaseAdmin.rpc(
        "create_ticket_after_verified_moyasar_payment_for_event",
        {
          p_user_id: userData.user.id,
          p_event_id: eventId,
          p_payment_id: paymentId,
          p_payment_status: paymentStatus,
          p_amount_halalas: amountHalalas,
          p_currency_code: currencyCode,
          p_provider_payload: providerPayload,
        },
      )
      : await supabaseAdmin.rpc(
        "create_ticket_after_verified_moyasar_payment",
        {
          p_user_id: userData.user.id,
          p_destination_id: destinationId,
          p_payment_id: paymentId,
          p_payment_status: paymentStatus,
          p_amount_halalas: amountHalalas,
          p_currency_code: currencyCode,
          p_provider_payload: providerPayload,
        },
      );

    if (error) {
      console.error("Ticket RPC failed", error);
      return jsonResponse({ error: "Ticket creation failed" }, 500);
    }

    return jsonResponse({ ticketId: data });
  } catch (error) {
    console.error("verify-moyasar-payment failed", error);
    return jsonResponse({ error: publicErrorMessage(error) }, 400);
  }
});

async function fetchMoyasarPayment(paymentId: string): Promise<MoyasarPayment> {
  const secretKey = requireEnv("MOYASAR_SECRET_KEY");
  const baseUrl = (Deno.env.get("MOYASAR_BASE_URL") ??
    "https://api.moyasar.com").replace(/\/+$/, "");
  const auth = btoa(`${secretKey}:`);

  const response = await fetch(
    `${baseUrl}/v1/payments/${encodeURIComponent(paymentId)}`,
    {
      method: "GET",
      headers: {
        Authorization: `Basic ${auth}`,
        Accept: "application/json",
      },
    },
  );

  if (!response.ok) {
    console.error("Moyasar verification failed", {
      paymentId,
      status: response.status,
      body: await response.text(),
    });
    throw new Error("Payment could not be verified");
  }

  const payment = await response.json();
  if (!isRecord(payment)) {
    throw new Error("Invalid payment response");
  }
  return payment;
}

function validatePayment(
  payment: MoyasarPayment,
  expected: {
    amountHalalas: number;
    currencyCode: string;
    destinationId?: string;
    eventId?: string;
    paymentId: string;
  },
) {
  if (payment.id !== expected.paymentId) {
    throw new Error("Payment id mismatch");
  }

  const status = typeof payment.status === "string" ? payment.status : "";
  if (!allowedPaidStatuses.has(status)) {
    throw new Error("Payment is not paid");
  }

  if (Number(payment.amount) !== expected.amountHalalas) {
    throw new Error("Payment amount mismatch");
  }

  const currency = typeof payment.currency === "string"
    ? payment.currency.toUpperCase()
    : "";
  if (currency !== expected.currencyCode) {
    throw new Error("Payment currency mismatch");
  }

  if (isRecord(payment.metadata)) {
    if (expected.destinationId) {
      const destinationId = payment.metadata.destination_id;
      if (
        typeof destinationId === "string" &&
        destinationId !== expected.destinationId
      ) {
        throw new Error("Payment destination mismatch");
      }
    }
    if (expected.eventId) {
      const eventId = payment.metadata.event_id;
      if (typeof eventId === "string" && eventId !== expected.eventId) {
        throw new Error("Payment event mismatch");
      }
    }
  }
}

async function readJson(req: Request): Promise<VerifyPaymentRequest> {
  try {
    const body = await req.json();
    if (!isRecord(body)) throw new Error("Invalid JSON body");
    return body;
  } catch {
    throw new Error("Invalid JSON body");
  }
}

function requiredString(value: unknown, name: string): string {
  if (typeof value !== "string" || value.trim().length === 0) {
    throw new Error(`Missing ${name}`);
  }
  return value.trim();
}

function optionalString(value: unknown): string | undefined {
  if (typeof value !== "string") return undefined;
  const trimmed = value.trim();
  return trimmed.length === 0 ? undefined : trimmed;
}

function requiredPositiveInteger(value: unknown, name: string): number {
  if (typeof value !== "number" || !Number.isInteger(value) || value <= 0) {
    throw new Error(`Invalid ${name}`);
  }
  return value;
}

function requireEnv(name: string): string {
  const value = Deno.env.get(name);
  if (!value) throw new Error(`Missing ${name}`);
  return value;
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
  return "Payment verification failed";
}

import { createClient } from "https://esm.sh/@supabase/supabase-js@2";

const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers":
    "authorization, x-client-info, apikey, content-type",
};

async function sha512(text: string): Promise<string> {
  const data = new TextEncoder().encode(text);

  const hashBuffer = await crypto.subtle.digest(
    "SHA-512",
    data,
  );

  const hashArray = Array.from(
    new Uint8Array(hashBuffer),
  );

  return hashArray
    .map((byte) =>
      byte.toString(16).padStart(2, "0")
    )
    .join("");
}

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") {
    return new Response("ok", {
      headers: corsHeaders,
    });
  }

  try {
    const supabaseUrl =
      Deno.env.get("SUPABASE_URL")!;

    const serviceRoleKey =
      Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!;

    const midtransServerKey =
      Deno.env.get("MIDTRANS_SERVER_KEY")!;

    const supabaseAdmin = createClient(
      supabaseUrl,
      serviceRoleKey,
    );

    // =========================
    // 1. AMBIL NOTIFICATION
    // =========================

    const notification = await req.json();

    const {
      order_id,
      status_code,
      gross_amount,
      signature_key,
      transaction_status,
      payment_type,
    } = notification;

    if (
      !order_id ||
      !status_code ||
      !gross_amount ||
      !signature_key
    ) {
      return new Response(
        JSON.stringify({
          error: "Invalid notification.",
        }),
        {
          status: 400,
          headers: {
            ...corsHeaders,
            "Content-Type": "application/json",
          },
        },
      );
    }

    // =========================
    // 2. VERIFIKASI SIGNATURE
    // =========================

    const signatureInput =
      `${order_id}${status_code}${gross_amount}${midtransServerKey}`;

    const calculatedSignature =
      await sha512(signatureInput);

    if (
      calculatedSignature !== signature_key
    ) {
      console.error(
        "INVALID MIDTRANS SIGNATURE",
      );

      return new Response(
        JSON.stringify({
          error: "Invalid signature.",
        }),
        {
          status: 403,
          headers: {
            ...corsHeaders,
            "Content-Type": "application/json",
          },
        },
      );
    }

    // =========================
    // 3. TENTUKAN STATUS LOOPIFY
    // =========================

    let donationStatus = "pending";

    if (
      transaction_status === "settlement" ||
      transaction_status === "capture"
    ) {
      donationStatus = "completed";
    } else if (
      transaction_status === "deny" ||
      transaction_status === "cancel" ||
      transaction_status === "expire"
    ) {
      donationStatus = "cancelled";
    } else if (
      transaction_status === "pending"
    ) {
      donationStatus = "pending";
    }

    // =========================
    // 4. UPDATE DONATION
    // =========================

    const updateData: Record<string, unknown> = {
      status: donationStatus,
      payment_method: payment_type ?? null,
    };

    if (donationStatus === "completed") {
      updateData.paid_at =
        new Date().toISOString();
    }

    const { error: updateError } =
      await supabaseAdmin
        .from("donations")
        .update(updateData)
        .eq("order_id", order_id);

    if (updateError) {
      throw updateError;
    }

    // =========================
    // 5. BALIK KE MIDTRANS
    // =========================

    return new Response(
      JSON.stringify({
        success: true,
      }),
      {
        status: 200,
        headers: {
          ...corsHeaders,
          "Content-Type": "application/json",
        },
      },
    );
  } catch (error) {
    console.error(
      "WEBHOOK ERROR:",
      error,
    );

    return new Response(
      JSON.stringify({
        error: error instanceof Error
          ? error.message
          : "Unknown error",
      }),
      {
        status: 500,
        headers: {
          ...corsHeaders,
          "Content-Type": "application/json",
        },
      },
    );
  }
});
import { createClient } from "https://esm.sh/@supabase/supabase-js@2";

const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers":
    "authorization, x-client-info, apikey, content-type",
  "Access-Control-Allow-Methods":
    "POST, OPTIONS",
};

// ============================================================
// RESPONSE HELPER
// ============================================================

function jsonResponse(
  body: Record<string, unknown>,
  status = 200,
) {
  return new Response(
    JSON.stringify(body),
    {
      status,
      headers: {
        ...corsHeaders,
        "Content-Type": "application/json",
      },
    },
  );
}

// ============================================================
// MAIN FUNCTION
// ============================================================

Deno.serve(async (req) => {
  // ==========================================================
  // CORS
  // ==========================================================

  if (req.method === "OPTIONS") {
    return new Response("ok", {
      headers: corsHeaders,
    });
  }

  if (req.method !== "POST") {
    return jsonResponse(
      {
        error: "Method tidak diizinkan.",
      },
      405,
    );
  }

  try {
    // ========================================================
    // 1. AMBIL ENVIRONMENT
    // ========================================================

    const supabaseUrl =
      Deno.env.get("SUPABASE_URL");

    const serviceRoleKey =
      Deno.env.get(
        "SUPABASE_SERVICE_ROLE_KEY",
      );

    const midtransServerKey =
      Deno.env.get(
        "MIDTRANS_SERVER_KEY",
      );

    const isProduction =
      Deno.env.get(
        "MIDTRANS_IS_PRODUCTION",
      ) === "true";

    if (!supabaseUrl) {
      throw new Error(
        "SUPABASE_URL belum diset.",
      );
    }

    if (!serviceRoleKey) {
      throw new Error(
        "SUPABASE_SERVICE_ROLE_KEY belum diset.",
      );
    }

    if (!midtransServerKey) {
      throw new Error(
        "MIDTRANS_SERVER_KEY belum diset.",
      );
    }

    // ========================================================
    // 2. CEK AUTH USER
    // ========================================================

    const authHeader =
      req.headers.get(
        "Authorization",
      );

    if (!authHeader) {
      return jsonResponse(
        {
          error: "Unauthorized.",
        },
        401,
      );
    }

    const token =
      authHeader.replace(
        "Bearer ",
        "",
      );

    const supabaseAdmin =
      createClient(
        supabaseUrl,
        serviceRoleKey,
      );

    const {
      data: {
        user,
      },
      error: userError,
    } =
      await supabaseAdmin.auth.getUser(
        token,
      );

    if (userError || !user) {
      return jsonResponse(
        {
          error:
            "User tidak valid.",
        },
        401,
      );
    }

    // ========================================================
    // 3. AMBIL REQUEST BODY
    // ========================================================

    const body =
      await req.json();

    const paymentType =
      body.payment_type ??
      "donation";

    const foundationId =
      body.foundation_id;

    const productId =
      body.product_id;

    const requestedAmount =
      Number(body.amount);

    const requestedProductName =
      body.product_name;

    // ========================================================
    // VALIDASI PAYMENT TYPE
    // ========================================================

    if (
      paymentType !==
        "donation" &&
      paymentType !==
        "product"
    ) {
      return jsonResponse(
        {
          error:
            "payment_type harus berupa donation atau product.",
        },
        400,
      );
    }

    // ========================================================
    // 4. VARIABEL TRANSAKSI
    // ========================================================

    let amount = 0;

    let itemId = "";

    let itemName = "";

    let donationId:
      | string
      | null = null;

    let productData:
      | {
          id: string;
          name: string;
          price: number;
          seller_id: string;
          is_active: boolean;
        }
      | null = null;

    let foundationData:
      | {
          id: string;
          name: string;
          verification_status: string;
        }
      | null = null;

    // ========================================================
    // 5A. PAYMENT PRODUK
    // ========================================================

    if (
      paymentType ===
      "product"
    ) {
      if (!productId) {
        return jsonResponse(
          {
            error:
              "product_id wajib diisi.",
          },
          400,
        );
      }

      // ------------------------------------------------------
      // Ambil produk dari database
      // ------------------------------------------------------

      const {
        data: product,
        error: productError,
      } =
        await supabaseAdmin
          .from("products")
          .select(
            "id, name, price, seller_id, is_active",
          )
          .eq(
            "id",
            productId,
          )
          .maybeSingle();

      if (productError) {
        throw productError;
      }

      if (!product) {
        return jsonResponse(
          {
            error:
              "Produk tidak ditemukan.",
          },
          404,
        );
      }

      if (
        product.is_active !== true
      ) {
        return jsonResponse(
          {
            error:
              "Produk sudah tidak tersedia.",
          },
          400,
        );
      }

      // ------------------------------------------------------
      // Jangan izinkan user membeli barang sendiri
      // ------------------------------------------------------

      if (
        product.seller_id ===
        user.id
      ) {
        return jsonResponse(
          {
            error:
              "Kamu tidak dapat membeli produk milik sendiri.",
          },
          400,
        );
      }

      const productPrice =
        Number(
          product.price,
        );

      if (
        !Number.isInteger(
          productPrice,
        ) ||
        productPrice < 1000
      ) {
        return jsonResponse(
          {
            error:
              "Harga produk tidak valid.",
          },
          400,
        );
      }

      // ------------------------------------------------------
      // Gunakan harga database
      // ------------------------------------------------------

      amount =
        productPrice;

      itemId =
        `PRODUCT-${product.id}`;

      itemName =
        product.name;

      productData = {
        id:
          product.id,
        name:
          product.name,
        price:
          productPrice,
        seller_id:
          product.seller_id,
        is_active:
          product.is_active,
      };
    }

    // ========================================================
    // 5B. PAYMENT DONASI
    // ========================================================

    if (
      paymentType ===
      "donation"
    ) {
      if (!foundationId) {
        return jsonResponse(
          {
            error:
              "foundation_id wajib diisi.",
          },
          400,
        );
      }

      if (
        !Number.isInteger(
          requestedAmount,
        ) ||
        requestedAmount < 1000
      ) {
        return jsonResponse(
          {
            error:
              "Nominal minimal Rp1.000.",
          },
          400,
        );
      }

      amount =
        requestedAmount;

      // ------------------------------------------------------
      // CEK FOUNDATION
      // ------------------------------------------------------

      const {
        data: foundation,
        error:
          foundationError,
      } =
        await supabaseAdmin
          .from("foundations")
          .select(
            "id, name, verification_status",
          )
          .eq(
            "id",
            foundationId,
          )
          .eq(
            "verification_status",
            "verified",
          )
          .maybeSingle();

      if (
        foundationError
      ) {
        throw foundationError;
      }

      if (!foundation) {
        return jsonResponse(
          {
            error:
              "Yayasan tidak ditemukan atau belum terverifikasi.",
          },
          404,
        );
      }

      foundationData =
        foundation;

      itemId =
        `DONATION-${foundation.id}`;

      itemName =
        `Donasi untuk ${foundation.name}`;
    }

    // ========================================================
    // 6. BUAT ORDER ID
    // ========================================================

    const uuid =
      crypto
        .randomUUID()
        .replaceAll(
          "-",
          "",
        );

    const orderId =
      `LOOPIFY-${uuid.substring(
        0,
        24,
      )}`;

    // ========================================================
    // 7. SIMPAN DONASI
    // ========================================================

    if (
      paymentType ===
      "donation"
    ) {
      const {
        data: donation,
        error:
          donationError,
      } =
        await supabaseAdmin
          .from("donations")
          .insert({
            donor_id:
              user.id,

            foundation_id:
              foundationId,

            donation_type:
              "money",

            amount:
              amount,

            status:
              "pending",

            order_id:
              orderId,
          })
          .select(
            "id, order_id",
          )
          .single();

      if (
        donationError
      ) {
        throw donationError;
      }

      donationId =
        donation.id;
    }

    // ========================================================
    // 8. MIDTRANS BASIC AUTH
    // ========================================================

    const basicAuth =
      btoa(
        `${midtransServerKey}:`,
      );

    const midtransUrl =
      isProduction
        ? "https://app.midtrans.com/snap/v1/transactions"
        : "https://app.sandbox.midtrans.com/snap/v1/transactions";

    // ========================================================
    // 9. CUSTOMER NAME
    // ========================================================

    const customerName =
      user.user_metadata?.full_name ??
      user.user_metadata?.name ??
      "Loopify User";

    // ========================================================
    // 10. REQUEST MIDTRANS
    // ========================================================

    const midtransResponse =
      await fetch(
        midtransUrl,
        {
          method: "POST",

          headers: {
            Accept:
              "application/json",

            "Content-Type":
              "application/json",

            Authorization:
              `Basic ${basicAuth}`,
          },

          body:
            JSON.stringify({
              transaction_details: {
                order_id:
                  orderId,

                gross_amount:
                  amount,
              },

              customer_details: {
                email:
                  user.email ??
                  "",

                first_name:
                  customerName,
              },

              item_details: [
                {
                  id:
                    itemId,

                  price:
                    amount,

                  quantity: 1,

                  name:
                    itemName,
                },
              ],
            }),
        },
      );

    const midtransData =
      await midtransResponse.json();

    // ========================================================
    // 11. CEK RESPONSE MIDTRANS
    // ========================================================

    if (
      !midtransResponse.ok
    ) {
      console.error(
        "MIDTRANS ERROR:",
        midtransData,
      );

      // ------------------------------------------------------
      // Kalau donation, hapus record pending.
      // ------------------------------------------------------

      if (
        donationId
      ) {
        await supabaseAdmin
          .from("donations")
          .delete()
          .eq(
            "id",
            donationId,
          );
      }

      return jsonResponse(
        {
          error:
            "Gagal membuat pembayaran Midtrans.",

          detail:
            midtransData,
        },
        500,
      );
    }

    // ========================================================
    // 12. SIMPAN TOKEN DONASI
    // ========================================================

    if (
      paymentType ===
        "donation" &&
      donationId
    ) {
      const {
        error:
          updateDonationError,
      } =
        await supabaseAdmin
          .from("donations")
          .update({
            payment_token:
              midtransData.token,

            payment_url:
              midtransData.redirect_url,
          })
          .eq(
            "id",
            donationId,
          );

      if (
        updateDonationError
      ) {
        throw updateDonationError;
      }
    }

    // ========================================================
    // 13. RESPONSE KE FLUTTER
    // ========================================================

    return jsonResponse({
      success: true,

      payment_type:
        paymentType,

      order_id:
        orderId,

      token:
        midtransData.token,

      redirect_url:
        midtransData.redirect_url,

      amount:
        amount,

      donation_id:
        donationId,

      product_id:
        productData?.id ??
        null,

      product_name:
        productData?.name ??
        requestedProductName ??
        null,

      seller_id:
        productData?.seller_id ??
        null,

      foundation_id:
        foundationData?.id ??
        null,

      foundation_name:
        foundationData?.name ??
        null,
    });
  } catch (error) {
    console.error(
      "FUNCTION ERROR:",
      error,
    );

    return jsonResponse(
      {
        error:
          error instanceof Error
            ? error.message
            : "Unknown error",
      },
      500,
    );
  }
});
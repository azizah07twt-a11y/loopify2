const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers":
    "authorization, x-client-info, apikey, content-type",
};

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") {
    return new Response("ok", {
      headers: corsHeaders,
    });
  }

  try {
    const apiKey = Deno.env.get("RAJAONGKIR_API_KEY");

    if (!apiKey) {
      throw new Error("RAJAONGKIR_API_KEY belum diset.");
    }

    const body = await req.json();

    const origin = body.origin;
    const destination = body.destination;
    const weight = body.weight;
    const courier = body.courier;

    if (!origin || !destination || !weight || !courier) {
      throw new Error("Data pengiriman belum lengkap.");
    }

    const formData = new URLSearchParams();

    formData.append("origin", String(origin));
    formData.append("destination", String(destination));
    formData.append("weight", String(weight));
    formData.append("courier", String(courier));
    formData.append("price", "lowest");

    const response = await fetch(
      "https://rajaongkir.komerce.id/api/v1/calculate/domestic-cost",
      {
        method: "POST",
        headers: {
          "key": apiKey,
          "Content-Type": "application/x-www-form-urlencoded",
        },
        body: formData,
      },
    );

    const data = await response.json();

    return new Response(
      JSON.stringify(data),
      {
        status: response.status,
        headers: {
          ...corsHeaders,
          "Content-Type": "application/json",
        },
      },
    );
  } catch (error) {
    return new Response(
      JSON.stringify({
        error: error instanceof Error
          ? error.message
          : "Terjadi kesalahan.",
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
});
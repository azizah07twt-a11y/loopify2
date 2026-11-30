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
    const search = String(body.search ?? "").trim();

    if (!search) {
      throw new Error("Kata pencarian belum diisi.");
    }

    const url =
      `https://rajaongkir.komerce.id/api/v1/destination/domestic-destination` +
      `?search=${encodeURIComponent(search)}&limit=10&offset=0`;

    const response = await fetch(url, {
      method: "GET",
      headers: {
        "key": apiKey,
      },
    });

    const data = await response.json();

    return new Response(JSON.stringify(data), {
      status: response.status,
      headers: {
        ...corsHeaders,
        "Content-Type": "application/json",
      },
    });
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
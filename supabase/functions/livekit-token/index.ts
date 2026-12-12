import "jsr:@supabase/functions-js/edge-runtime.d.ts";

// Retired. Live tokens come only from the worker route /api/livekit/token,
// which applies the room rules (short tokens, guest identity, keeping
// removed people out, mutes). The apps no longer call this function; it
// answers 410 so old clients get a clear message instead of a token.

const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers":
    "authorization, x-client-info, apikey, content-type",
};

Deno.serve((req: Request) => {
  if (req.method === "OPTIONS") {
    return new Response("ok", { headers: corsHeaders });
  }
  return new Response(
    JSON.stringify({
      error: "Bitte aktualisiere die App, um dem Live beizutreten.",
    }),
    {
      status: 410,
      headers: { ...corsHeaders, "Content-Type": "application/json" },
    },
  );
});

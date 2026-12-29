import { createClient } from "https://esm.sh/@supabase/supabase-js@2.90.1";

const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
  "Access-Control-Allow-Methods": "POST, OPTIONS",
};

const genericFailure = () =>
  new Response(JSON.stringify({ error: "Usuario o contraseña incorrectos." }), {
    status: 401,
    headers: { ...corsHeaders, "Content-Type": "application/json" },
  });

Deno.serve(async (req: Request) => {
  if (req.method === "OPTIONS") {
    return new Response("ok", { headers: corsHeaders });
  }
  if (req.method !== "POST") {
    return new Response("Method not allowed", { status: 405, headers: corsHeaders });
  }

  try {
    const supabaseUrl = Deno.env.get("SUPABASE_URL");
    const secretKeys = JSON.parse(Deno.env.get("SUPABASE_SECRET_KEYS") || "{}");
    const publishableKeys = JSON.parse(Deno.env.get("SUPABASE_PUBLISHABLE_KEYS") || "{}");
    const secretKey = secretKeys.default;
    const publishableKey = publishableKeys.default;

    // This function is intentionally callable before a user has logged in.
    // Authenticate the application itself with its publishable key.
    if (!publishableKey || req.headers.get("apikey") !== publishableKey) {
      return new Response("Unauthorized", { status: 401, headers: corsHeaders });
    }
    if (!supabaseUrl || !secretKey) {
      return new Response("Server configuration error", { status: 500, headers: corsHeaders });
    }

    const body = await req.json();
    const username = String(body.username || "").trim().toLowerCase();
    const password = String(body.password || "");

    if (!/^[a-z0-9_.-]{3,24}$/.test(username) || password.length < 1 || password.length > 256) {
      return genericFailure();
    }

    const admin = createClient(supabaseUrl, secretKey, {
      auth: { autoRefreshToken: false, persistSession: false },
    });
    const authClient = createClient(supabaseUrl, publishableKey, {
      auth: { autoRefreshToken: false, persistSession: false },
    });

    const { data: profile, error: profileError } = await admin
      .from("profiles")
      .select("id")
      .eq("username", username)
      .maybeSingle();

    if (profileError || !profile?.id) return genericFailure();

    const { data: userResult, error: userError } = await admin.auth.admin.getUserById(profile.id);
    const email = userResult?.user?.email;
    if (userError || !email) return genericFailure();

    const { data: authResult, error: authError } = await authClient.auth.signInWithPassword({
      email,
      password,
    });

    if (authError || !authResult.session) return genericFailure();

    return new Response(
      JSON.stringify({
        session: {
          access_token: authResult.session.access_token,
          refresh_token: authResult.session.refresh_token,
        },
        user: {
          id: authResult.user.id,
          email: authResult.user.email,
          user_metadata: authResult.user.user_metadata,
        },
      }),
      { status: 200, headers: { ...corsHeaders, "Content-Type": "application/json" } },
    );
  } catch (_error) {
    return genericFailure();
  }
});

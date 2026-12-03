import { createClient } from "npm:@supabase/supabase-js@2";
import { corsHeaders, handleOptions } from "../shared/cors.ts";

const json = (body: unknown, status = 200) =>
  new Response(JSON.stringify(body), {
    status,
    headers: {
      ...corsHeaders,
      "Content-Type": "application/json",
    },
  });

Deno.serve(async (req) => {
  const options = handleOptions(req);
  if (options) return options;

  try {
    if (req.method !== "POST" && req.method !== "DELETE") {
      return json({ success: false, message: "Method not allowed" }, 405);
    }

    const authHeader = req.headers.get("Authorization");
    if (!authHeader?.startsWith("Bearer ")) {
      return json(
        { success: false, message: "Missing Authorization header" },
        401,
      );
    }

    const supabaseUrl = Deno.env.get("SUPABASE_URL");
    const anonKey = Deno.env.get("SUPABASE_ANON_KEY");
    const serviceRoleKey = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY");
    if (!supabaseUrl || !anonKey || !serviceRoleKey) {
      return json(
        { success: false, message: "Server configuration error" },
        500,
      );
    }

    const supabase = createClient(supabaseUrl, anonKey, {
      global: { headers: { Authorization: authHeader } },
    });

    const {
      data: { user },
      error,
    } = await supabase.auth.getUser();
    if (error || !user) {
      return json({ success: false, message: "Unauthorized" }, 401);
    }

    const admin = createClient(supabaseUrl, serviceRoleKey);

    const { error: playersErr } = await admin
      .from("players")
      .delete()
      .eq("user_id", user.id);
    if (playersErr) {
      console.error("delete-account players delete failed:", playersErr);
      return json(
        { success: false, message: "Failed to clean up player sessions" },
        500,
      );
    }

    const { error: profilesErr } = await admin
      .from("profiles")
      .delete()
      .eq("id", user.id);
    if (profilesErr) {
      console.error("delete-account profiles delete failed:", profilesErr);
      return json(
        { success: false, message: "Failed to delete user profile" },
        500,
      );
    }

    const { error: deleteError } = await admin.auth.admin.deleteUser(user.id);
    if (deleteError != null) {
      console.error("delete-account auth delete failed:", deleteError);
      return json(
        { success: false, message: "Failed to delete account" },
        400,
      );
    }

    return json({ success: true }, 200);
  } catch (e) {
    console.error("delete-account unhandled error:", e);
    return json(
      { success: false, message: "Internal server error" },
      500,
    );
  }
});

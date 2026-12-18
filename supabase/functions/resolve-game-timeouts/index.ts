import { createClient } from "npm:@supabase/supabase-js@2";
import { timingSafeEqual } from "../shared/crypto.ts";

const jsonHeaders = {
  "content-type": "application/json; charset=utf-8",
  "cache-control": "no-store",
};

function json(body: unknown, status = 200) {
  return new Response(JSON.stringify(body), {
    status,
    headers: jsonHeaders,
  });
}

Deno.serve(async (request) => {
  const requestId = crypto.randomUUID();

  try {
    if (request.method !== "POST") {
      return json({ error: "method_not_allowed", request_id: requestId }, 405);
    }

    const schedulerSecret = Deno.env.get("TIMEOUT_WORKER_SECRET");
    const maintenanceSecret = Deno.env.get("GAME_MAINTENANCE_SECRET");
    const suppliedSchedulerSecret =
      request.headers.get("x-timeout-worker-secret") ?? "";
    const suppliedMaintenanceSecret =
      request.headers.get("x-game-maintenance-secret") ?? "";

    const isAuthorized =
      (Boolean(schedulerSecret) &&
        timingSafeEqual(suppliedSchedulerSecret, schedulerSecret!)) ||
      (Boolean(maintenanceSecret) &&
        timingSafeEqual(suppliedMaintenanceSecret, maintenanceSecret!));

    if (!isAuthorized) {
      return json({ error: "unauthorized", request_id: requestId }, 401);
    }

    const supabaseUrl = Deno.env.get("SUPABASE_URL");
    const serviceRoleKey = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY");
    if (!supabaseUrl || !serviceRoleKey) {
      return json(
        { error: "missing_service_credentials", request_id: requestId },
        500,
      );
    }

    const client = createClient(supabaseUrl, serviceRoleKey, {
      auth: { persistSession: false, autoRefreshToken: false },
      global: { headers: { "x-request-id": requestId } },
    });

    const presence = await client.rpc("mark_stale_game_presence", {
      p_stale_after_seconds: 45,
    });
    if (presence.error) {
      console.error(
        JSON.stringify({
          request_id: requestId,
          step: "presence",
          error: presence.error.message,
        }),
      );
    }

    const timeouts = await client.rpc("resolve_due_game_timeouts", {
      p_limit: 100,
    });
    if (timeouts.error) {
      console.error(
        JSON.stringify({
          request_id: requestId,
          step: "timeouts",
          error: timeouts.error.message,
        }),
      );
    }

    const cleanup = await client.rpc("cleanup_stale_game_rooms", {
      p_waiting_stale_minutes: 30,
      p_playing_abandoned_minutes: 30,
      p_finished_older_than_minutes: 120,
      p_limit: 100,
    });
    if (cleanup.error) {
      console.error(
        JSON.stringify({
          request_id: requestId,
          step: "cleanup",
          error: cleanup.error.message,
        }),
      );
    }

    const hasError = Boolean(
      presence.error || timeouts.error || cleanup.error,
    );

    return json(
      {
        request_id: requestId,
        stale_players_marked: presence.error ? null : presence.data,
        timeout_results: timeouts.error ? null : timeouts.data,
        rooms_cleaned: cleanup.error ? null : cleanup.data,
        partial_errors: {
          presence: presence.error ? "presence_failed" : null,
          timeouts: timeouts.error ? "timeouts_failed" : null,
          cleanup: cleanup.error ? "cleanup_failed" : null,
        },
      },
      hasError ? 207 : 200,
    );
  } catch (error) {
    console.error("resolve-game-timeouts unhandled error:", error);
    return json(
      { error: "timeout_worker_failed", request_id: requestId },
      500,
    );
  }
});

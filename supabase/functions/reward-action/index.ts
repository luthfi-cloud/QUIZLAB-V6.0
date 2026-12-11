// Production template only. Implement transactional checks in Postgres RPC before enabling.
// Configure SUPABASE_URL and SUPABASE_SERVICE_ROLE_KEY as Edge Function secrets (server-side only).
import { serve } from "https://deno.land/std@0.224.0/http/server.ts";
serve((_req) => new Response(JSON.stringify({
  error: "NOT_IMPLEMENTED",
  message: "Reward transactions are disabled until atomic server-side validation and idempotency checks are implemented."
}), { status: 501, headers: { "content-type": "application/json" } }));

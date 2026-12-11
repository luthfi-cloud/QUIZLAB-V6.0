// Production template only. Add provider integration, moderation, class-level grounding and rate limits.
// Store AI_PROVIDER_API_KEY only as an Edge Function secret; never expose it to browser code.
import { serve } from "https://deno.land/std@0.224.0/http/server.ts";
serve((_req) => new Response(JSON.stringify({
  error: "NOT_CONFIGURED",
  message: "AI Tutor is disabled until a secure provider, age-appropriate guardrails, and request limits are configured."
}), { status: 501, headers: { "content-type": "application/json" } }));

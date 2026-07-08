# Security — Life Manual

## Secret Handling
- `OPENAI_API_KEY`, `STRIPE_SECRET_KEY`, `STRIPE_WEBHOOK_SECRET`, `SUPABASE_SERVICE_ROLE_KEY` — server-side only, set as Vercel environment variables, never imported in any client component
- Only `NEXT_PUBLIC_SUPABASE_URL` and `NEXT_PUBLIC_SUPABASE_ANON_KEY` exposed to the browser
- Stripe Checkout session created server-side; the browser only receives a redirect URL

## Webhook Integrity
- Every inbound Stripe webhook verified with `stripe.webhooks.constructEvent(rawBody, sig, STRIPE_WEBHOOK_SECRET)` before any DB write
- If verification fails: 400 response, no action, audit log entry

## Permission Model (v1 → lock-down)
- v1: open RLS policies — demo works for anyone
- Lock-down sprint: replace with `auth.uid() = user_id` on all tables; unauthenticated users can only read seeded demo rows (identified by `user_id IS NULL`)
- Agent (AI call) runs under the server's service-role only inside trusted API routes; it cannot be invoked directly from the client

## Approved Tools Rule
- AI may only call `generate_report` — it cannot call Stripe, send email, or modify payments
- Payment actions are triggered only by verified Stripe webhook callbacks

## Audit Principle
Every meaningful state change (report generated, payment event, report unlocked) writes a row to `audit_logs` before the response is returned. Audit rows are append-only; no delete policy exists on `audit_logs`.

## If in Doubt
For any refund, data deletion, or RLS policy change: stop, do it manually via Stripe Dashboard or Supabase Studio, and record the action in audit_logs.

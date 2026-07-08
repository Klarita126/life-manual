# Architecture — Life Manual

## Stack
- **Frontend:** Next.js 14 (App Router) on Vercel
- **Database + Auth:** Supabase (Postgres + RLS)
- **Payments:** Stripe Checkout (server-side session) + Stripe Webhooks
- **AI:** OpenAI GPT-4o via server-side API route

## Now vs Later
| Now | Later |
|---|---|
| Assessment form → AI report → Stripe payment | User accounts, login, per-user dashboard |
| Open RLS (demo-first) | Owner-scoped RLS (lock-down sprint) |
| Single room per visit | Multi-room household management |

## Key User Action — Step by Step
1. Visitor fills assessment form (room type, size, direction, goals)
2. Browser POSTs to `/api/assess` — server saves `room` row, calls OpenAI, saves `report` row with `is_unlocked = false`
3. Report page loads: fetches report by ID, shows summary + first 2 tips
4. User clicks "Unlock Full Report" → `/api/checkout` creates a Stripe Checkout session, redirects
5. Stripe calls `/api/webhooks/stripe`; server verifies signature, sets `payment.status = succeeded`, `report.is_unlocked = true`
6. User returns to report page; full recommendations render

## Layer Plan
1. **Data first** — tables, constraints, RLS policies
2. **App logic** — form → API routes → DB reads/writes → Stripe
3. **Intelligence on top** — OpenAI call is isolated in one server function; if it fails, an error state shows and no broken row is saved

## Core Without AI
If the OpenAI call is disabled, the form still saves the room row and returns a graceful error — no data is lost, payment flow is unaffected.

# Test Plan — Life Manual

## 1. Demo Mode (no login)
| Step | Expected |
|---|---|
| Visit `/` | 3 demo room cards render; no login prompt |
| Click a demo report | Report page loads with summary + 2 tips |
| Hard-refresh report page | Same content; no flicker |

## 2. Assessment Form
| Step | Expected |
|---|---|
| Submit form with all fields | Loading spinner appears |
| AI responds | Redirected to new report page with teaser |
| Check Supabase: rooms table | New row with correct fields |
| Check Supabase: reports table | New row, `is_unlocked = false` |
| Submit with OpenAI disabled (env var removed) | Error message shown; room row exists; report row does NOT exist |
| Visit `/report/[id]` for non-existent ID | 404 / not-found state |

## 3. Stripe Payment Flow
| Step | Expected |
|---|---|
| Click "Unlock Full Report" | Redirected to Stripe Checkout |
| Complete with test card `4242 4242 4242 4242` | Redirected back to report page |
| Report page | All recommendations visible |
| Hard-refresh report page | Still fully unlocked |
| Check Supabase: payments | Row with `status = succeeded` |
| Check Supabase: reports | `is_unlocked = true` |
| Check Supabase: audit_logs | `payment.succeeded` and `report.unlocked` rows |
| Use test card `4000 0000 0000 9995` (decline) | Error shown on Stripe page; report stays locked; payment row `status = failed` |

## 4. Webhook Security
| Step | Expected |
|---|---|
| POST to `/api/webhooks/stripe` with invalid signature | 400 response; no DB write |
| Replay same valid webhook twice | Idempotent — second call does not create duplicate payment row |

## 5. Lock-Down (Sprint 3)
| Step | Expected |
|---|---|
| User A logs in, creates a report | Report visible in My Reports |
| User B logs in | Cannot see User A's report via direct URL |
| Anonymous visitor hits seed report URL | Seed report renders (user_id IS NULL policy) |

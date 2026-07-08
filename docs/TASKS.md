# Tasks — Life Manual

## Gantt Overview
```
Sprint 1 [DB + Core Engine]   ████████
Sprint 2 [Stripe Payment]             ████████
Sprint 3 [Lock It Down]                       ████████
Sprint 4 [Polish + Production]                        ████████
```

---

## Sprint 1 — DB + Core Assessment Engine
**Goal:** App renders with seed data, assessment form saves a room + AI report to DB. Demoable without login.

- [ ] Run migration SQL (rooms, reports, payments, audit_logs + seed rows)
- [ ] `GET /` — homepage renders 3 seeded demo room reports (loading / empty / error states)
- [ ] Assessment form page: room type dropdown, size input, direction dropdown, goals multi-select
- [ ] `POST /api/assess` — saves room row, calls OpenAI, saves report row (`is_unlocked: false`)
- [ ] Report page `GET /report/[id]` — shows summary + first 2 tips (teaser), "Unlock" CTA
- [ ] Seeded demo reports render on `/report/[seed-id]` without any form submission
- [ ] Error state if OpenAI call fails (room row saved; report row not saved; user sees clear message)
- [ ] Loading spinner during AI generation

**Definition of Done:** Visiting `/` shows 3 demo reports. Filling the form and submitting creates a new room + report row visible in Supabase; the report page shows the teaser. No login required.

---

## Sprint 2 — Stripe Payment Gate ✦ v1 functional milestone
**Goal:** User can pay and unlock a full report. Real money can be taken.

- [ ] `POST /api/checkout` — creates Stripe Checkout session server-side, returns redirect URL
- [ ] Report page "Unlock Full Report" button triggers checkout redirect
- [ ] `POST /api/webhooks/stripe` — verifies signature; on `checkout.session.completed`: inserts payment row, sets `report.is_unlocked = true`, logs `payment.succeeded`
- [ ] Report page shows full recommendations when `is_unlocked = true` (hard-refresh proof)
- [ ] Partial (locked) state: summary + 2 tips + blur/gate on remaining tips
- [ ] Error state: payment failed or webhook error shows user-friendly message
- [ ] Smoke test with Stripe test card `4242 4242 4242 4242`

**Definition of Done:** Test payment completes → `payments.status = succeeded` + `reports.is_unlocked = true` in DB → full report visible on hard refresh. No secrets in browser network tab.

---

## Sprint 3 — Lock It Down
**Goal:** Add auth; every user's data is private.

- [ ] Enable Supabase Auth; add sign-up and login pages
- [ ] Attach `user_id = auth.uid()` on room + report + payment creation
- [ ] Replace v1 open RLS policies with owner-scoped policies on all tables
- [ ] Seeded demo rows (`user_id IS NULL`) remain publicly readable via explicit policy
- [ ] "My Reports" dashboard lists authenticated user's reports
- [ ] Redirect unauthenticated users who try to access owned reports

**Definition of Done:** User A cannot read User B's report rows (confirm in Supabase RLS simulator). Seeded demo rows still visible to everyone.

---

## Sprint 4 — Polish + Production Readiness
**Goal:** Shippable, mobile-friendly, monitored.

- [ ] Mobile-responsive layout (form, report page, homepage)
- [ ] Review all copy: form labels, tip headings, CTA text, error messages
- [ ] 404 page and global error boundary
- [ ] Confirm audit_logs rows exist for `report.generated` and `payment.succeeded` events
- [ ] Deploy to Vercel; set all env vars; run smoke test on production URL
- [ ] Execute full TEST_PLAN.md manually; all cases pass

**Definition of Done:** Production URL passes every step in TEST_PLAN.md. Stripe live-mode test completed with $0.50 real payment (or builder's discretion).

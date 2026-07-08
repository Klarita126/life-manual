# PRD — Life Manual

## Problem
People want personalised Feng Shui guidance for their rooms but have no affordable, instant way to get it. Generic advice online isn't room-specific; hiring a consultant is expensive.

## Target User
Anyone — homeowner, renter, remote worker — who wants to improve the energy of a specific room and is willing to pay a small fee for a concrete, actionable plan.

## Core Objects
| Object | Purpose |
|---|---|
| Room | The physical space being assessed (type, size, direction, goals) |
| Report | AI-generated Feng Shui recommendations for a room |
| Payment | Stripe checkout record; unlocks the full report |
| Audit Log | Immutable record of significant events |

## MVP Must-Haves
- [ ] Assessment form: room type, square footage, compass-facing direction, personal goals
- [ ] AI generates a Feng Shui report saved to the database
- [ ] Report page shows a 2-tip teaser for free; full report gated behind payment
- [ ] Stripe Checkout flow charges the user and unlocks the full report
- [ ] Demo mode: seed reports visible to anyone — no login required
- [ ] Loading, empty, and error states on every interactive surface

## Non-Goals (v1)
- User accounts and login
- Multiple rooms per user session
- PDF export or email delivery
- Subscription / recurring billing
- Bagua floor-plan visualiser

## Definition of Done
**End-to-end pass:** A visitor opens the app, fills in the assessment form for their bedroom, sees a 2-tip teaser, clicks "Unlock Full Report", completes a real Stripe test payment, and immediately views all 4+ personalised recommendations — with the unlocked state persisted in the database and verified on a hard refresh.

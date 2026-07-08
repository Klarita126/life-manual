# Agentic Layer — Life Manual

## Risk Classification

### Low — Auto-execute (no approval needed)
| Action | Trigger | Tool |
|---|---|---|
| Generate Feng Shui recommendations | Form submitted | `generate_report(room_data)` |
| Derive bagua zone + element | Direction selected | Pure lookup function |
| Write audit log entry | Any significant event | `log_action(entity, action, meta)` |

### Medium — Light approval
| Action | Trigger | Tool |
|---|---|---|
| Re-generate report (replace existing) | User requests refresh | `generate_report` — show diff, confirm before save |

### High — Always requires approval
| Action | Trigger | Tool |
|---|---|---|
| Initiate Stripe Checkout | User clicks Unlock | `create_checkout_session(report_id, price)` — user must actively click Pay |

### Critical — Human only
| Action | Who |
|---|---|
| Issue Stripe refund | Builder manually in Stripe Dashboard |
| Delete a report or payment row | Builder manually in Supabase Studio |
| Alter RLS policies | Builder manually, committed to repo |

## Named Tools (v1)
- `generate_report(room_data)` — calls OpenAI, returns structured JSON
- `create_checkout_session(report_id, amount_cents)` — server-side Stripe call only
- `mark_report_unlocked(report_id)` — triggered by verified Stripe webhook
- `log_action(user_id, action, entity_type, entity_id, meta)` — inserts to audit_logs

## Audit Log Events
`report.generated`, `checkout.created`, `payment.succeeded`, `payment.failed`, `report.unlocked`

## v1 vs Later
- v1: all actions triggered by explicit user clicks or verified webhooks
- Later: scheduled re-assessment reminder email (medium risk, needs approval flow)

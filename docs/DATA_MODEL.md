# Data Model — Life Manual

## rooms
| Field | Type | Notes |
|---|---|---|
| id | uuid PK | gen_random_uuid() |
| user_id | uuid nullable | owner-scoping at lock-down |
| room_type | text | e.g. "Bedroom", "Living Room" |
| size_sqft | numeric | optional |
| facing_direction | text | N/NE/E/SE/S/SW/W/NW |
| goals | text[] | e.g. ["better sleep"] |
| created_at | timestamptz | default now() |

## reports
| Field | Type | Notes |
|---|---|---|
| id | uuid PK | |
| user_id | uuid nullable | |
| room_id | uuid FK → rooms.id | cascade delete |
| is_unlocked | boolean | false until payment succeeds |
| summary | text | short intro paragraph |
| recommendations | jsonb | **AI field** |
| recommendations_source | text | e.g. "openai/gpt-4o" |
| recommendations_confidence | numeric | 0–1 |
| recommendations_review_status | text | default 'unreviewed' |
| bagua_zone | text | e.g. "Career & Life Path" |
| element_balance | jsonb | {fire:%, wood:%, …} |
| created_at | timestamptz | |

## payments
| Field | Type | Notes |
|---|---|---|
| id | uuid PK | |
| user_id | uuid nullable | |
| report_id | uuid FK → reports.id | |
| stripe_session_id | text | |
| stripe_payment_intent | text | |
| amount_cents | integer | |
| currency | text | default 'usd' |
| status | text | pending → succeeded / failed |
| created_at | timestamptz | |

## audit_logs
| Field | Type | Notes |
|---|---|---|
| id | uuid PK | |
| user_id | uuid nullable | |
| action | text | e.g. 'report.generated', 'payment.succeeded' |
| entity_type | text | 'report' / 'payment' |
| entity_id | uuid | |
| meta | jsonb | extra context |
| created_at | timestamptz | |

## RLS (v1 — demo-first)
All tables: open `SELECT` and `ALL` policies so the app renders without login. Replaced with `auth.uid() = user_id` policies in the lock-down sprint.

# Intelligence Layer — Life Manual

## Messy Input (what the user gives us)
- Free-text goals ("I want better sleep", "make money")
- Room type as a dropdown selection
- Compass direction (dropdown)
- Square footage (number, optional)

## Auto-Structured Prompt Schema
Before calling the AI the server normalises input into:
```json
{
  "room_type": "Bedroom",
  "size_sqft": 210,
  "facing_direction": "East",
  "bagua_zone": "Family & Health",
  "goals": ["better sleep", "reduce stress"],
  "element_for_zone": "Wood"
}
```
The `bagua_zone` and `element_for_zone` are derived deterministically from `facing_direction` using a lookup table — **no AI needed for that step**.

## AI Output Schema (stored in `reports.recommendations`)
```json
[
  {"tip": "Place a wooden bookshelf on the east wall."},
  {"tip": "Use soft green bedding to support Wood element."},
  {"tip": "Remove mirrors facing the bed."}
]
```
Also: `summary` (text) and `element_balance` (% breakdown).

## Stored AI Fields
`recommendations`, `recommendations_source`, `recommendations_confidence`, `recommendations_review_status`

## Scoring — v1 Rule-Based
- Confidence set to model's `logprobs` average or a fixed heuristic (0.85 default)
- `review_status` starts as `'unreviewed'`; builder can flip to `'approved'` in Supabase Studio

## v1 vs Later
| v1 | Later |
|---|---|
| Single AI call per assessment | Retry + fallback prompt on low confidence |
| Fixed confidence heuristic | Real logprobs or self-critique scoring |
| Manual review via Studio | Admin review UI with approve/reject buttons |

create table if not exists rooms (
  id uuid primary key default gen_random_uuid(),
  user_id uuid,
  room_type text not null,
  size_sqft numeric,
  facing_direction text,
  goals text[],
  created_at timestamptz not null default now()
);

alter table rooms enable row level security;
drop policy if exists "rooms_v1_read" on rooms;
create policy "rooms_v1_read" on rooms for select using (true);
drop policy if exists "rooms_v1_write" on rooms;
create policy "rooms_v1_write" on rooms for all using (true) with check (true);

create table if not exists reports (
  id uuid primary key default gen_random_uuid(),
  user_id uuid,
  room_id uuid references rooms(id) on delete cascade,
  is_unlocked boolean not null default false,
  summary text,
  recommendations jsonb,
  recommendations_source text,
  recommendations_confidence numeric,
  recommendations_review_status text default 'unreviewed',
  bagua_zone text,
  element_balance jsonb,
  created_at timestamptz not null default now()
);

alter table reports enable row level security;
drop policy if exists "reports_v1_read" on reports;
create policy "reports_v1_read" on reports for select using (true);
drop policy if exists "reports_v1_write" on reports;
create policy "reports_v1_write" on reports for all using (true) with check (true);

create table if not exists payments (
  id uuid primary key default gen_random_uuid(),
  user_id uuid,
  report_id uuid references reports(id) on delete cascade,
  stripe_session_id text,
  stripe_payment_intent text,
  amount_cents integer,
  currency text default 'usd',
  status text default 'pending',
  created_at timestamptz not null default now()
);

alter table payments enable row level security;
drop policy if exists "payments_v1_read" on payments;
create policy "payments_v1_read" on payments for select using (true);
drop policy if exists "payments_v1_write" on payments;
create policy "payments_v1_write" on payments for all using (true) with check (true);

create table if not exists audit_logs (
  id uuid primary key default gen_random_uuid(),
  user_id uuid,
  action text not null,
  entity_type text,
  entity_id uuid,
  meta jsonb,
  created_at timestamptz not null default now()
);

alter table audit_logs enable row level security;
drop policy if exists "audit_logs_v1_read" on audit_logs;
create policy "audit_logs_v1_read" on audit_logs for select using (true);
drop policy if exists "audit_logs_v1_write" on audit_logs;
create policy "audit_logs_v1_write" on audit_logs for all using (true) with check (true);

insert into rooms (id, room_type, size_sqft, facing_direction, goals) values
  ('a1000000-0000-0000-0000-000000000001', 'Living Room', 320, 'South', array['improve relationships','boost energy']),
  ('a1000000-0000-0000-0000-000000000002', 'Home Office', 140, 'North', array['increase focus','attract wealth']),
  ('a1000000-0000-0000-0000-000000000003', 'Bedroom', 210, 'East', array['better sleep','reduce stress']);

insert into reports (id, room_id, is_unlocked, summary, recommendations, recommendations_source, recommendations_confidence, recommendations_review_status, bagua_zone, element_balance) values
  ('b2000000-0000-0000-0000-000000000001', 'a1000000-0000-0000-0000-000000000001', true,
   'Your south-facing living room sits in the Fame & Reputation zone. Fire energy dominates — balance it with Wood.',
   '[{"tip":"Place a wooden bookshelf on the east wall to feed the Fire zone with Wood energy."},{"tip":"Add a red or orange accent cushion near the sofa to amplify Fame chi."},{"tip":"Remove clutter from the south corner — stagnant energy blocks recognition."},{"tip":"Hang a round mirror on the north wall to invite career opportunities."}]',
   'openai/gpt-4o', 0.87, 'unreviewed', 'Fame & Reputation', '{"fire":40,"wood":25,"earth":20,"metal":10,"water":5}'),
  ('b2000000-0000-0000-0000-000000000002', 'a1000000-0000-0000-0000-000000000002', false,
   'Your north-facing home office sits in the Career & Life Path zone. Water energy is your ally here.',
   '[{"tip":"Place a small water feature or blue artwork on the north wall to activate career luck."},{"tip":"Keep your desk facing the door — the command position strengthens focus and authority."},{"tip":"Add a healthy green plant in the east sector to support growth energy."},{"tip":"Remove broken equipment immediately — dysfunction objects drain chi."}]',
   'openai/gpt-4o', 0.82, 'unreviewed', 'Career & Life Path', '{"water":35,"wood":30,"metal":20,"earth":10,"fire":5}'),
  ('b2000000-0000-0000-0000-000000000003', 'a1000000-0000-0000-0000-000000000003', true,
   'Your east-facing bedroom aligns with the Family & Health zone. Wood energy nurtures rest and renewal.',
   '[{"tip":"Use soft green or blue tones in bedding to support Wood element and calm the nervous system."},{"tip":"Position the bed headboard against a solid wall — never floating in the room."},{"tip":"Remove electronics and mirrors facing the bed to protect restorative sleep chi."},{"tip":"Place a pair of rose quartz stones on the nightstand to invite harmonious relationship energy."}]',
   'openai/gpt-4o', 0.91, 'unreviewed', 'Family & Health', '{"wood":45,"water":20,"earth":20,"fire":10,"metal":5}');
# Needora backend

FastAPI + SQLAlchemy + Alembic. One API for the customer app, the pro app, the admin portal and the website.
It follows the Development and Deployment Guide (sections 6, 8, 9 and 10).

## Run it locally

```
run_dev.bat
```

That creates the venv, runs the migrations, seeds the data and starts the API on http://localhost:8000.
API docs: http://localhost:8000/docs

Manual steps if you prefer:

```
python -m venv .venv
.venv\Scripts\pip install -r requirements.txt
copy .env.example .env
.venv\Scripts\alembic upgrade head
.venv\Scripts\python -m scripts.seed --demo
.venv\Scripts\uvicorn app.main:app --reload --host 0.0.0.0 --port 8000
```

Tests: `.venv\Scripts\python -m pytest -q`. Full journeys of the app on a real server: `apps/mobile/test/e2e/README.md`. Last QA report: `docs/qa`.

### Demo accounts (development only, OTP code is 1234)

| Who | Phone |
|---|---|
| Admin (super admin) | 0300 0000001 |
| Customer Ajmal Khan | 0300 1234567 |
| Pro Bilal Ahmed (plumbing, geyser, pumps) | 0301 1111111 |
| Pro Sana Raza (cleaning, sofa) | 0302 2222222 |
| Pro Usman Tariq (electrical, solar, generator) | 0303 3333333 |
| Pro Hamza Ali (AC, appliances) | 0304 4444444 |
| Pro Ali Raza (plumbing, electrical) | 0305 5555555 |

Any other number signs up as a new user.

## Folder layout

```
app/
  api/v1/        routes (auth, me, public, files, jobs, pro, support, admin, ai, ws)
  core/          settings, auth tokens, roles, errors, status values, realtime hub
  db/models/     tables (users, catalogue, pros, jobs, money, support, admin)
  schemas/       request bodies and the JSON views sent back
  services/      business rules (job flow, matching, visit/quote/work, notifications)
  integrations/  file storage (local / Supabase) and Firebase push
  ai/            category model, safety words, questions, knowledge search
migrations/      Alembic
scripts/seed.py  16 categories, Sahiwal areas, FAQs, policies, admin, demo data
tests/           end to end API tests
```

## Connecting the apps

- Admin portal and website (`apps/web`): `NEXT_PUBLIC_API_BASE_URL=http://localhost:8000` is already in `.env.development`.
  Run `npm run dev`, open http://localhost:3000/admin/login and sign in with the admin phone (code 1234).
  On Vercel set `NEXT_PUBLIC_API_BASE_URL` to the Railway URL.
- Mobile app (`apps/mobile`): the API address is a build setting.
  - Phone on USB: `adb reverse tcp:8000 tcp:8000`, then `flutter run` (default is http://localhost:8000).
  - Emulator: `flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8000`
  - Release APK for the live server: `flutter build apk --dart-define=API_BASE_URL=https://<railway-url>`

## Job flow

`PENDING_MATCH -> (pro accepts) QUOTE_ACCEPTED -> BOOKED -> (arrive, quote approved, start) IN_PROGRESS -> COMPLETION_REQUESTED -> COMPLETED -> (cash confirmed) CLOSED`

Side paths: `CANCELLED`, `EXPIRED`, `DISPUTED`. Every change is checked against `JOB_FLOW` in `core/enums.py`,
saved in `job_events` and pushed live to both sides.

1. Customer creates the job (`POST /jobs`) after confirming the category. Visit fee is shown up front.
2. Customer picks a professional from `GET /jobs/{id}/matches` and sends `POST /jobs/{id}/request-pro`
   (admin can also dispatch, and `auto_broadcast_leads` can send it to the top 5 automatically).
3. Pro sees it in `GET /pro/leads`, accepts with `POST /pro/leads/{id}/accept`. That books the visit.
4. Pro: `depart`, `arrive` (optional 4 digit code from the customer's app), then sends a quote.
5. Customer approves the quote (`POST /quotes/{id}/accept`). Work cannot start before that.
6. Pro: `start`, then `request-completion`. Customer confirms (`/completion/confirm`) or sends it back.
7. A cash payment is created. When the pro confirms the cash, the job closes. Customer can review.

## Live updates

Open one WebSocket per app: `ws://<host>/api/v1/ws?token=<access_token>`.
Events look like `{"type": "job.updated", "job_id": "...", "status": "BOOKED", "event": "pro_accepted"}`.
When an event arrives, refetch the screen that shows that record. Types used:
`job.updated, notification.new, chat.message, chat.read, payment.updated, pro.location, lead.closed,
verification.updated, dispute.updated, ticket.updated, account.updated, catalogue.updated`.
Staff sockets also get `verification.new, dispute.new, ticket.new, payout.new, website_lead.new, settings.updated`.
Send `ping` to keep it alive.

## Errors

Always `{"error": {"code": "QUOTE_PENDING", "message": "...", "request_id": "..."}}` with 400/401/403/404/409/422/429/5xx.
Show `message` to the user, use `code` in the app logic.

## Status of modules

Done: auth (phone OTP), profiles, addresses, catalogue, pro application and verification, matching, leads,
booking, visit, quotes with versions, work progress, chat, cash payments, reviews, disputes and refunds,
support tickets, notifications (in-app + live + push ready), admin portal API, settings, audit log,
website forms, file uploads, live updates.

AI (`app/ai`): a text model picks the service category from the customer's words (English, Urdu, Roman Urdu),
danger words are checked first, unclear cases go to the admin review queue. `python -m app.ai.train` trains it
again and writes `model/metrics.json`. The complaints in `dataset/` were written by the team, so the scores say
nothing yet about real customers. With `GEMINI_API_KEY` set the follow-up questions come from Gemini, without it
they come from `questions.py`.

Online payment: `PAYMENT_PROVIDER=test` opens a practice page (no real money, refused when `APP_ENV=production`).
`safepay` is written from their documentation but was never run against a real merchant account. A job counts as
paid only after a signed event or a status check from our server.

Pending: Redis based rate limits for more than one server, real payouts to bank or wallet, push and SMS keys.

## Going live

See `SETUP_NEEDED.md` for the accounts and keys that have to be created.

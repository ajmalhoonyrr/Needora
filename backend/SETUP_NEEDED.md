# Things only the team can set up

The backend runs locally without any of these. They are needed for a real deployment.

## 1. Supabase (database, auth, file storage)
1. Create a project at supabase.com (region close to Pakistan, e.g. Mumbai or Singapore).
2. Settings > Database > connection string (Session pooler) goes into `DATABASE_URL`
   as `postgresql+psycopg://...`. Then run `alembic upgrade head` and `python -m scripts.seed`.
3. Settings > API: copy the URL, anon key, service role key and JWT secret into the `.env`.
   The service role key stays on the server only.
4. Storage: create private buckets `job-media`, `professional-docs`, `support-evidence`, `portfolio`
   and `profile-avatars`. Set `STORAGE_MODE=supabase`.
5. Phone sign-in: Authentication > Providers > Phone needs an SMS provider (Twilio, MessageBird or Vonage).
   This costs money per SMS. Until then keep `AUTH_MODE=dev`.

## 2. Railway (hosting the API)
New project from the GitHub repo, root folder `backend`, it uses the `Dockerfile`.
Add the `.env` values as variables, set `APP_ENV=production`, a long `APP_SECRET`,
`PUBLIC_BASE_URL` to the Railway URL and `CORS_ORIGINS` to the Vercel website URL.

## 3. Firebase (push notifications)
Create a Firebase project, add the Android app `com.needora.needora_mobile`, download
`google-services.json` for the app, and a service account JSON for the server.
Set `FCM_PROJECT_ID` and `FCM_SERVICE_ACCOUNT_FILE`.

## 4. Real contact numbers
From the admin portal settings: `support_phone`, `support_email`, emergency numbers.

## 5. AI and payments
- `GEMINI_API_KEY` is optional, it only makes the follow-up questions smarter.
- Safepay sandbox merchant account, then `PAYMENT_PROVIDER=safepay` with the keys from `.env.example`.
  Test it fully in the sandbox first, this adapter has not met a real account yet.
- Legal review of the terms, privacy and safety text (seeded text is a draft).

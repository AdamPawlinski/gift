# Losowanie prezentów

Christmas gift lottery (Secret Santa). Users register, create or join one named draw, the draw master starts the lottery, and everyone sees who they should buy a gift for. The result can be emailed to the user.

Stack: Nuxt 3 and FastAPI in one Vercel project (Vercel Services), Supabase (Auth and Postgres), Brevo (email).

## 1. Supabase

1. Create a project.
2. Authentication → Sign In / Providers → Email: turn off "Enable email provider" sign-ups and "Secure email change" (users are created by the backend).
3. Run `supabase/migrations/0001_init.sql`, then `0002_account_deletion.sql` and `0003_wishlists.sql`, in order in the SQL editor.
4. Collect: project URL, publishable (anon) key, service role key, and the connection strings (Connect → Session pooler for local use, Transaction pooler for Vercel).
5. Authentication → URL Configuration: add the frontend recovery URL to Redirect URLs, for example `http://localhost:3000/reset-password` locally and `https://<your-domain>/reset-password` in production. Add preview URLs if they are used. Keep the previous `/ustaw-haslo` URL allowed until previously issued recovery links expire.
6. Configure Supabase Auth email delivery (custom SMTP for production) and its password-reset email template. Supabase's default email service has restricted recipients and rate limits. Password recovery emails are sent by Supabase Auth, not the backend's Brevo integration.

## 2. Brevo

Create an account, verify a sender address, and create an API key.

## 3. Run locally

Backend:

```bash
cd backend
cp .env.example .env    # fill it in
uv sync
uv run uvicorn app.main:app --reload --port 8000
uv run pytest
```

Frontend:

```bash
cd frontend
cp .env.example .env    # fill it in
yarn install
yarn dev                # http://localhost:3000
yarn test               # frontend tests
```

On the login page, users can request a password-reset email. After opening the link and setting a new password, they are signed out of the current session and can sign in with the new password. Expired or used links require a new request.
The former Polish registration and password-recovery URLs redirect to their English equivalents.

## 4. Deploy

1. Vercel: import the repo with root directory = repository root. `vercel.json` defines two services: `/api/*` goes to the FastAPI backend, everything else to the static Nuxt frontend.
2. Set env vars in the project:
   - `NUXT_PUBLIC_SUPABASE_URL`, `NUXT_PUBLIC_SUPABASE_ANON_KEY`, `NUXT_PUBLIC_API_BASE=/api`
   - the backend vars from `backend/.env.example`, with `DATABASE_URL` set to the Transaction pooler string (port 6543) and `APP_URL` set to the public frontend URL
3. Deploy, then check `https://<your-domain>/api/health`.

Free-tier limits: Vercel Hobby is for non-commercial use and functions have cold starts; a Supabase project pauses after 7 days without activity.

## Checking a lottery

Every lottery has an id. In Supabase, `lotteries` holds the status (`finished` or `cancelled`) and `lottery_logs` records each action with its `lottery_id`.

## Wishlists

Users can manage a personal wishlist of gifts with optional descriptions and links. The person who drew them can view it during an active lottery. Changes trigger a best-effort email notification; a delivery failure does not undo the saved changes.

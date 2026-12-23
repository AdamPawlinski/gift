# CLAUDE.md

Christmas gift lottery (Secret Santa). Users sign up and log in, one "lottery master" runs the draw, and each user sees who they should buy a gift for and can email themselves the result. UI text is Polish. Plan and decisions: [docs/refactor-plan.md](docs/refactor-plan.md).

## Structure

- `frontend/`: Nuxt 3 SPA (`ssr: false`) with `@nuxt/ui` and `@supabase/supabase-js`. Managed with **yarn**.
  - `pages/index.vue` login, `pages/register.vue` sign-up, `pages/panel.vue` personal page. `pages/forgot-password.vue` requests a recovery email; `pages/reset-password.vue` sets a new password.
  - `middleware/auth.global.ts`: logged out goes to `/`; logged in on `/` or `/register` goes to `/panel`. Both password-recovery pages are public even when a session exists. Legacy Polish URLs redirect to their English equivalents.
  - `plugins/supabase.client.ts` holds the client and session and tracks the `PASSWORD_RECOVERY` event across refreshes in the current tab, bound to the Supabase session ID; `composables/useAuth.ts` handles login and logout; `composables/useApi.ts` calls the backend with a Bearer token. The auth client uses the implicit flow for recovery links.
- `backend/`: FastAPI, managed with **uv**. Its modules:
  - `app/main.py` (the `/api` prefix, CORS, lifespan pool), `config.py`, `db.py` (psycopg async pool).
  - `auth.py` verifies the Supabase JWT (JWKS, ES256) and provides `require_master`.
  - `supabase_admin.py` creates users through the admin API.
  - `draw.py` is the pairing algorithm. `email.py` sends mail through the Brevo HTTP API.
  - `routers/auth.py`, `me.py`, `lottery.py`, `wishlist.py`.
- `supabase/migrations/`: schema (`0001_init.sql`, `0002_account_deletion.sql`, `0003_wishlists.sql`); run them in order in the Supabase SQL editor.
- `vercel.json`: one Vercel project with two Services, `frontend` (static SPA) and `backend` (FastAPI). `/api/*` goes to the backend, everything else to the frontend.

## Commands

```bash
# backend (run from backend/)
uv sync
uv run uvicorn app.main:app --reload --port 8000
uv run pytest
uv run ruff check .

# frontend (run from frontend/; never from the repo root)
yarn install
yarn dev            # http://localhost:3000
yarn generate       # static build -> .output/public
npx nuxi typecheck
yarn test           # frontend tests
```

## Environment

- `backend/.env` (see `.env.example`): `SUPABASE_URL` (project URL only, no path), `SUPABASE_SERVICE_ROLE_KEY`, `DATABASE_URL` (Session pooler locally, Transaction pooler on Vercel), `BREVO_API_KEY`, `EMAIL_SENDER_ADDRESS` (verified in Brevo), `EMAIL_SENDER_NAME`, `APP_URL` (trusted public frontend URL for wishlist email links; defaults to `http://localhost:3000`), `CORS_ORIGINS` (comma-separated, no trailing slash), `MIN_PARTICIPANTS` (default 3), `EMAIL_COOLDOWN_MINUTES` (default 10).
- `frontend/.env` (see `.env.example`): `NUXT_PUBLIC_SUPABASE_URL`, `NUXT_PUBLIC_SUPABASE_ANON_KEY` (publishable key), `NUXT_PUBLIC_API_BASE` (for example `http://localhost:8000/api`).
- Never commit `.env` files or the service role key.

## Data model

- `draws` (named group, `name` 1-50 chars, `master_id`, `closed_at`), `profiles` (one per auth user: `username`, `draw_id`, `joined_at`; a user is in at most one draw), `lotteries` (one run of a draw, `draw_id`, `status`: `finished` or `cancelled`), `lottery_results` (giver, receiver), `lottery_logs` (every action with `lottery_id`).
- Partial unique indexes enforce one active lottery per draw (`lotteries_single_active`), unique open draw names ignoring case (`draws_name_open_ci`) and unique usernames ignoring case (`profiles_username_ci`). The master is the user with `draws.master_id = profiles.id` for an open draw; there is no `is_master` column.
- The creator of a draw is its master. When the master leaves (or deletes the account) the draw is closed for all members. When a member leaves, the active lottery of the draw is cancelled. Joining a draw that has results is not possible.
- RLS is on with no policies, so only the backend (service role) reads and writes the tables. Public sign-up is disabled in Supabase; users are created through `POST /api/auth/register`.
- Account deletion (`POST /me/delete`) is a tombstone: `profiles` keeps the id, but `username`/`email` become null, `is_master` false and `deleted_at` is set, and the auth user is deleted (the `profiles.id` foreign key to `auth.users` is dropped in `0002`). The user leaves the draw first (see above). Deleted profiles are excluded from login (`get_current_profile`), the participant list and the draw.
- Cancelling a lottery is a soft cancel (status `cancelled`), so old ids and logs stay queryable.
- Wishlists are optional and owned by one profile. Each contains at most 50 gifts; gift names are 1-50 characters, descriptions are optional and at most 500 characters, and each gift has at most 10 HTTP(S) links of at most 2,048 characters. Database constraints and a locking trigger enforce the limits.
- Wishlist tables have RLS enabled without client policies. The owner can manage their list. A participant can read only the wishlist belonging to the receiver in their own active lottery result. Deleting a list or gift cascades to its contents; account deletion explicitly removes the wishlist before scrubbing the profile tombstone.
- Each saved wishlist creation, update or deletion attempts a best-effort email to the active giver. The email contains only a change notice and the `APP_URL` link. No email is sent when there is no active lottery result, and failed delivery does not undo the saved change. There is no retry queue.

## API (prefix `/api`)

`GET /health`, `POST /auth/register` (409: `email_taken`, `username_taken`), `GET /me`, `GET /draws` (open draws without results), `POST /draws` (body `name`; 409 `already_in_draw`, `draw_name_taken`), `POST /draws/{id}/join` (404 `draw_not_found`; 409 `already_in_draw`, `lottery_active`), `POST /me/draw/leave` (404 `not_in_draw`), `POST /me/delete` (body `password`; 403 `wrong_password`, 502 `delete_failed`/`auth_failed`), `GET /lottery/current`, `GET /participants` (master), `POST /lottery` (master; 400 `not_enough_participants`, 409 `lottery_active`), `DELETE /lottery/current` (master), `POST /lottery/current/email` (404 `no_result`, 429 `rate_limited`, 502 `email_failed`).

Wishlist routes (all require authentication): `GET /wishlist/me`, `POST /wishlist/me`, `DELETE /wishlist/me`, `POST /wishlist/me/gifts`, `PATCH /wishlist/me/gifts/{gift_id}`, `DELETE /wishlist/me/gifts/{gift_id}`, and `GET /wishlist/recipient` (active lottery receiver only). Mutation responses return `notification: sent|not_applicable|failed`; request validation returns 422, missing lists/gifts/results return 404, and duplicate wishlist creation or the 50-gift limit return 409.

## Gotchas

- Everyone in a draw, including the master, takes part in its lottery. Nobody can join after the lottery ran.
- Test emails must use a real-looking domain such as `example.com`; `.test` is rejected by validation.
- Emails need Brevo configured, otherwise the email endpoint returns 502.
- Password recovery uses Supabase Auth email, not the backend email endpoint. A valid recovery event and matching session are required for the password form. After `updateUser`, the current session is signed out locally. Sign-out errors are shown; retry is possible while the session remains available. Supabase can remove the local session even when server-side revocation fails, so a later empty-session sign-out must not be reported as confirmed revocation.
- Backend tests use a scripted fake DB connection and dummy env vars (`tests/conftest.py`); they don't touch Supabase.
- The backend runs on Vercel Fluid compute: each instance has its own small pool (`min_size=0`, `max_size=3`, `prepare_threshold=None` for the Transaction pooler), and shutdown cleanup must finish within 500 ms (`pool.close(timeout=0.3)`).
- Free tiers: Vercel Hobby is non-commercial and functions have cold starts; a Supabase project pauses after 7 days without activity.
- Vercel Services is in beta.
- Multiple groups are not supported yet (planned as a later stage).

## Deployment

1. Vercel: import the repo with root directory = repository root (`vercel.json` defines the services).
2. Env vars (shared by both services): `NUXT_PUBLIC_SUPABASE_URL`, `NUXT_PUBLIC_SUPABASE_ANON_KEY`, `NUXT_PUBLIC_API_BASE=/api`, and the backend vars with `DATABASE_URL` set to the Transaction pooler (port 6543).
3. Frontend and API share one origin, so `CORS_ORIGINS` only matters locally.
4. Set backend `APP_URL` to the trusted public frontend URL. Wishlist-change emails link to this URL.
5. Add each frontend origin's `/reset-password` URL to Supabase Auth Redirect URLs, configure its recovery email template, and use custom SMTP for production. Keep the legacy `/ustaw-haslo` URL allowed while previously issued links remain valid. The default Supabase email service has recipient and rate limits.

# Wishlist implementation plan

## Current structure

- [The user panel](frontend/pages/panel.vue) displays the draw result and uses Polish text.
- [The lottery router](backend/app/routers/lottery.py) identifies the recipient of each participant's active lottery result.
- [The email module](backend/app/email.py) sends email through Brevo.
- [Migration 0002](supabase/migrations/0002_account_deletion.sql) was the latest existing migration. This feature adds [migration 0003](supabase/migrations/0003_wishlists.sql) without changing existing account, lottery or result records. Account deletion keeps a profile tombstone.

## Agreed behavior

- Each account has one optional wishlist. It is available before joining a draw and stays with the account across draws.
- The owner can create and delete the list and add, edit or delete gifts. Removing the last gift leaves an empty list.
- A gift has a required name of at most 50 characters, an optional description of at most 500 characters, and up to 10 optional HTTP(S) links of at most 2,048 characters each. A list has at most 50 gifts.
- Only the owner and the person who drew them in the **active** lottery can see the list. The giver sees the latest version when opening or refreshing it.
- After each saved creation or change, including deletion, attempt to email the current giver. Do not send an email for a list created before the draw when the draw later runs.
- Save the change even if email fails. Show the owner a Polish warning. Email contains only a change notice and a link to the application, not wishlist contents.

## Stage 1: Frontend

1. Create low-fidelity wireframes for the panel, owner's list, gift form and giver's read-only view. Include empty, loading, validation and error states. **Obtain approval before implementing the UI.**
2. Add Polish panel buttons: "Utwórz listę życzeń" or "Otwórz listę życzeń", and "Zobacz listę życzeń" beside the active lottery result.
3. Add forms and controls for creating and deleting the list, and adding, editing and deleting gifts. Validate limits and links; display clear save and email-failure messages.
4. Fetch the giver's view again whenever it opens. Distinguish an empty list from a list that has not been created.
5. Check mobile layout, keyboard access and existing panel flows.
6. Add unit tests for the frontend components, including the panel, owner's list, gift form and giver's read-only view. Test empty, loading, validation and error states.

## Stage 2: Backend

1. Add authenticated wishlist endpoints and schemas for the owner and a separate read-only endpoint for the current lottery recipient's list. Register the router in [the application](backend/app/main.py).
2. Enforce validation and limits server-side. Derive the recipient from the authenticated user's active lottery result; never trust a client-supplied recipient ID. Reject access after cancellation, leaving a draw or account deletion.
3. Commit each change before attempting email. Look up the current giver and recheck the active lottery before sending. Return an explicit notification status without revealing the giver's identity.
4. Add a configured, trusted application URL for the email link. Document that best-effort delivery has no automatic retries and can fail if Brevo is unavailable.
5. Delete wishlist data as part of the existing [account-deletion flow](backend/app/routers/me.py). Add focused API, authorization, validation and email-failure tests.

## Stage 3: Database and rollout

1. Add an additive migration under [supabase/migrations/](supabase/migrations/): account-owned wishlist, gift and link tables with foreign keys, relevant constraints and RLS enabled without public policies.
2. Enforce count limits safely under concurrent writes. Ensure account deletion removes wishlist content despite the retained profile tombstone.
3. Test the migration against a copy of existing data: existing accounts, draws, results and logs must remain unchanged.
4. Deploy the migration before the backend and frontend changes. Update [README.md](README.md) with migration, configuration and rollout steps. Verify existing login, draw, result email and account deletion flows, plus the new wishlist flows.

Database work is listed as the third stage as requested, but the migration and backend must be available before end-to-end frontend integration.

## Final step: Update project instructions

Update [CLAUDE.md](CLAUDE.md) with the implemented wishlist model, API, permissions, email behavior, configuration and migration.

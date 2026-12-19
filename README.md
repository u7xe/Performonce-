# Performonce Academy — S1 PC

- Module: Algèbre et Analyse
- Professeur: Oussama

## Student portal
Static student portal powered by Supabase.

### Repository files
- `index.html`: sign-in, pending access requests, approved Lives/Replays, private PDF library, admin requests and QR invitations.
- `schema.sql`: database tables, Row Level Security policies, private PDF bucket and signup trigger.
- `invites.sql`: QR invitation table and invitation-aware signup trigger.

### Supabase setup
1. Create a Supabase project.
2. In SQL Editor, run `schema.sql` once.
3. Run `invites.sql` once after `schema.sql`.
4. Sign up on the deployed site with the email that should become the admin.
5. In SQL Editor, run the final admin statement in `schema.sql`, replacing the example email with that exact email.
6. In Project Settings → API, copy the Project URL and publishable/anon key into the two constants near the top of `index.html`.

### Vercel setup
Import this GitHub repository as a static site. Entry point: `index.html`. No build command is required.

### Security notes
- Never place a Supabase service-role key in `index.html`; use only the publishable/anon key.
- Keep the `pdfs` Storage bucket private.
- Supabase RLS and Storage policies enforce access. Browser-side admin controls are only UI.
- If email confirmation is enabled, students must confirm their email before signing in.

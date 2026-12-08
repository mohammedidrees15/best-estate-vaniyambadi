# Best Estate Vaniyambadi
React + Vite + Supabase. No fake property listings. Public read-only, owner-only writes.

## Setup
1. Install Node.js 22 or newer. Open this folder in VS Code.
2. Create a project at https://supabase.com/dashboard. In SQL Editor run the entire `supabase.sql` once in a fresh project.
3. Authentication > Users > Add user > Create new user. Enter owner email and a strong password, auto-confirm the user if offered. Copy the user UUID. Disable public signups in Authentication settings (email signups / allow new users to sign up).
4. SQL Editor: run `insert into public.admin_users (user_id) values ('REPLACE_WITH_USER_UUID');` with the actual UUID. Repeat for another trusted owner if needed. Never give visitors admin access.
5. From project Connect or Settings > API Keys copy Project URL and publishable key (or legacy anon key). Copy `.env.example` to `.env` and replace both values. Never use a service role or secret key.
6. Run `npm install` then `npm run dev`. Open the URL printed by Vite (normally http://localhost:5173).
7. Open http://localhost:5173/#/admin and sign in. Add a property with title, size, address, landmark, photos and optional sketch. Publish. Edit to change details, remove/add photos, replace sketch or mark sold. Delete removes listing and attempts media cleanup. JPG/PNG/WebP only, max 5 MB each, up to 12 photos. Public images are intentionally public; do not upload private documents.

## Deployment
Push source to GitHub (not .env). In Cloudflare dashboard Workers & Pages, create a Pages project connected to your repository. Build command `npm run build`, output directory `dist`, add the two VITE_ environment variables in build settings. Deploy. Hash-based navigation works on static hosting without rewrite rules. Free tiers have limits; confirm current commercial terms and quotas. Set Supabase Auth Site URL to deployed URL. For production verify public browsing, login, add/edit/sold/delete and unauthorized writes. Use a second non-admin test user if desired, then remove it. Supabase free projects may pause after inactivity.

## Security
Database and storage policies enforce admin access; frontend checks are not the security boundary. Admin membership can only be granted via privileged SQL/dashboard. To revoke: `delete from public.admin_users where user_id = 'USER_UUID';`. Public users can read all listed properties and public media URLs. No customer accounts required. Back up data and images periodically. No live Supabase credentials are included.

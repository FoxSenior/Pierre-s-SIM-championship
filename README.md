# Pierre's SIM Championship

Standalone iRacing hot-lap leaderboard with two separate series:
- Monza · GT4
- Silverstone · GT3

## Deploy
1. GitHub Pages serves `index.html` from branch `main`, folder `/(root)`.
2. Existing Supabase project: run the current `supabase-migration-two-series.sql` once. It preserves current driver records and adds two-series support, international country codes, surnames, photo storage, podium colours and favourite manufacturer.
3. Fresh Supabase project: run `supabase-schema.sql`.
4. In Supabase Authentication > URL Configuration, set the GitHub Pages URL as Site URL and allow it under Redirect URLs.
5. Email OTP / magic links are limited to the configured admin email by the database write policies.

## Features
- Independent Monza GT4 and Silverstone GT3 rankings, per-driver best laps, gaps, circuit/car settings and CSV exports.
- Each driver chooses a favourite car manufacturer independently of the actual car used for the hot lap. The leaderboard shows that marque as their team identity.
- Favourite manufacturer is editable per driver; the table includes a manufacturer logo/wordmark when available.
- Top-three podium in a staggered F1-style layout: P1 centered and higher, P2 left, P3 right.
- Portrait photos are fitted into the podium card; the admin can upload JPG, PNG or WebP (maximum 5 MB) from the participant editor. Files are stored in the public `driver-photos` bucket; only admin can upload, replace or delete.
- Each driver has an individual neon-frame colour editable from the admin panel.
- Podium shows names only (no flags); P1 shows the pole lap and P2/P3 show the gap to P1.
- Exact circuit map reference images supplied for Monza and Silverstone are stored in `assets/*.webp.b64`.
- Separate first-name and surname inputs; surname renders in bold.
- 250 country / territory flag choices, sorted alphabetically; Spanish drivers also select an autonomous community.
- Public read access; admin-only writes enforced by Supabase Row Level Security.

## Security
The browser includes only the publishable key. Never publish a Supabase secret or service_role key.
Keep this project separate from Sindicato in Thailand and 360Travels.

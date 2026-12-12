# Pierre's SIM Championship

Standalone iRacing hot-lap leaderboard with two separate series:
- Monza · GT4
- Silverstone · GT3

## Deploy
1. GitHub Pages serves `index.html` from branch `main`, folder `/(root)`.
2. For an existing Supabase installation, run `supabase-migration-two-series.sql` (current version, safe to re-run). It preserves current lap records and adds surnames, international country codes, driver photo paths and the photo storage bucket.
3. For a fresh Supabase installation, run `supabase-schema.sql`.
4. In Supabase Authentication > URL Configuration, set the GitHub Pages URL as Site URL and allow it under Redirect URLs.
5. Email OTP / magic links are restricted to the admin email by the database write policies.

## Features
- Independent Monza GT4 and Silverstone GT3 rankings, per-driver best laps, gaps, circuit/car settings and CSV exports.
- Top-three podium layout with driver photos; photos follow drivers when their positions change.
- Admin can upload JPG, PNG or WebP driver portraits (maximum 5 MB) from the participant editor. Files are stored in the public `driver-photos` bucket; only the admin can upload, replace or delete.
- Exact circuit map reference images supplied for Monza and Silverstone are stored in `assets/*.webp.b64`.
- Separate first-name and surname inputs; surname renders in bold.
- 250 country / territory flag choices, sorted alphabetically; Spanish drivers also select an autonomous community.
- Public read access; admin-only writes enforced by Supabase Row Level Security.

## Security
The browser includes only the publishable key. Never publish a Supabase secret or service_role key.
Keep this project separate from Sindicato in Thailand and 360Travels.

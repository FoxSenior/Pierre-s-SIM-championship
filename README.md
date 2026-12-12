# Pierre's SIM Championship

Standalone iRacing hot-lap leaderboard with two independent series:
- Monza · GT4
- Silverstone · GT3

## Deploy
1. GitHub repository: `FoxSenior/Pierre-s-SIM-championship`.
2. GitHub Pages serves `index.html` from branch `main`, folder `/(root)`.
3. Supabase project: use the dedicated Pierre's SIM Championship project only.
4. For an existing installation, run `supabase-migration-two-series.sql` once in Supabase SQL Editor. Existing driver records are preserved and assigned to Monza. Silverstone starts empty.
5. For a fresh installation, run `supabase-schema.sql`.
6. In Supabase Authentication > URL Configuration, set the GitHub Pages URL as Site URL and allow it under Redirect URLs.
7. Enable email OTP / magic links for `foxseniorty@gmail.com`.

## Behavior
- The tabs show separate Monza GT4 and Silverstone GT3 leaderboards.
- Drivers can have independent best laps in both series.
- Adding, editing, deleting, clearing, and exporting apply only to the selected series.
- Circuit and car labels are saved separately for each series.
- The public can read; only the authenticated admin email can write through RLS.

## Security
The browser includes only the publishable key. Never publish a Supabase secret or service_role key.

Keep this project separate from Sindicato in Thailand and 360Travels.

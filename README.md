# Pierre's SIM Championship

Standalone iRacing hot-lap leaderboard with three separate championships:

- Monza · Porsche 718 Cayman GT4 Clubsport
- Silverstone · Mercedes-AMG GT3 2020
- Red Bull Ring · Dallara F3

## Deploy
1. GitHub Pages serves `index.html` from branch `main`, folder `/(root)`.
2. Existing Supabase project: run the current `supabase-migration-two-series.sql` once. Despite the historical filename, this migration now adds Formula 3 at Red Bull Ring, preserves all existing records and allows the third series value.
3. Fresh Supabase install: run `supabase-schema.sql`.
4. In Supabase Authentication > URL Configuration, set the GitHub Pages URL as Site URL and allow it under Redirect URLs.
5. Email OTP / magic links are limited to the configured admin email by the database write policies.

## Features
- Independent Monza GT4, Silverstone GT3 and Red Bull Ring F3 rankings.
- A discreet F1 historical archive inside the admin panel, with separate records and its own editor.
- Separate best laps, gaps, top-three podiums, portrait photos, driver neon colours, favourite manufacturer/team badges, settings, exports and clear-ranking actions for each series.
- Red Bull Ring map is stored locally at `assets/red-bull-ring.svg`; the other two supplied track-map assets remain unchanged.
- The admin can upload JPG, PNG or WebP driver portraits (maximum 5 MB) from the participant editor. Files are stored in the public `driver-photos` bucket; only admin can upload, replace or delete.
- Public read access; admin-only writes enforced by Supabase Row Level Security.

## Security
The browser includes only the publishable key. Never publish a Supabase secret or service_role key.
Keep this project separate from Sindicato in Thailand and 360Travels.

## Circuit-map attribution
The Red Bull Ring Grand Prix outline in `assets/red-bull-ring.svg` is adapted from [julesr0y/f1-circuits-svg](https://github.com/julesr0y/f1-circuits-svg), file `circuits/minimal/black/spielberg-3.svg`, licensed under [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). The outline was restyled for this site.


## F1 24 Historical Archive

- Open the independent F1 24 archive from the **F1 24** button in the site header. It opens in a new browser tab.
- The archive displays a Top 3 podium with driver photos and the full qualifying classification.
- Admins can add/edit historical times and upload driver photos from the F1 24 page.
- The Supabase Auth redirect allowlist must include `https://foxsenior.github.io/Pierre-s-SIM-championship/f1-24.html` for the magic link to return to the archive page.

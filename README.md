# Pierre's SIM Championship

Standalone iRacing hot-lap leaderboard.

## Deploy
1. GitHub repository: `FoxSenior/Pierre-s-SIM-championship`.
2. Commit `index.html` to the root (this is the GitHub Pages entry point).
3. In repository Settings > Pages, choose Deploy from a branch, branch `main`, folder `/(root)`.
4. In Supabase SQL Editor for the dedicated project `wqpmeaxqkusflnkkfzss`, run `supabase-schema.sql`.
5. In Supabase Authentication > URL Configuration, set the published GitHub Pages URL as Site URL and allow it under Redirect URLs.
6. Enable email OTP / magic links for `foxseniorty@gmail.com`.

## Security
The browser includes only the publishable key. Row Level Security allows public reads, and permits write operations only when the authenticated JWT email is `foxseniorty@gmail.com`. Never publish a Supabase secret or service_role key.

Keep this project separate from Sindicato in Thailand and 360Travels.

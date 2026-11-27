# Agriloft Harvest + Green Valley CRM

Field CRM for Agriloft Harvest Pvt. Ltd. (farmer survey) and Green Valley by Omkara Groups (plot leads).
30 field officers · 15 mandals of Komaram Bheem Asifabad · Telugu + English · works offline and syncs later.

## Files
| File | What it is |
|---|---|
| `index.html` | The app (officer + admin + farmer page `#farmer`) |
| `config.js` | Your Supabase Project URL + Publishable key (edit this one file) |
| `manifest.json`, `sw.js`, `icon-*.png` | Lets phones install it like an app |
| `supabase/schema.sql` | All tables + security rules – run once in Supabase SQL Editor |
| `supabase/functions/agl-admin/index.ts` | Edge Function for adding officers / resetting passwords |

## Setup (one time)
1. **Supabase** → New project (name: `agriloft-crm`, region: Mumbai).
2. **Authentication → Users → Add user → Create new user**: email `tbr@agriloft.app`, your password, tick *Auto Confirm User*.
3. **SQL Editor → New query** → paste all of `supabase/schema.sql` → **Run**.
4. **Edge Functions → Deploy a new function → Via editor**: name `agl-admin`, paste `supabase/functions/agl-admin/index.ts`, **Deploy**.
5. **Project Settings → API**: copy *Project URL* and *Publishable key* into `config.js`.
6. **GitHub** → New repository `agriloft-crm` (Public) → *uploading an existing file* → drag all files and the `supabase` folder → Commit.
7. Repo **Settings → Pages** → Source: *Deploy from a branch* → `main` / `(root)` → Save.
8. App link: `https://<your-github-name>.github.io/agriloft-crm/` · Farmer page: add `#farmer` at the end.

## Logins
- Admin tab: user ID `tbr` + the password from step 2.
- Officers: Admin → ఆఫీసర్లు → + ఆఫీసర్ జోడించు (user ID in small English letters, password at least 6 characters, mandal). Send details with the WhatsApp button.

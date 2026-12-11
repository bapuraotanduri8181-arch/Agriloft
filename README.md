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
| `supabase/ref_data.sql` | Reference-data table + officer permission – run once after schema.sql (run it again if you ever re-run schema.sql) |
| `supabase/security_v2.sql` | Extra security (blocked officers lose access at once, server time on check-ins, photo limits, no access for outsiders) – run once after the two files above |
| `supabase/admin_email.sql` | Connects the Admin login (tbr) to agriloftharvest@gmail.com so password-change codes arrive there – run once |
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

## Mandal → GP → Village and reference data
- Admin → **🗺 మండలాలు**: 15 mandals → tap a mandal → its GPs → tap a GP → its villages → tap a village → village details + **Start survey**.
- Admin → **📂 రిఫరెన్స్ డేటా**:
  1. **Load district GP list** – adds the 335 GPs and 532 villages/habitations of Komaram Bheem Asifabad (only the ones not already in the app).
  2. **Upload** an Excel (.xlsx) or CSV file with columns `mandal, gp, village` + any other columns (households, population, acres …). Download the template from the same page.
  3. **Compare** – per mandal: GPs/villages that match ✅, are only in the uploaded file ⚠️ (one-click add), or only in the app ❌; plus surveys done vs households in the file.
  4. **Permission** – tick an officer to let him see the reference data and comparison of **his own mandal only**. Without the tick he sees nothing (enforced in Supabase, not just the screen).

## Download data (Admin)
Admin → **⬇️ డేటా డౌన్‌లోడ్**: choose mandal, officer and dates, tick the sheets, press **Excel డౌన్‌లోడ్ చేయి**.
One .xlsx file with sheets: farmer surveys (every answer, crop-wise acres, GPS + map link), Green Valley leads (booking, advance, balance), attendance, calls, mandal / village / officer summaries. Officers do not have this option.

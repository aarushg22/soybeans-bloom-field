# Soyabean's Bloom Field

A cozy animated garden that grows a new flower every day. Click any bloom to see its name, scientific name, and native region.

The site is a single static HTML page with no build step — it works as plain files and deploys to Vercel in under a minute on the Hobby tier. A tiny Supabase Postgres backend keeps the garden's state (how many days have passed, which flowers have been tended) the **same for every visitor** in real time.

## Local preview

Any static file server works. The easiest way:

```bash
npm run dev
# → http://localhost:3000
```

Or with Python:

```bash
python3 -m http.server 3000
```

Leave `config.js` blank while you preview locally — the site will fall back to a per-browser "solo mode" until you point it at a Supabase project.

## Set up the shared database (Supabase)

This is what makes every visitor see the same flowers at the same bloom percentage.

1. Go to <https://supabase.com> and create a free project (Hobby tier is plenty).
2. In the project sidebar, open **SQL editor → New query**, paste the full contents of `supabase-schema.sql`, and click **Run**. This creates:
   - `field_state` — one row holding the global `started_at` (your "day 1")
   - `tended_flowers` — which flowers have been watered, and how often
   - `tend_flower(day, flower)` RPC — safe upsert-and-increment used by the site
   - Row-Level Security policies so the anon key can only do the intended things
   - Realtime publication so tends appear live for everyone
3. In **Settings → API**, copy **Project URL** and the **anon public** key.
4. Open `config.js` and paste them in:

   ```js
   window.BLOOM_CONFIG = {
     SUPABASE_URL: "https://YOUR_PROJECT.supabase.co",
     SUPABASE_ANON_KEY: "eyJ... (anon public)",
   };
   ```

5. Refresh the page. The small pill next to the day badge should turn green and say **"synced · shared garden"**.

> The anon key is safe to commit — it's locked down by the RLS policies in `supabase-schema.sql`. Never commit your `service_role` key.

### Resetting the shared field

If you ever want to start the garden over for everyone:

```sql
update public.field_state set started_at = now() where id = 1;
truncate public.tended_flowers;
```

## Deploy to Vercel (Hobby)

### Option A — Vercel CLI (fastest)

```bash
# one-time: install and log in
npm i -g vercel
vercel login

# from inside this folder:
vercel            # first run: creates the project, gives you a preview URL
vercel --prod     # promote to your production URL
```

Accept the defaults when Vercel asks:

- **Set up and deploy?** → `Y`
- **Which scope?** → your personal (Hobby) account
- **Link to existing project?** → `N`
- **Project name?** → `soyabeans-bloom-field` (or whatever you want)
- **In which directory is your code?** → `./`
- **Override settings?** → `N`

Vercel auto-detects this as a static site (no framework preset needed) and serves `index.html` from the root. Because `config.js` is a normal file committed to the repo, it ships with your deploy and points the browser at your Supabase project automatically.

### Option B — Git + Vercel dashboard

1. Push this folder to a new GitHub / GitLab / Bitbucket repository.
2. Go to <https://vercel.com/new> and import the repo.
3. Framework preset: **Other** (or leave auto-detected).
4. Build command: **leave empty**.
5. Output directory: **leave empty** (root).
6. Click **Deploy**.

Every push to `main` will redeploy automatically. Pull requests get their own preview URLs.

## Project structure

```
soyabeans-bloom-field/
├── index.html             # the whole site (HTML + CSS + JS + SVG)
├── config.js              # Supabase URL + anon key (edit this)
├── supabase-schema.sql    # paste into Supabase SQL editor to set up the DB
├── favicon.svg            # tab icon
├── og-image.svg           # social preview (1200×630)
├── vercel.json            # caching + security headers
├── package.json           # optional local-dev script
├── .gitignore
├── .vercelignore
└── README.md
```

## How the bloom cycle works

- The Supabase `field_state` row holds a single `started_at` timestamp — the shared "day 1" for every visitor.
- Each real 24-hour window grows exactly one flower from 0% to 100%.
- Previously bloomed flowers stay fully grown in the field.
- The page refreshes growth every minute while open, and listens for live tend events via Supabase Realtime.

When you press **Tend to the garden**, the gardener walks out, waters three flowers, and calls the `tend_flower` RPC for each. Tended flowers get a warm aura for all visitors, and the count is shown in the flower's modal.

If `config.js` isn't filled in (or Supabase is unreachable), the site silently falls back to local-only mode so you always see *something*.

## Customizing

- **Add flowers:** append entries to the `FLOWERS` array in `index.html`. Each entry has a name, scientific name, family, native region, fun fact, and a palette/shape spec for the SVG renderer.
- **Change placement:** edit the `SLOTS` array — `[leftPercent, bottomPx]` coordinates.
- **Colors:** tweak the CSS custom properties at the top of the `<style>` block (`--sky-top`, `--ground-bot`, etc.).
- **Mobile:** the breakpoints live at the bottom of the `<style>` block (`--f-scale` + `--f-w`/`--f-h`).

## License

MIT.

# Soyabean's Bloom Field

A cozy animated garden that grows a new flower every day. Click any bloom to see its name, scientific name, and native region.

The site is a single static HTML page with no build step — it works as plain files and deploys to Vercel in under a minute on the Hobby tier.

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

Vercel auto-detects this as a static site (no framework preset needed) and serves `index.html` from the root.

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
├── index.html       # the whole site (HTML + CSS + JS + SVG)
├── favicon.svg      # tab icon
├── og-image.svg     # social preview (1200×630)
├── vercel.json      # caching + security headers
├── package.json     # optional local-dev script
├── .gitignore
├── .vercelignore
└── README.md
```

## How the bloom cycle works

- On first visit, the current moment is stored in `localStorage` as "day 1."
- Each real 24-hour window grows exactly one flower from 0% to 100%.
- Previously bloomed flowers stay fully grown in the field.
- The page refreshes growth every minute while open.

Because the timer is stored per-browser in `localStorage`, each visitor has their own field that advances at their own pace.

## Customizing

- **Add flowers:** append entries to the `FLOWERS` array in `index.html`. Each entry has a name, scientific name, family, native region, fun fact, and a palette/shape spec for the SVG renderer.
- **Change placement:** edit the `SLOTS` array — `[leftPercent, bottomPx]` coordinates.
- **Colors:** tweak the CSS custom properties at the top of the `<style>` block (`--sky-top`, `--ground-bot`, etc.).

## License

MIT.

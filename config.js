/*
 * Soyabean's Bloom Field — site configuration
 *
 * Fill these two values in after you've set up your Supabase project:
 *   1. Go to https://supabase.com and create (or open) a project.
 *   2. SQL editor → paste supabase-schema.sql → Run.
 *   3. Settings → API → copy "Project URL" and "anon public" key.
 *   4. Paste them below. Commit this file.
 *
 * Leaving the values blank is fine — the site will run in "solo mode"
 * and fall back to local-only state in that browser.
 *
 * Note: the anon key is safe to expose publicly. It is limited to the
 *       Row-Level Security policies in supabase-schema.sql.
 */
window.BLOOM_CONFIG = {
  SUPABASE_URL: "",      // e.g. "https://abcd1234.supabase.co"
  SUPABASE_ANON_KEY: "", // e.g. "eyJhbGciOi..." (the "anon public" key)
};

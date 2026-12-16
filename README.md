# speakeden

Morar — Spanish learning landing page.

## Secure creator editing

Creator Studio uses Supabase Auth, Postgres, and Realtime. Anyone can view the current site design, but database policies permit changes only from GitHub account `jsutsoren` (GitHub user ID `369671363`). The browser never receives an OAuth client secret or database service-role key.

1. Create a Supabase project.
2. In the Supabase SQL Editor, run [`supabase-setup.sql`](supabase-setup.sql).
3. Configure GitHub as a provider in Supabase Auth. Create a GitHub OAuth App under `jsutsoren`, use the Supabase callback URL shown in the provider settings, and enter its client ID and secret in Supabase. Never put the OAuth secret in this repository.
4. In this repository’s Settings → Pages, set the build and deployment source to **GitHub Actions**. The included workflow deploys updates from `main` to `https://jsutsoren.github.io/speakeden/`. Set the resulting HTTPS page as the GitHub OAuth App homepage.
5. In Supabase Auth URL Configuration, set the deployed site as the Site URL and add `https://jsutsoren.github.io/speakeden/` to the allowed redirect URLs.
6. Copy the Supabase project URL and its public publishable (or legacy `anon`) key into [`supabase-config.js`](supabase-config.js). These client values are public; access control is enforced by database row-level security.

Once configured, the page reads the shared design publicly and updates all open visitors through Supabase Realtime. Only the authenticated GitHub owner can write or reset the design. Creator settings are public site content; do not store secrets in them.

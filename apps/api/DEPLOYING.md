# Deploying the API

The API deploys on Vercel from `main` whenever something under `apps/api`, `packages` or `pnpm-lock.yaml` changes
(see `vercel.json` `ignoreCommand`). Merging a pull request is the normal way to deploy.

Environment variables are read only when a deployment starts. After changing one in Vercel (for example
`PAPERS_SERVICE_URL` / `PAPERS_SERVICE_SECRET`, BOLT-0136), merge any change under `apps/api` to start a fresh
deployment, or use Redeploy in the Vercel dashboard.

Checks after a deploy:

- `GET https://api.heymey.app/v1/health` returns `{"status":"ok"}`.
- Desk, Operations, Question papers shows the papers service as Ready or Asleep (not "Not set up").

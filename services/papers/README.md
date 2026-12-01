# HeyMey papers service

Fetches official question papers and answer keys from **exam bodies' own websites only** (TNPSC, SSC, IBPS, CTET,
UGC NET, CUET, ICAI; see `SOURCES` in `app/crawler.py`). Sites that block bots (UPSC, JEE Main, NEET) are skipped.
Stores each PDF on Cloudinary,
and reports it to the HeyMey API. Papers arrive in Desk (Ops → Question papers) as **hidden**; Ops publishes them
after a check. Third-party sites and Google Drive copies are not fetched (CLAUDE.md section 6).

## Deploy on Render (free)

1. Render → New → Blueprint → pick this repository. Render reads `services/papers/render.yaml`.
2. In the service's Environment tab set:
   - `CLOUDINARY_URL`: `cloudinary://<api_key>:<api_secret>@dekitmlm7`
   - `PAPERS_SERVICE_SECRET`: a random string of 32+ characters (for example `openssl rand -hex 32`)
   - `HEYMEY_API_URL` is preset to `https://api.heymey.app`.
3. In Vercel (project `heymey-api`) set the same `PAPERS_SERVICE_SECRET`, and `PAPERS_SERVICE_URL` to the Render
   URL (for example `https://heymey-papers.onrender.com`). Redeploy the API.
4. In Cloudinary → Settings → Security, turn on **Allow delivery of PDF and ZIP files** so the app can open them.
5. Desk → Ops → Question papers → **Fetch new papers**. The first call wakes the free instance (up to a minute).

## Run locally

```bash
cd services/papers
python -m venv .venv && . .venv/bin/activate   # Windows: .venv\Scripts\activate
pip install -r requirements.txt
pytest
CLOUDINARY_URL=... HEYMEY_API_URL=http://localhost:4567 PAPERS_SERVICE_SECRET=... uvicorn app.main:app --port 4580
```

## Rules it follows

- robots.txt is read first; if it can't be read, nothing is fetched.
- One request every 1.2 seconds, with a crawler name that links to heymey.app/bot.
- PDFs over 60 MB or files that are not PDFs are skipped.
- Each file is stored once on Cloudinary, named by its SHA-256.

## Notices, exam dates and syllabus links (r21)

Each run also reads the seed pages of every official source in `app/crawler.py` and reports notifications, exam-date or
calendar pages and syllabus PDFs to `POST /v1/internal/papers/notices` (same secret header). They arrive in Desk, Exam
changes, as pending items with the dates found in the listing; a person picks the exam and approves or rejects. Nothing
reaches learners before that. No new environment variables.

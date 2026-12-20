# GigGuard

GigGuard is a mobile app that helps gig workers and freelancers plan their money. People who drive for ride-share apps, deliver food or freelance online get paid a different amount every week, so most budgeting apps don't fit them. GigGuard learns from a user's own income and expense history, predicts the next 30 days, and uses that forecast to suggest tax set-aside, warn about lean weeks and track savings goals.

This is my Final Year Project for the BSc (Hons) Computing course at Itahari International College (London Metropolitan University), module CS6PO5NT, 2026-27.

- Student: Bhaskar Mehta
- Internal supervisor: Khilendra Chaudhary
- External supervisor: Dipesh Khanal

## Status

Proposal stage. The proposal was submitted on 23 December 2026. Design and project setup come next, followed by the app itself.

## Features

Tracking
1. Income and expense dashboard
2. Invoice tracker
3. Visual analytics

Forecasting and planning
4. AI income forecast (30 days)
5. Expense forecast and net cash-flow
6. Tax-withholding estimator (the user sets the tax percentage)
7. Low-balance alerts
8. Smart savings goal

Smart insights
9. Budget and overspending alerts
10. Unusual spending detection
11. Income stability score
12. Client dependency risk alert

## Tech stack

| Part | Technology |
|---|---|
| Mobile app | Flutter (Dart), fl_chart |
| Backend | FastAPI (Python) |
| Database | PostgreSQL |
| Machine learning | scikit-learn, pandas (Linear Regression for forecasts, Isolation Forest for unusual spending) |
| Notifications | Firebase Cloud Messaging |
| Hosting | Render or Railway (free tier) |

The forecast models are checked with MAE and RMSE on a time-based train/test split and compared against a simple average baseline. New users see the simple average until they have logged enough weeks of data.

## Repository layout

```
GigGuard-FYP/
├── mobile_app/            Flutter app (created with flutter create, see mobile_app/README.md)
├── backend/               FastAPI REST API
│   ├── app/
│   │   ├── main.py        app entry point, /health endpoint
│   │   ├── core/          settings, security (JWT)
│   │   ├── routers/       one file per feature (auth, income, expenses, ...)
│   │   ├── models/        database tables (SQLAlchemy)
│   │   ├── schemas/       request and response shapes (Pydantic)
│   │   └── services/      business logic (tax, alerts, savings, ...)
│   ├── requirements.txt
│   └── .env.example       copy to .env, never commit .env
├── ml/                    machine learning
│   ├── data/              raw/ and sample/ data
│   ├── notebooks/         experiments
│   ├── src/               forecast, anomaly detection, evaluation code
│   └── models/            saved models
├── database/
│   ├── schema.sql         creates all 10 tables
│   └── seed/              sample data for testing
├── tests/
│   ├── backend/           API tests (pytest)
│   └── ml/                model tests
└── docs/
    ├── proposal/          project proposal
    ├── design/            ER diagram, UI screens, prototype
    ├── planning/          Gantt chart and WBS
    ├── diagrams/          use case, sequence, collaboration diagrams
    ├── reports/           SRS, interim report, final report, user manual
    └── meeting-logs/      supervisor meeting logs
```

## Getting started

Backend:

```
cd backend
python -m venv .venv
.venv\Scripts\activate          (Windows)
pip install -r requirements.txt
copy .env.example .env
uvicorn app.main:app --reload
```

Open http://127.0.0.1:8000/docs to see the API. `/health` should return `{"status": "ok"}`.

Database:

```
createdb gigguard
psql -d gigguard -f database/schema.sql
```

Tests (from the project root):

```
pytest
```

Mobile app: see `mobile_app/README.md`.

## How I work on this repo

- One small commit for each finished piece of work, for example one screen or one endpoint.
- Commit messages say what changed: `Add income entry endpoint`, `Build login screen`, `Train first income forecast model`.
- Larger features go on their own branch (for example `feature/forecast`) and are merged into `main` when they work.
- Push at least at the end of every working day so supervisors can follow progress.

## Timeline

| Milestone | Date |
|---|---|
| Proposal submission | 23 December 2026 |
| Interim report | 20 January 2027 |
| Core app done | 4 February 2027 |
| Forecasting engine done | 24 February 2027 |
| Planning features done | 11 March 2027 |
| Smart insights done | 28 March 2027 |
| Final submission | 12 April 2027 |

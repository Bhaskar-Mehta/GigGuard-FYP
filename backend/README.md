# backend

FastAPI REST API for GigGuard. It handles login (JWT), income, expenses, invoices, budgets and savings goals, and serves the forecasts and insights from the `ml` folder.

Planned endpoints:

| Method | Endpoint | Purpose |
|---|---|---|
| POST | /auth/register | Create a new user account |
| POST | /auth/login | Log in and receive a JWT token |
| GET / POST | /income | List and add income entries |
| GET / POST | /expenses | List and add expenses |
| GET / POST | /invoices | List and add invoices, and change their status |
| GET | /forecast/income | 30-day income forecast |
| GET | /forecast/expenses | 30-day expense forecast and net cash-flow |
| GET | /tax/estimate | Amount to set aside for tax |
| GET / POST | /savings-goals | View and create savings goals |
| GET / POST | /budgets | View and set monthly budgets |
| GET | /insights/anomalies | Unusual spending flagged by Isolation Forest |
| GET | /insights/stability | Income stability score and client dependency |

## Run it

```
python -m venv .venv
.venv\Scripts\activate
pip install -r requirements.txt
copy .env.example .env
uvicorn app.main:app --reload
```

Then open http://127.0.0.1:8000/docs. Right now only `/health` exists; the endpoints above are added one by one.

## Where code goes

- `app/routers/` one file per feature, for example `income.py`
- `app/models/` database tables
- `app/schemas/` request and response models
- `app/services/` logic such as the tax estimate and alerts
- `app/core/` settings and JWT security

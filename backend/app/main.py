"""GigGuard backend entry point.

Run from the backend folder:
    uvicorn app.main:app --reload
Then open http://127.0.0.1:8000/docs
"""
from fastapi import FastAPI

from app.core.config import settings

app = FastAPI(title=settings.app_name, version=settings.version)


@app.get("/health", tags=["system"])
def health() -> dict:
    """Simple check that the API is running."""
    return {"status": "ok", "app": settings.app_name, "version": settings.version}


# Routers are added here as each feature is built, for example:
# from app.routers import auth, income, expenses
# app.include_router(auth.router, prefix="/auth", tags=["auth"])

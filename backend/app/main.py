"""GigGuard backend entry point.

Run from the backend folder:
    uvicorn app.main:app --reload
Then open http://127.0.0.1:8000/docs
"""
from contextlib import asynccontextmanager

from fastapi import FastAPI

from app import models  # noqa: F401  (registers all 10 tables on Base.metadata)
from app.core.config import settings
from app.core.database import Base, engine
from app.routers import auth


@asynccontextmanager
async def lifespan(app: FastAPI):
    """Runs once when the server starts.
    For now we create any missing tables here; later this can move to
    database migrations (for example Alembic)."""
    Base.metadata.create_all(bind=engine)
    yield


app = FastAPI(title=settings.app_name, version=settings.version, lifespan=lifespan)


@app.get("/health", tags=["system"])
def health() -> dict:
    """Simple check that the API is running."""
    return {"status": "ok", "app": settings.app_name, "version": settings.version}


# One router per feature. More (income, expenses, ...) are added as they are built.
app.include_router(auth.router, prefix="/auth", tags=["auth"])

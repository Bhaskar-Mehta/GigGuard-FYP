"""Database connection: the engine, a session factory and the get_db dependency."""
from sqlalchemy import create_engine
from sqlalchemy.orm import DeclarativeBase, sessionmaker

from app.core.config import settings

# SQLite (used for quick local runs) only allows one thread per connection by
# default. FastAPI serves requests on several threads, so we switch that off.
connect_args = {}
if settings.database_url.startswith("sqlite"):
    connect_args = {"check_same_thread": False}

# The engine holds the connection pool to the database.
engine = create_engine(settings.database_url, connect_args=connect_args)

# Each request gets its own Session made by this factory.
SessionLocal = sessionmaker(bind=engine, autoflush=False, autocommit=False)


class Base(DeclarativeBase):
    """Parent class for every table model in app/models."""


def get_db():
    """FastAPI dependency: open a session for one request and always close it."""
    db = SessionLocal()
    try:
        yield db
    finally:
        db.close()

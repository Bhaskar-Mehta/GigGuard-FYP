"""App settings, read from environment variables (see backend/.env.example)."""
import os
from pathlib import Path

from dotenv import load_dotenv

# Load backend/.env if it exists. Variables already set in the shell win,
# so tests and one-off runs can override DATABASE_URL without editing .env.
load_dotenv(Path(__file__).resolve().parents[2] / ".env")


class Settings:
    app_name: str = "GigGuard API"
    version: str = "0.1.0"
    database_url: str = os.getenv(
        "DATABASE_URL", "postgresql://postgres:postgres@localhost:5432/gigguard"
    )
    jwt_secret: str = os.getenv("JWT_SECRET", "change-me")
    jwt_algorithm: str = "HS256"
    jwt_expire_minutes: int = int(os.getenv("JWT_EXPIRE_MINUTES", "60"))


settings = Settings()

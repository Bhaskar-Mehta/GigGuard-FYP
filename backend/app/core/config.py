"""App settings, read from environment variables (see backend/.env.example)."""
import os


class Settings:
    app_name: str = "GigGuard API"
    version: str = "0.1.0"
    database_url: str = os.getenv(
        "DATABASE_URL", "postgresql://postgres:postgres@localhost:5432/gigguard"
    )
    jwt_secret: str = os.getenv("JWT_SECRET", "change-me")
    jwt_expire_minutes: int = int(os.getenv("JWT_EXPIRE_MINUTES", "60"))


settings = Settings()

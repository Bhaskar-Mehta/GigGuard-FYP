"""Shared setup for the backend tests. pytest runs this before any test file."""
import os
import sys
from pathlib import Path

# Make "import app" work when pytest is run from the project root.
sys.path.insert(0, str(Path(__file__).resolve().parents[2] / "backend"))

# Point the app at a throwaway in-memory SQLite database and a test secret
# BEFORE the app is imported, so tests never touch PostgreSQL or a real .env value.
os.environ["DATABASE_URL"] = "sqlite://"
os.environ["JWT_SECRET"] = "test-secret-not-for-production"

"""Password hashing and JWT login tokens."""
from datetime import datetime, timedelta, timezone
from typing import Optional

from fastapi import Depends, HTTPException, status
from fastapi.security import HTTPAuthorizationCredentials, HTTPBearer
from jose import JWTError, jwt
from passlib.context import CryptContext
from sqlalchemy.orm import Session

from app.core.config import settings
from app.core.database import get_db
from app.models.user import User

# bcrypt adds a random salt and is slow on purpose, which makes stolen
# hashes hard to crack.
pwd_context = CryptContext(schemes=["bcrypt"], deprecated="auto")

# Reads the "Authorization: Bearer <token>" header. auto_error=False means
# we raise our own 401 when the header is missing, instead of FastAPI's 403.
bearer_scheme = HTTPBearer(auto_error=False)


def hash_password(password: str) -> str:
    """Turn a plain password into a bcrypt hash for storing."""
    return pwd_context.hash(password)


def verify_password(plain_password: str, password_hash: str) -> bool:
    """Check a plain password against the stored hash."""
    return pwd_context.verify(plain_password, password_hash)


def create_access_token(user_id: int, expires_minutes: Optional[int] = None) -> str:
    """Make a signed JWT that says which user it belongs to and when it expires."""
    minutes = settings.jwt_expire_minutes if expires_minutes is None else expires_minutes
    expire = datetime.now(timezone.utc) + timedelta(minutes=minutes)
    payload = {"sub": str(user_id), "exp": expire}  # "sub" (subject) must be a string
    return jwt.encode(payload, settings.jwt_secret, algorithm=settings.jwt_algorithm)


def get_current_user(
    credentials: Optional[HTTPAuthorizationCredentials] = Depends(bearer_scheme),
    db: Session = Depends(get_db),
) -> User:
    """FastAPI dependency: return the logged-in user, or raise 401."""
    unauthorized = HTTPException(
        status_code=status.HTTP_401_UNAUTHORIZED,
        detail="Could not validate credentials",
        headers={"WWW-Authenticate": "Bearer"},
    )
    if credentials is None:  # no Authorization header at all
        raise unauthorized

    try:
        # decode() also checks the signature and the expiry time.
        payload = jwt.decode(
            credentials.credentials, settings.jwt_secret, algorithms=[settings.jwt_algorithm]
        )
        user_id = int(payload["sub"])
    except (JWTError, KeyError, ValueError):  # bad signature, expired, or no/invalid "sub"
        raise unauthorized

    user = db.get(User, user_id)
    if user is None:  # token is valid but the account no longer exists
        raise unauthorized
    return user

"""Auth endpoints: register, login and "who am I"."""
from fastapi import APIRouter, Depends, HTTPException, status
from sqlalchemy import select
from sqlalchemy.orm import Session

from app.core.database import get_db
from app.core.security import (create_access_token, get_current_user,
                               hash_password, verify_password)
from app.models.user import User
from app.schemas.user import Token, UserCreate, UserLogin, UserOut

router = APIRouter()


@router.post("/register", response_model=UserOut, status_code=status.HTTP_201_CREATED)
def register(user_in: UserCreate, db: Session = Depends(get_db)):
    """Create a new account. Emails are stored in lower case so
    'Ana@x.com' and 'ana@x.com' count as the same account."""
    email = user_in.email.lower()

    existing = db.scalar(select(User).where(User.email == email))
    if existing:
        raise HTTPException(status_code=400, detail="Email already registered")

    user = User(
        full_name=user_in.full_name,
        email=email,
        password_hash=hash_password(user_in.password),  # store the hash only
        tax_rate=user_in.tax_rate,
    )
    db.add(user)
    db.commit()
    db.refresh(user)  # load id and created_at set by the database
    return user


@router.post("/login", response_model=Token)
def login(credentials: UserLogin, db: Session = Depends(get_db)):
    """Check email and password, then return a JWT."""
    user = db.scalar(select(User).where(User.email == credentials.email.lower()))

    # Same message for "no such email" and "wrong password", so an attacker
    # can't use this endpoint to find out which emails are registered.
    if user is None or not verify_password(credentials.password, user.password_hash):
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Incorrect email or password",
            headers={"WWW-Authenticate": "Bearer"},
        )

    return Token(access_token=create_access_token(user.id))


@router.get("/me", response_model=UserOut)
def read_me(current_user: User = Depends(get_current_user)):
    """Return the user who owns the token."""
    return current_user

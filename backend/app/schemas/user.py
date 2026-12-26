"""Request and response shapes for users and login (checked by Pydantic)."""
from datetime import datetime
from decimal import Decimal

from pydantic import BaseModel, ConfigDict, EmailStr, Field, field_validator


def check_bcrypt_length(password: str) -> str:
    """bcrypt can only hash up to 72 bytes. Letters like 'é' take 2 bytes,
    so we count bytes, not characters. Too long gives a 422, not a crash."""
    if len(password.encode("utf-8")) > 72:
        raise ValueError("Password must be at most 72 bytes long")
    return password


class UserCreate(BaseModel):
    """What the app sends to POST /auth/register."""
    full_name: str = Field(min_length=1, max_length=100)
    email: EmailStr  # rejects things like "not-an-email" with a 422
    password: str = Field(min_length=8)
    # Tax percentage the user wants set aside. Fits DECIMAL(4,2) in the database.
    tax_rate: Decimal = Field(default=Decimal("10"), ge=0, le=99.99, decimal_places=2)

    _check_password = field_validator("password")(check_bcrypt_length)


class UserLogin(BaseModel):
    """What the app sends to POST /auth/login."""
    email: EmailStr
    password: str = Field(min_length=1)

    _check_password = field_validator("password")(check_bcrypt_length)


class UserOut(BaseModel):
    """What the API sends back about a user. It has no password field at all,
    so the hash can never leak in a response."""
    model_config = ConfigDict(from_attributes=True)  # build it from a User model

    id: int
    full_name: str
    email: EmailStr
    tax_rate: Decimal
    created_at: datetime


class Token(BaseModel):
    """The JWT returned after a successful login."""
    access_token: str
    token_type: str = "bearer"

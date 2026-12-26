"""clients table: the people or platforms that pay a user."""
from typing import Optional

from sqlalchemy import ForeignKey, Integer, String
from sqlalchemy.orm import Mapped, mapped_column, relationship

from app.core.database import Base


class Client(Base):
    __tablename__ = "clients"

    id: Mapped[int] = mapped_column(Integer, primary_key=True)
    user_id: Mapped[int] = mapped_column(
        ForeignKey("users.id", ondelete="CASCADE"), nullable=False
    )
    name: Mapped[str] = mapped_column(String(100), nullable=False)
    contact: Mapped[Optional[str]] = mapped_column(String(100))

    user = relationship("User", back_populates="clients")
    # Deleting a client keeps its income entries (client_id becomes NULL)...
    income_entries = relationship("IncomeEntry", back_populates="client")
    # ...but deletes its invoices (ON DELETE CASCADE).
    invoices = relationship("Invoice", back_populates="client", cascade="all, delete-orphan")

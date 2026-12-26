"""income_entries table: each payment a user receives."""
from datetime import date
from decimal import Decimal
from typing import Optional

from sqlalchemy import (Boolean, CheckConstraint, Date, ForeignKey, Index,
                        Integer, Numeric, Text, false)
from sqlalchemy.orm import Mapped, mapped_column, relationship

from app.core.database import Base


class IncomeEntry(Base):
    __tablename__ = "income_entries"
    __table_args__ = (
        CheckConstraint("amount > 0", name="ck_income_amount_positive"),
        Index("idx_income_user_date", "user_id", "income_date"),
    )

    id: Mapped[int] = mapped_column(Integer, primary_key=True)
    user_id: Mapped[int] = mapped_column(
        ForeignKey("users.id", ondelete="CASCADE"), nullable=False
    )
    client_id: Mapped[Optional[int]] = mapped_column(
        ForeignKey("clients.id", ondelete="SET NULL")
    )
    amount: Mapped[Decimal] = mapped_column(Numeric(10, 2), nullable=False)
    income_date: Mapped[date] = mapped_column(Date, nullable=False)
    is_recurring: Mapped[bool] = mapped_column(Boolean, nullable=False, server_default=false())
    note: Mapped[Optional[str]] = mapped_column(Text)

    user = relationship("User", back_populates="income_entries")
    client = relationship("Client", back_populates="income_entries")

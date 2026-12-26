"""forecasts table: predicted income, expense or net cash flow for one day."""
from datetime import date
from decimal import Decimal

from sqlalchemy import CheckConstraint, Date, ForeignKey, Integer, Numeric, String
from sqlalchemy.orm import Mapped, mapped_column, relationship

from app.core.database import Base


class Forecast(Base):
    __tablename__ = "forecasts"
    __table_args__ = (
        CheckConstraint(
            "forecast_type IN ('income', 'expense', 'net_cash_flow')",
            name="ck_forecast_type",
        ),
    )

    id: Mapped[int] = mapped_column(Integer, primary_key=True)
    user_id: Mapped[int] = mapped_column(
        ForeignKey("users.id", ondelete="CASCADE"), nullable=False
    )
    forecast_type: Mapped[str] = mapped_column(String(20), nullable=False)
    target_date: Mapped[date] = mapped_column(Date, nullable=False)
    predicted_value: Mapped[Decimal] = mapped_column(Numeric(10, 2), nullable=False)

    user = relationship("User", back_populates="forecasts")

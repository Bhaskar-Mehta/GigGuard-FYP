"""Import every model here so SQLAlchemy knows about all 10 tables
(needed for relationships and for Base.metadata.create_all)."""
from app.models.alert import Alert
from app.models.budget import Budget
from app.models.category import Category
from app.models.client import Client
from app.models.expense import Expense
from app.models.forecast import Forecast
from app.models.income_entry import IncomeEntry
from app.models.invoice import Invoice
from app.models.savings_goal import SavingsGoal
from app.models.user import User

__all__ = [
    "Alert", "Budget", "Category", "Client", "Expense",
    "Forecast", "IncomeEntry", "Invoice", "SavingsGoal", "User",
]

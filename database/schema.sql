-- GigGuard database schema (PostgreSQL)
-- Matches the project ER diagram

CREATE TABLE users (
    id            SERIAL PRIMARY KEY,
    full_name     VARCHAR(100) NOT NULL,
    email         VARCHAR(120) NOT NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    tax_rate      DECIMAL(4,2) NOT NULL DEFAULT 10.00,
    created_at    TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE categories (
    id   SERIAL PRIMARY KEY,
    name VARCHAR(50) NOT NULL,
    type VARCHAR(10) NOT NULL CHECK (type IN ('income', 'expense'))
);

CREATE TABLE clients (
    id      SERIAL PRIMARY KEY,
    user_id INT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    name    VARCHAR(100) NOT NULL,
    contact VARCHAR(100)
);

CREATE TABLE income_entries (
    id           SERIAL PRIMARY KEY,
    user_id      INT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    client_id    INT REFERENCES clients(id) ON DELETE SET NULL,
    amount       DECIMAL(10,2) NOT NULL CHECK (amount > 0),
    income_date  DATE NOT NULL,
    is_recurring BOOLEAN NOT NULL DEFAULT FALSE,
    note         TEXT
);

CREATE TABLE expenses (
    id           SERIAL PRIMARY KEY,
    user_id      INT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    category_id  INT NOT NULL REFERENCES categories(id),
    amount       DECIMAL(10,2) NOT NULL CHECK (amount > 0),
    expense_date DATE NOT NULL,
    is_recurring BOOLEAN NOT NULL DEFAULT FALSE,
    note         TEXT
);

CREATE TABLE invoices (
    id        SERIAL PRIMARY KEY,
    client_id INT NOT NULL REFERENCES clients(id) ON DELETE CASCADE,
    amount    DECIMAL(10,2) NOT NULL CHECK (amount > 0),
    due_date  DATE NOT NULL,
    status    VARCHAR(10) NOT NULL DEFAULT 'draft'
              CHECK (status IN ('draft', 'sent', 'paid', 'overdue'))
);

CREATE TABLE budgets (
    id            SERIAL PRIMARY KEY,
    user_id       INT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    category_id   INT NOT NULL REFERENCES categories(id),
    monthly_limit DECIMAL(10,2) NOT NULL CHECK (monthly_limit > 0)
);

CREATE TABLE savings_goals (
    id            SERIAL PRIMARY KEY,
    user_id       INT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    target_amount DECIMAL(10,2) NOT NULL CHECK (target_amount > 0),
    saved_amount  DECIMAL(10,2) NOT NULL DEFAULT 0,
    deadline      DATE NOT NULL
);

CREATE TABLE forecasts (
    id              SERIAL PRIMARY KEY,
    user_id         INT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    forecast_type   VARCHAR(20) NOT NULL CHECK (forecast_type IN ('income', 'expense', 'net_cash_flow')),
    target_date     DATE NOT NULL,
    predicted_value DECIMAL(10,2) NOT NULL
);

CREATE TABLE alerts (
    id         SERIAL PRIMARY KEY,
    user_id    INT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    alert_type VARCHAR(30) NOT NULL,
    message    TEXT NOT NULL,
    is_read    BOOLEAN NOT NULL DEFAULT FALSE,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_income_user_date  ON income_entries (user_id, income_date);
CREATE INDEX idx_expense_user_date ON expenses (user_id, expense_date);
CREATE INDEX idx_alerts_user_read  ON alerts (user_id, is_read);

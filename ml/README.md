# ml

Machine learning part of GigGuard.

- Income and expense forecast: daily entries are grouped into weekly totals with pandas, and a Linear Regression model (scikit-learn) predicts the next four weeks.
- Unusual spending: an Isolation Forest model learns each user's normal spending and flags expenses far outside it.
- Evaluation: MAE and RMSE on a time-based train/test split (earlier weeks for training, later weeks for testing), compared with a simple average baseline.

Sample data that copies gig-income patterns (busy weeks, quiet weeks, rising and falling trends) will be used during development.

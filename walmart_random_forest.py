import pandas as pd
import matplotlib.pyplot as plt
from sklearn.ensemble import RandomForestRegressor
from sklearn.metrics import mean_absolute_error, mean_squared_error

## load walmart cleaned file
file_name = "Walmart_prepared_week3.csv"
df = pd.read_csv(file_name)
df["Date"] = pd.to_datetime(df["Date"])

## converts store numbers into categories so it doesn't affect model
df = pd.get_dummies(df, prefix=["Store"], columns=["Store"], drop_first=True)

## creates list of predictors we know 8 weeks ahead
feature_columns = ["Year", "Month", "WeekOfYear", "Holiday_Flag"]
for column in df.columns:
    if "Store_" in column:
        feature_columns = feature_columns + [column]

## creating list of forecasting periods
forecast_periods = [
    ["2011-10-07", "2011-08-12"],
    ["2011-10-14", "2011-08-19"],
    ["2011-10-21", "2011-08-26"],
    ["2011-10-28", "2011-09-02"],
    ["2011-11-04", "2011-09-09"],
    ["2011-11-11", "2011-09-16"],
    ["2011-11-18", "2011-09-23"],
    ["2011-11-25", "2011-09-30"],
    ["2011-12-02", "2011-10-07"],
    ["2011-12-09", "2011-10-14"],
    ["2011-12-16", "2011-10-21"],
    ["2011-12-23", "2011-10-28"],
    ["2011-12-30", "2011-11-04"]
]

## create MAE and MSE variables and lists to store values
total_mae = 0
total_mse = 0
weekly_mae = [0] * len(forecast_periods)
weekly_rmse = [0] * len(forecast_periods)
total_mape = 0
weekly_mape = [0] * len(forecast_periods)
week_number = 0

## save actual and predicted sales for visuals 
weekly_actual_sales = []
weekly_predicted_sales = []

## creates loop to go through each forecast period
## creates training and test sets
for period in forecast_periods:
    predict_date = period[0]
    cutoff_date = period[1]

    train = df[df["Date"] <= cutoff_date]
    test = df[df["Date"] == predict_date]

    X_train = train[feature_columns]
    y_train = train["Weekly_Sales"]
    X_val = test[feature_columns]
    y_val = test["Weekly_Sales"]

    ## create and train the random forest model
    ## generate sales predictions
    random_forest_model = RandomForestRegressor(
        n_estimators=100,
        random_state=42,
        n_jobs=-1
    )
    random_forest_model.fit(X_train, y_train)
    predicted_sales = random_forest_model.predict(X_val)

    ## add together actual and predicted sales 
    weekly_actual_sales.append(y_val.sum())
    weekly_predicted_sales.append(predicted_sales.sum())
    
    ## compares our predicted sales to actual sales
    ## calculates MAE, MSE RMSE and MAPE
    mae_forest = mean_absolute_error(y_val, predicted_sales)
    mse_forest = mean_squared_error(y_val, predicted_sales)
    rmse_forest = mse_forest ** 0.5
    mape_forest = (abs((y_val - predicted_sales) / y_val) * 100).mean()

    print(f"\nWeek ending: {predict_date}")
    print(f"Training through: {cutoff_date}")
    print(f"MAE: {mae_forest:,.2f}")
    print(f"RMSE: {rmse_forest:,.2f}")
    print(f"MAPE: {mape_forest:,.2f}%")
    
    ## add each week's errors to running total
    ## stores weekly MAE and RMSE values for our graphs
    total_mae = total_mae + mae_forest
    total_mse = total_mse + mse_forest
    weekly_mae[week_number] = mae_forest
    weekly_rmse[week_number] = rmse_forest
    total_mape = total_mape + mape_forest
    weekly_mape[week_number] = mape_forest
    week_number = week_number + 1

## calculates average MAE MSE and MAPE across all test weeks
## calculates the overall RMSE
mae_forest = total_mae / len(forecast_periods)
mse_forest = total_mse / len(forecast_periods)
rmse_forest = mse_forest ** 0.5
mape_forest = total_mape / len(forecast_periods)

print("\n--- Random Forest Regression: October-December 2011 ---")
print("Forecast horizon: 8 weeks")
print(f"MAE:  {mae_forest:,.2f}")
print(f"RMSE: {rmse_forest:,.2f}")
print(f"MAPE: {mape_forest:,.2f}%")

## visualizations to show errors over time
plt.figure()
plt.plot(weekly_mae)
plt.title("Random Forest MAE: October-December 2011")
plt.xlabel("Test Week (1-13)")
plt.ylabel("MAE ($)")
plt.tight_layout()
plt.show()

plt.figure()
plt.plot(weekly_rmse)
plt.title("Random Forest RMSE: October-December 2011")
plt.xlabel("Test Week (1-13)")
plt.ylabel("RMSE ($)")
plt.tight_layout()
plt.show()

plt.figure()
plt.plot(weekly_mape)
plt.title("Random Forest MAPE: October-December 2011")
plt.xlabel("Test Week (1-13)")
plt.ylabel("MAPE (%)")
plt.tight_layout()
plt.show()

## actual vs predicted total sales
weekly_dates = [period[0] for period in forecast_periods]
plt.figure()
plt.plot(weekly_dates, weekly_actual_sales, label="Actual Sales")
plt.plot(weekly_dates, weekly_predicted_sales, label="Predicted Sales")
plt.title("Random Forest Actual vs Predicted Sales: October-December 2011")
plt.xlabel("Week Ending")
plt.ylabel("Total Weekly Sales ($)")
plt.xticks(rotation=45)
plt.legend()
plt.tight_layout()
plt.show()
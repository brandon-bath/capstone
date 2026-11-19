## loading libraries for forecasting
library(tidyverse)
library(tsibble)
library(fable)

## loads walmart cleaned dataset
## converting date column
file_name <- "Walmart_prepared_week3.csv"
df <- read.csv(file_name)
df$Date <- as.Date(df$Date)

## creates time series from each store for weekly data 
df_ts <- df %>%
  mutate(Week = yearweek(Date)) %>%
  as_tsibble(index = Week, key = Store)

## creates the list of 13 week periods to predict 8 weeks ahead
forecast_periods <- list(
  c("2011-10-07", "2011-08-12"),
  c("2011-10-14", "2011-08-19"),
  c("2011-10-21", "2011-08-26"),
  c("2011-10-28", "2011-09-02"),
  c("2011-11-04", "2011-09-09"),
  c("2011-11-11", "2011-09-16"),
  c("2011-11-18", "2011-09-23"),
  c("2011-11-25", "2011-09-30"),
  c("2011-12-02", "2011-10-07"),
  c("2011-12-09", "2011-10-14"),
  c("2011-12-16", "2011-10-21"),
  c("2011-12-23", "2011-10-28"),
  c("2011-12-30", "2011-11-04")
)


## creates total error variables and lists to store error values

## seasonal naive
total_mae_seasonal <- 0
total_mse_seasonal <- 0
weekly_mae_seasonal <- rep(0, length(forecast_periods))
weekly_rmse_seasonal <- rep(0, length(forecast_periods))
total_mape_seasonal <- 0
weekly_mape_seasonal <- rep(0, length(forecast_periods))

## exponential smoothing
total_mae_smooth <- 0
total_mse_smooth <- 0
weekly_mae_smooth <- rep(0, length(forecast_periods))
weekly_rmse_smooth <- rep(0, length(forecast_periods))
total_mape_smooth <- 0
weekly_mape_smooth <- rep(0, length(forecast_periods))

## ARIMA
total_mae_arima <- 0
total_mse_arima <- 0
weekly_mae_arima <- rep(0, length(forecast_periods))
weekly_rmse_arima <- rep(0, length(forecast_periods))
total_mape_arima <- 0
weekly_mape_arima <- rep(0, length(forecast_periods))

## stores actual and predicted weekly sales values 
weekly_actual_sales <- rep(0, length(forecast_periods))
weekly_predicted_seasonal <- rep(0, length(forecast_periods))
weekly_predicted_smooth <- rep(0, length(forecast_periods))
weekly_predicted_arima <- rep(0, length(forecast_periods))


week_number <- 1

## loops through each period 
for (period in forecast_periods) {
  predict_date <- as.Date(period[1])
  cutoff_date <- as.Date(period[2])
  
## creates training and test datasets
  train <- df_ts %>% filter(Date <= cutoff_date)
  test <- df_ts %>% filter(Date == predict_date)

  
## seasonal naive model using sales from 52 weeks earlier
  seasonal_model <- train %>%
    model(SeasonalNaive = SNAIVE(Weekly_Sales ~ lag(52)))
  
## forecast 8 weeks ahead
  seasonal_forecast <- seasonal_model %>% forecast(h = 8)
  seasonal_week <- seasonal_forecast %>%
    filter(Week == yearweek(predict_date))
  
## compare forecasts to actual sales
  seasonal_accuracy <- accuracy(seasonal_week, test)
  mae_seasonal <- mean(seasonal_accuracy$MAE)
  mse_seasonal <- mean(seasonal_accuracy$RMSE^2)
  rmse_seasonal <- mse_seasonal^0.5
  mape_seasonal <- mean(seasonal_accuracy$MAPE)

## exponential smoothing model
  exp_smooth_model <- train %>%
    model(ExpSmoothing = ETS(Weekly_Sales))
  
## forecast 8 weeks ahead
  smooth_forecast <- exp_smooth_model %>% forecast(h = 8)
  smooth_week <- smooth_forecast %>%
    filter(Week == yearweek(predict_date))
  
## compare forecasts to actual sales
  smooth_accuracy <- accuracy(smooth_week, test)
  mae_smooth <- mean(smooth_accuracy$MAE)
  mse_smooth <- mean(smooth_accuracy$RMSE^2)
  rmse_smooth <- mse_smooth^0.5
  mape_smooth <- mean(smooth_accuracy$MAPE)
  
## ARIMA
  arima_model <- train %>%
    model(ArimaModel1 = ARIMA(Weekly_Sales ~ 1 + pdq(0,1,1) + PDQ(0,0,0)))
  
## forecast 8 weeks ahead
  arima_forecast <- arima_model %>% forecast(h = 8)
  arima_week <- arima_forecast %>%
    filter(Week == yearweek(predict_date))
  
## compare forecasts to actual sales
  arima_accuracy <- accuracy(arima_week, test)
  mae_arima <- mean(arima_accuracy$MAE)
  mse_arima <- mean(arima_accuracy$RMSE^2)
  rmse_arima <- mse_arima^0.5
  mape_arima <- mean(arima_accuracy$MAPE)

## prints the weekly results for all three models
  print(paste("Week ending:", predict_date))
  print(paste("Training through:", cutoff_date))
  
  print(paste("Seasonal Naive MAE:", round(mae_seasonal, 2)))
  print(paste("Seasonal Naive RMSE:", round(rmse_seasonal, 2)))
  print(paste("Seasonal Naive MAPE:", round(mape_seasonal, 2), "%"))
  
  print(paste("Exponential Smoothing MAE:", round(mae_smooth, 2)))
  print(paste("Exponential Smoothing RMSE:", round(rmse_smooth, 2)))
  print(paste("Exponential Smoothing MAPE:", round(mape_smooth, 2), "%"))
  
  print(paste("ARIMA MAE:", round(mae_arima, 2)))
  print(paste("ARIMA RMSE:", round(rmse_arima, 2)))
  print(paste("ARIMA MAPE:", round(mape_arima, 2), "%"))
  
## adds weekly errors to totals for all three models
  
## seasonal naive
  total_mae_seasonal <- total_mae_seasonal + mae_seasonal
  total_mse_seasonal <- total_mse_seasonal + mse_seasonal
  weekly_mae_seasonal[week_number] <- mae_seasonal
  weekly_rmse_seasonal[week_number] <- rmse_seasonal
  total_mape_seasonal <- total_mape_seasonal + mape_seasonal
  weekly_mape_seasonal[week_number] <- mape_seasonal
  
## exponential smoothing
  total_mae_smooth <- total_mae_smooth + mae_smooth
  total_mse_smooth <- total_mse_smooth + mse_smooth
  weekly_mae_smooth[week_number] <- mae_smooth
  weekly_rmse_smooth[week_number] <- rmse_smooth
  total_mape_smooth <- total_mape_smooth + mape_smooth
  weekly_mape_smooth[week_number] <- mape_smooth
  
## ARIMA
  total_mae_arima <- total_mae_arima + mae_arima
  total_mse_arima <- total_mse_arima + mse_arima
  weekly_mae_arima[week_number] <- mae_arima
  weekly_rmse_arima[week_number] <- rmse_arima
  total_mape_arima <- total_mape_arima + mape_arima
  weekly_mape_arima[week_number] <- mape_arima
  
## saves total actual and predicted sales values
  weekly_actual_sales[week_number] <- sum(test$Weekly_Sales)
  
  weekly_predicted_seasonal[week_number] <- sum(seasonal_week$.mean)
  weekly_predicted_smooth[week_number] <- sum(smooth_week$.mean)
  weekly_predicted_arima[week_number] <- sum(arima_week$.mean)
  
  week_number <- week_number + 1
}


## calculating average MAE/MSE and RMSE for each model

## seasonal naive
mae_seasonal <- total_mae_seasonal / length(forecast_periods)
mse_seasonal <- total_mse_seasonal / length(forecast_periods)
rmse_seasonal <- mse_seasonal^0.5
mape_seasonal <- total_mape_seasonal / length(forecast_periods)

## exponential smoothing
mae_smooth <- total_mae_smooth / length(forecast_periods)
mse_smooth <- total_mse_smooth / length(forecast_periods)
rmse_smooth <- mse_smooth^0.5
mape_smooth <- total_mape_smooth / length(forecast_periods)

## ARIMA
mae_arima <- total_mae_arima / length(forecast_periods)
mse_arima <- total_mse_arima / length(forecast_periods)
rmse_arima <- mse_arima^0.5
mape_arima <- total_mape_arima / length(forecast_periods)

## prints final results
print("R Forecasting Model Comparison: October-December 2011")
print("Forecast horizon: 8 weeks")

print(paste("Seasonal Naive MAE:", round(mae_seasonal, 2)))
print(paste("Seasonal Naive RMSE:", round(rmse_seasonal, 2)))
print(paste("Seasonal Naive MAPE:", round(mape_seasonal, 2), "%"))


print(paste("Exponential Smoothing MAE:", round(mae_smooth, 2)))
print(paste("Exponential Smoothing RMSE:", round(rmse_smooth, 2)))
print(paste("Exponential Smoothing MAPE:", round(mape_smooth, 2), "%"))


print(paste("ARIMA MAE:", round(mae_arima, 2)))
print(paste("ARIMA RMSE:", round(rmse_arima, 2)))
print(paste("ARIMA MAPE:", round(mape_arima, 2), "%"))

## seasonal naive visualizations
mae_graph <- data.frame(Test_Week = 1:13, MAE = weekly_mae_seasonal)
print(ggplot(mae_graph, aes(x = Test_Week, y = MAE)) +
        geom_line() +
        labs(title = "Seasonal Naive MAE: October-December 2011",
             x = "Test Weeks", y = "MAE"))

rmse_graph <- data.frame(Test_Week = 1:13, RMSE = weekly_rmse_seasonal)
print(ggplot(rmse_graph, aes(x = Test_Week, y = RMSE)) +
        geom_line() +
        labs(title = "Seasonal Naive RMSE: October-December 2011",
             x = "Test Weeks", y = "RMSE"))

## exponential smoothing visualizations
mae_graph <- data.frame(Test_Week = 1:13, MAE = weekly_mae_smooth)
print(ggplot(mae_graph, aes(x = Test_Week, y = MAE)) +
        geom_line() +
        labs(title = "Exponential Smoothing MAE: October-December 2011",
             x = "Test Weeks", y = "MAE"))

rmse_graph <- data.frame(Test_Week = 1:13, RMSE = weekly_rmse_smooth)
print(ggplot(rmse_graph, aes(x = Test_Week, y = RMSE)) +
        geom_line() +
        labs(title = "Exponential Smoothing RMSE: October-December 2011",
             x = "Test Weeks", y = "RMSE"))

## ARIMA visualizations
mae_graph <- data.frame(Test_Week = 1:13, MAE = weekly_mae_arima)
print(ggplot(mae_graph, aes(x = Test_Week, y = MAE)) +
        geom_line() +
        labs(title = "ARIMA MAE: October-December 2011",
             x = "Test Weeks", y = "MAE"))

rmse_graph <- data.frame(Test_Week = 1:13, RMSE = weekly_rmse_arima)
print(ggplot(rmse_graph, aes(x = Test_Week, y = RMSE)) +
        geom_line() +
        labs(title = "ARIMA RMSE: October-December 2011",
             x = "Test Weeks", y = "RMSE"))

## seasonal naive actual vs predicted sales
sales_graph <- data.frame(
  Test_Week = 1:13,
  Actual_Sales = weekly_actual_sales,
  Predicted_Sales = weekly_predicted_seasonal
)

print(ggplot(sales_graph, aes(x = Test_Week)) +
        geom_line(aes(y = Actual_Sales, color = "Actual Sales")) +
        geom_line(aes(y = Predicted_Sales, color = "Predicted Sales")) +
        labs(title = "Seasonal Naive: Actual vs Predicted Weekly Sales",
             x = "Test Weeks", y = "Total Weekly Sales",
             color = "Sales"))

## exponential smoothing actual vs predicted sales
sales_graph <- data.frame(
  Test_Week = 1:13,
  Actual_Sales = weekly_actual_sales,
  Predicted_Sales = weekly_predicted_smooth
)

print(ggplot(sales_graph, aes(x = Test_Week)) +
        geom_line(aes(y = Actual_Sales, color = "Actual Sales")) +
        geom_line(aes(y = Predicted_Sales, color = "Predicted Sales")) +
        labs(title = "Exponential Smoothing: Actual vs Predicted Weekly Sales",
             x = "Test Weeks", y = "Total Weekly Sales",
             color = "Sales"))

## ARIMA actual vs predicted sales
sales_graph <- data.frame(
  Test_Week = 1:13,
  Actual_Sales = weekly_actual_sales,
  Predicted_Sales = weekly_predicted_arima
)

print(ggplot(sales_graph, aes(x = Test_Week)) +
        geom_line(aes(y = Actual_Sales, color = "Actual Sales")) +
        geom_line(aes(y = Predicted_Sales, color = "Predicted Sales")) +
        labs(title = "ARIMA: Actual vs Predicted Weekly Sales",
             x = "Test Weeks", y = "Total Weekly Sales",
             color = "Sales"))

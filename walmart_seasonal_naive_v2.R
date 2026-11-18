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

## creates the list of 8 week periods to predict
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
total_mae <- 0
total_mse <- 0
weekly_mae <- rep(0, length(forecast_periods))
weekly_rmse <- rep(0, length(forecast_periods))
week_number <- 1

## loops through each period 
for (period in forecast_periods) {
  predict_date <- as.Date(period[1])
  cutoff_date <- as.Date(period[2])
  
  ## creates training and test datasets
  train <- df_ts %>% filter(Date <= cutoff_date)
  test <- df_ts %>% filter(Date == predict_date)
  
  ## seasonal naive model using data from last yearhe same week 52 weeks earlier
  seasonal_model <- train %>%
    model(SeasonalNaive = SNAIVE(Weekly_Sales ~ lag(52)))
  
  ## forecast 8 weeks ahead and select the eighth week
  forecast_results <- seasonal_model %>% forecast(h = 8)
  forecast_week <- forecast_results %>% filter(Week == yearweek(predict_date))
  
  ## comparing our forecasts vs actual sales 
  ## calculates weekly errors
  week_accuracy <- accuracy(forecast_week, test)
  mae_seasonal <- mean(week_accuracy$MAE)
  mse_seasonal <- mean(week_accuracy$RMSE^2)
  rmse_seasonal <- mse_seasonal^0.5
  
  print(paste("Week ending:", predict_date))
  print(paste("Training through:", cutoff_date))
  print(paste("MAE:", round(mae_seasonal, 2)))
  print(paste("RMSE:", round(rmse_seasonal, 2)))
  
  ## adding weekly errors up for total errors to use for graphs/charts
  total_mae <- total_mae + mae_seasonal
  total_mse <- total_mse + mse_seasonal
  weekly_mae[week_number] <- mae_seasonal
  weekly_rmse[week_number] <- rmse_seasonal
  week_number <- week_number + 1
}

## calculating average MAE/MSE 
## calculating RMSE 
mae_seasonal <- total_mae / length(forecast_periods)
mse_seasonal <- total_mse / length(forecast_periods)
rmse_seasonal <- mse_seasonal^0.5

print("Seasonal Naive: October-December 2011")
print("Forecast horizon: 8 weeks")
print(paste("MAE:", round(mae_seasonal, 2)))
print(paste("RMSE:", round(rmse_seasonal, 2)))

## visulizations 
mae_graph <- data.frame(Test_Week = 1:13, MAE = weekly_mae)
print(ggplot(mae_graph, aes(x = Test_Week, y = MAE)) +
        geom_line() +
        labs(title = "Seasonal Naive MAE: October-December 2011",
             x = "Test Weeks", y = "MAE"))

rmse_graph <- data.frame(Test_Week = 1:13, RMSE = weekly_rmse)
print(ggplot(rmse_graph, aes(x = Test_Week, y = RMSE)) +
        geom_line() +
        labs(title = "Seasonal Naive RMSE: October-December 2011",
             x = "Test Weeks", y = "RMSE"))

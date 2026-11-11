## import libraries
import os
import pandas as pd
import matplotlib.pyplot as plt

## load dataset and confirm loading correctly
def load_data(file_name="Walmart.csv"):
    print("Loading data...")
    print(f"File path: {os.path.abspath(file_name)}")
    df = pd.read_csv(file_name)
    print(f"Dataset shape: {df.shape}")
    print(df.head())
    return df

## convert dates
def prepare_data(df):
    print("\nConvert date...")
    df["Date"] = pd.to_datetime(df["Date"], dayfirst=True)
    df["Year"] = df["Date"].dt.year
    df["Month"] = df["Date"].dt.month
    df["WeekOfYear"] = df["Date"].dt.isocalendar().week.astype(int)
    return df

## check for missing values and print if missing
def check_missing_values(df):
    print("\n Missing Values Summary ")
    missing = df.isna().sum()
    print(missing[missing > 0])

## show weekly sales stats
def basic_descriptives(df):
    print("\n Weekly Sales Descriptive Statistics ")
    print(df["Weekly_Sales"].describe())

## compare holiday week sales vs non-holiday week sales
def analyze_holidays(df):
    print("\n Holiday vs. Non-Holiday Average Sales ")
    holiday_sales = df.groupby("Holiday_Flag")["Weekly_Sales"].mean()
    print(holiday_sales)

## show chart of holiday week sales vs non-holiday comparison
    plt.figure()
    holiday_sales.plot(kind="bar")
    plt.title("Average Weekly Sales: Holiday vs. Non-Holiday")
    plt.xlabel("Holiday Flag (0 = No, 1 = Yes)")
    plt.ylabel("Average Weekly Sales")
    plt.tight_layout()
    plt.show()

## average weekly sales per month
def analyze_monthly_seasonality(df):
    print("\n Average Weekly Sales by Month ")
    month_sales = df.groupby("Month")["Weekly_Sales"].mean().sort_index()
    print(month_sales)

## chart of weekly sales per month 
    plt.figure()
    month_sales.plot(kind="bar")
    plt.title("Average Weekly Sales by Month")
    plt.xlabel("Month (1-12)")
    plt.ylabel("Average Weekly Sales ($)")
    plt.tight_layout()
    plt.show()

## average weekly sales for each store sorted 
def analyze_stores(df):
    print("\n Average Weekly Sales by Store ")
    store_sales = df.groupby("Store")["Weekly_Sales"].mean().sort_values(ascending=False)
    print(store_sales)

## show chart of weekly sales by store
    plt.figure()
    store_sales.plot(kind="bar")
    plt.title("Average Weekly Sales by Walmart Store")
    plt.xlabel("Store")
    plt.ylabel("Average Weekly Sales")
    plt.tight_layout()
    plt.show()

## average weekly sales for all stores
def analyze_weekly_trends(df):
    print("\n Average Weekly Sales Over Time ")
    weekly_sales = df.groupby("Date")["Weekly_Sales"].mean().sort_index()
    print(weekly_sales)

    plt.figure()
    weekly_sales.plot()
    plt.title("Average Weekly Sales Across Stores")
    plt.xlabel("Week Ending")
    plt.ylabel("Average Weekly Sales")
    plt.tight_layout()
    plt.show()

## average weekly sales during holiday period 
def analyze_2011_holiday_period(df):
    print("\n Average Weekly Sales: October-December 2011")
    holiday_period = df[(df["Date"] >= "2011-10-07") & (df["Date"] <= "2011-12-30")]
    weekly_sales = holiday_period.groupby("Date")["Weekly_Sales"].mean().sort_index()
    print(weekly_sales)

    plt.figure()
    weekly_sales.plot()
    plt.title("Average Weekly Sales")
    plt.xlabel("Week Ending")
    plt.ylabel("Average Weekly Sales")
    plt.tight_layout()
    plt.show()

## save new CSV file 
def save_cleaned_data(df, output_file="Walmart_prepared_week3.csv"):
    print(f"\nSaving prepared dataset: {os.path.abspath(output_file)}")
    df.to_csv(output_file, index=False)
    print("File saved.")


def main():
    ## load dataset
    df = load_data()

    ## prepare dates
    df = prepare_data(df)

    ## check for missing values and show basic stats
    check_missing_values(df)
    basic_descriptives(df)

    ## charts for EDA
    analyze_holidays(df)
    analyze_monthly_seasonality(df)
    analyze_stores(df)
    analyze_weekly_trends(df)
    analyze_2011_holiday_period(df)

    ## save new CSV
    save_cleaned_data(df)


if __name__ == "__main__":
    main()

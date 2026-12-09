import matplotlib.pyplot as plt
from matplotlib.widgets import RadioButtons

## create list of models
models = [
    "Seasonal Naive",
    "Random Forest",
    "Linear Regression",
    "ARIMA",
    "Exponential Smoothing"
]

## forecasting model results
results = {
    "Overall": {
        "MAE": [70054.38, 82243.81, 162791.40, 187595.15, 187960.97],
        "RMSE": [96953.17, 123583.69, 293117.92, 335506.91, 331319.86],
        "MAPE": [6.65, 6.87, 12.68, 13.18, 13.30]
    },
    "Thanksgiving Week": {
        "MAE": [56174.27, 153943.11, 405292.51, 520716.31, 529631.44],
        "RMSE": [81188.74, 205862.85, 482292.53, 619583.30, 628566.24],
        "MAPE": [4.39, 9.22, 25.51, 31.63, 32.09]
    },
    "Pre-Christmas Week": {
        "MAE": [107059.71, 151845.83, 662264.90, 706576.26, 692318.45],
        "RMSE": [145095.08, 197894.73, 801733.87, 851268.31, 833896.53],
        "MAPE": [6.58, 9.27, 34.54, 36.70, 35.86]
    }
}

selected_metric = "MAPE"
selected_period = "Overall"

## format values
def format_value(metric, value):
    if metric == "MAPE":
        return f"{value:.2f}%"
    return f"${value:,.0f}"

## create dashboard
fig = plt.figure(figsize=(14, 8))
fig.suptitle("Walmart Holiday Sales Forecasting Dashboard", fontsize=17, fontweight="bold", y=0.97)
fig.text(0.5, 0.925, "45 stores  |  8-week forecasting horizon  |  October-December 2011", ha="center", fontsize=10)

## create dashboard areas
metric_area = fig.add_axes([0.04, 0.62, 0.15, 0.17])
period_area = fig.add_axes([0.04, 0.35, 0.15, 0.17])
chart_area = fig.add_axes([0.32, 0.44, 0.63, 0.36])
table_area = fig.add_axes([0.25, 0.14, 0.71, 0.20])
table_area.axis("off")

## add labels for selectors
fig.text(0.04, 0.81, "Accuracy metric", fontsize=11, fontweight="bold")
fig.text(0.04, 0.54, "Testing period", fontsize=11, fontweight="bold")

## create buttons for selectors
metric_buttons = RadioButtons(metric_area, ("MAE", "RMSE", "MAPE"), active=2)
period_buttons = RadioButtons(period_area, ("Overall", "Thanksgiving Week", "Pre-Christmas Week"), active=0)

## create function to update dashboard 
def update_dashboard():
    ## update bar graph for the selected metric and testing period
    values = results[selected_period][selected_metric]
    chart_area.clear()
    bars = chart_area.barh(models, values)
    bars[0].set_color("tab:green")
    chart_area.invert_yaxis()
    chart_area.set_xlim(0, max(values) * 1.25)
    chart_area.set_title(f"{selected_metric} Comparison - {selected_period}")
    chart_area.set_xlabel("Error (%)" if selected_metric == "MAPE" else "Error ($)")
    chart_area.grid(axis="x", alpha=0.2)
    chart_area.set_axisbelow(True)
    
    ## add value labels to the bars
    for bar, value in zip(bars, values):
        chart_area.text(value + max(values) * 0.02,
                        bar.get_y() + bar.get_height() / 2,
                        format_value(selected_metric, value),
                        va="center", fontsize=9)

    ## create results table with all three metrics 
    table_area.clear()
    table_area.axis("off")
    table_data = []
    for i, model in enumerate(models):
        table_data.append([
            model,
            format_value("MAE", results[selected_period]["MAE"][i]),
            format_value("RMSE", results[selected_period]["RMSE"][i]),
            format_value("MAPE", results[selected_period]["MAPE"][i])
        ])
    
    ## create table in the table area
    table = table_area.table(cellText=table_data,
                             colLabels=["Model", "MAE", "RMSE", "MAPE"],
                             colWidths=[0.34, 0.22, 0.22, 0.16],
                             cellLoc="center", loc="center")
    table.auto_set_font_size(False)
    table.set_fontsize(9)
    table.scale(1, 1.25)
    for column in range(4):
        table[(0, column)].set_text_props(weight="bold")
        table[(1, column)].set_facecolor("#e6f3e6")

    fig.canvas.draw_idle()

## create functions for button clicks
def choose_metric(label):
    global selected_metric
    selected_metric = label
    update_dashboard()

def choose_period(label):
    global selected_period
    selected_period = label
    update_dashboard()

## connect button clicks to functions
metric_buttons.on_clicked(choose_metric)
period_buttons.on_clicked(choose_period)
update_dashboard()

## add recommendation to dashboard
fig.text(0.5, 0.075,
         "Recommendation: Seasonal Naive had the lowest overall error and performed best during the major holiday sales peaks.",
         ha="center", fontsize=10, fontweight="bold")
fig.text(0.5, 0.045,
         "Lower errors are better. Thanksgiving Week = Nov 25, 2011; Pre-Christmas Week = Dec 23, 2011.",
         ha="center", fontsize=9)

## show dashboard   
plt.show()
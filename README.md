# ARIMA Stock Price Prediction

This repository contains R scripts for predicting stock prices using ARIMA (AutoRegressive Integrated Moving Average) models. The focus is on forecasting the next 25 trading days with uncertainty quantification through simulations.

## Features

- **Price Prediction**: Forecast stock prices using ARIMA with automatic model selection.
- **Window Evaluation**: Assess optimal training window sizes by backtesting RMSE.
- **Visualizations**: Plots include forecasts, confidence intervals, moving averages, Bollinger bands, and simulation distributions.
- **Simulations**: Generate multiple future trajectories to understand prediction uncertainty.

## Scripts

- `arima_prediction.R`: Main script for predicting stock prices and generating plots.
- `arima_window_evaluation.R`: Script to evaluate different window sizes for model training.

## Usage

### Prediction

```r
source("arima_prediction.R")
result <- predict_stock_arima("PETR4.SA", window_days = 360)
```

### Window Evaluation

```r
source("arima_window_evaluation.R")
results <- evaluate_arima_windows("PETR4.SA")
```

## Requirements

Install the following R packages:

```r
install.packages(c("quantmod", "forecast", "tidyverse", "ggplot2", "gridExtra", "TTR", "lubridate", "Metrics"))
```

## Methodology

- **Data**: Stock prices from Yahoo Finance.
- **Model**: ARIMA selected automatically using `auto.arima`.
- **Forecast**: 25-day ahead predictions with 80% and 95% confidence intervals.
- **Simulations**: 1000 Monte Carlo simulations of future paths.
- **Evaluation**: RMSE calculation on historical sliding windows.

## Example Output

- Forecast plot with historical data, predictions, and technical indicators.
- Boxplot of simulated prices at the 25th day.

## Stocks Tested

- PETR4.SA (Petrobras)
- VALE3.SA (Vale)
- ITUB4.SA (Itaú Unibanco)

## Notes

- Predictions are for educational purposes only.
- Past performance does not guarantee future results.
- Adjust window sizes based on evaluation results for better accuracy.

## Contributing

Feel free to submit issues or pull requests for improvements.
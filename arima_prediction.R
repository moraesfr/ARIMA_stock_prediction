# ARIMA Stock Price Prediction
# This script predicts stock prices for the next 25 trading days using ARIMA models
# Includes simulations, visualizations with moving averages and Bollinger bands

# Load required packages
if (!require(quantmod)) install.packages("quantmod")
if (!require(forecast)) install.packages("forecast")
if (!require(tidyverse)) install.packages("tidyverse")
if (!require(ggplot2)) install.packages("ggplot2")
if (!require(gridExtra)) install.packages("gridExtra")
if (!require(TTR)) install.packages("TTR")
if (!require(lubridate)) install.packages("lubridate")

library(quantmod)
library(forecast)
library(tidyverse)
library(ggplot2)
library(gridExtra)
library(TTR)
library(lubridate)

# Function to predict stock prices with ARIMA
predict_stock_arima <- function(ticker, window_days = 360, forecast_days = 25, n_simulations = 1000) {
  cat("Analyzing:", ticker, "\n")

  # Fetch data (last 2 years)
  data <- suppressWarnings(getSymbols(ticker, auto.assign = FALSE, from = Sys.Date() - years(2)))
  price <- Cl(data)
  colnames(price) <- "close"

  # Use recent data for plotting (last 60 days)
  recent_price <- tail(price, 60)
  dates <- index(recent_price)
  values <- as.numeric(recent_price)

  # Fit ARIMA on the specified window
  model_data <- tail(price, window_days)
  model <- auto.arima(model_data)

  # Forecast next 25 days
  forecast <- forecast(model, h = forecast_days)

  # Simulate 1000 trajectories
  simulations <- replicate(n_simulations, {
    sim <- simulate(model, nsim = forecast_days, future = TRUE)
    as.numeric(sim)
  })

  # Data for plotting
  plot_df <- data.frame(
    date = c(dates, seq(max(dates) + 1, by = 1, length.out = forecast_days)),
    price = c(values, rep(NA, forecast_days)),
    mean = c(rep(NA, length(dates)), as.numeric(forecast$mean)),
    lower = c(rep(NA, length(dates)), as.numeric(forecast$lower[,2])),
    upper = c(rep(NA, length(dates)), as.numeric(forecast$upper[,2]))
  )

  # Moving average and Bollinger bands (for observed data)
  ma <- SMA(recent_price, n = 20)
  sd <- runSD(recent_price, n = 20)
  bb_upper <- ma + 2 * sd
  bb_lower <- ma - 2 * sd

  bb_df <- data.frame(
    date = dates,
    ma = as.numeric(ma),
    bb_upper = as.numeric(bb_upper),
    bb_lower = as.numeric(bb_lower)
  ) %>% drop_na()

  # Main plot
  p1 <- ggplot(plot_df, aes(x = date)) +
    geom_line(aes(y = price), color = "black") +
    geom_line(aes(y = mean), color = "red", linetype = "dashed") +
    geom_ribbon(aes(ymin = lower, ymax = upper), fill = "red", alpha = 0.2) +
    geom_vline(xintercept = min(plot_df$date[is.na(plot_df$price)]), linetype = "dotted", color = "blue") +
    geom_line(data = bb_df, aes(x = date, y = ma), color = "blue") +
    geom_line(data = bb_df, aes(x = date, y = bb_upper), color = "blue", linetype = "dotted") +
    geom_line(data = bb_df, aes(x = date, y = bb_lower), color = "blue", linetype = "dotted") +
    ggtitle(paste("ARIMA Forecast for", ticker)) +
    xlab("Date") + ylab("Price") + theme_minimal()

  # Boxplot of 25th day simulations
  sim_25th <- simulations[forecast_days, ]
  box_df <- data.frame(value = sim_25th)

  p2 <- ggplot(box_df, aes(x = "", y = value)) +
    geom_boxplot(fill = "darkgreen", alpha = 0.4) +
    xlab("") + ylab("Price at 25th Day") + theme_minimal() +
    coord_flip()

  # Combine plots
  grid.arrange(p1, p2, nrow = 2, heights = c(3, 1))

  # Return forecast and simulations
  return(list(forecast = forecast, simulations = simulations))
}

# Example usage
# result <- predict_stock_arima("PETR4.SA", window_days = 360)
# ARIMA Window Evaluation
# This script evaluates different window sizes for ARIMA models by computing RMSE on historical data

# Load required packages
if (!require(quantmod)) install.packages("quantmod")
if (!require(forecast)) install.packages("forecast")
if (!require(ggplot2)) install.packages("ggplot2")
if (!require(Metrics)) install.packages("Metrics")
if (!require(dplyr)) install.packages("dplyr")

library(quantmod)
library(forecast)
library(ggplot2)
library(Metrics)
library(dplyr)

# Function to evaluate ARIMA windows
evaluate_arima_windows <- function(ticker, windows = c(60, 120, 240, 360), forecast_horizon = 25, step = 5) {
  message("Downloading data for: ", ticker)
  data <- getSymbols(ticker, auto.assign = FALSE, from = "2015-01-01")
  data <- na.omit(Cl(data))

  results <- list()

  for (window in windows) {
    rmse_values <- c()

    # Sliding window evaluation
    for (i in seq(window, nrow(data) - forecast_horizon - 1, by = step)) {
      train <- data[(i - window + 1):i]
      test <- data[(i + 1):(i + forecast_horizon)]

      if (length(train) < window || length(test) < forecast_horizon) next

      model <- tryCatch(auto.arima(train), error = function(e) NULL)

      if (!is.null(model)) {
        pred <- forecast(model, h = forecast_horizon)

        if (length(test) == length(pred$mean)) {
          rmse_val <- rmse(as.numeric(test), as.numeric(pred$mean))
          rmse_values <- c(rmse_values, rmse_val)
        }
      }
    }

    avg_rmse <- mean(rmse_values, na.rm = TRUE)
    results[[as.character(window)]] <- avg_rmse
  }

  results_df <- data.frame(
    Window = as.numeric(names(results)),
    RMSE = unlist(results)
  )

  # Plot RMSE vs Window
  p <- ggplot(results_df, aes(x = Window, y = RMSE)) +
    geom_line(color = "blue", size = 1.2) +
    geom_point(size = 3) +
    labs(title = paste("ARIMA Window Evaluation for", ticker),
         x = "Window Size (days)",
         y = "Average RMSE") +
    theme_minimal()

  ggsave(paste0(ticker, "_window_evaluation.png"), p, width = 8, height = 5)

  return(results_df)
}

# Example usage
# evaluate_arima_windows("PETR4.SA")
library(uPlot)

# Default slider
uPlot(eco2mix[, c("datetime", "consumption")], use_gzipped_json = TRUE) |>
  uRangeSelector()

# Initial range and custom colors
uPlot(temperatures) |>
  uRangeSelector(
    start = as.Date("2022-06-01"),
    end = as.Date("2022-08-31"),
    color = "#F28E2B",
    handle_color = "#B85F0E"
  )

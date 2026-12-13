library(uPlot)

data <- eco2mix[1:720, ]

# Synchronize cursor and zoom of several charts,
# the range selector on the last chart zooms all charts
uPlot(data[, c("datetime", "consumption")], height = "250px") |>
  uSync(group = "eco2mix") |>
  uTooltip()
uPlot(data[, c("datetime", "nuclear", "wind", "solar")], height = "250px") |>
  uSync(group = "eco2mix") |>
  uTooltip() |>
  uRangeSelector()

library(uPlot)

# Default tooltip
uPlot(eco2mix[1:168, c("datetime", "consumption", "nuclear", "wind")]) |>
  uTooltip()

# Custom date format, values sorted and formatted with a unit
fmt_mw <- JS(
  "(u, v) => v == null ? '--' : new Intl.NumberFormat('fr-FR').format(v) + ' MW'"
)
uPlot(eco2mix[1:168, c("datetime", "consumption", "nuclear", "wind")]) |>
  uSeries("consumption", label = "Consumption", value = fmt_mw) |>
  uSeries("nuclear", label = "Nuclear", value = fmt_mw) |>
  uSeries("wind", label = "Wind", value = fmt_mw) |>
  uTooltip(
    date_format = "{DD}/{MM} at {HH}:{mm}",
    sort = "desc",
    hide_legend = TRUE
  )

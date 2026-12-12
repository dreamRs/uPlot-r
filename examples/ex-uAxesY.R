library(uPlot)

# Hide y-axis
uPlot(eco2mix[1:150, c(1, 2, 6)]) |>
  uAxesY(
    show = FALSE
  )

# y-axis on right
uPlot(eco2mix[1:150, c(1, 2, 6)]) |>
  uAxesY(
    side = 1
  )


# label + style
uPlot(eco2mix[1:150, c(1, 2, 6)]) |>
  uAxesY(
    label = "Y Axis",
    border = list( # axis line
      show = TRUE,
      stroke = "red"
    ),
    ticks = list( # axis ticks
      show = TRUE,
      stroke = "blue"
    ),
    stroke = "green" # label color
  )


# don't show grid
uPlot(eco2mix[1:150, c(1, 2, 6)]) |>
  uAxesY(
    grid = list(
      show = FALSE
    )
  )

# grid style
uPlot(eco2mix[1:150, c(1, 2, 6)]) |>
  uAxesY(
    grid = list(
      stroke = "#000",
      width = 5,
      dash = c(4, 2)
    )
  )


# Second y-axis on the right for a series
uPlot(eco2mix[1:150, c("datetime", "consumption", "wind")]) |>
  uSeries("wind", scale = "y2") |>
  uAxesY(label = "Consumption (MW)") |>
  uAxesY(
    scale = "y2",
    side = 1,
    label = "Wind (MW)",
    grid = list(show = FALSE)
  )

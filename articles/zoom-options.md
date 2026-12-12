# Zoom options

``` r

library(uPlot)
```

By default, select an area with the mouse to zoom on the x-axis, and
double-click to reset the zoom.

## X only (default)

``` r

uPlot(temperatures[, c(1, 2)], use_gzipped_json = TRUE)
```

## Y only

``` r

uPlot(temperatures[, c(1, 2)], use_gzipped_json = TRUE) |>
  uCursor(
    drag = list(y = TRUE, x = FALSE)
  )
```

## X or Y (adaptive)

``` r

uPlot(temperatures[, c(1, 2)], use_gzipped_json = TRUE) |>
  uCursor(
    drag = list(y = TRUE, x = TRUE, uni = JS("Infinity"))
  )
```

## X or Y (omni)

``` r

uPlot(temperatures[, c(1, 2)], use_gzipped_json = TRUE) |>
  uCursor(
    drag = list(y = TRUE, x = TRUE)
  )
```

## Disable zoom

``` r

uPlot(temperatures[, c(1, 2)]) |>
  uCursor(
    drag = list(x = FALSE, y = FALSE)
  )
```

## Fixed range

Use the `range` option of a scale to set its limits:

``` r

uPlot(temperatures[, c(1, 2)]) |>
  uOptions(
    scales = list(
      y = list(range = c(-10, 40))
    )
  )
```

Or set the initial zoom when the chart is created:

``` r

uPlot(temperatures[, c(1, 2)]) |>
  uOptions(
    hooks = list(
      ready = list(JS(
        "u => u.setScale('x', {min: Date.UTC(2022, 5, 1) / 1000, max: Date.UTC(2022, 7, 31) / 1000})"
      ))
    )
  )
```

## Wheel Zoom & Drag

Zoom with the mouse wheel, and move along the x-axis by clicking with
the middle button (wheel) and dragging:

``` r

uPlot(
  data = temperatures[, c(1, 2)],
  use_gzipped_json = TRUE
) |> 
  uOptions(
    plugins = list(
      JS("wheelZoomPlugin({factor: 0.75})")
    )
  )
```

## Range selector

``` r

# main chart
uPlot(data = temperatures[, c(1, 2)]) |>
  uCursor(
    sync = list(
      key = "mysynckey"
    )
  )

# ranger chart
uPlot(
  height = "85px",
  data = temperatures[, c(1, 2)],
  options = list(
    legend = list(show = FALSE)
  )
) |>
  uCursor(
    drag = list(
      setScale = FALSE,
      x = TRUE,
      y = FALSE
    ),
    sync = list(
      key = "mysynckey"
    )
  ) |>
  uAxesX(show = FALSE) |>
  uAxesY(
    stroke = "#FFFFFF",
    grid = list(show = FALSE),
    ticks = list(show = FALSE)
  )
```

Select an area in the bottom chart to zoom on the main chart.

## Zoom in Shiny

In a Shiny application, use
[`uSetScale()`](https://dreamrs.github.io/uplot/reference/uSetScale.md)
with a proxy to zoom programmatically, e.g. from a date range input:

``` r

library(shiny)
library(uPlot)

ui <- fluidPage(
  dateRangeInput("range", "Period:", start = "2022-06-01", end = "2022-08-31"),
  uPlotOutput("chart")
)

server <- function(input, output, session) {
  output$chart <- renderUPlot({
    uPlot(temperatures[, c(1, 2)])
  })
  observeEvent(input$range, {
    uProxy("chart") |>
      uSetScale(min = input$range[1], max = input$range[2], scaleKey = "x")
  }, ignoreInit = TRUE)
}

shinyApp(ui, server)
```

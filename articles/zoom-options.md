# Zoom options

``` r

library(uPlot)
```

By default, select an area with the mouse to zoom on the x-axis, and
double-click to reset the zoom.

## X only (default)

``` r

uPlot(temperatures[, c(1, 2)])
```

## Y only

``` r

uPlot(temperatures[, c(1, 2)]) |>
  uCursor(
    drag = list(y = TRUE, x = FALSE)
  )
```

## X or Y (adaptive)

``` r

uPlot(temperatures[, c(1, 2)]) |>
  uCursor(
    drag = list(y = TRUE, x = TRUE, uni = JS("Infinity"))
  )
```

## X or Y (omni)

``` r

uPlot(temperatures[, c(1, 2)]) |>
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

uPlot(data = temperatures[, c(1, 2)]) |> 
  uOptions(
    plugins = list(
      JS("wheelZoomPlugin({factor: 0.75})")
    )
  )
```

## Range selector

Add a slider below the chart with
[`uRangeSelector()`](https://dreamrs.github.io/uPlot-r/reference/uRangeSelector.md):
drag the handles to resize the selection, drag the selection to move it,
click on the slider to center the selection and double-click to reset.
The slider is synchronized with the other zoom actions.

``` r

uPlot(eco2mix[, c("datetime", "consumption")]) |>
  uRangeSelector(
    start = as.POSIXct("2026-01-01"),
    end = as.POSIXct("2026-01-31")
  )
```

## Range selector with a second chart

A second chart can also be used to select the range, with synchronized
cursors (see also
[`vignette("synchronization")`](https://dreamrs.github.io/uPlot-r/articles/synchronization.md)
to use
[`uRangeSelector()`](https://dreamrs.github.io/uPlot-r/reference/uRangeSelector.md)
with several charts):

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
[`uSetScale()`](https://dreamrs.github.io/uPlot-r/reference/uSetScale.md)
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
      uSetScale(min = input$range[1], max = input$range[2], scale = "x")
  }, ignoreInit = TRUE)
}

shinyApp(ui, server)
```

The range of the x-axis displayed is sent back to Shiny in
`input$<outputId>_range` (here `input$chart_range`), after each zoom. It
has the same class as the x values (`POSIXct`, `Date` or `numeric`):

``` r

ui <- fluidPage(
  uPlotOutput("chart"),
  verbatimTextOutput("range")
)

server <- function(input, output, session) {
  output$chart <- renderUPlot({
    uPlot(temperatures[, c(1, 2)]) |>
      uRangeSelector()
  })
  output$range <- renderPrint({
    input$chart_range
  })
}

shinyApp(ui, server)
```

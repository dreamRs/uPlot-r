# Update chart series

Update chart series

## Usage

``` r
uSetSeries(uplot, series, show = NULL, focus = NULL)

uAddSeries(uplot, index, ...)

uDelSeries(uplot, series)
```

## Arguments

- uplot:

  Chart created with
  [`uPlot()`](https://dreamrs.github.io/uPlot-r/reference/uPlot.md) or
  [`uProxy()`](https://dreamrs.github.io/uPlot-r/reference/uProxy.md).

- series:

  Name (column's name in data) or index of the series (the first series,
  index 1, is the x-axis).

- show, focus:

  Toggles series visibility or focus.

- index:

  Position of the new series (index 1 is the x-axis).

- ...:

  Options for the series, see
  [`uSeries()`](https://dreamrs.github.io/uPlot-r/reference/uSeries.md).

## Value

An `htmlwidget` object of class `"uPlot"` or a `uProxy` object.

## Examples

``` r
# Toggle visibility with Proxy --------------------------------------------

library(shiny)
library(uPlot)

ui <- fluidPage(
  tags$h3("uPlot update series with proxy"),
  fluidRow(
    column(
      width = 4,
      checkboxGroupInput(
        inputId = "series",
        label = "Show series",
        choices = names(eco2mix)[-c(1, 2)],
        selected = "fuel"
      )
    ),
    column(
      width = 8,
      uPlotOutput(outputId = "plot", height = "500px")
    )
  )
)

server <- function(input, output, session) {

  output$plot <- renderUPlot({
    uPlot(data = eco2mix[1:1500, -2]) |>
      uSeries(series = "fuel", show = TRUE) |>
      uSeries(series = "coal", show = FALSE) |>
      uSeries(series = "gas", show = FALSE) |>
      uSeries(series = "nuclear", show = FALSE) |>
      uSeries(series = "wind", show = FALSE) |>
      uSeries(series = "solar", show = FALSE) |>
      uSeries(series = "hydraulic", show = FALSE) |>
      uSeries(series = "pumping", show = FALSE) |>
      uSeries(series = "bioenergies", show = FALSE)
  })

  observeEvent(input$series, {
    for (series in names(eco2mix)[-c(1, 2)]) {
      uProxy("plot") |>
        uSetSeries(
          series = series, # series can be targeted by name or by index
          show = series %in% input$series
        )
    }
  }, ignoreInit = TRUE, ignoreNULL = FALSE)

}

if (interactive())
  shinyApp(ui, server)
# Toggle visibility with Proxy --------------------------------------------

library(shiny)
library(uPlot)

ui <- fluidPage(
  tags$h3("uPlot update series with proxy"),
  fluidRow(
    column(
      width = 4,
      textInput(
        inputId = "label",
        label = "Label:",
        value = "Consumption"
      ),
      selectInput(
        inputId = "stroke",
        label = "Stroke color:",
        choices = c("firebrick", "steelblue", "forestgreen", "goldenrod")
      ),
      actionButton("update", "Update plot")
    ),
    column(
      width = 8,
      uPlotOutput(outputId = "plot", height = "500px")
    )
  )
)

server <- function(input, output, session) {

  output$plot <- renderUPlot({
    uPlot(data = eco2mix[1:1500, c(1, 2)]) |>
      uSeries("consumption", label = "Consumption", stroke = "firebrick")
  })

  observeEvent(input$update, {
    uProxy("plot") |>
      # First delete existing series
      uDelSeries(series = 2) |>
      # Then add with new parameters
      uAddSeries(
        index = 2,
        label = input$label,
        stroke = input$stroke
      ) |>
      uRedraw(rebuild_paths = TRUE, recalc_axes = FALSE)
  })

}

if (interactive())
  shinyApp(ui, server)
```

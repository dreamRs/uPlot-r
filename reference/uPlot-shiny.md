# Shiny bindings for uPlot

Output and render functions for using uPlot within Shiny applications
and interactive Rmd documents.

## Usage

``` r
uPlotOutput(outputId, width = "100%", height = "400px")

renderUPlot(expr, env = parent.frame(), quoted = FALSE)
```

## Arguments

- outputId:

  output variable to read from

- width, height:

  Must be a valid CSS unit (like `"100%"`, `"400px"`, `"auto"`) or a
  number, which will be coerced to a string and have `"px"` appended.

- expr:

  An expression that generates an HTML widget (or a
  [promise](https://rstudio.github.io/promises/) of an HTML widget).

- env:

  The environment in which to evaluate `expr`.

- quoted:

  Is `expr` a quoted expression (with
  [`quote()`](https://rdrr.io/r/base/substitute.html))? This is useful
  if you want to save an expression in a variable.

## Value

`uPlotOutput()`: an output element to use in the UI of a Shiny
application, `renderUPlot()`: a render function to use in the server of
a Shiny application.

## Input value

The range of the x-axis currently displayed is available in the server
with `input$<outputId>_range`, e.g. `input$chart_range` for
`uPlotOutput("chart")`. It's a vector of length 2 (minimum and maximum),
of the same class as the x values in the data: `POSIXct` (with the same
time zone), `Date` (rounded to include the whole range) or `numeric`.
The value is updated when the chart is displayed and after each zoom
(mouse selection, double-click, range selector, wheel zoom,
[`uSetScale()`](https://dreamrs.github.io/uPlot-r/reference/uSetScale.md),
...), at most every 150 milliseconds.

## Examples

``` r
library(shiny)
library(uPlot)

ui <- fluidPage(
  fluidRow(
    column(
      width = 8,
      offset = 2,
      tags$h3("uPlot example"),
      selectInput(
        inputId = "variable",
        label = "Select variable to display:",
        choices = names(eco2mix)[-1]
      ),
      uPlotOutput(outputId = "plot")
    )
  )
)

server <- function(input, output, session) {
  output$plot <- renderUPlot({
    uPlot(
      data = eco2mix[, c("datetime", input$variable)],
      options = list(
        title = "Electricity consumption and production (2025 - 2026)"
      )
    ) |>
      uSeries(
        series = "datetime",
        label = "Datetime"
      ) |>
      uSeries(
        series = input$variable,
        label = paste(input$variable, "(MW)"),
        stroke = "#0174DF"
      )
  })
}

if (interactive())
  shinyApp(ui, server)
```

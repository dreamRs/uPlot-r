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

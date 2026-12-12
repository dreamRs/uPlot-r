# Proxy for uPlot

Proxy for uPlot

## Usage

``` r
uProxy(shinyId, session = shiny::getDefaultReactiveDomain())
```

## Arguments

- shinyId:

  single-element character vector indicating the output ID of the chart
  to modify (if invoked from a Shiny module, the namespace will be added
  automatically).

- session:

  the Shiny session object to which the chart belongs; usually the
  default value will suffice.

## Value

A `uProxy` object.

## Examples

``` r
# setData with Proxy ------------------------------------------------------

library(shiny)
library(uPlot)

ui <- fluidPage(
  tags$h3("uPlot set data with proxy"),
  selectInput(
    inputId = "variable",
    label = "Energy source:",
    choices = names(eco2mix)[-c(1, 2)]
  ),
  uPlotOutput(outputId = "plot", height = "500px")
)

server <- function(input, output, session) {

  output$plot <- renderUPlot({
    uPlot(data = eco2mix[, c("datetime", "fuel")]) |>
      uSeries(series = "fuel", label = "Production (MW)", stroke = "blue")
  })

  observeEvent(input$variable, {
    uProxy("plot") |>
      uSetData(eco2mix[, c("datetime", input$variable)])
  }, ignoreInit = TRUE)

}

if (interactive())
  shinyApp(ui, server)
```

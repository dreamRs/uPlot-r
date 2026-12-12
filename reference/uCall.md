# Call any uPlot method

Low-level function to call a method of the uPlot instance (see
<https://github.com/leeoniya/uPlot/tree/master/docs#api>).

## Usage

``` r
uCall(proxy, method, ...)
```

## Arguments

- proxy:

  Proxy for a chart created with
  [`uProxy()`](https://dreamrs.github.io/uPlot-r/reference/uProxy.md).

- method:

  Name of the method to call, e.g. `"setData"` or `"setSelect"`.

- ...:

  Arguments passed to the method, in the order expected by uPlot.

## Value

A `uProxy` object.

## Examples

``` r
library(shiny)
library(uPlot)

ui <- fluidPage(
  tags$h3("uPlot proxy example"),
  fluidRow(
    column(
      width = 6,
      selectInput(
        inputId = "variable1",
        label = "Energy source:",
        choices = names(eco2mix)[-c(1, 2)]
      ),
      uPlotOutput(outputId = "plot1")
    ),
    column(
      width = 6,
      selectInput(
        inputId = "variable2",
        label = "Energy source:",
        choices = names(eco2mix)[-c(1, 2)]
      ),
      uPlotOutput(outputId = "plot2")
    )
  )
)

server <- function(input, output, session) {

  colors <- list(
    "bioenergies" = "#156956",
    "fuel" = "#80549f",
    "coal" = "#a68832",
    "solar" = "#d66b0d",
    "gas" = "#f20809",
    "wind" = "#72cbb7",
    "hydraulic" = "#2672b0",
    "nuclear" = "#e4a701",
    "pumping" = "#0e4269"
  )

  output$plot1 <- renderUPlot({
    uPlot::uPlot(
      data = list(
        as.numeric(eco2mix$datetime),
        eco2mix$fuel
      ),
      options = list(
        title = "Electricity production",
        series = list(
          list(label = "Time"),
          list(label = "Production (MW)", stroke = "blue")
        )
      )
    )
  })

  observeEvent(input$variable1, {
    session$sendCustomMessage(
      type = "uplot-setData",
      message = list(
        id = "plot1",
        data = list(
          as.numeric(eco2mix$datetime),
          eco2mix[[input$variable1]]
        )
      )
    )
  }, ignoreInit = TRUE)


  output$plot2 <- renderUPlot({
    uPlot::uPlot(
      data = list(
        as.numeric(eco2mix$datetime),
        eco2mix$fuel
      ),
      options = list(
        title = "Electricity production",
        series = list(
          list(label = "Time"),
          list(label = "Production (MW)", stroke = "blue")
        )
      )
    )
  })

  observeEvent(input$variable2, {
    uProxy("plot2") |>
      uCall(
        "setData",
        list(
          as.numeric(eco2mix$datetime),
          eco2mix[[input$variable2]]
        )
      )
  }, ignoreInit = TRUE)

}

if (interactive()) {
  shinyApp(ui, server)
}
```

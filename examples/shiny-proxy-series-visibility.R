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

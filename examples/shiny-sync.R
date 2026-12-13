# Synchronized charts in Shiny -------------------------------------------

library(shiny)
library(uPlot)

sources <- c("nuclear", "hydraulic", "wind", "solar", "gas", "bioenergies")

ui <- fluidPage(
  tags$h3("Electricity in France"),
  fluidRow(
    column(
      width = 4,
      dateRangeInput(
        inputId = "period",
        label = "Zoom on period:",
        start = "2025-01-01",
        end = "2025-01-31"
      )
    ),
    column(
      width = 4,
      selectInput(
        inputId = "source",
        label = "Production source:",
        choices = sources
      )
    )
  ),
  uPlotOutput(outputId = "consumption", height = "250px"),
  uPlotOutput(outputId = "production", height = "250px"),
  uPlotOutput(outputId = "overview", height = "220px")
)

server <- function(input, output, session) {

  output$consumption <- renderUPlot({
    uPlot(eco2mix[, c("datetime", "consumption")]) |>
      uSeries("consumption", label = "Consumption (MW)", stroke = "#424242") |>
      uSync(group = "eco2mix") |>
      uTooltip(date_format = "{DD}/{MM}/{YYYY} {HH}:{mm}")
  })

  # Rendered only once: the source is updated with a proxy,
  # so the chart is not recreated
  output$production <- renderUPlot({
    uPlot(eco2mix[, c("datetime", "nuclear")]) |>
      uSeries(2, label = "Production (MW)", stroke = "#2F6FB3") |>
      uSync(group = "eco2mix") |>
      uTooltip(date_format = "{DD}/{MM}/{YYYY} {HH}:{mm}")
  })

  # All sources, with legend displayed as a tooltip
  # and a range selector to zoom on all charts
  output$overview <- renderUPlot({
    uPlot(eco2mix[, c("datetime", sources)]) |>
      uColors(
        nuclear = "#e4a701", hydraulic = "#2672b0", wind = "#72cbb7",
        solar = "#d66b0d", gas = "#f20809", bioenergies = "#156956"
      ) |>
      uOptions(plugins = list(JS("legendAsTooltipPlugin()"))) |>
      uSync(group = "eco2mix") |>
      uRangeSelector(
        start = as.POSIXct("2025-01-01"),
        end = as.POSIXct("2025-01-31")
      )
  })

  # Change production source without recreating the chart
  observeEvent(input$source, {
    uProxy("production") |>
      uSetData(eco2mix[, c("datetime", input$source)])
  }, ignoreInit = TRUE)

  # Zoom on a period: applied to the whole group
  observeEvent(input$period, {
    uProxy("consumption") |>
      uSetScale(
        min = as.POSIXct(input$period[1]),
        max = as.POSIXct(input$period[2] + 1)
      )
  }, ignoreInit = TRUE)

}

if (interactive())
  shinyApp(ui, server)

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
        start = as.POSIXct("2025-01-01", tz = "Europe/Paris"),
        end = as.POSIXct("2025-02-01", tz = "Europe/Paris")
      )
  })

  # Change production source without recreating the chart
  observeEvent(input$source, {
    uProxy("production") |>
      uSetData(eco2mix[, c("datetime", input$source)])
  }, ignoreInit = TRUE)

  # Zoom on the period selected: applied to the whole group
  from_chart <- reactiveVal(NULL)
  observeEvent(input$period, {
    # ignore the update made below from the chart
    if (isTRUE(all(input$period == from_chart()))) return()
    uProxy("consumption") |>
      uSetScale(
        min = as.POSIXct(format(input$period[1]), tz = "Europe/Paris"),
        max = as.POSIXct(format(input$period[2] + 1), tz = "Europe/Paris")
      )
  }, ignoreInit = TRUE)

  # Update the period when zooming in the charts:
  # input$<outputId>_range contains the range of the x-axis displayed
  observeEvent(input$consumption_range, {
    range <- input$consumption_range
    dates <- as.Date(c(range[1], range[2] - 1), tz = "Europe/Paris")
    from_chart(dates)
    updateDateRangeInput(session, "period", start = dates[1], end = dates[2])
  })

}

if (interactive())
  shinyApp(ui, server)

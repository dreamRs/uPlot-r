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

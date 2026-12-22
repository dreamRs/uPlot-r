# Charts hidden when the application starts, in a bslib::page_navbar():
#  * rendered when their tab is displayed (default in Shiny)
#  * rendered while they are hidden (suspendWhenHidden = FALSE)
#  * included directly in the UI, without renderUPlot()
#  * updated with a proxy while they are hidden
#  * in nested tabs, in a closed accordion, in a conditionalPanel()

library(shiny)
library(bslib)
library(uPlot)

sources <- c("nuclear", "hydraulic", "wind", "solar", "gas")
colors <- c("#e4a701", "#2672b0", "#72cbb7", "#d66b0d", "#f20809")

# Production by sources during a month
get_production <- function(month) {
  eco2mix[format(eco2mix$datetime, "%Y-%m") == month, c("datetime", sources)]
}

ui <- page_navbar(
  title = "uPlot & bslib",
  id = "navbar",
  fillable = TRUE,
  sidebar = sidebar(
    selectInput(
      inputId = "month",
      label = "Month:",
      choices = format(seq(as.Date("2025-01-01"), by = "month", length.out = 12), "%Y-%m")
    ),
    helpText("Change the month, then go to another tab: hidden charts are updated too.")
  ),

  nav_panel(
    title = "Visible",
    card(
      full_screen = TRUE,
      card_header("Displayed at launch"),
      uPlotOutput("visible")
    )
  ),

  nav_panel(
    title = "Hidden",
    layout_columns(
      col_widths = c(6, 6, 12),
      # without it, the height of each row depends on the charts it contains
      row_heights = c(1, 1),
      card(
        full_screen = TRUE,
        card_header("Rendered when the tab is displayed"),
        uPlotOutput("suspended")
      ),
      card(
        full_screen = TRUE,
        card_header("Rendered while hidden"),
        uPlotOutput("not_suspended")
      ),
      card(
        full_screen = TRUE,
        card_header("Included in the UI, without renderUPlot()"),
        uPlot(temperatures) |>
          uOptions(title = "Temperatures in 2022") |>
          uRangeSelector()
      )
    )
  ),

  nav_panel(
    title = "Proxy",
    card(
      full_screen = TRUE,
      card_header("Rendered once, then updated with a proxy (even if hidden)"),
      uPlotOutput("proxy")
    )
  ),

  nav_panel(
    title = "Nested tabs",
    navset_card_tab(
      id = "nested",
      full_screen = TRUE,
      nav_panel("Consumption", uPlotOutput("nested_consumption")),
      nav_panel("Temperatures", uPlotOutput("nested_temperatures"))
    )
  ),

  nav_panel(
    title = "Accordion & conditional",
    # charts have a fixed height here: no need to fill the page
    div(
      class = "overflow-auto",
      accordion(
        id = "accordion",
        open = FALSE,
        accordion_panel(
          title = "Open to display the chart",
          uPlotOutput("accordion_chart", height = "300px")
        )
      ),
      checkboxInput("show", "Show the chart in the conditionalPanel()", value = FALSE),
      conditionalPanel(
        condition = "input.show",
        uPlotOutput("conditional", height = "300px")
      )
    )
  )
)

server <- function(input, output, session) {

  production <- reactive(get_production(input$month))

  stacked_chart <- function(data) {
    chart <- uPlot(data, stacked = TRUE)
    for (i in seq_along(sources)) {
      chart <- uSeries(chart, sources[i], stroke = colors[i], fill = paste0(colors[i], "80"))
    }
    chart |>
      uAxesY(label = "Production (MW)") |>
      uTooltip(date_format = "{YYYY}-{MM}-{DD} {HH}:{mm}")
  }

  line_chart <- function(data) {
    uPlot(data) |>
      uAxesY(label = "Production (MW)") |>
      uTooltip() |>
      uRangeSelector()
  }

  output$visible <- renderUPlot(line_chart(production()))

  # Default: rendered when the tab is displayed for the first time
  output$suspended <- renderUPlot(line_chart(production()))

  # Rendered at launch, while the tab is hidden
  output$not_suspended <- renderUPlot(line_chart(production()))
  outputOptions(output, "not_suspended", suspendWhenHidden = FALSE)

  # The chart must exist to be updated with a proxy: render it at launch
  output$proxy <- renderUPlot(stacked_chart(isolate(production())))
  outputOptions(output, "proxy", suspendWhenHidden = FALSE)
  observeEvent(input$month, {
    uProxy("proxy") |>
      uSetData(production())
  }, ignoreInit = TRUE)

  output$nested_consumption <- renderUPlot({
    uPlot(eco2mix[, c("datetime", "consumption")]) |>
      uRangeSelector()
  })
  output$nested_temperatures <- renderUPlot({
    uPlot(temperatures) |>
      uTooltip()
  })
  outputOptions(output, "nested_temperatures", suspendWhenHidden = FALSE)

  output$accordion_chart <- renderUPlot(line_chart(production()))
  output$conditional <- renderUPlot(stacked_chart(production()))
  outputOptions(output, "conditional", suspendWhenHidden = FALSE)
}

if (interactive())
  shinyApp(ui, server)

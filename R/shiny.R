
#' Shiny bindings for uPlot
#'
#' Output and render functions for using uPlot within Shiny
#' applications and interactive Rmd documents.
#'
#' @section Input value:
#'  The range of the x-axis currently displayed is available in the server
#'  with `input$<outputId>_range`, e.g. `input$chart_range` for `uPlotOutput("chart")`.
#'  It's a vector of length 2 (minimum and maximum), of the same class as the
#'  x values in the data: `POSIXct` (with the same time zone), `Date` (rounded to
#'  include the whole range) or `numeric`. The value is updated when the chart is
#'  displayed and after each zoom (mouse selection, double-click, range selector,
#'  wheel zoom, [uSetScale()], ...), at most every 150 milliseconds.
#'
#' @inheritParams htmlwidgets::shinyWidgetOutput
#'
#' @return `uPlotOutput()`: an output element to use in the UI of a Shiny application,
#'  `renderUPlot()`: a render function to use in the server of a Shiny application.
#'
#' @name uPlot-shiny
#'
#' @importFrom htmlwidgets shinyWidgetOutput shinyRenderWidget
#'
#' @export
#'
#' @example examples/shiny-default.R
uPlotOutput <- function(outputId, width = "100%", height = "400px") {
  htmlwidgets::shinyWidgetOutput(outputId, "uPlot", width, height, package = "uPlot")
}

#' @inheritParams htmlwidgets::shinyRenderWidget
#' @rdname uPlot-shiny
#' @export
renderUPlot <- function(expr, env = parent.frame(), quoted = FALSE) {
  if (!quoted) { expr <- substitute(expr) } # force quoted
  htmlwidgets::shinyRenderWidget(expr, uPlotOutput, env, quoted = TRUE)
}

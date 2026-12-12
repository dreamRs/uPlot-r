#' @title uPlot
#'
#' @description Fast, memory-efficient Canvas 2D-based charts with Javascript library [µPlot](https://github.com/leeoniya/uPlot).
#'
#' @param data Data to plot as a `list` (must match `µPlot.js` expectations) or
#'  a `data.frame` where first column is the x-axis and the others the series to plot.
#' @param options Options to generate the plot.
#'  If no series options are provided, series are colored using the palette
#'  defined with `options(uPlot.palette = c(...))` (a default palette is used otherwise).
#' @param ... Additional arguments. Use `stacked = TRUE` to stack series.
#' @param encoding How data are sent to the browser:
#'  * `"auto"` (default): `"binary"` for large data (from 10,000 values), `"json"` otherwise.
#'  * `"json"`: data are serialized in JSON.
#'  * `"binary"`: numeric vectors are sent as binary arrays (encoded in base64), which is much
#'   faster to create in R and lighter for large data. Encoding is lossless: regularly spaced
#'   x values (e.g. hourly data) are sent as a start and a step only, and values with few
#'   decimals are stored as small integers (1, 2 or 4 bytes instead of 8).
#'  * `"gzip"`: gzipped JSON, see [jsonlite::as_gzjson_b64()].
#' @param use_gzipped_json Use [jsonlite::as_gzjson_b64()] to compress JSON data,
#'  same as `encoding = "gzip"`.
#' @param width,height A numeric input in pixels.
#' @param elementId Use an explicit element ID for the widget.
#'
#' @return An `htmlwidget` object of class `"uPlot"`.
#'
#' @importFrom htmlwidgets createWidget sizingPolicy
#' @importFrom jsonlite as_gzjson_b64
#'
#' @export
#'
#' @examples
#' uPlot::uPlot(
#'   data = list(
#'     as.numeric(eco2mix$datetime),
#'     eco2mix$consumption
#'   ),
#'   options = list(
#'     title = "Electricity consumption in France (2025 - 2026)",
#'     series = list(
#'       list(label = "Time"),
#'       list(label = "Consumption", stroke = "#088A08")
#'     )
#'   )
#' )
uPlot <- function(data = NULL,
                  options = list(),
                  ...,
                  encoding = c("auto", "json", "binary", "gzip"),
                  use_gzipped_json = FALSE,
                  width = NULL,
                  height = NULL,
                  elementId = NULL) {

  options <- as.list(options)
  encoding <- match.arg(encoding)
  if (isTRUE(use_gzipped_json))
    encoding <- "gzip"
  args <- list(...)
  stacked <- isTRUE(args$stacked)
  args$stacked <- NULL
  data <- as_uplot_data(data)
  series_nms <- attr(data, ".nms")
  if (is.null(options$series)) {
    options$series <- default_series(series_nms)
  }
  if (is.null(options$bands)) {
    options$bands <- list()
  }
  if (is.null(options$axes)) {
    options$axes <- list()
  }

  x <- list(
    config = c(
      list(
        data = encode_data(data, encoding = encoding),
        options = options
      ),
      args
    ),
    use_gzipped_json = identical(encoding, "gzip"),
    encoding = encoding,
    stacked = stacked,
    series_nms = series_nms
  )

  htmlwidgets::createWidget(
    name = "uPlot",
    x = x,
    width = width,
    height = height,
    package = "uPlot",
    elementId = elementId,
    sizingPolicy = htmlwidgets::sizingPolicy(
      defaultWidth = "100%",
      defaultHeight = "100%",
      viewer.defaultHeight = "100%",
      viewer.defaultWidth = "100%",
      knitr.figure = FALSE,
      knitr.defaultWidth = "100%",
      knitr.defaultHeight = "350px",
      browser.fill = TRUE,
      # viewer.suppress = TRUE,
      # browser.external = TRUE,
      padding = 5
    )
  )
}


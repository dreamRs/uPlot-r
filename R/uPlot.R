#' @title uPlot
#'
#' @description Fast, memory-efficient Canvas 2D-based charts with Javascript library [µPlot](https://github.com/leeoniya/uPlot).
#'
#' @param data Data to plot as a `list` (must match `µPlot.js` expectations) or
#'  a `data.frame` where first column is the x-axis and the others the series to plot.
#'  With a `data.frame`, the x-axis is a time scale only if the first column is a `Date` or a `POSIXct`.
#'  With a `list`, it's a time scale by default.
#'  Use `uOptions(scales = list(x = list(time = TRUE)))` (or `FALSE`) to change it.
#' @param options Options to generate the plot.
#'  If no series options are provided, series are colored using the palette
#'  defined with `options(uPlot.palette = c(...))` (a default palette is used otherwise).
#' @param ... Currently ignored, reserved for future use.
#' @param stacked Stack series: each series is drawn on top of the previous ones
#'  (set a `fill` color on series with [uSeries()] to display areas).
#' @param encoding How data are sent to the browser:
#'  * `"auto"` (default): `"binary"` for large data (from 10,000 values), `"json"` otherwise.
#'  * `"json"`: data are serialized in JSON.
#'  * `"binary"`: numeric vectors are sent as binary arrays (encoded in base64), which is much
#'   faster to create in R and lighter for large data. Encoding is lossless: regularly spaced
#'   x values (e.g. hourly data) are sent as a start and a step only, and values with few
#'   decimals are stored as small integers (1, 2 or 4 bytes instead of 8).
#'  * `"gzip"`: gzipped JSON, see [jsonlite::as_gzjson_b64()].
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
                  stacked = FALSE,
                  encoding = c("auto", "json", "binary", "gzip"),
                  width = NULL,
                  height = NULL,
                  elementId = NULL) {

  options <- as.list(options)
  encoding <- match.arg(encoding)
  stopifnot("'stacked' must be TRUE or FALSE" = isTRUE(stacked) || isFALSE(stacked))
  x_time <- get_x_time(data)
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
    config = list(
      data = encode_data(data, encoding = encoding),
      options = options
    ),
    encoding = encoding,
    stacked = stacked,
    series_nms = series_nms,
    x_type = attr(data, ".xtype") %||% get_x_type(NULL),
    x_time = x_time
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


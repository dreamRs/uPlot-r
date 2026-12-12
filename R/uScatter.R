
#' Create a scatter chart
#'
#' @param x Numeric vector to use on x-axis.
#' @param y Numeric vector to use on y-axis.
#' @param color A vector (same length as `x`) used to split points into several series,
#'  each one with its own color.
#' @param default_stroke Default stroke color to use if `color` is `NULL`.
#' @param label_x,label_y Labels for x and y axes.
#' @param encoding How data are sent to the browser: `"auto"` and `"json"` use JSON,
#'  `"gzip"` gzipped JSON (binary encoding is not available for scatter charts).
#' @inheritParams uPlot
#'
#' @details Scatter charts use uPlot "mode 2" (each series has its own x values),
#'  so some features are not available: [uTooltip()], [uRangeSelector()] and
#'  stacked series.
#'
#' @return An `htmlwidget` object of class `"uPlot"`.
#' @export
#'
#' @example examples/ex-uScatter.R
uScatter <- function(x,
                     y,
                     color = NULL,
                     default_stroke = "black",
                     label_x = NULL,
                     label_y = NULL,
                     options = list(),
                     encoding = c("auto", "json", "gzip"),
                     width = NULL,
                     height = NULL,
                     elementId = NULL) {
  encoding <- match.arg(encoding)
  if (is.null(label_x))
    label_x <- deparse1(substitute(x))
  if (is.null(label_y))
    label_y <- deparse1(substitute(y))
  stopifnot(
    "'x' must be numeric" = is.numeric(x),
    "'y' must be numeric" = is.numeric(y),
    "'x' and 'y' must have the same length" = length(x) == length(y)
  )
  if (is.null(color)) {
    groups <- list(seq_along(x))
    labels <- label_y
    strokes <- default_stroke
  } else {
    stopifnot("'color' must have the same length as 'x'" = length(color) == length(x))
    groups <- split(seq_along(x), color, drop = TRUE)
    labels <- names(groups)
    strokes <- get_palette(length(groups))
  }
  data <- c(
    list(NULL),
    lapply(groups, function(idx) list(I(x[idx]), I(y[idx])))
  )
  names(data) <- NULL

  options <- as.list(options)
  if (is.null(options$axes))
    options$axes <- list(list(), list())
  if (is.null(options$axes[[1]]$label))
    options$axes[[1]]$label <- label_x
  if (is.null(options$axes[[2]]$label))
    options$axes[[2]]$label <- label_y
  options$mode <- 2
  if (is.null(options$legend$show))
    options$legend$show <- !is.null(color)
  if (is.null(options$legend$live))
    options$legend$live <- FALSE
  if (is.null(options$scales$x$time))
    options$scales$x$time <- FALSE
  if (is.null(options$scales$y))
    options$scales$y <- list()
  series <- options$series
  if (length(series) < 1 || is.null(series[[1]]))
    series[[1]] <- list()
  for (i in seq_along(groups)) {
    user_opts <- if (length(series) >= i + 1 && !is.null(series[[i + 1]])) series[[i + 1]] else list()
    series[[i + 1]] <- modifyList(
      list(
        label = labels[i],
        stroke = strokes[i],
        paths = htmlwidgets::JS("drawPoints")
      ),
      user_opts
    )
  }
  options$series <- series
  uPlot(
    data = data,
    options = options,
    encoding = encoding,
    width = width,
    height = height,
    elementId = elementId
  )
}

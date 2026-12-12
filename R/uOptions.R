
#' Options for uPlot
#'
#' @param uplot Chart created with [uPlot()].
#' @param ... Options for the chart.
#'
#' @return An `htmlwidget` object of class `"uPlot"`.
#' @export
#'
#' @examples
#' uPlot(eco2mix[1:24, c(1, 2)]) |>
#'   uOptions(
#'     title = "Title for the chart"
#'   )
uOptions <- function(uplot, ...) {
  check_uplot(uplot)
  if (is.null(uplot$x$config$options))
    uplot$x$config$options <- list()
  uplot$x$config$options <- modifyList(
    x = uplot$x$config$options,
    val = drop_nulls(list(...))
  )
  return(uplot)
}



#' Series options
#'
#' @param uplot Chart created with [uPlot()].
#' @param series Name (column's name in data) or index of the series
#'  (the first series, index 1, is the x-axis).
#' @param label Label to display in legend.
#' @param stroke Stroke color of the line.
#' @param ... Other options.
#'
#' @return An `htmlwidget` object of class `"uPlot"`.
#' @export
#'
#' @importFrom utils modifyList
#'
#' @example examples/ex-uSeries.R
uSeries <- function(uplot, series, label = NULL, stroke = NULL, ...) {
  check_uplot(uplot)
  check_series(series)
  if (is.character(series)) {
    index <- find_series_index(uplot, series)
  } else {
    index <- as.integer(series)
  }
  opts_series <- uplot$x$config$options$series
  current <- if (index <= length(opts_series)) opts_series[[index]] else NULL
  if (is.null(current))
    current <- list()
  uplot$x$config$options$series[[index]] <- modifyList(
    x = current,
    val = drop_nulls(list(
      label = label,
      stroke = stroke,
      ...
    ))
  )
  return(uplot)
}


find_series_index <- function(uplot, name) {
  index <- which(uplot$x$series_nms == name)
  if (length(index) < 1)
    stop("series '", name, "' not found.", call. = FALSE)
  return(index)
}

check_series <- function(series) {
  stopifnot(
    "'series' must be a character or a numeric of length 1" = identical(length(series), 1L) && (is.character(series) || is.numeric(series))
  )
}




#' Series colors
#'
#' Allow to specify series colors in one call.
#'
#' @param uplot Chart created with [uPlot()].
#' @param ... Colors to attribute to each series.
#'
#' @return An `htmlwidget` object of class `"uPlot"`.
#' @export
#'
#' @examples
#' uPlot(temperatures[, c("date", "temperature")]) |>
#'   uColors(temperature = "black")
#'
#' uPlot(temperatures[, c("date", "low", "high")]) |>
#'   uColors(
#'     low = "blue",
#'     high = "red"
#'   )
uColors <- function(uplot, ...) {
  args <- list(...)
  for (i in seq_along(args)) {
    uplot <- uSeries(uplot, series = names(args)[i], stroke = args[[i]])
  }
  uplot
}




#' Cursor configuration
#'
#' @param uplot Chart created with [uPlot()].
#' @param ... Cursor options, see examples. Options are merged with
#'  existing ones, so `uCursor()` can be called several times.
#'
#' @return An `htmlwidget` object of class `"uPlot"`.
#' @export
#'
#' @example examples/ex-uCursor.R
uCursor <- function(uplot, ...) {
  check_uplot(uplot)
  uplot$x$config$options$cursor <- modifyList(
    x = uplot$x$config$options$cursor %||% list(),
    val = list(...)
  )
  return(uplot)
}




#' Draw bands between series
#'
#' @param uplot Chart created with [uPlot()].
#' @param lower Name of the lower series.
#' @param upper Name of the upper series.
#' @param fill Fill color.
#' @param ... Other options.
#'
#' @return An `htmlwidget` object of class `"uPlot"`.
#' @export
#'
#' @example examples/ex-uBands.R
uBands <- function(uplot, lower, upper, fill, ...) {
  check_uplot(uplot)
  stopifnot(
    "'lower' must be a character of length 1" = is.character(lower) & identical(length(lower), 1L)
  )
  stopifnot(
    "'upper' must be a character of length 1" = is.character(upper) & identical(length(upper), 1L)
  )
  lower_index <- find_series_index(uplot, lower)
  upper_index <- find_series_index(uplot, upper)
  uplot$x$config$options$bands <- append(
    uplot$x$config$options$bands,
    list(drop_nulls(list(
      series = c(upper_index, lower_index) - 1,
      fill = fill,
      ...
    )))
  )
  return(uplot)
}




#' X axis configuration
#'
#' @param uplot Chart created with [uPlot()].
#' @param ... Axis options, merged with existing ones.
#'
#' @return An `htmlwidget` object of class `"uPlot"`.
#' @export
#'
#' @example examples/ex-uAxesX.R
uAxesX <- function(uplot, ...) {
  check_uplot(uplot)
  axes <- init_axes(uplot$x$config$options$axes)
  axes[[1]] <- modifyList(axes[[1]], list(...))
  uplot$x$config$options$axes <- axes
  return(uplot)
}


#' Y axis configuration
#'
#' @param uplot Chart created with [uPlot()].
#' @param ... Axis options, merged with existing ones.
#' @param scale Scale key of the axis to configure: use a new key (e.g. `"y2"`)
#'  to create a second y-axis, and set the same `scale` on series
#'  with [uSeries()] to plot them on this axis.
#'
#' @return An `htmlwidget` object of class `"uPlot"`.
#' @export
#'
#' @example examples/ex-uAxesY.R
uAxesY <- function(uplot, ..., scale = "y") {
  check_uplot(uplot)
  stopifnot("'scale' must be a character of length 1" = is.character(scale) && length(scale) == 1)
  axes <- init_axes(uplot$x$config$options$axes)
  # find the axis associated with the scale (default scale is "y")
  idx <- NULL
  for (i in seq(2, length(axes))) {
    if (identical(axes[[i]]$scale %||% "y", scale)) {
      idx <- i
      break
    }
  }
  if (is.null(idx))
    idx <- length(axes) + 1
  current <- if (idx <= length(axes)) axes[[idx]] else NULL
  new <- list(...)
  if (!identical(scale, "y"))
    new$scale <- scale
  axes[[idx]] <- modifyList(current %||% list(), new)
  uplot$x$config$options$axes <- axes
  return(uplot)
}



# uPlot only draws the axes provided: make sure x and y axes exist
init_axes <- function(axes) {
  empty <- structure(list(), names = character(0)) # serialized as {}
  axes <- axes %||% list()
  if (length(axes) < 1 || is.null(axes[[1]]))
    axes[[1]] <- empty
  if (length(axes) < 2 || is.null(axes[[2]]))
    axes[[2]] <- empty
  axes
}

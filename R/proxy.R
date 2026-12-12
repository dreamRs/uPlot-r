
#' Call a proxy method
#'
#' @param proxy  A \code{proxy} \code{htmlwidget} object.
#' @param name Proxy method.
#' @param ... Arguments passed to method.
#'
#' @return A \code{htmlwidgetProxy} \code{htmlwidget} object.
#' @noRd
.call_proxy <- function(proxy, name, ...) {
  if (!"htmlwidgetProxy" %in% class(proxy))
    stop("This function must be used with a htmlwidgetProxy object", call. = FALSE)
  proxy$session$sendCustomMessage(
    type = sprintf("uplot-%s", name),
    message = drop_nulls(list(id = proxy$id, ...))
  )
  proxy
}

#' Proxy for uPlot
#'
#' @param shinyId single-element character vector indicating the output ID of the
#'   chart to modify (if invoked from a Shiny module, the namespace will be added
#'   automatically).
#' @param session the Shiny session object to which the chart belongs; usually the
#'   default value will suffice.
#'
#' @return A `uProxy` object.
#'
#'
#' @export
#'
#' @importFrom shiny getDefaultReactiveDomain
#'
#' @example examples/shiny-proxy-setdata.R
uProxy <- function(shinyId, session = shiny::getDefaultReactiveDomain()) {
  if (is.null(session)) {
    stop("uProxy must be called from the server function of a Shiny app")
  }
  if (!is.null(session$ns) && nzchar(session$ns(NULL)) && substring(shinyId, 1, nchar(session$ns(""))) != session$ns("")) {
    shinyId <- session$ns(shinyId)
  }
  structure(
    list(
      session = session,
      id = shinyId,
      x = list()
    ),
    class = c("uProxy", "htmlwidgetProxy")
  )
}


is_proxy <- function(uplot) {
  inherits(uplot, "uProxy")
}


#' Redraw a chart
#'
#' @param uplot Proxy for a chart created with [uProxy()].
#' @param rebuildPaths If `FALSE` use cached series.
#' @param recalcAxes Recalculate axes.
#'
#' @return An `htmlwidget` object of class `"uPlot"` or a `uProxy` object.
#' @export
#'
#'
#' @example examples/shiny-proxy-series-deladd.R
uRedraw <- function(uplot, rebuildPaths = TRUE, recalcAxes = TRUE) {
  if (is_proxy(uplot)) {
    proxy <- .call_proxy(
      proxy = uplot,
      name = "redraw",
      rebuildPaths = rebuildPaths,
      recalcAxes = recalcAxes
    )
    return(proxy)
  }
  check_uplot(uplot)
  warning("uRedraw: no method for uPlot object, can only be used with uProxy()")
  return(uplot)
}


#' Set chart data
#'
#' @param uplot Chart created with [uPlot()] or [uProxy()].
#' @param data The `data.frame` to use in chart (first column is the x-axis),
#'  or a `list` of arrays in the format expected by uPlot.
#' @param encoding How data are sent to the browser, see [uPlot()].
#'  By default, same encoding as the chart for an `uPlot()` object, `"auto"` for a proxy.
#'
#' @return An `htmlwidget` object of class `"uPlot"` or a `uProxy` object.
#' @export
#'
#' @examples
#' uPlot() |>
#'  uSetData(temperatures)
#'
#' @example examples/shiny-proxy-setdata.R
uSetData <- function(uplot, data, encoding = c("auto", "json", "binary")) {
  if (is_proxy(uplot)) {
    encoding <- match.arg(encoding)
    proxy <- .call_proxy(
      proxy = uplot,
      name = "setData",
      data = encode_data(as_uplot_data(data), encoding = encoding)
    )
    return(proxy)
  }
  check_uplot(uplot)
  data <- as_uplot_data(data)
  series_nms <- attr(data, ".nms")
  if (missing(encoding) && !is.null(uplot$x$encoding)) {
    encoding <- uplot$x$encoding
  } else {
    encoding <- match.arg(encoding)
  }
  if (isTRUE(uplot$x$use_gzipped_json))
    encoding <- "gzip"
  uplot$x$config$data <- encode_data(data, encoding = encoding)
  if (!is.null(series_nms))
    uplot$x$series_nms <- series_nms
  if (length(uplot$x$config$options$series) < 1) {
    uplot$x$config$options$series <- default_series(series_nms)
  }
  return(uplot)
}


#' Update chart series
#'
#' @param uplot Chart created with [uPlot()] or [uProxy()].
#' @param seriesIdx Index of the serie to set.
#' @param show,focus Toggles series visibility or focus.
#' @param ... Options for the series, see [uSeries()].
#'
#' @return An `htmlwidget` object of class `"uPlot"` or a `uProxy` object.
#' @export
#'
#' @name proxy-series
#'
#' @example examples/shiny-proxy-series-visibility.R
#' @example examples/shiny-proxy-series-deladd.R
uSetSeries <- function(uplot, seriesIdx, show = NULL, focus = NULL) {
  if (is_proxy(uplot)) {
    proxy <- .call_proxy(
      proxy = uplot,
      name = "setSeries",
      seriesIdx = seriesIdx - 1,
      options = drop_nulls(list(show = show, focus = focus))
    )
    return(proxy)
  }
  check_uplot(uplot)
  warning("uSetSeries: no method for uPlot object, can only be used with uProxy()")
  return(uplot)
}

#' @export
#'
#' @rdname proxy-series
uAddSeries <- function(uplot, seriesIdx, ...) {
  if (is_proxy(uplot)) {
    proxy <- .call_proxy(
      proxy = uplot,
      name = "addSeries",
      seriesIdx = seriesIdx - 1,
      options = list(...)
    )
    return(proxy)
  }
  check_uplot(uplot)
  uplot <- uSeries(uplot, serie = seriesIdx, ...)
  return(uplot)
}

#' @export
#'
#' @rdname proxy-series
uDelSeries <- function(uplot, seriesIdx) {
  if (is_proxy(uplot)) {
    proxy <- .call_proxy(
      proxy = uplot,
      name = "delSeries",
      seriesIdx = seriesIdx - 1
    )
    return(proxy)
  }
  check_uplot(uplot)
  warning("uDelSeries: no method for uPlot object, can only be used with uProxy()")
  return(uplot)
}




#' Set the scale of a chart
#'
#' @param uplot Chart created with [uProxy()].
#' @param min,max Minimum and maximum values to display on the scale.
#' @param scaleKey Scale key: "x" or "y".
#'
#' @return An `htmlwidget` object of class `"uPlot"` or a `uProxy` object.
#' @export
#'
#' @example examples/shiny-proxy-setscale.R
uSetScale <- function(uplot, min, max, scaleKey = "x") {
  min <- to_num(min)
  max <- to_num(max)
  if (is_proxy(uplot)) {
    proxy <- .call_proxy(
      proxy = uplot,
      name = "setScale",
      scaleKey = scaleKey,
      limits = list(min = min, max = max)
    )
    return(proxy)
  }
  check_uplot(uplot)
  warning("uSetScale: no method for uPlot object, can only be used with uProxy()")
  return(uplot)
}



#' Call any uPlot method
#'
#' Low-level function to call a method of the uPlot instance
#' (see \url{https://github.com/leeoniya/uPlot/tree/master/docs#api}).
#'
#' @param proxy Proxy for a chart created with [uProxy()].
#' @param method Name of the method to call, e.g. `"setData"` or `"setSelect"`.
#' @param ... Arguments passed to the method, in the order expected by uPlot.
#'
#' @return A `uProxy` object.
#' @export
#'
#' @example examples/shiny-update-proxy.R
uCall <- function(proxy, method, ...) {
  stopifnot(
    "uCall can only be used with uProxy()" = is_proxy(proxy),
    "'method' must be a character of length 1" = is.character(method) && length(method) == 1
  )
  .call_proxy(
    proxy = proxy,
    name = "api",
    method = method,
    args = list(...)
  )
}

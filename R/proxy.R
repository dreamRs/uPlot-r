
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
#' @param rebuild_paths If `FALSE` use cached series paths.
#' @param recalc_axes Recalculate axes.
#'
#' @return An `htmlwidget` object of class `"uPlot"` or a `uProxy` object.
#' @export
#'
#'
#' @example examples/shiny-proxy-series-deladd.R
uRedraw <- function(uplot, rebuild_paths = TRUE, recalc_axes = TRUE) {
  if (is_proxy(uplot)) {
    proxy <- .call_proxy(
      proxy = uplot,
      name = "redraw",
      rebuildPaths = rebuild_paths,
      recalcAxes = recalc_axes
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
    data <- as_uplot_data(data)
    proxy <- .call_proxy(
      proxy = uplot,
      name = "setData",
      data = encode_data(data, encoding = encoding),
      names = attr(data, ".nms"),
      xType = attr(data, ".xtype")
    )
    return(proxy)
  }
  check_uplot(uplot)
  uplot$x$x_time <- get_x_time(data)
  data <- as_uplot_data(data)
  series_nms <- attr(data, ".nms")
  if (missing(encoding) && !is.null(uplot$x$encoding)) {
    encoding <- uplot$x$encoding
  } else {
    encoding <- match.arg(encoding)
  }
  uplot$x$config$data <- encode_data(data, encoding = encoding)
  if (!is.null(attr(data, ".xtype")))
    uplot$x$x_type <- attr(data, ".xtype")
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
#' @param series Name (column's name in data) or index of the series
#'  (the first series, index 1, is the x-axis).
#' @param index Position of the new series (index 1 is the x-axis).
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
uSetSeries <- function(uplot, series, show = NULL, focus = NULL) {
  check_series(series)
  if (is_proxy(uplot)) {
    proxy <- do.call(.call_proxy, c(
      list(proxy = uplot, name = "setSeries"),
      proxy_series(series),
      list(options = drop_nulls(list(show = show, focus = focus)))
    ))
    return(proxy)
  }
  check_uplot(uplot)
  warning("uSetSeries: no method for uPlot object, can only be used with uProxy()")
  return(uplot)
}

#' @export
#'
#' @rdname proxy-series
uAddSeries <- function(uplot, index, ...) {
  stopifnot("'index' must be a number" = is.numeric(index) && length(index) == 1)
  if (is_proxy(uplot)) {
    proxy <- .call_proxy(
      proxy = uplot,
      name = "addSeries",
      seriesIdx = index - 1,
      options = list(...)
    )
    return(proxy)
  }
  check_uplot(uplot)
  uplot <- uSeries(uplot, series = index, ...)
  return(uplot)
}

#' @export
#'
#' @rdname proxy-series
uDelSeries <- function(uplot, series) {
  check_series(series)
  if (is_proxy(uplot)) {
    proxy <- do.call(.call_proxy, c(
      list(proxy = uplot, name = "delSeries"),
      proxy_series(series)
    ))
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
#' @param scale Scale key: `"x"`, `"y"` or another scale defined in the chart.
#'
#' @return An `htmlwidget` object of class `"uPlot"` or a `uProxy` object.
#' @export
#'
#' @example examples/shiny-proxy-setscale.R
uSetScale <- function(uplot, min, max, scale = "x") {
  min <- to_num(min)
  max <- to_num(max)
  if (is_proxy(uplot)) {
    proxy <- .call_proxy(
      proxy = uplot,
      name = "setScale",
      scaleKey = scale,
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


# Series targeted in proxy messages: by name (resolved in JavaScript) or by index
proxy_series <- function(series) {
  if (is.character(series)) {
    list(seriesName = series)
  } else {
    list(seriesIdx = series - 1)
  }
}

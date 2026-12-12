
#' Hooks for drawing lines and rectangles
#'
#' @param uplot Chart created with [uPlot()].
#' @param xintercept,yintercept Coordinates for lines, can be vectors of
#'  several values to draw several lines.
#' @param xmin,xmax,ymin,ymax Coordinates for rectangles, can be vectors to draw several rectangles
#'  (`xmin` and `xmax`, or `ymin` and `ymax`, must have the same length).
#' @param color,fill Color.
#' @param width Width for lines (in CSS pixels).
#' @param dash Line dash pattern, e.g. `c(5, 5)`.
#' @param alpha Transparency parameter.
#' @param scale Scale key to use for y values, default to `"y"`.
#'
#' @return An `htmlwidget` object of class `"uPlot"`.
#' @export
#'
#' @name draw-lines-rectangles
#'
#' @example examples/ex-draw.R
uHookVLine <- function(uplot, xintercept, color = NULL, width = NULL, dash = NULL) {
  check_uplot(uplot)
  add_draw_hook(uplot, "drawVLine", list(
    xintercept = to_num(xintercept),
    color = color,
    width = width,
    dash = if (!is.null(dash)) I(dash)
  ))
}

#' @export
#'
#' @rdname draw-lines-rectangles
uHookHLine <- function(uplot, yintercept, color = NULL, width = NULL, dash = NULL, scale = NULL) {
  check_uplot(uplot)
  add_draw_hook(uplot, "drawHLine", list(
    yintercept = to_num(yintercept),
    color = color,
    width = width,
    dash = if (!is.null(dash)) I(dash),
    scale = scale
  ))
}

#' @export
#'
#' @rdname draw-lines-rectangles
uHookVRect <- function(uplot, xmin, xmax, fill = NULL, alpha = NULL) {
  check_uplot(uplot)
  stopifnot("'xmin' and 'xmax' must have the same length" = length(xmin) == length(xmax))
  add_draw_hook(uplot, "drawVRect", list(
    xmin = to_num(xmin),
    xmax = to_num(xmax),
    fill = fill,
    alpha = alpha
  ))
}

#' @export
#'
#' @rdname draw-lines-rectangles
uHookHRect <- function(uplot, ymin, ymax, fill = NULL, alpha = NULL, scale = NULL) {
  check_uplot(uplot)
  stopifnot("'ymin' and 'ymax' must have the same length" = length(ymin) == length(ymax))
  add_draw_hook(uplot, "drawHRect", list(
    ymin = to_num(ymin),
    ymax = to_num(ymax),
    fill = fill,
    alpha = alpha,
    scale = scale
  ))
}

add_draw_hook <- function(uplot, fun, params) {
  params <- drop_nulls(params)
  uplot$x$config$options$hooks$drawAxes <- c(
    as.list(uplot$x$config$options$hooks$drawAxes),
    list(
      JS(sprintf(
        "%s(%s)",
        fun,
        jsonlite::toJSON(params, auto_unbox = TRUE, digits = NA)
      ))
    )
  )
  return(uplot)
}

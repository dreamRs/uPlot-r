
#' Synchronize charts
#'
#' Charts created with the same `group` are synchronized: moving the cursor or zooming
#' in one chart is applied to the others.
#'
#' @param uplot Chart created with [uPlot()].
#' @param group Name of the group of charts to synchronize.
#' @param cursor Synchronize cursor position.
#' @param zoom Synchronize the x-axis range (zoom), whatever how it's changed:
#'  mouse selection, [uRangeSelector()], wheel zoom plugin, [uSetScale()] or [uSetData()].
#' @param series Synchronize series visibility and focus (when clicking or hovering
#'  the legend), series are matched by their position, so use this option with charts
#'  having the same series. Requires `cursor = TRUE`.
#' @param y Synchronize the cursor position on the y-axis, use it only
#'  with charts sharing the same y scale.
#'
#' @details Charts should have the same x-axis (e.g. same time period) for the
#'  cursor and the zoom synchronization to make sense.
#'
#'  [uTooltip()] is displayed only on the chart hovered, use `uTooltip(synced = TRUE)`
#'  to also display it on synchronized charts.
#'
#' @return An `htmlwidget` object of class `"uPlot"`.
#' @export
#'
#' @seealso `vignette("synchronization", package = "uPlot")`
#'
#' @example examples/ex-uSync.R
#' @example examples/shiny-sync.R
uSync <- function(uplot,
                  group,
                  cursor = TRUE,
                  zoom = TRUE,
                  series = FALSE,
                  y = FALSE) {
  check_uplot(uplot)
  is_flag <- function(x) isTRUE(x) || isFALSE(x)
  stopifnot(
    "'group' must be a character of length 1" = is.character(group) && length(group) == 1 && !is.na(group),
    "'cursor', 'zoom', 'series' and 'y' must be TRUE or FALSE" = is_flag(cursor) && is_flag(zoom) && is_flag(series) && is_flag(y)
  )
  if (series && !cursor)
    stop("uSync: 'series = TRUE' requires 'cursor = TRUE'.", call. = FALSE)
  if (cursor) {
    sync <- list(
      key = group,
      setSeries = series,
      scales = list("x", if (y) "y" else NULL)
    )
    if (!zoom) {
      # uPlot cursor sync also publishes mouse selection and double-click,
      # which zoom (or reset zoom) on synchronized charts: only publish cursor moves
      sync$filters <- list(
        pub = JS("(type) => type !== 'mousedown' && type !== 'mouseup' && type !== 'dblclick'")
      )
    }
    uplot$x$config$options$cursor$sync <- sync
  } else {
    uplot$x$config$options$cursor$sync <- NULL
  }
  uplot$x$syncZoom <- if (zoom) group else NULL
  return(uplot)
}

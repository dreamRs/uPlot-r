
#' Range selector
#'
#' Add a slider below the chart to select the range displayed on the x-axis.
#' Drag the handles to resize the selection, drag the selection to move it,
#' click on the slider to center the selection and double-click to reset the zoom.
#' The slider follows other zoom actions (mouse selection, wheel zoom, [uSetScale()]).
#'
#' @param uplot Chart created with [uPlot()].
#' @param start,end Initial range to display, `NULL` for the beginning / end of the data.
#'  Can be numeric, `Date` or `POSIXct`.
#' @param height Height of the slider (in pixels).
#' @param color Color of the selected range.
#' @param handle_color Color of the handles.
#' @param background Color of the slider background.
#' @param show_icon Display a magnifier icon on the left of the slider.
#'
#' @return An `htmlwidget` object of class `"uPlot"`.
#' @export
#'
#' @example examples/ex-uRangeSelector.R
uRangeSelector <- function(uplot,
                           start = NULL,
                           end = NULL,
                           height = 16,
                           color = "#4DA3FF",
                           handle_color = "#2F6FB3",
                           background = "#EFEFEF",
                           show_icon = TRUE) {
  check_uplot(uplot)
  if (identical(uplot$x$config$options$mode, 2))
    stop("uRangeSelector: not available for scatter charts (mode = 2).", call. = FALSE)
  stopifnot(
    "'height' must be a positive number" = is.numeric(height) && length(height) == 1 && height > 0,
    "'show_icon' must be TRUE or FALSE" = isTRUE(show_icon) || isFALSE(show_icon)
  )
  if (!is.null(start))
    start <- to_num(start)
  if (!is.null(end))
    end <- to_num(end)
  uplot$x$rangeSelector <- drop_nulls(list(
    start = start,
    end = end,
    height = height,
    color = color,
    handleColor = handle_color,
    background = background,
    showIcon = show_icon
  ))
  return(uplot)
}

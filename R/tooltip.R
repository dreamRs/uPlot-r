
#' Shared tooltip
#'
#' Display a tooltip with the values of all visible series at the cursor position.
#' Values are formatted with the `value` option of each series (see [uSeries()]),
#' as in the legend.
#'
#' @param uplot Chart created with [uPlot()].
#' @param date_format Format of the date displayed in the tooltip title
#'  (see `vignette("time-formatting")`), e.g. `"{DD}/{MM} at {HH}:{mm}"`.
#'  If `NULL`, the format of the legend is used.
#' @param sort Order of series in the tooltip: `"none"` (order of the series),
#'  `"desc"` or `"asc"` (sorted by value).
#' @param show_null Display series with a missing value.
#' @param hide_legend Hide the legend under the chart. Note that the legend
#'  allows to show/hide series.
#' @param offset Distance between the cursor and the tooltip (in pixels).
#' @param synced For charts synchronized with [uSync()]: display the tooltip on all
#'  charts of the group (`TRUE`) or only on the chart hovered (`FALSE`, default).
#'
#' @details The tooltip can be styled with CSS, using classes
#'  `.u-tooltip-shared` (container), `.u-tooltip-shared-title`,
#'  `.u-tooltip-shared-row`, `.u-tooltip-shared-marker`,
#'  `.u-tooltip-shared-value` and `.u-tooltip-shared-label`.
#'
#' @return An `htmlwidget` object of class `"uPlot"`.
#' @export
#'
#' @example examples/ex-uTooltip.R
uTooltip <- function(uplot,
                     date_format = NULL,
                     sort = c("none", "desc", "asc"),
                     show_null = FALSE,
                     hide_legend = FALSE,
                     offset = 15,
                     synced = FALSE) {
  check_uplot(uplot)
  if (identical(uplot$x$config$options$mode, 2))
    stop("uTooltip: not available for scatter charts (mode = 2).", call. = FALSE)
  sort <- match.arg(sort)
  stopifnot(
    "'date_format' must be NULL or a character of length 1" = is.null(date_format) || (is.character(date_format) && length(date_format) == 1),
    "'show_null' must be TRUE or FALSE" = isTRUE(show_null) || isFALSE(show_null),
    "'hide_legend' must be TRUE or FALSE" = isTRUE(hide_legend) || isFALSE(hide_legend),
    "'offset' must be a number" = is.numeric(offset) && length(offset) == 1,
    "'synced' must be TRUE or FALSE" = isTRUE(synced) || isFALSE(synced)
  )
  uplot$x$tooltip <- drop_nulls(list(
    dateFormat = date_format,
    sort = sort,
    showNull = show_null,
    offset = offset,
    synced = synced
  ))
  if (hide_legend)
    uplot$x$config$options$legend$show <- FALSE
  return(uplot)
}

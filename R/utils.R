
check_uplot <- function(x) {
  stopifnot(
    "uplot must be a uPlot() object." = inherits(x, "uPlot")
  )
}

drop_nulls <- function(x) {
  x[lengths(x) > 0]
}

all_numeric <- function(.data) {
  all(vapply(.data, FUN = is.numeric, FUN.VALUE = logical(1)))
}

`%||%` <- function(x, y) {
  if (is.null(x)) y else x
}

default_palette <- c(
  "#4E79A7", "#F28E2B", "#E15759", "#76B7B2", "#59A14F",
  "#EDC948", "#B07AA1", "#FF9DA7", "#9C755F", "#BAB0AC"
)

# Palette used for series colors, can be set with options(uPlot.palette = c(...))
get_palette <- function(n) {
  pal <- getOption("uPlot.palette", default = default_palette)
  rep_len(pal, n)
}

# Default series options: x series only has a label
default_series <- function(series_nms) {
  n <- length(series_nms)
  if (n < 1)
    return(list())
  strokes <- get_palette(max(n - 1, 0))
  lapply(seq_len(n), function(i) {
    if (i == 1) {
      list(label = series_nms[[1]])
    } else {
      list(label = series_nms[[i]], stroke = strokes[[i - 1]])
    }
  })
}

# Data to uPlot format: a list of arrays (unnamed), series names as attribute
as_uplot_data <- function(data) {
  if (is.null(data))
    return(NULL)
  if (is.data.frame(data))
    return(prepare_data(data))
  stopifnot("'data' must be a data.frame or a list" = is.list(data))
  nms <- names(data)
  data <- unname(data)
  if (length(data) > 0 && inherits(data[[1]], c("Date", "POSIXt")))
    data[[1]] <- to_num(data[[1]])
  attr(data, ".nms") <- nms
  return(data)
}

prepare_data <- function(.data) {
  stopifnot(".data must be a data.frame or equivalent" = is.data.frame(.data))
  stopifnot(".data must have at least 2 columns" = ncol(.data) >= 2)
  stopifnot("First column of .data must be either a numeric, a Date or a POSIXct" = is.numeric(.data[[1]]) || inherits(.data[[1]], c("POSIXct", "Date")))
  stopifnot("All columns except first one of .data must be numeric" = all_numeric(.data[-1]))
  .nms <- names(.data)
  .data <- unname(as.list(.data))
  .data[[1]] <- to_num(.data[[1]])
  # I() avoid columns of length 1 to be serialized as scalar
  .data <- lapply(.data, function(x) I(as.numeric(x)))
  attr(.data, ".nms") <- .nms
  return(.data)
}


encode_data <- function(data, use_gzipped_json = FALSE) {
  if (!isTRUE(use_gzipped_json) || is.null(data))
    return(data)
  attr(data, ".nms") <- NULL
  as_gzjson_b64(data, na = "null", digits = NA)
}

# Convert x values to what uPlot expects (Date -> seconds since epoch)
to_num <- function(x) {
  if (inherits(x, "Date")) {
    as.numeric(x) * 86400
  } else {
    as.numeric(x)
  }
}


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

prepare_data <- function(.data) {
  stopifnot(".data must be a data.frame or equivalent" = is.data.frame(.data))
  stopifnot(".data must have at least 2 columns" = ncol(.data) >= 2)
  stopifnot("First column of .data must be either a numeric, a Date or a POSIXct" = is.numeric(.data[[1]]) || inherits(.data[[1]], c("POSIXct", "Date")))
  stopifnot("All columns except first one of .data must be numeric" = all_numeric(.data[-1]))
  .nms <- names(.data)
  .data <- unname(as.list(.data))
  .data[[1]] <- to_num(.data[[1]])
  attr(.data, ".nms") <- .nms
  return(.data)
}

prepare_options_series <- function(...) {
  opts <- list(...)
  lapply(
    X = seq_along(opts[[1]]),
    FUN = function(i) {
      lapply(X = opts, FUN = `[[`, i)
    }
  )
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

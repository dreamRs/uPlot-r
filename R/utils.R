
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
  if (is.data.frame(data)) {
    x_type <- get_x_type(data[[1]])
    data <- prepare_data(data)
    attr(data, ".xtype") <- x_type
    return(data)
  }
  stopifnot("'data' must be a data.frame or a list" = is.list(data))
  nms <- names(data)
  data <- unname(data)
  x_type <- if (length(data) > 0) get_x_type(data[[1]]) else get_x_type(NULL)
  if (length(data) > 0 && inherits(data[[1]], c("Date", "POSIXt")))
    data[[1]] <- to_num(data[[1]])
  attr(data, ".nms") <- nms
  attr(data, ".xtype") <- x_type
  return(data)
}

# Type of x values, used to convert back the range sent to Shiny (input$<id>_range)
get_x_type <- function(x) {
  if (inherits(x, "Date")) {
    list(type = "Date")
  } else if (inherits(x, "POSIXt")) {
    list(type = "POSIXct", tz = attr(as.POSIXct(x), "tzone")[1] %||% "")
  } else {
    list(type = "numeric")
  }
}

# Is the x-axis a time scale? FALSE for a data.frame whose first column is not a
# Date or a POSIXct, NULL otherwise: use uPlot default (TRUE), e.g. for a list
# with timestamps. Always overridden by option scales$x$time if provided.
get_x_time <- function(data) {
  if (is.data.frame(data) && !inherits(data[[1]], c("Date", "POSIXt")))
    return(FALSE)
  NULL
}

# Convert the range of the x-axis sent by the browser
convert_range <- function(data) {
  if (is.null(data) || is.null(data$min) || is.null(data$max))
    return(NULL)
  range <- c(as.numeric(data$min), as.numeric(data$max))
  type <- data$type %||% "numeric"
  if (identical(type, "Date")) {
    range <- as.Date(c(floor(range[1] / 86400), ceiling(range[2] / 86400)), origin = "1970-01-01")
  } else if (identical(type, "POSIXct")) {
    tz <- data$tz %||% ""
    range <- as.POSIXct(range, origin = "1970-01-01", tz = tz)
  }
  range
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


# Number of values from which "auto" encoding uses binary
binary_threshold <- 1e4

# Data can be sent as binary if it's a list of numeric vectors (not mode 2 / scatter data)
is_binary_compatible <- function(data) {
  is.list(data) && length(data) > 0 && all(vapply(
    X = data,
    FUN = function(x) is.atomic(x) && (is.numeric(x) || all(is.na(x))),
    FUN.VALUE = logical(1)
  ))
}

b64_numeric <- function(x, size = 8) {
  jsonlite::base64_enc(writeBin(as.numeric(x), raw(), size = size, endian = "little"))
}

# Integer types used to pack values (min value of each type is used for NA)
int_types <- list(
  i8 = list(size = 1L, max = 127),
  i16 = list(size = 2L, max = 32767),
  i32 = list(size = 4L, max = 2147483647)
)

# Lossless packing of numeric values as integers:
# if values have at most 4 decimals, they are multiplied by 10^d and stored
# in the smallest integer type possible (1, 2 or 4 bytes instead of 8).
# Values are packed only if they can be exactly restored (int / 10^d).
pack_integers <- function(x, has_na) {
  vals <- if (has_na) x[!is.na(x)] else x
  if (length(vals) < 1 || !all(is.finite(vals)))
    return(NULL)
  for (d in 0:4) {
    scale <- 10^d
    v <- vals * scale
    if (max(abs(v)) >= int_types$i32$max)
      return(NULL)
    v <- round(v)
    # strict check: JS will compute int / scale, result must be identical
    if (all(v / scale == vals)) {
      for (type in names(int_types)) {
        type_max <- int_types[[type]]$max
        if (min(v) >= -type_max && max(v) <= type_max) {
          ints <- round(x * scale)
          # NA sentinel: min value of the type
          # (for 32-bit integers, it's the representation of NA_integer_)
          if (type != "i32")
            ints[is.na(ints)] <- -type_max - 1
          return(list(
            type = type,
            scale = scale,
            data = jsonlite::base64_enc(writeBin(
              as.integer(ints), raw(), size = int_types[[type]]$size, endian = "little"
            ))
          ))
        }
      }
    }
  }
  return(NULL)
}

encode_column <- function(x, is_x = FALSE) {
  x <- as.numeric(x)
  n <- length(x)
  has_na <- anyNA(x)
  # regularly spaced x values (e.g. time series): only send start and step
  if (is_x && n > 2 && !has_na) {
    step <- x[2] - x[1]
    if (all(x == x[1] + (seq_len(n) - 1) * step)) {
      return(list(type = "seq", n = n, data = b64_numeric(c(x[1], step))))
    }
  }
  packed <- pack_integers(x, has_na)
  if (!is.null(packed)) {
    return(c(list(n = n, na = has_na), packed))
  }
  list(type = "f64", n = n, na = has_na, data = b64_numeric(x))
}

encode_binary <- function(data) {
  list(
    binary = TRUE,
    columns = lapply(
      X = seq_along(data),
      FUN = function(i) encode_column(data[[i]], is_x = i == 1)
    )
  )
}

# Encode data to be sent to the browser:
#  * json: data as is (serialized by htmlwidgets)
#  * binary: numeric vectors as base64 encoded binary arrays
#  * gzip: gzipped JSON
#  * auto: binary for large data (when possible), json otherwise
encode_data <- function(data, encoding = "json") {
  if (is.null(data))
    return(data)
  if (identical(encoding, "gzip")) {
    attr(data, ".nms") <- NULL
    return(as_gzjson_b64(data, na = "null", digits = NA))
  }
  compatible <- is_binary_compatible(data)
  if (identical(encoding, "auto")) {
    encoding <- if (compatible && sum(lengths(data)) >= binary_threshold) "binary" else "json"
  }
  if (identical(encoding, "binary")) {
    if (!compatible) {
      warning("Data can't be encoded as binary, JSON is used instead.", call. = FALSE)
      return(data)
    }
    return(encode_binary(data))
  }
  return(data)
}

# Convert x values to what uPlot expects (Date -> seconds since epoch)
to_num <- function(x) {
  if (inherits(x, "Date")) {
    as.numeric(x) * 86400
  } else {
    as.numeric(x)
  }
}


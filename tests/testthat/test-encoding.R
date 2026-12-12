decode_b64 <- function(col) {
  bytes <- jsonlite::base64_dec(col$data)
  if (col$type %in% c("f64", "seq"))
    return(readBin(bytes, "numeric", n = length(bytes) / 8, size = 8, endian = "little"))
  size <- c(i8 = 1, i16 = 2, i32 = 4)[[col$type]]
  ints <- readBin(bytes, "integer", n = length(bytes) / size, size = size, endian = "little")
  ints / col$scale
}

test_that("auto encoding uses JSON for small data and binary for large data", {
  small <- uPlot(temperatures)
  expect_type(small$x$config$data, "list")
  expect_null(small$x$config$data$binary)
  big <- uPlot(eco2mix[, 1:2])
  expect_true(big$x$config$data$binary)
  expect_length(big$x$config$data$columns, 2)
  expect_identical(big$x$encoding, "auto")
})

test_that("regularly spaced x values are encoded as start and step", {
  p <- uPlot(data.frame(x = seq(10, 100, by = 10), y = 1:10), encoding = "binary")
  col <- p$x$config$data$columns[[1]]
  expect_identical(col$type, "seq")
  expect_identical(col$n, 10L)
  expect_identical(decode_b64(col), c(10, 10))
})

test_that("values are packed as small integers when lossless", {
  enc <- function(y) uPlot:::encode_column(y)
  expect_identical(enc(c(1, -5, 100))$type, "i8")
  expect_identical(enc(c(1, 30000))$type, "i16")
  expect_identical(enc(c(1, 1e6))$type, "i32")
  col <- enc(c(1.5, 2.25, -3))
  expect_identical(col$type, "i16")
  expect_identical(col$scale, 100)
  expect_identical(decode_b64(col), c(1.5, 2.25, -3))
  # not exactly representable: double precision
  expect_identical(enc(c(0.1 + 0.2, 1))$type, "f64")
  expect_identical(enc(rnorm(10))$type, "f64")
  expect_identical(enc(c(Inf, 1))$type, "f64")
  expect_identical(enc(c(3e9, 1))$type, "f64")
})

test_that("missing values are flagged and use a sentinel value", {
  col <- uPlot:::encode_column(c(1, NA, 3))
  expect_true(col$na)
  expect_identical(col$type, "i8")
  bytes <- jsonlite::base64_dec(col$data)
  expect_identical(readBin(bytes, "integer", n = 3, size = 1), c(1L, -128L, 3L))
  col <- uPlot:::encode_column(c(1e6, NA))
  expect_identical(col$type, "i32")
  expect_identical(readBin(jsonlite::base64_dec(col$data), "integer", n = 2, size = 4), c(1000000L, NA))
  expect_silent(uPlot:::encode_column(c(1e6, NA)))
  col <- uPlot:::encode_column(c(NA_real_, NA_real_))
  expect_identical(col$type, "f64")
  expect_true(col$na)
})

test_that("encoding can be forced", {
  p <- uPlot(eco2mix[, 1:2], encoding = "json")
  expect_null(p$x$config$data$binary)
  p <- uPlot(temperatures, encoding = "binary")
  expect_true(p$x$config$data$binary)
  p <- uPlot(temperatures, encoding = "gzip")
  expect_type(p$x$config$data, "character")
  expect_true(p$x$use_gzipped_json)
  p <- uPlot(temperatures, use_gzipped_json = TRUE)
  expect_identical(p$x$encoding, "gzip")
})

test_that("scatter data fall back to JSON", {
  expect_null(uScatter(rnorm(2e4), rnorm(2e4))$x$config$data$binary)
  expect_warning(
    uPlot:::encode_data(list(NULL, list(1:3, 1:3)), encoding = "binary"),
    "JSON is used instead"
  )
})

test_that("uSetData() keeps the encoding of the chart", {
  p <- uPlot(temperatures, encoding = "binary") |> uSetData(temperatures[1:10, ])
  expect_true(p$x$config$data$binary)
  p <- uPlot(temperatures, encoding = "binary") |> uSetData(temperatures[1:10, ], encoding = "json")
  expect_null(p$x$config$data$binary)
})

test_that("proxy uSetData() encodes large data as binary", {
  session <- fake_session()
  uProxy("plot", session = session) |> uSetData(eco2mix[, 1:2])
  expect_true(last_message(session)$message$data$binary)
  uProxy("plot", session = session) |> uSetData(temperatures)
  expect_null(last_message(session)$message$data$binary)
})

test_that("prepare_data converts a data.frame to a list of columns", {
  df <- data.frame(x = c(1, 2, 3), a = c(4, 5, 6), b = c(7, 8, 9))
  res <- uPlot:::prepare_data(df)
  expect_type(res, "list")
  expect_length(res, 3)
  expect_null(names(res))
  expect_identical(attr(res, ".nms"), c("x", "a", "b"))
})

test_that("prepare_data accepts integer, Date and POSIXct x values", {
  expect_identical(uPlot:::prepare_data(data.frame(x = 1:3, y = 1:3))[[1]], c(1, 2, 3))
  res <- uPlot:::prepare_data(data.frame(x = as.Date("1970-01-02"), y = 1))
  expect_identical(res[[1]], 86400)
  res <- uPlot:::prepare_data(data.frame(x = as.POSIXct("1970-01-01 00:01:00", tz = "UTC"), y = 1))
  expect_identical(res[[1]], 60)
})

test_that("prepare_data validates its input", {
  expect_error(uPlot:::prepare_data(list(1, 2)), "data.frame")
  expect_error(uPlot:::prepare_data(data.frame(x = 1:3)), "at least 2 columns")
  expect_error(uPlot:::prepare_data(data.frame(x = letters[1:3], y = 1:3)), "First column")
  expect_error(uPlot:::prepare_data(data.frame(x = 1:3, y = letters[1:3])), "must be numeric")
})

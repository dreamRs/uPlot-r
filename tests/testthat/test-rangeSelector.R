test_that("uRangeSelector() stores its parameters", {
  p <- uPlot(temperatures) |> uRangeSelector()
  rs <- p$x$rangeSelector
  expect_identical(rs$height, 16)
  expect_identical(rs$color, "#4DA3FF")
  expect_true(rs$showIcon)
  expect_null(rs$start)
  expect_null(rs$end)
})

test_that("uRangeSelector() converts start and end", {
  p <- uPlot(temperatures) |>
    uRangeSelector(start = as.Date("1970-01-02"), end = as.POSIXct("1970-01-03", tz = "UTC"))
  expect_identical(p$x$rangeSelector$start, 86400)
  expect_identical(p$x$rangeSelector$end, 172800)
})

test_that("calling uRangeSelector() twice replaces the slider", {
  p <- uPlot(temperatures) |>
    uRangeSelector(color = "red") |>
    uRangeSelector(color = "blue", show_icon = FALSE)
  expect_identical(p$x$rangeSelector$color, "blue")
  expect_false(p$x$rangeSelector$showIcon)
})

test_that("uRangeSelector() validates its inputs", {
  expect_error(uRangeSelector(list()), "uPlot\\(\\) object")
  expect_error(uRangeSelector(uPlot(temperatures), height = -1), "height")
  expect_error(uRangeSelector(uScatter(cars$speed, cars$dist)), "scatter")
})
